# JASHU: TOMB OF THE ECLIPSE — 2.5D PARALLAX & VFX PROMPT PACK

Generate these in Google Flow / Nano Banana 3 using only supported wide ratios (`21:9`, `16:9`, `4:1`).
Do NOT use `2:1`.
Save every generated PNG directly into `raw_art/STORY NOVELS/` using the exact filename below.
Transparent cutout layers use pure flat `#FF00FF` magenta background so they cut cleanly with zero fringe.

---

## HOW THE 4-PLANE 2.5D PARALLAX WORKS

This matches `systems/backdrop_layer.gd` and `systems/foreground_parallax_layer.gd` cleanly under `gl_compatibility` while staying under the 45 MB APK limit (~3–5 MB total when resized and imported as lossy WebP/VRAM compressed):

| Plane | Z Depth | Scroll Speed | Ratio | Background | Role |
|---|---|---|---|---|---|
| Plane 0 — Far Sky | `-34 m` | `0.08x` | `21:9` | Opaque | Sky, moon, clouds, distant horizon silhouette |
| Plane 1 — Mid-Far | `-20 m` | `0.28x` | `21:9` | `#FF00FF` upper | Distant cranes, pyramids, arches, cliffs, ships |
| Plane 2 — Mid-Near | `-10 m` | `0.55x` | `21:9` | `#FF00FF` upper | Closer columns, gantries, rigging, cave ribs |
| Plane 3 — Gameplay | `0 m` | `1.00x` | Existing | — | Playable floors, props, Jashu, enemies |
| Plane 4 — Foreground | `+2.3 m` | `1.25x` | `4:1` | `#FF00FF` | Sparse dark edge silhouettes (open center!) |

**Hard Art Rules For Every Seamless Strip:**
- Left edge and right edge must align horizontally for infinite tiling.
- NO characters, NO text, NO letters, NO logos, NO UI, NO glowing beams crossing the middle.
- Plane 1 and Plane 2 keep elements in the lower 70% with pure `#FF00FF` above.
- Plane 4 keeps elements ONLY at extreme bottom edge or upper corners so Jashu is never hidden.
- Keep one consistent graphic-novel dark-ink linework and painterly shading style matching the accepted comics.

---

## LEVEL-TO-PARALLAX MAPPING (L01–L16)

| Level | Title | Existing Backdrop Kept on Plane 0 | Parallax Kit |
|---|---|---|---|
| L01 | Rain on Pier Nine | `bg_l1_pier_nine.png` / `bg_l01_cargo_hold_interior.png` | **Kit 1 — Harbor Rain Night** |
| L02 | Hall of Erased Faces | `bg_l2_cairo_museum.png` | **Kit 2 — Cairo Museum** |
| L03 | The Night Viaduct | `bg_l3_viaduct_chase.png` | **Kit 3 — Night Viaduct** |
| L04 | The Auction Ship | `bg_l4_auction_ship.png` / `bg_l04_ship_vault_interior.png` | **Kit 4 — Auction Ship Night** |
| L05 | The Bent Passage | `bg_l5_bent_pyramid.png` / `bg_l7_the_angle_breaks.png` / `bg_l6_two_doors.png` | **Kit 5 — Bent Pyramid** |
| L06 | The Sand Warden | `bg_l06_sand_warden_arena.png` / `bg_l6_two_doors.png` | **Kit 5 — Bent Pyramid** |
| L07 | The Red Dust Workbench | `bg_l8_red_dust_workbench.png` | **Kit 6 — Red Pyramid** |
| L08 | Forty-Three Degrees | `bg_l08_red_pyramid_exterior.png` / `bg_l9_red_pyramid.png` | **Kit 6 — Red Pyramid** |
| L09 | The Unfinished Obelisk | `bg_l10_aswan_quarry.png` | **Kit 7 — Aswan Quarry** |
| L10 | Iron Wing Down | `bg_l10_gunship_rig_arena.png` | **Kit 7 — Aswan Quarry** |
| L11 | Pink Stone Echo | `bg_l11_nile_barge_day.png` | **Kit 7B — Nile Barge Day** |
| L12 | The Captain's Decree | `bg_l14_granite_cage.png` | **Kit 7C — Granite Prison** |
| L13 | The Bitter Cup | `bg_l16_forest_of_stones.png` | **Kit 8 — Sinai & Turquoise** |
| L14 | The First Alphabet | `bg_l17_first_alphabet.png` / `bg_l18_turquoise_cave.png` | **Kit 8 — Sinai & Turquoise** |
| L15 | The Broken Seal | `bg_l18_turquoise_cave.png` / `bg_l19_broken_seal.png` | **Kit 8 — Sinai & Turquoise** |
| L16 | The Oath Stone | `bg_l20_oath_stone.png` | **Kit 8 — Sinai & Turquoise** |

