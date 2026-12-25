# Multi-Angle Prop Prompts & Parallax Guide

All solid props use a **strict 2x2 grid** on **flat pure neon green `#00FF00`**, no text, no watermark, no drop shadows on green, crisp dark ink outlines, consistent top-left light.
That gives **all 4 angles in ONE generation credit**:
- Top-Left: **Front** (`0 deg`)
- Top-Right: **3/4 Side Left** (faces Jashu walking right -> ideal for side-scrolling gates & doors!)
- Bottom-Left: **Pure Side Profile** (`90 deg` edge-on)
- Bottom-Right: **3/4 Back / Open State** (or rotated rear angle)

---

## 1. Gates & Doors Facing the Player (Highest Priority!)

### A. Modern Iron Harbor / Viaduct / Prison Gate (`sheet_iron_gate_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide empty green margins between quadrants. One heavy rusted riveted industrial steel barred gate with welded brass padlock latch, painted dark archaeological graphic-novel style with crisp dark ink outlines.
Top-Left: straight front view closed.
Top-Right: 3/4 isometric side-angle view angled left facing an approaching player, showing thick steel frame depth and bars in perspective.
Bottom-Left: pure edge-on side profile showing hinge pins, lock bolt, and steel thickness.
Bottom-Right: 3/4 isometric side-angle view OPEN swung inward with broken padlock hanging.
No text, no labels, no shadows cast on green, no watermark, no grid lines.
```

### B. Ancient Carved Tomb Door (`sheet_tomb_door_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide empty green margins between quadrants. One massive Egyptian sandstone sealed tomb doorway slab carved with eroded jackal/scarab reliefs and antique bronze ring handles, painted dark archaeological graphic-novel style with crisp dark ink outlines.
Top-Left: straight front view sealed.
Top-Right: 3/4 side-angle view facing left toward the player, showing thick carved stone jamb depth and lintel overhang.
Bottom-Left: pure side profile showing stone slab thickness and floor track grooves.
Bottom-Right: 3/4 side-angle view slid partially OPEN revealing dark recessed doorway cavity.
No text, no labels, no shadows on green, no watermark, no grid lines.
```

### C. Heavy Steel Ship Bulkhead / Quarry Blast Shutter (`sheet_bulkhead_shutter_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide empty green margins between quadrants. One watertight riveted steel ship/quarry blast bulkhead door with yellow-black weathered hazard stripes and rotating steel wheel lock, dark graphic-novel painted style with crisp dark ink outlines.
Top-Left: straight front view sealed.
Top-Right: 3/4 side perspective facing left toward the player showing steel frame thickness and protruding wheel crank.
Bottom-Left: pure side profile showing sliding rail channel and bolts.
Bottom-Right: 3/4 side perspective raised half-OPEN showing steel teeth underneath.
No text, no labels, no shadows on green, no watermark, no grid lines.
```

---

## 2. Interactive Props & Landmarks (4-Angle Sheets)

### D. Winged Tomb Exit Arch (`sheet_tomb_arch_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide margins. One monumental carved Egyptian sandstone exit archway crowned with a weathered winged sun-disc cornice and hollow open doorway interior (pure #00FF00 inside arch hole), dark graphic-novel painted style.
Top-Left: straight front view.
Top-Right: 3/4 side-angle facing left showing carved pillar depth.
Bottom-Left: pure side profile showing arch cornice overhang.
Bottom-Right: 3/4 side-angle facing right showing opposite hieroglyph face.
No text, no shadows on green, no watermark, no grid lines.
```

### E. Sealed Iron Crate 09 (`sheet_crate09_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide margins. One heavy riveted dark-iron archaeological transport chest sealed shut with thick steel straps, brass clasps, and reinforced corners (do NOT open it, do NOT print letters), dark graphic-novel painted style.
Top-Left: straight front view.
Top-Right: 3/4 angled view facing right showing lid and side handles.
Bottom-Left: pure side profile showing iron handles and rivet rows.
Bottom-Right: 3/4 angled rear view showing heavy back hinges.
No text, no labels, no shadows on green, no watermark, no grid lines.
```

### F. Keeper Flame Checkpoint Statue (`sheet_keeper_statue_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide margins. One weathered Egyptian jackal-or-pharaoh stone guardian statue holding two unlit bronze fire bowls outstretched on both hands, carved sun seal on chest, dark graphic-novel painted style.
Top-Left: straight front view.
Top-Right: 3/4 angled view facing left showing outstretched bowl depth.
Bottom-Left: pure side profile showing posture and pedestal.
Bottom-Right: straight front view with glowing amber fire flames ignited in both bowls and warm glowing chest seal.
No text, no shadows on green, no watermark, no grid lines.
```

### G. Escape Van & Zodiac Boat (`sheet_vehicles_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide margins. Top row: weathered matte-grey archaeological cargo van (Left: side profile facing right, Right: 3/4 front-left angle with rear doors slightly ajar). Bottom row: dark inflatable Nile river Zodiac escape boat with outboard motor (Left: side profile facing right, Right: 3/4 rear-left angle). Dark graphic-novel painted style, crisp dark ink outlines.
No text, no license plates, no shadows on green, no watermark, no grid lines.
```

### H. Interactive Levers, Cell Switch & Oath Stone (`sheet_switches_oath_4way.png`)
```
2x2 grid game asset sprite sheet on solid flat pure neon green #00FF00 background with wide margins. Dark graphic-novel painted style, crisp ink outlines.
Top-Left: rusted steel floor lever upright unpulled.
Top-Right: same lever pulled down at 45 degrees.
Bottom-Left: heavy industrial prison wall switch box with deep emerald-teal glass lamp in 3/4 view.
Bottom-Right: tall monolithic cracked Egyptian Oath Stone pillar with glowing cyan-gold faint hieroglyph seam in 3/4 view.
No text, no shadows on green, no watermark, no grid lines.
```

---

## 3. Recommended Background Strategy: Hybrid 3-Layer Parallax

Do NOT generate 16 bespoke multi-layer parallax sets (expensive and slows web/Android RAM).
Use **Hybrid 3-Layer Biome Parallax** (`gl_compatibility` friendly, 3 draw calls total):

1. **Far Sky + Horizon Strip (`scroll = 0.12x`)**: 1 wide seamless painted strip per biome hub (4 total: Cairo Rain Night, Nile Dusk River, Aswan Quarry Haze, Ancient Tomb Darkness).
2. **Mid Landmark Strip (`scroll = 0.42x`)**: Transparent PNG silhouette arches, cranes, pyramids, or rock columns drifting slowly behind the action.
3. **Gameplay Midground (`scroll = 1.00x`)**: Solid decks + grounded 3/4 props (gates, crates, bollards, shards, enemies).
4. **Foreground Occluder (`scroll = 1.25x`)**: Subtle blurred dark chains, beams, or cave columns sweeping quickly near the camera edges.

### Sample Parallax Strip Prompt (Wide Seamless 2:1 Mid-Layer on `#00FF00`)
```
Ultra-wide seamless horizontally tileable 2D mid-ground parallax game layer strip on solid flat pure neon green #00FF00 upper sky background, dark Egyptian archaeological graphic-novel painted style. Ancient weathered sandstone pillars, distant collapsed arches, dangling chains, and low drifting stone walls strictly along the bottom half. Zero foreground ground floor, zero characters, zero text, zero watermark, crisp dark ink silhouettes fading slightly into cool slate mist.
```
