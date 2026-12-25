#!/usr/bin/env python3
"""Serves the deck on localhost and mirrors the phone into a virtual camera, so the deck shows it live.

Heals itself: scrcpy restarts when it stops, adb finds a wireless phone again by mDNS (a cable wins
when plugged), and the deck asks for a restart (POST /phone/restart) when its picture drops.
localhost, not file://: Chrome remembers the camera permission only for a real origin. Ctrl+C stops.
"""
import http.server, json, os, queue, re, signal, subprocess, sys, threading, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE.parent.parent / "out"
ADB = os.environ.get("ADB", str(Path.home() / "Android/Sdk/platform-tools/adb"))
DEV = "/dev/video9"
PORT = int(os.environ.get("PORT", "8765"))
state = {"phone": None, "mirror": False}
proc = None
last_kick = 0.0
kicks = 0


def log(*a):
    print(time.strftime("%H:%M:%S"), *a, flush=True)


def adb(*a, serial=None):
    cmd = [ADB] + (["-s", serial] if serial else []) + list(a)
    try:
        return subprocess.run(cmd, capture_output=True, text=True, timeout=15).stdout.strip()
    except subprocess.TimeoutExpired:  # weak Wi-Fi: the caller tries again
        return ""


def v4l2(*controls):
    subprocess.run(["v4l2-ctl", "-d", DEV, *(x for c in controls for x in ("-c", c))], capture_output=True)


def has_picture():
    """True once scrcpy has set its portrait frame size on the camera."""
    out = subprocess.run(["v4l2-ctl", "-d", DEV, "--get-fmt-video"], capture_output=True, text=True).stdout
    m = re.search(r"Width/Height\s*:\s*(\d+)/(\d+)", out)
    return bool(m) and int(m[2]) > int(m[1])


def keep_awake(phone):
    """Saves the phone's own settings, applies the talk's; False when the link dropped a step."""
    # the phone's own values live in a file, so a run that died without restoring can't lose them
    orig = json.loads(SAVED.read_text()) if SAVED.exists() else {}
    for key, value in TALK.items():
        now = adb("shell", "settings", "get", "system", key, serial=phone)
        if not now.isdigit():
            return False
        if now == value:
            continue
        if not orig.get(key, "").isdigit():
            orig[key] = now
            SAVED.parent.mkdir(exist_ok=True)
            SAVED.write_text(json.dumps(orig))
        adb("shell", "settings", "put", "system", key, value, serial=phone)
        if adb("shell", "settings", "get", "system", key, serial=phone) != value:
            return False
    return True


# only this phone: a shared network shows other people's devices too
# (its serial is in docs/tmp/phone-serial, which git ignores)
SERIAL_FILE = HERE.parents[2] / "tmp" / "phone-serial"
SERIAL = os.environ.get("PHONE_SERIAL") or (SERIAL_FILE.read_text().strip() if SERIAL_FILE.exists() else "")
if not SERIAL and not os.environ.get("ANDROID_SERIAL"):
    sys.exit(f"write the phone's serial (adb devices) to {SERIAL_FILE}")


def is_ours(device):
    return SERIAL in device or (":" in device and adb("-s", device, "shell", "getprop", "ro.serialno").strip() == SERIAL)


def find_phone():
    if os.environ.get("ANDROID_SERIAL"):
        return os.environ["ANDROID_SERIAL"]
    ready = [l.split("\t")[0] for l in adb("devices").splitlines()[1:] if l.endswith("\tdevice")]
    ready = [d for d in ready if is_ours(d)]
    cable = [d for d in ready if ":" not in d and "._adb" not in d]
    if cable or ready:
        return (cable or ready)[0]
    # wireless debugging moves its port, so look it up again
    for m in re.finditer(rf"adb-{SERIAL}\S*\s+_adb-tls-connect\._tcp\s+(\S+:\d+)", adb("mdns", "services")):
        adb("connect", m.group(1))
    return None


def supervise():
    global proc
    seen = set()
    while True:
        try:
            phone = find_phone()
        except Exception as e:  # adb itself hung or vanished
            log("adb:", e)
            phone = None
        state["phone"] = phone
        if not phone:
            log("no phone on adb yet")
            time.sleep(3)
            continue
        if phone not in seen:
            # for the talk the screen stays on; the setting goes back on exit
            if phone not in restore:
                restore.append(phone)
            if keep_awake(phone):
                seen.add(phone)
            else:
                log("screen timeout not set yet, trying again on the next start")
        log("mirroring", phone)
        # portrait only: a v4l2 camera cannot change its frame size mid-stream
        v4l2("keep_format=0")
        proc = subprocess.Popen(["scrcpy", "-s", phone, f"--v4l2-sink={DEV}", "--no-window", "--no-audio",
                                 "--no-control", "--max-size", "1600", "--capture-orientation=@0", *sys.argv[1:]])
        state["mirror"] = True
        state["since"] = time.time()
        # hold the format only once the picture is there, or the camera stays stuck at 640x480
        while proc.poll() is None and not has_picture():
            if time.time() - state["since"] > 25:
                log("no picture after 25 s, restarting scrcpy")
                proc.kill()
                break
            time.sleep(0.5)
        else:
            if proc.poll() is None:
                log("picture is on")
                # repeat the last frame while the phone's screen stands still, so a reader always gets one
                v4l2("sustain_framerate=1", "keep_format=1")
        proc.wait()
        state["mirror"] = False
        log("scrcpy stopped, restarting")
        time.sleep(1.5)