---

## BONUS — ANIMATED BOOT DUST PUFF (FIXES GREY BOX AT JASHU'S FEET)

### `vfx_foot_dust_sheet.png` — Ratio `4:1` (Replaces untextured quad in `scenes/player/Jashu.gd`)
```text
2D game VFX horizontal sprite sheet arranged strictly in 4 equal side-by-side frames from left to right showing a single small animated footstep dust puff drifting leftward, graphic novel comic ink linework with soft painterly shading matching an ancient Egyptian action-adventure game. Warm neutral grey-beige limestone dust and faint mist curls so it tints cleanly on docks, stone, and sand. Frame 1 far left: tiny crisp flat impact puff kicking up right off the ground line. Frame 2 mid-left: rising curled billowing dust cloud expanding slightly left. Frame 3 mid-right: wider looser cloud splitting into soft drifting wisps. Frame 4 far right: faint dissolving scattered micro-puffs fading away. Equal spacing across all 4 frames, consistent ground baseline near the bottom of each cell, NO frame borders, NO grid lines, NO numbers, NO text, NO characters, NO boots, NO glow, NO dark rectangle shadow, centered on a pure flat solid #FF00FF magenta background.
```

---

## PLANE 0 — SHARED FAR SKY BACKGROUNDS (OPTIONAL CLEAN UPGRADE, RATIO `21:9`)

Use these if you want crisp moving clouds/horizons behind the transparent mid layers instead of static full paintings.

### `px_sky_cairo_night.png` — Ratio `21:9` (L01, L03, L04)
```text
Seamless horizontally tileable ultra-wide 2.5D parallax far sky backdrop, rainy night over Alexandria and Cairo, graphic novel painted comic style. Deep navy-slate storm clouds illuminated faintly by a veiled pale silver moon near the upper third, warm distant amber coastal harbor glow fading softly along the bottom horizon line, atmospheric rain mist. Flat low-contrast background layer with zero foreground objects, zero cranes, zero buildings close up, zero boats, zero characters, zero text, zero watermark. Left and right edges match seamlessly for horizontal looping.
```

### `px_sky_dahshur_dusk.png` — Ratio `21:9` (L05, L07, L08 ext, L09, L10)
```text
Seamless horizontally tileable ultra-wide 2.5D parallax far sky backdrop, Egyptian desert dusk above Dahshur and Aswan, graphic novel painted comic style. Rich dusty twilight indigo fading down through burnt sienna and muted amber apricot haze at the horizon, faint distant rolling sand dune ridges barely visible at the bottom 15 percent. Low contrast atmospheric haze, zero close pyramids, zero structures, zero characters, zero text, zero watermark. Left and right edges match seamlessly for horizontal looping.
```

### `px_sky_nile_day.png` — Ratio `21:9` (L11)
```text
Seamless horizontally tileable ultra-wide 2.5D parallax far sky backdrop, hazy golden-afternoon Nile River sky in Upper Egypt, graphic novel painted comic style. Soft dusty cerulean blue upper sky grading smoothly into pale warm cream-gold desert haze along the bottom horizon with thin wispy sunlit clouds and faint distant flat desert bluff silhouettes along the bottom 12 percent. Low contrast, zero boats, zero close buildings, zero characters, zero text, zero watermark. Left and right edges match seamlessly for horizontal looping.
```

