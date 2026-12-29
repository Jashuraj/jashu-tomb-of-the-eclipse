# Enemy & Sniper Line-of-Sight Audit (`s1r_l03..l16.json`)

Generated from `tools/audit_prop_spatial.py` -> `AI_BRIDGE/PROP_SPATIAL_AUDIT.json` (D08 legacy L02 excluded).

## Summary
- Total `ironwing_rifle` snipers audited: **25**
- Snipers supported by authored elevated/floor geometry: **25 / 25**
- Snipers obstructed by nearby props (`|dx|<1.8, |dz|<1.2, |dy|<2.2`): **0 / 25**
- Total enemy-to-prop bounding overlaps across all archetypes: **0**

## Verification Rules Enforced
1. Ranged sniper perches (`z = -3.6..-4.0` elevated catwalks, plus `l11_rifle_1` deck sightline at `z = 0.0`) remain visually clear at gameplay camera zoom.
2. Floor-standing prop rear clamp (`z >= -1.72`) affects only `z_min=-2.0` main-deck props and never enters `z=-3.6..-4.0` sniper catwalks.
3. No shield enemy, brute, or boss lost arena clearance during switch plinth or collapsing-panel updates.
4. Mummy canon gate preserved: zero physical mummies before L14 (`L06` claw marks only, `L08` wrapped mural only, `L13` vision shadows only, `L14` first Linen Husk, `L15` Tomb Crawlers + Khopesh Guardians, `L16` waking dead).
