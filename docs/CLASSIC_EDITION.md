# Verdant Oath — Classic Edition

The visual presentation has been rebuilt to resemble a classic handheld fantasy RPG: a north-up, fixed overhead camera; crisp, painted tiles and overhead cottages; readable original pixel characters with equipment overlays; and a navy, gold and glossy crimson interface. The visual references guided composition and the feeling of a period RPG, not the copying of any external game asset.

## What changed

- **World:** 261 original world paintings, sprites and tiles, including 26 wide battle panoramas (13 regions × wilderness/dungeon). Roofs, doors, shop symbols, gardens, connected cobblestone streets, trees, regional cliffs, paths, water, treasure caches, landmarks, puzzle props, village square motifs and dungeon surfaces share a nearest-filter pixel palette. The Bondyard's roof has an overhead cutaway so all companions remain visible.
- **Actors:** Original 64-pixel directional frame sheets for heroes, NPCs, companions, enemies and bosses; selectable class/cosmetic/equipment palettes and separate weapon/armor ornament layers, frames for walking, attacks, hits, defeat and mounted poses. Distinctive guardian motifs and unique bonded creature markings. Dynamic equipment icons display in the existing shops and equipment preview. Hidden logical rigs preserve gameplay behavior and authored movement, mount and weapon contact invariants.
- **Presentation:** Orthographic exploration with WASD or arrow-key movement. A fixed battle camera preserves the side-on party-versus-enemy stage; the authored pixel-art panoramas, elemental flashes and rings replace scenery and effects. Cinematic framing gently pans between speakers without orbiting through scenery. Local NPCs face the road and greet nearby players. Near-player signs fade out, while yellow/red interaction and contact cues remain.
- **Interface:** Original crimson/gold pill-shaped buttons in hover, focus, pressed, disabled and skill states; navy dialogue panels and gold corner studs; compact field and battle health bars, an updated map, skill tree and pixel dialogue portraits for known speakers. UI remains readable and selectable independently of world resolution.
- **Persistence:** No changes to the quest, XP, gold, enemy, item, weapon or class rules/data; no save schema or user-data-directory change. Existing save recovery, one-time class reassignment, world tour isolation, both finales and postgame remain.

## Authoring source

- `tools/generate_retro_world.py` generates editable painted tile/sprite assets and packed banks.
- `tools/generate_retro_battle.py` generates biome-specific wilderness and dungeon battle panoramas.
- `tools/generate_retro_actors.py` generates directional actor sheets, equipment layers and icons.
- `tools/build_retro_ui_theme.py` and `tools/draw_retro_portraits.py` generate the authored theme and portrait art.
- Generated assets are self-contained in `assets/retro/` and `assets/retro_ui/`; the player needs neither Python nor internet access to run them after importing the complete project.

The new artwork is original. Existing credited project assets remain available to the legacy logical rigs and art lab, not as the primary visible characters or environment.

## Verification boundaries

Actual Godot 4.8 headless scene tests can verify load paths, sprite textures, camera framing, controls, collision-safe exploration, dialogue, legal combat and save persistence; this is not a substitute for a native GPU visual playthrough. A local virtual display could not start on the cloud machine. Original sprite and tile artwork, theme swatches, and the source-backed projected layout were separately inspected. The earlier Windows ARM issue is not claimed definitively solved. See [Windows graphics guidance](WINDOWS_ARM_GRAPHICS.md).

## Release QA — December 27, 2026

**62 regression suites, 23,183 case checks passed after focused reruns.** Old mesh-preview and HUD-position assertions were adapted to verify the actual pixel-art item preview and compact top HUD. Missing retro decorations in the Bondyard and several boss stages were corrected; the final clean-archive audit passed. The final visual-only additions (connected stone paths, NPC-facing sprites, painted battle panoramas, and doorstep refinements) were covered by targeted real-scene tests.

| Final integration verification | Result |
| --- | ---: |
| Live Classic art coverage: 28 area scenes, 14 real boss stages, 65 actor identities | 5,050 / 5,050 |
| Original world art, asset-bank coverage and 26 battle stage builds | 385 / 385 |
| Original directional characters, weapons, bosses and companions | 351 / 351 |
| Interface, theme, buttons, dialogue and skill graph | 91 / 91 |
| Collision-safe landscape exploration and rewards | 1,021 / 1,021 |
| Sprint and camera stress: 447 actual test samples | 1,841 / 1,841; zero obstructed or unframed |
| Long-session render lifetime: 720 dialogue lines, 8 animated boss fights | 3,438 / 3,438 |

The long-session test repeated the same two warmed cycles with exactly 1,938 nodes, 5,984 objects and 219 resources. Tracked static memory was 267.343 → 267.345 MiB; compared with the earlier clarity build's roughly 383 MiB during its comparable headless test, this is a smaller resource footprint, **not** a guarantee about the Windows ARM GPU driver.

### Earned progression, both complete endings

The integrated Classic Edition was exercised through two fresh earned-progression routes, with real legal actions, shops, puzzle gates and reloaded campaign saves rather than invented victory flags. No repeated enemy farming was necessary. Later visual-only adjustments were rechecked in the focused final archive tests above.

| Route | Checks passed | Distinct normal battles | Combat rounds | Final level |
| --- | ---: | ---: | ---: | ---: |
| Caster / Human Crown | 1,984 | 113 | 520 | 55 |
| Dagger / Demon Throne | 1,936 | 113 | 470 | 55 |

Both endings persisted after reload, blocked the opposite route as designed, and permitted earlier-world travel in postgame. All gameplay data files, core combat and progression logic, and the master plan remain unchanged from the preceding build.

### Release archive

A separately extracted source ZIP passed archive-integrity validation, a clean Godot 4.8 import, the title-screen launch, and five focused suites (5,050 + 385 + 351 + 91 + 1,021 = 6,898 checks). Only these written verification notes were added after that clean runtime archive was tested. No native Windows GPU playback is claimed.