### `px_sky_sinai_night.png` — Ratio `21:9` (L13, L16)
```text
Seamless horizontally tileable ultra-wide 2.5D parallax far sky backdrop, cold crisp Sinai mountain night before dawn, graphic novel painted comic style. Deep midnight slate blue studded with subtle faint stars above soft dusty violet-blue cloud banks and a thin warm terracotta-amber pre-dawn horizon sliver along the bottom 18 percent behind faint jagged far mountain crests. Low contrast, zero foreground rocks, zero characters, zero text, zero watermark. Left and right edges match seamlessly for horizontal looping.
```

---

## KIT 1 — L01 ALEXANDRIA HARBOR RAIN NIGHT

### `px_l01_harbor_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far layer strip for Alexandria Harbor at night in heavy rain, graphic novel comic ink linework with dark atmospheric painterly shading. Silhouetted distant wet industrial port warehouses, tall lattice cargo gantry cranes with tiny dull amber warning lamps, moored rusted freighter ship hulls and funnels aligned cleanly along a flat horizon waterline at the bottom edge. Lower 70 percent contains port architecture; top 30 percent is pure open empty #FF00FF magenta sky. Zero foreground pier floor, zero rain streaks, zero glowing flares, zero characters, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l01_harbor_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip for a rainy industrial harbor dock at night, dark graphic novel ink silhouette style. Sparse wet dark-steel mooring bollards, coiled heavy dock ropes, low rusty chain railing segments, and occasional dark crane hook silhouettes strictly along the very bottom 18 percent and extreme left/right edge tips. Over 80 percent of the center frame must remain completely empty #FF00FF magenta so the player is never blocked. Zero text, zero glow, zero characters, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 2 — L02 CAIRO MUSEUM (HALL OF ERASED FACES)

### `px_l02_museum_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far interior arcade strip for the Cairo Museum grand Egyptian hall, graphic novel comic ink linework with warm dusty slate-stone painterly shading. Repeating vaulted colonial-Egyptian stone arches, carved limestone pilasters, tall distant glass display cabinets containing vague shadowed pottery and erased pharaoh busts, warm recessed ceiling beams near the top. Open arch windows and upper gaps cleanly show pure #FF00FF magenta. Zero floor tiles, zero characters, zero text, zero modern exit signs, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l02_museum_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip for an antique Egyptian museum gallery, dark muted graphic novel silhouette style. Very sparse dark brass velvet-rope stanchion tops along the bottom 12 percent and two slender shadowed carved column capital trims hanging slightly from the top corners. Over 85 percent of the middle viewport must remain completely empty #FF00FF magenta. Zero text, zero glow, zero characters, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 3 — L03 CAIRO NIGHT VIADUCT

### `px_l03_viaduct_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far cityscape strip for a rainy Cairo metro viaduct at night, graphic novel comic ink linework with cool steel-blue and warm amber painterly shading. Dense mid-distance North African apartment blocks, old water towers, glowing tiny warm apartment windows, distant mosque minaret silhouettes, overhead steel catenary gantries and concrete elevated track piers lining the bottom edge. Top 35 percent is pure open #FF00FF magenta sky. Zero close foreground train rails, zero rain lines, zero characters, zero text, zero logos, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l03_viaduct_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip for a night urban railway viaduct, dark graphic novel silhouette style. Sparse steel overhead wire truss ribs along the extreme top 12 percent and low dark concrete parapet edge teeth along the bottom 14 percent with occasional thin vertical signal poles near the edges. Over 80 percent of the center remains pure empty #FF00FF magenta. Zero text, zero characters, zero bright lights, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 4 — L04 NILE NIGHT AUCTION SHIP

### `px_l04_ship_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far strip for an upscale Nile riverfront viewed from a dark smuggling auction ship deck at night, graphic novel comic ink linework. Distant dark Cairo Corniche riverbank silhouettes, palm tree crowns, low glowing waterfront hotel blocks, steel truss bridge spans, and quiet mooring buoys aligned along a calm river waterline at the bottom edge. Upper 40 percent is pure empty #FF00FF magenta sky. Zero ship deck floor, zero characters, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l04_ship_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip for a steel river cargo ship at night, dark graphic novel silhouette style. Sparse dark diagonal steel deck cables near the upper edge corners and low riveted ship gunwale rail cap silhouettes strictly along the bottom 14 percent. Over 85 percent of the center remains completely empty #FF00FF magenta. Zero text, zero characters, zero glow, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 5 — L05 & L06 BENT PYRAMID EXTERIOR & CRYPT INTERIOR

