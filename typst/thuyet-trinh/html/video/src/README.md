# Demo videos

Scripts that recorded and composed `../demo-1.mp4` and `../demo-2.mp4` on the dev stack.
Run from a scratch folder (they read and write state, raw frames and `out/` next to themselves).

- `rec.mjs`: panes with a fake cursor, click ripple and highlight ring; CDP screencast frames; event log.
- `prep-d1.mjs` then `rec-d1.mjs`: Demo 1, two fresh quick accounts side by side, captured at 2x so the camera can zoom. The offer carries the address and the seller's Đồng ý is the order. `mkcfg.mjs <state> <raw> <out>` writes its compose config with the pair's names; `mklisting.mjs <state>` gives a dry-run pair another listing.
- `rec-d2a.mjs` (devseed seller, photo AI fill), `rec-d2bc.mjs` (quick buyer: search, scam warning, report; `WITH_D=1` also runs `rec-d2d.mjs`, the console agent with a throwaway admin).
- `rec-ring.mjs`: Demo 2 part D as it ships. The console assistant looks into a new scam report, finds three new accounts asking deposits to one bank account it only reads as a hidden name, the member reveals the number and approves suspending the three. First `stage-ring.mjs` (three quick sellers and buyers, `STATE`/`NAMES` for another ring), then `setup-staff.mjs` (throwaway admin's sign-in; `grant` gives the assistant `accounts.suspend` for the take, `restore` puts its capabilities back). Run with `STATE` and `SELLER` (the newest case's seller). A take suspends the ring, so a retake needs a new one; then `concat.sh` joins parts A–C, cut from the shipped clip at its black frame (1:46.6), with the new part.
- `prep-d2c.mjs`: off camera, a quick seller with the MacBook listing in `d2-state.json` for part C alone (`SKIP_B=1 NAME=… node rec-d2bc.mjs`); part C reports from the warning inside the chat. Delete the seller within 15 minutes.
- `ff-stream.py raw/d2r`: before composing part D, keeps fast-forward on tool-call waits only, so the text the agent streams plays at 1x.
- `compose.mjs <cfg>`: 1920x1080 clip with title card, role labels, step band and captions (Be Vietnam Pro); `ff` events play waits fast (`ffSpeed`, default 4) with a badge. It renders the overlays, then `camera.py` composites frame by frame: `zoom`/`unzoom` events move a pane's camera (eased), `act` events dim the idle pane. In `rec.mjs`, `zoom()` also spotlights the box in the page and `click(…, { punch: true })` leans in on a key click. A bad zoom can be dropped from `timeline.json` and recomposed without a retake. `concat.sh` joins Demo 2's parts.
- Cleanup helpers: `d2-listings.mjs`, `delacc.mjs`, `signout.mjs`, `capi.mjs`. Quick accounts can only be deleted within 15 minutes of creation.
- `pw.mjs` loads Playwright from another checkout's node_modules; point it at any Playwright 1.6x.
