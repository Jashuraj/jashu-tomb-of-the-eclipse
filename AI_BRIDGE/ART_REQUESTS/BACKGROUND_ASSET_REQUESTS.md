# Background, Floor-Tile & Wall-Tile Asset Requests

Reference-led visual parity pack for `JASHU: TOMB OF THE ECLIPSE` Season 1 reboot.
**Attach/tag rule:** Attach ZERO character or face references to these prompts.
**Format:** Seamless tileable PNGs for floors/walls (1024x1024, sRGB, seamless edges); 16:9 PNGs for panoramas (2560x1440 or 1920x1080).

---

## PRIORITY 1 — Seamless Floor & Wall Tiles Matching Level Backgrounds

### L16 — The Oath Stone Summit (FIXES `l16_01_establish.png` Floor/Background Mismatch)
- **Current mismatch:** Uses pale beige `bent_pyramid/tex_pyramid_limestone.png` on the floor deck and bright orange-brown `turquoise_mine/tex_turquoise_mine.png` on the vertical slab side face behind dark slate/eclipse `bg_l20_oath_stone.png`.
- **Target paths:**
  - `assets/textures/oath_stone/tex_oath_summit_floor.png` (1024x1024 seamless top/front-angled stone deck)
  - `assets/textures/oath_stone/tex_oath_summit_wall.png` (1024x1024 seamless vertical cliff/slab face)
- **Copy-ready prompt — L16 Floor Tile:**
  ```
  Seamless tileable game texture, top-down 2.5D angled ancient Egyptian summit temple floor stone, weathered dark basalt-grey and muted ash-sandstone flagstones matching an eclipse mountain cliff palette, subtle warm terracotta sunset rim dust trapped in deep mortar cracks, tiny turquoise mineral flecks near worn seams, crisp hand-painted ink-line bevel edges matching stylized graphic-novel action adventure art, matte rough surface, even flat diffuse lighting with zero directional cast shadows, zero characters, zero text, zero UI, 1024x1024, perfectly seamless repeating horizontally and vertically.
  ```
- **Copy-ready prompt — L16 Vertical Wall / Slab Side Tile:**
  ```
  Seamless tileable game texture, side-view vertical masonry face of an ancient Egyptian mountain sanctuary cliff deck, carved dark slate-grey basalt and dusty charcoal ash-sandstone blocks matching dark grey flagstones above, subtle faint weathered eclipse-amber dust in crevices and narrow horizontal stratification lines, faint ancient hairline fractures, stylized graphic-novel inked outlines matching hand-painted 2.5D action adventure art, even diffuse lighting, zero shadows, zero glowing cyan runes, zero text, zero characters, 1024x1024, perfectly seamless repeating left-right and top-bottom.
  ```

### L15 — The Broken Seal (Inner Turquoise Shrine)
- **Current mismatch:** Pale beige `tex_pyramid_limestone.png` deck over orange-brown `tex_turquoise_mine.png` side face behind cool teal-cyan `bg_l19_broken_seal.png`.
- **Target paths:** `assets/textures/turquoise_shrine/tex_shrine_floor.png`, `tex_shrine_wall.png`
- **Copy-ready prompt — L15 Floor & Wall Pair:**
  ```
  Seamless tileable 2.5D game texture, weathered pale blue-grey limestone sanctuary flagstones inlaid with oxidized verdigris-copper and muted turquoise dust in recessed seams, dark wet shadow cracks, hand-painted inked bevel edges, stylized graphic-novel adventure art, matte diffuse lighting, zero directional shadows, zero characters, zero text, 1024x1024, seamless left-right and top-bottom.
  ```