restore = []
listeners = []


def touches():
    """Reads the touchscreen with getevent and sends each frame's fingers (0..1 of the screen) to the deck."""
    while True:
        phone = state["phone"]
        if not phone:
            time.sleep(2)
            continue
        try:
            dev, mx, my = None, 1, 1
            for line in adb("shell", "getevent", "-lp", serial=phone).splitlines():
                if line.startswith("add device"):
                    cur = line.split()[-1]
                m = re.search(r"ABS_MT_POSITION_([XY])\s*: .*max (\d+)", line)
                if m:
                    dev = cur
                    if m.group(1) == "X": mx = int(m.group(2))
                    else: my = int(m.group(2))
            if not dev:
                time.sleep(5)
                continue
            log("touches from", dev)
            p = subprocess.Popen([ADB, "-s", phone, "shell", "getevent", "-l", dev], stdout=subprocess.PIPE, text=True)
            slot, fingers = 0, {}
            for line in p.stdout:
                f = line.split()
                if len(f) < 3:
                    continue
                code, val = f[1], f[2]
                if code == "ABS_MT_SLOT":
                    slot = int(val, 16)
                elif code == "ABS_MT_TRACKING_ID":
                    if val == "ffffffff": fingers.pop(slot, None)
                    else: fingers[slot] = [0, 0]
                elif code == "ABS_MT_POSITION_X" and slot in fingers:
                    fingers[slot][0] = round(int(val, 16) / mx, 4)
                elif code == "ABS_MT_POSITION_Y" and slot in fingers:
                    fingers[slot][1] = round(int(val, 16) / my, 4)
                elif code == "SYN_REPORT":
                    msg = json.dumps({str(k): v for k, v in fingers.items()})
                    for q in list(listeners):
                        q.put(msg)
            p.wait()
        except Exception as e:
            log("touches:", e)
        time.sleep(2)
TALK = {"screen_off_timeout": "1800000"}
SAVED = HERE.parents[2] / "tmp" / "phone-live-settings.json"


class Deck(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k):
        super().__init__(*a, directory=str(OUT), **k)

    def log_message(self, format, *args):
        pass

    def reply(self, code, body=b""):
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/phone/status":
            return self.reply(200, json.dumps(state).encode())
        if self.path == "/phone/touches":
            return self.stream()
        super().do_GET()

    def stream(self):
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        q = queue.Queue()
        listeners.append(q)
        try:
            while True:
                try:
                    msg = q.get(timeout=15)
                except queue.Empty:
                    msg = None  # keeps the connection alive
                self.wfile.write((f"data: {msg}\n\n" if msg else ": ping\n\n").encode())
                self.wfile.flush()
        except (BrokenPipeError, ConnectionResetError):
            pass
        finally:
            listeners.remove(q)

    def do_POST(self):
        global last_kick
        if self.path == "/phone/report":
            body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
            log("deck:", body.decode(errors="replace"))
            return self.reply(204)
        if self.path != "/phone/restart":
            return self.reply(404)
        # Two tabs or a stuck camera can ask over and over; restarting each time would only loop,
        # so wait for a fresh mirror to settle and back off: 8 s, 30 s, then once a minute.
        global kicks
        now = time.time()
        if now - last_kick > 120:
            kicks = 0
        wait = (8, 30, 60)[min(kicks, 2)]
        if proc and proc.poll() is None and now - state.get("since", 0) > 15 and now - last_kick > wait:
            last_kick, kicks = now, kicks + 1
            log("deck lost the picture, restarting scrcpy")
            proc.terminate()
        self.reply(204)


def main():
    if not Path(DEV).exists():
        subprocess.run(["sudo", "modprobe", "v4l2loopback", "video_nr=9", "card_label=Pixel 9", "exclusive_caps=1"], check=True)
    threading.Thread(target=supervise, daemon=True).start()
    threading.Thread(target=touches, daemon=True).start()
    # a plain kill puts the phone's settings back too
    signal.signal(signal.SIGTERM, lambda *_: (_ for _ in ()).throw(KeyboardInterrupt()))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", PORT), Deck)
    log(f"deck: http://localhost:{PORT}/thuyet-trinh.html")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        if proc and proc.poll() is None:
            proc.terminate()
        if restore and SAVED.exists():
            for key, old in json.loads(SAVED.read_text()).items():
                if old.isdigit():
                    adb("shell", "settings", "put", "system", key, old, serial=restore[-1])
            SAVED.unlink()


if __name__ == "__main__":
    main()