### `px_l05_bent_exterior_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far desert horizon strip for Dahshur Egypt featuring the iconic Bent Pyramid silhouette, graphic novel comic ink linework with warm dusty sandstone and burnt-ochre painterly shading. Rolling windswept desert sand dunes across the lower 30 percent, one weathered Bent Pyramid silhouette with its unmistakable steep lower angle changing to a shallower upper slope off-center left, smaller distant smooth pyramid and broken limestone tomb rubble blocks right. Upper 35 percent is pure empty #FF00FF magenta sky. Zero characters, zero text, zero modern buildings, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l05_crypt_interior_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far interior temple wall strip inside an ancient Egyptian Bent Pyramid corbelled stone crypt, graphic novel comic ink linework with warm dusty limestone and recessed umber shadow shading. Massive stepped corbelled sandstone blocks, deeply carved shadowed alcoves, tall cracked square stone pillars, subtle eroded wall reliefs, dark recessed horizontal stone ledges, faint drifting sand corners. Arched ceiling openings and far dark voids kept cleanly cut out against solid #FF00FF magenta where transparent, or low-contrast warm stone mid-back strip. Zero modern props, zero floating orbs, zero mummies, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l05_pyramid_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip inside a weathered Egyptian limestone tomb, dark warm-umber graphic novel silhouette style. Sparse jagged fallen limestone rubble chips along the extreme bottom 14 percent and occasional dark broken stone lintel corners along the extreme top 12 percent. Over 85 percent of the center remains pure empty #FF00FF magenta so gameplay stays crystal clear. Zero text, zero characters, zero glow, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 6 — L07 & L08 RED PYRAMID CAMP & INTERIOR

### `px_l07_red_camp_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far desert strip for the Red Pyramid dig camp at Dahshur, graphic novel comic ink linework with warm rust-red sandstone and terracotta dust shading. Smooth rust-pink slopes of the massive Red Pyramid rising gently in the distance off-center, layered red-ochre desert ridges, weathered excavation spoil heaps, distant small canvas survey tent silhouettes and wooden tripod stakes along the bottom horizon edge. Upper 35 percent is pure empty #FF00FF magenta sky. Zero close camp props, zero characters, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l08_red_interior_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far interior corridor strip inside the Red Pyramid 43-degree stone chamber, graphic novel comic ink linework with deep rust-red granite and soot-dark bronze shadow tones. Massive sloping corbelled red limestone walls, ancient narrow vertical ventilation shafts, worn recessed niches, subtle weathered geometric carving bands, cold steel-blue skylight dust tint contrasting faintly with warm torchlit rock edges. Upper cut corners open to pure #FF00FF magenta. Zero characters, zero mummies, zero glowing runes, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 7 — L09 & L10 ASWAN QUARRY, L11 DAY BARGE, L12 GRANITE PRISON

