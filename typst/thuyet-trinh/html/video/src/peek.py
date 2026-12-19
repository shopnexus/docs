# peek.py <rawdir> <t_seconds...>: side-by-side frames of every pane at those times -> peek/<name>.png
import json, sys, os, subprocess
d = sys.argv[1]; tl = json.load(open(f'{d}/timeline.json')); os.makedirs('peek', exist_ok=True)
for ts in sys.argv[2:]:
    t = float(ts) * 1000; files = []
    for name, p in tl['panes'].items():
        fr = [f for f in p['frames'] if f['t'] <= t] or p['frames'][:1]
        files.append(f"{d}/{name}/{fr[-1]['file']}")
    out = f"peek/{os.path.basename(d)}-{ts}.png"
    subprocess.run(['magick', 'montage', *files, '-tile', f'{len(files)}x', '-geometry', '+4+4', '-resize', '1400x', out], check=True)
    print(out)
