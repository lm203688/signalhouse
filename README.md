# Hidden Ones: The Signal House

A story-rich 7×7 lamp-signal mystery for iPhone and iPad, built with Godot 4.8. One-time paid ($3.99), English only, fully offline, no ads and no in-app purchases.

## Story

Cinder Point, 3 November 1931, 11:40 p.m. Three years after the trawler *Maid of Rye* broke on Cinder Shoal with nine hands lost, the Harbour Board inquiry still blames junior lamp-man Thomas Wray for leaving the signal house dark. His sister Clara, a signals clerk at the Admiralty, climbs the ridge with a brass switch key and four pencil words: **TWENTY-FOUR LAMPS. ALL MUST BURN.**

## Rules

- Every board is a 7×7 matrix of 49 brass signal lamps, some burning and some dark.
- Press any lamp: it flips together with its up, down, left and right neighbours (a cross of three to five lamps).
- Wake the board by making all 49 lamps burn.
- 7×7 Lights Out has nullity zero: every board has exactly one press set that solves it, and that set is the unique optimal solution.
- HINT presses one lamp from the unique optimal solution of the current board, recomputed after any detour. UNDO and RESET are free. No timer and no fail state.
- A clean solve at or under par with no hints gives **CLEAN SIGNAL** and 100; each hint costs 8, floor 50.
- After each chapter's fourth board, choose to LIGHT the room or KEEP it dark. Four or more LIGHT choices lead to **LIGHT THE SIGNAL HOUSE**; otherwise **DARKEN THE SIGNAL HOUSE**.

## Campaign

24 boards across 6 chapters: The Watch Room, The Oil Cellar, The Clockwork Gallery, The Relay Floor, The Chart Store, The Great Lamp. Par ramps from 10 to 37 presses. Four characters unlock as the night unfolds.

## Layout

- `scripts/signal_state.gd` — pure rules state (taps, rewind, hint, scoring, save/load)
- `scripts/level_data.gd` — generated 24 boards (deterministic from `tools/gen_levels.py`)
- `scripts/data.gd` — story, cast, chapters, endings
- `scripts/main.gd`, `board_view.gd`, `tray_view.gd`, `scene_view.gd`, `crest_view.gd`, `backdrop_view.gd` — scene and UI
- `scripts/capture_shots.gd` — deterministic screenshot fixture
- `tests/test_rules.gd`, `tests/test_playthrough.gd` — rules and full Main-scene playthrough
- `tools/gen_levels.py`, `tools/gen_assets.py`, `tools/make_store_shots.py`
- `index.html`, `privacy.html`, `support.html` — public site

## Run

```sh
godot --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
python3 tools/gen_levels.py   # deterministic; CI diffs the output
python3 tools/gen_assets.py   # icon + synthesised audio
```

CI captures 720×1280, 1320×2868 and 2064×2752 screenshots and composes App Store art.

## Privacy

No accounts, no analytics, no ads, no third-party SDKs, no network. Progress stays in local device storage. See `privacy.html`.