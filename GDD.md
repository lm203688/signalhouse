# GDD — Hidden Ones: The Signal House (G25)

## Identity

- **Title:** Hidden Ones: The Signal House
- **Subtitle:** A storm-night lamp mystery
- **Tagline:** Every lamp keeps a shadow of the night it burned.
- **Bundle:** com.lixing.hiddenones.signalhouse
- **SKU:** HIDDEN25SIGNALHOUSE
- **Platform:** iPhone / iPad, iOS 16+, Godot 4.8, Xcode 27 / iOS 27 SDK archive
- **Price:** USA $3.99, paid up front, no IAP, no ads, no subscriptions
- **Availability:** 174 of 175 App Store territories (all except mainland China)
- **Languages:** English only
- **Orientation:** portrait; responsive canvas 360×640 base, expands to tall phones and iPad

## Pillars

1. One exact solution per board. 7×7 Lights Out has a zero-dimensional nullspace, so every reachable state has a unique clearing press set; the minimum number of presses is its weight.
2. Kind puzzle. No timer, no move limit, no fail state. HINT and UNDO and RESET are always free.
3. Story earned board by board. Each woken board releases a physical clue and a line of dialogue; each chapter closes with a moral choice about whether the room is lit tonight or kept dark for a slower court.
4. Atmosphere. Storm-night coastal signal house, brass sockets, amber lamps, rain and a turning Great Lamp.

## Rules

- 7×7 grid, 49 lamps, represented as a 49-bit integer `mask` (bit = 1 burns).
- Press at flat index `i`: `mask ^= cross_mask(i)`, where `cross_mask(i)` contains `i` and its valid up/down/left/right neighbours.
- Solved when `mask == (1<<49)-1`.
- `optimal_press(state_mask)` row-chases all 128 possible first-row patterns. Exactly one yields a zero last row; its press bitmask is the unique solution.
- `HINT` computes `optimal_press(mask)` from the current position and presses the lowest-index bit. Works even after detours.
- Scoring: clean (no hints, moves ≤ par) = 100; otherwise `max(50, 100 - 8*hints)`.
- `UNDO` pops history and XORs the same cross back. `RESET` reloads the board.

## Campaign structure

- 24 boards = 6 chapters × 4 boards.
- Par curve: `[10,11,12,14,15,16,17,18,19,21,22,23,24,25,26,28,29,30,31,32,33,35,36,37]`.
- Generation (`tools/gen_levels.py`, seed 20261225): for each board, choose `solution` = `par` distinct cells from `rng.sample(range(49), par)`, set `initial = FULL XOR xor_of_crosses(solution)`; assert `optimal_press(initial) == solution`. This guarantees `par` is the true minimum and the press count is exact.
- After each chapter's 4th board, choice: `develop` (LIGHT) or `dark` (KEEP DARK). `develop_count() >= 4` → `develop` ending, else `dark` ending.
- Endings: **LIGHT THE SIGNAL HOUSE** / **DARKEN THE SIGNAL HOUSE**, each body > 500 chars.

## Narrative

Cinder Point, 3 November 1931, 11:40 p.m. – 1:15 a.m.

Three years earlier the trawler *Maid of Rye* struck Cinder Shoal at 00:19 and nine hands drowned. The Board of Trade inquiry relied on the signal house watch log, which said junior lamp-man Thomas Wray left the starter bank dark. In truth Sir Edmund Craye, Chairman of the Harbour Board and owner of the Craye Steam Line, had his tramp steamer *Grey Heron* run the Cinder channel without lights carrying untaxed spirits and rifles. To keep the coastguard record clear, his clerk drained the oil reservoir, pinned the striking clock, cut the Great Lamp coil and copied Thomas's hand in blue-black ink into a grey watch book. Thomas drowned trying to relight the signal. His sister Clara Wray, Admiralty signals clerk, returns with the brass switch key and her brother's pencil note: TWENTY-FOUR LAMPS. ALL MUST BURN.

### Cast
- **Clara Wray** — Admiralty signals clerk, Thomas's sister (player).
- **Aldous Pike** — relief keeper, 26 years on the lamp floor, kept silent at the inquiry.
- **Dr. Muriel Fen** — coast medical officer, keeps the true casualty roll (nine names, not seven).
- **Sir Edmund Craye** — Chairman of the Harbour Board, owner of the Craye Steam Line, arrives at 1:15 to open the station as a museum.

### Chapters and choices
1. **The Watch Room** (11:40 p.m.) — LIGHT THE WATCH ROOM / KEEP THE WATCH DARK.
2. **The Oil Cellar** (12:02 a.m.) — OPEN THE RESERVE COCKS / SEAL THE RESERVE COCKS.
3. **The Clockwork Gallery** (12:24 a.m.) — START THE CLOCKWORK / LET THE WEIGHTS SLEEP.
4. **The Relay Floor** (12:45 a.m.) — THROW THE RELAYS / HOLD THE RELAYS DOWN.
5. **The Chart Store** (1:00 a.m.) — READ THE BOOK ALOUD / POCKET THE BOOK.
6. **The Great Lamp** (1:12 a.m.) — LIGHT THE GREAT LAMP / KEEP THE GREAT LAMP DARK.

All places, companies and persons are fictional; no real events or protected third-party content are referenced.

## UX and accessibility

- Portrait layout: header (chapter/board, HINT/UNDO/MENU), 160px story scene with dialogue strip, 40px goal strip with 7×7 mini lamp map, square lamp board, 72px status tray (lit pressure, par/turns/hints, 24-lamp strip), info line, footer.
- Views: `backdrop_view` (procedural storm coast), `scene_view` (six chapter interiors + four portraits), `board_view` (brass sockets and warm lamps, hint ring, spark/ring fx), `tray_view`, `crest_view` (lighthouse crest).
- Settings: Reduce Motion, High Contrast, Large Text, Sound. Persisted locally with progress (`user://signalhouse_save.json`).
- Overlays: title, how-to, characters, settings, chapter intro, board complete, choice, chapter outro, ending, menu, stuck recovery.

## Audio

Synthesised WAV via `tools/gen_assets.py`: 12s storm drone bed, set, clear, combo, hint, undo, deny, print, seal, chime, click. No external samples.

## Art

All visuals procedural in Godot `_draw` plus a generated 1024×1024 icon (banded lighthouse with turning amber beams over a 7×7 lamp matrix and sea waves).

## Technical

- Godot 4.8 GL Compatibility; base viewport 360×640, canvas_items stretch, portrait.
- Tests: `tests/test_rules.gd` (data, all 24 boards, cross/tap, undo/reset, hints/scoring, progression/endings, save/corruption, meta) and `tests/test_playthrough.gd` (real Main scene through overlays, 24 boards, both endings, resume).
- Screenshot fixture `scripts/capture_shots.gd` produces 17 deterministic frames at 720×1280, 1320×2868, 2064×2752.
- Store art: 6 iPhone 6.7"/6.9" (1320×2868, APP_IPHONE_67) and 6 iPad 13" (2064×2752, APP_IPAD_PRO_3GEN_129).