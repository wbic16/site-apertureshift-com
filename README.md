# apertureshift.com — Ultima

This site primarily hosts **Ultima**, the Time Computer: the ultimate
emulator, where every machine in our alternate history of computing
lives in one shared record. The founding machine — the Bux quad-box,
four Apple II-class machines booting the Phext, Inc. ROM — already
runs in the browser, and the build improves daily on the road from
1977 to 1982.

- **`/`** — the Ultima front page.
- **`/ultima/`** — the workstation: the real Bux quad-box, compiled
  to WebAssembly. Built from `wbic16/time-computer` by
  `build-ultima.sh` (the pinned revision lives in that script);
  the built files are committed under `ultima/`.
- **`/games.html`** — **Roads to the Future**, Ultima's games shelf:
  the hub and the XP Road Card.
- **The eighteen games**, at the paths they have always had:
  - **0–2 · First Taps** — `tap-home.html`, `zap-listen-mode.html`
  - **3–5 · First Bricks** — `sort-the-scrolls.html`, `one-number-road.html`, `echo-tiles.html`
  - **6–9 · Roads and Atlas** — `nine-numbers.html`, `word-home.html`, `zap-zoom-echo.html`
  - **10–12 · Builders** — `scroll-seeker.html`, `place-a-word.html`
  - **13–15 · Systems** — `kardashev-climb.html`, `find-it-fast.html`, `exocortex-quest-i.html`
  - **16–17 · Mechanism and Meaning** — `neuralese.html`, `the-long-road.html`
  - **18–20 · The Hand-off** — `your-own-archive.html`, `runway.html`, `the-choir.html`
- **`about.html` / `legal.html`** — about the games, and the privacy,
  terms, license, and grant pages. The grant's design of record lives
  in `GRANT-PROCESS.md`; `ANTI-VIRAL.md` explains why the games
  re-deal themselves after every solution.

The XP Road Card (on `games.html`) carries the stamps: finish all
eighteen games to earn a Volumen-class Wavefront grant of disk space
on edit.phext.io. Stamps live only in the player's browser, on this
origin — the games kept their paths in the reprise so stamps and
links survive.

Everything here: free forever, no sign-up, no ads, no tracking —
nothing is collected or sent anywhere.
Deploying: see `deploy/README.md`. MIT licensed — see `LICENSE`.

Copyright (c) 2026 Phext, Inc.