### L12 — The Captain's Decree (Granite Prison)
- **Current mismatch:** `pier_nine/tex_dock_concrete.png` deck over `two_doors/tex_crypt_floor.png` side face behind cool slate `bg_l14_granite_cage.png`.
- **Target paths:** `assets/textures/granite_prison/tex_prison_floor.png`, `tex_prison_wall.png`
- **Copy-ready prompt — L12 Floor & Wall Pair:**
  ```
  Seamless tileable 2.5D game texture, heavy cold grey Aswan-granite prison block floor and retaining wall masonry, iron-rivet wear marks and dark damp mortar joints, cool steel-slate undertone matching moonlit barred cell halls, stylized hand-painted graphic-novel linework, matte stone, flat diffuse lighting, zero harsh shadows, zero characters, zero text, 1024x1024, seamless left-right and top-bottom.
  ```

### L11 — Pink Stone Echo (Daytime Nile Barge)
- **Current mismatch:** Reuses night `auction_ship/tex_ship_steel_deck.png` and `tex_ship_hull_panel.png` on a bright daytime Nile cargo barge.
- **Target paths:** `assets/textures/nile_barge_day/tex_barge_sun_timber.png`, `tex_barge_pink_granite_hull.png`
- **Copy-ready prompt — L11 Deck Tile:**
  ```
  Seamless tileable 2.5D game texture, sun-bleached Egyptian cedar barge deck planks dusted with warm pink Aswan granite powder and hemp rope grit, hammered bronze nail heads, stylized graphic-novel ink outlines, warm daylight diffuse palette, zero directional shadows, zero text, zero characters, 1024x1024, seamless horizontally and vertically.
  ```

### L07 — The Red Dust Workbench (Red Pyramid Camp)
- **Current mismatch:** Reuses pale `bent_pyramid/tex_pyramid_limestone.png` instead of warm red-dust desert camp strata.
- **Target paths:** `assets/textures/red_camp/tex_red_camp_ground.png`
- **Copy-ready prompt — L07 Ground Tile:**
  ```
  Seamless tileable 2.5D game texture, packed iron-oxide red desert dust and cracked terracotta sandstone slabs at an archaeological camp base, scattered tiny limestone chips, stylized hand-painted graphic-novel ink cracks, warm late-afternoon matte palette, flat diffuse lighting, zero shadows, zero text, zero characters, 1024x1024, seamless horizontally and vertically.
  ```

---

## PRIORITY 2 — Level Panorama Polish & Distinct Sub-Zone Backdrops

Existing `assets/textures/backgrounds/` holds 26 authored panoramas; request replacement only for chapters that need deeper architectural silhouettes or distinct interior/exterior zone transitions.

| Level | Biome | Missing / Upgrade Need | Aspect / Res |
|---|---|---|---|
| L03 | Cairo Metro Viaduct | Recessed mid-bridge curved girder vista for `Switchyard_Trench` | 16:9, 1920x1080 |
| L05 | Bent Pyramid Interior | Bent-angle 54-degree corbelled chamber panorama separating entry from inner hall | 16:9, 1920x1080 |
| L09 | Aswan Quarry | Stepped granite trench panorama framing the unfinished obelisk bed | 16:9, 1920x1080 |
| L13 | Sinai Forest of Stones | Moonlit standing-stone valley mist panorama (vision-only wrapped shadows, zero physical mummies) | 16:9, 1920x1080 |
| L16 | Oath Stone Summit | Subtle eclipse-corona horizon layer separating summit cliff silhouette from sky | 16:9, 1920x1080 |

### Sample Panorama Prompt (L16 Horizon Layer)
```
2.5D side-scrolling action-adventure background panorama, ancient Egyptian mountain summit sanctuary at solar eclipse dusk, towering dark basalt columns and broken cliff arches receding into atmospheric dusty rose and charcoal horizon mist, subtle burnt-amber rim glow, layered depth planes (far peaks, mid ruined colonnade, open center clearance for gameplay foreground), stylized graphic-novel painted shading with crisp dark ink linework, zero foreground platforms, zero characters, zero glowing sci-fi circles, zero text, 1920x1080.
```
