# User-Generated Art Asset Requests — Antigravity Audit

**Purpose:** The user has offered to generate missing art locally with Google Flow / Nano Banana 3 and place it directly in the project. The user is not able to upload files into ChatGPT. Antigravity must audit the exact current local project and produce a precise asset request manifest; ChatGPT will turn those specifications into ready-to-run prompts. Do not ask the user to relay messages or re-upload assets.

## Required immediate actions

1. Inspect the current working tree and exact runtime scripts/scenes/metadata on `ai/season1-production`.
2. Create/verify the local drop folder:
   `D:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY\raw_art\user_generated_s1\
   `
   This folder is local-only; do not commit the raw PNGs or expose the existing `raw_art/` directory.
3. Write the definitive, current inventory to `AI_BRIDGE/USER_ASSET_REQUESTS.md` in GitHub with every genuinely missing user-generatable asset.
4. For each requested asset include:
   - Priority (blocker / high / optional / deferred)
   - Exact destination filename and intended project path
   - Exact local source/drop filename expected
   - Target dimensions, per-cell dimensions, rows/columns/frame count, baseline, padding and transparent-background/chroma requirements
   - Exact animation names and frame order required by the runtime code
   - Character/style authority references (exact existing filenames from local `raw_art/` or existing game assets) and what each reference controls
   - Which existing atlas/scene/script will consume it
   - Whether a separate strip is safer than modifying an existing atlas
   - Validation/import checklist and acceptance test
   - A concise reason why reuse/procedural generation cannot satisfy the need
5. Audit all L03–L16 painted background files and scene references. The repo already contains 20 painted level backdrops under `assets/textures/backgrounds/`; do NOT request replacement backgrounds unless a specific level's currently linked file is genuinely missing, incorrect, visually inadequate, or lacks needed parallax separation. Identify exact filenames and whether existing backdrops can simply be wired/retouched.
6. Audit L03/L10 material gaps: determine whether new granite/steel deck textures, prop atlases or lighting cards are genuinely needed and specify tile dimensions/repeatability if so.
7. Verify Jashu's current atlas metadata: `assets/sprites/player/jashu_sheet.png` is 2048×2048, 8×8, 256px cells, baseline_y=246, 59 used cells and only 5 free cells. Existing animations already include idle, run, jump, fall, lane_hop, shoot_aim, parry, slash_combo, dodge, death, stone_recall_kneel, mind_cast, hurt and wall_run. Do not request duplicate idle/run/jump/wall-run. Determine whether ledge_grab, ledge_hang, shimmy, mantle/climb are referenced at runtime; prefer separate transparent animation strips if existing atlas capacity is insufficient. Preserve wall_run exactly.
8. Verify `hold_worker_sheet_meta.json`: it currently has idle/warn only, no walk. Determine required walk frames/fps/loop and import method. Do not ask for a whole new worker character; request only the missing animation strip if possible.
9. Verify current Rashid/Kareem boss sprite sheets and animation keys. The known gap is that the surrendered character sprite still visually shows a weapon in hand while a temporary 3D weapon prop is dropped. Determine exact separate empty-handed kneel/surrender frames needed for each character and whether both can share a template pose while preserving identity.
10. Check if other identified NPCs have any true missing poses needed for current campaign scenes. Do not request comic panels or final VO now; those remain deferred unless there is an actual playable-first blocker.

## Known candidate gaps (verify before listing as final)

- Jashu: ledge grab/hang, shimmy and mantle/climb animation coverage. Existing atlas is nearly full; inspect runtime animation naming and separate-strip support before setting specs.
- Quarry workers: a walk cycle for the existing worker sprite sheet (current metadata has idle/warn only).
- Rashid: empty-handed disarm/surrender/kneeling pose/animation.
- Kareem: empty-handed disarm/surrender/kneeling pose/animation.
- L03/L10: currently tracked dark flat steel deck material; determine whether a tileable material texture can fix it without any geometry/source art overhaul.
- Individual level backgrounds: inspect actual art and wiring; most painted panorama files already exist.

## Prompt-ready output format

Make `AI_BRIDGE/USER_ASSET_REQUESTS.md` a complete table plus per-asset spec sheets. No generic requests such as "make more backgrounds" or "improve animations." Each request must be independently generatable and use exact file names, transparent-background rules and grid dimensions. If an asset is not yet technically safe to integrate, mark it blocked pending the exact script/metadata change rather than inventing dimensions.

When finished, update `AI_BRIDGE/TASK_QUEUE.md` with the manifest path and mark this audit task done. Push a coherent commit and report the commit hash. Keep L01/L02 unchanged and preserve every canon lock, especially D08. Never read or touch `data/levels/s1_l02.json`.
