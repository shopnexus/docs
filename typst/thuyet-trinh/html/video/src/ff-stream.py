#!/usr/bin/env python3
# ff-stream.py <raw dir> [pane]: keep 'ff' only on tool-call waits; text the agent streams plays at 1x.
# Reads the recorded ff windows (timeline.prestream.json, made on first run) and finds runs of on-screen text
# growth in the frames: runs of 1 s or more at a window's ends, or 1.5 s or more inside, leave fast-forward.
import json, os, shutil, sys
import numpy as np
from PIL import Image

raw = sys.argv[1]; pane = sys.argv[2] if len(sys.argv) > 2 else 'staff'
orig = os.path.join(raw, 'timeline.prestream.json'); cur = os.path.join(raw, 'timeline.json')
if not os.path.exists(orig): shutil.copy(cur, orig)
tl = json.load(open(orig)); frames = tl['panes'][pane]['frames']
B = 500  # bucket ms

def active(a, b):
    """Bucket flags: True where the chat column changed in at least one frame."""
    prev, hits = None, {}
    for f in (f for f in frames if a <= f['t'] <= b):
        im = np.asarray(Image.open(os.path.join(raw, pane, f['file'])).convert('L'))
        ink = int((im[:, im.shape[1] * 2 // 15: im.shape[1] * 13 // 15] < 140).sum())
        if prev is not None and abs(ink - prev) > 30: hits[(f['t'] - a) // B] = True
        prev = ink
    return [hits.get(k, False) for k in range((b - a) // B + 1)]

events = [e for e in tl['events'] if e['type'] != 'ff']
ffs = [e for e in tl['events'] if e['type'] == 'ff']
for i in range(0, len(ffs), 2):
    a, b = ffs[i]['t'], ffs[i + 1]['t']
    act = active(a, b); n = len(act)
    runs, k = [], 0
    while k < n:
        if act[k]:
            j = k
            while j + 1 < n and act[j + 1]: j += 1
            runs.append((k, j)); k = j + 1
        else: k += 1
    slow = []
    for s, e in runs:
        ln = e - s + 1
        if (e >= n - 2 and ln >= 2) or (s <= 1 and ln >= 2) or ln >= 3: slow.append((a + s * B, min(b, a + (e + 1) * B)))
    # fast-forward the gaps between the 1x runs; drop gaps under 1 s
    t, segs = a, []
    for s, e in slow:
        if s - t >= 1000: segs.append((t, s))
        t = max(t, e)
    if b - t >= 1000: segs.append((t, b))
    print(f'{a}-{b}: 1x {[(s - a, e - a) for s, e in slow]} ff {[(s - a, e - a) for s, e in segs]}')
    for s, e in segs: events += [{'t': s, 'type': 'ff', 'on': True}, {'t': e, 'type': 'ff', 'on': False, 'ms': e - s}]
events.sort(key=lambda e: (e['t'], e['type'] != 'ff' or not e.get('on')))
tl['events'] = events
json.dump(tl, open(cur, 'w'), ensure_ascii=False)