### `px_l09_quarry_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far industrial quarry strip for the Aswan pink-granite quarry by day, graphic novel comic ink linework with warm rose-granite and dusty ochre steel shading. Stepped cut pink-granite cliff faces, carved ancient trench walls, distant massive horizontal unfinished obelisk outline resting in rock, towering weathered yellow-grey steel quarry derrick cranes and wooden scaffolding catwalks along the ridge line. Upper 35 percent is pure empty #FF00FF magenta sky. Zero gunships, zero characters, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l09_quarry_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip for a dusty granite quarry trench, dark warm-brown graphic novel silhouette style. Sparse chipped pink-granite boulders and low steel cable spool rims along the extreme bottom 14 percent, plus subtle dangling iron crane chain hints in extreme upper corners. Over 85 percent of the middle viewport stays pure empty #FF00FF magenta. Zero text, zero characters, zero glow, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l11_nile_day_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far riverbank strip for the Upper Nile near Aswan in bright dusty afternoon sunlight, graphic novel comic ink linework with warm golden sandstone and muted olive-teal river palm tones. Layered pale pink-granite boulders along the far Nile bank, swaying distant date palm clusters, low mud-brick riverbank ruins, subtle white felucca sail triangles far in the haze, flat water edge along bottom. Upper 45 percent is pure empty #FF00FF magenta sky. Zero characters, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l12_prison_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far interior strip for a fortified modern-meets-ancient granite quarry prison yard, graphic novel comic ink linework with cool slate-concrete and dusty pink-granite shading. High brutalist concrete retaining walls bolted directly onto raw pink-granite cliff rock, barred recessed cell block windows, iron watchtower walkways, steel floodlight brackets, barbed-wire wall crests along the upper line. Open sky gaps above the wall crest are pure empty #FF00FF magenta. Zero guards, zero characters, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## KIT 8 — L13 SINAI STONES, L14–L15 TURQUOISE MINES & SHRINE, L16 OATH STONE

### `px_l13_sinai_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far mountain pass strip for the Sinai Forest of Stones at night, graphic novel comic ink linework with cold slate-indigo stone and subtle amber horizon rim light. Tall eerie clusters of weathered natural sandstone hoodoo monoliths, ancient leaning standing stelae silhouettes, sharp layered desert canyon ridges descending cleanly to a dark rocky base along the bottom. Upper 40 percent is pure empty #FF00FF magenta sky. Zero campfires, zero characters, zero mummies, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l14_turquoise_mine_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far subterranean cavern strip inside ancient Sinai turquoise mines, graphic novel comic ink linework with dark charcoal-slate rock, weathered copper timber shoring, and faint natural mineral veins of dusty turquoise-cyan stone embedded along rock strata. Repeating carved tunnel pillars, ancient narrow adit arch openings, old rotting timber support beams, jagged stalactites near top border. Recessed outer cutouts pure #FF00FF magenta. Zero bright neon glow beams, zero characters, zero mummies, zero text, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l15_shrine_fg.png` — Ratio `4:1` (`1.25x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax foreground framing strip inside a cavernous ancient Sinai turquoise shrine, dark blue-black rock graphic novel silhouette style. Sparse craggy stalactite tips dipping slightly along the top 14 percent and low rugged dark mineral boulder silhouettes along the bottom 12 percent with tiny muted matte turquoise crystal chips. Over 85 percent of the center remains pure empty #FF00FF magenta. Zero text, zero glow, zero characters, left and right edges align seamlessly, on a pure flat solid #FF00FF magenta background.
```

### `px_l16_summit_mid.png` — Ratio `21:9` (`0.28x` scroll, `#FF00FF`)
```text
Seamless horizontally tileable 2.5D parallax mid-far mountain summit ridge strip for the Oath Stone finale at dawn in Sinai, graphic novel comic ink linework with cool dark basalt cliffs, cracked ancient carved stone balustrade fragments, and faint turquoise-dusted shrine pillars framed by dramatic jagged desert peaks rising along both sides under a warm pre-dawn rim edge. Upper 40 percent is pure empty #FF00FF magenta sky. Zero characters, zero text, zero Oath Stone monolith centerpiece, left and right edges loop seamlessly, on a pure flat solid #FF00FF magenta background.
```

---

## GENERATION SUMMARY

- **Urgent single-asset VFX fix:** `vfx_foot_dust_sheet.png` (1 image, `4:1`).
- **Mid-far parallax strips (`0.28x`):** 14 images (`21:9`).
- **Foreground framing strips (`1.25x`):** 7 images (`4:1`).
- **Optional far sky strips (`0.08x`):** 4 images (`21:9`).
- **Total full pack:** 26 images (22 core + 4 optional clean skies).
- **Drop path:** `raw_art/STORY NOVELS/` — I will cut out magenta, normalize heights, add `.import` settings, wire `BackdropLayer` + `ForegroundParallaxLayer` + `Jashu.gd`, capture live `gl_compatibility` proof, and rebuild Web/APK once you supply them.
