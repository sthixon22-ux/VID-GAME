# Verdant Oath — story, transitions and stability update

This pass follows the player's first real playthrough feedback on the art release. It extends the same game, preserving the twelve-dungeon campaign, both finales, class/equipment/companion rules, original art direction and existing save directory. No paid assets or services were used. The older art release and original story branches remain available.

## Opening and chapter flow

- The character creator now leads to a short original in-engine prologue in which the customized wanderer follows news of Willowbrook's ancient bell, reaches the village and meets Mira and her loan wolf. There are four cinematic shots, subtitles, advance and skip controls. The hero's lineage stays hidden until the established reveal in dungeon eight. Existing progressed saves do not replay the introduction.
- On bringing the restored guardian's living ember to Mira, she gives the hero an invitation and physically walks to the Moonleaf Bondyard. The barn has working hinged doors. Inside, six unique creatures have their own sheltered stalls and role descriptions; the player confirms a permanent bond only after inspecting a creature in person. Mira's post-bond conversation and a Reedcross messenger introduce the next emergency, with explicit but non-railroaded directions.
- The first sanctuary has an actual stone doorway and animated sliding leaves. The same threshold approach carries into all later major dungeons: each has locally styled stone/wood/iron architecture, a visible sealed door, named latch, moving door leaves, an authored return portal and location transition. The guide unlocks the entrance after the original three site interactions. The eastern route has a real closed road barrier until the existing chapter/story requirements are met. Arrival greetings name each settlement's actual next story NPC; maps mark the local guide, road and dungeon. Optional site discovery and existing side quests remain intact.
- Reedcross is its own broad, marked settlement with the original shopkeepers, inn, royal audience and side quests. Its northern sluice-road arch leads to a separate river area: broad banks/islands, two waterways, four actual bridges, ferry remnants, survey stones, five original unique encounters and two existing finite caches. Return to Warden Iona after reading the stones, use her key at the iron sluice lever, watch the portcullis raise, and enter the physical reliquary doorway. Exit returns to the river entrance and the road leads back to Reedcross. Old combined-map saves move to the equivalent safe river or town location; the original readings, quest flags and encounter IDs are preserved.
- All of these additions retain the original RPG mechanics, gear, shops, mastery thresholds, and balance, and add no compulsory repeat battles. The main goal text is supportive; it does not force optional exploration.

## Stability and recovery

- On defeat in normal or auto combat, recover at full HP and MP with the companion fully restored. The actual last successfully paid inn stay is the checkpoint, or Willowbrook camp if no inn was recorded (camp rest can reset it). A failed rest does not modify the checkpoint; defeat never grants enemy clear/rewards or erases story progress. Older zero-HP saves recover safely. Schema-five is additive to earlier saves.
- Fixed a specific camera obstruction bug: the original sphere cast ignored initial overlap and could place the camera behind a thin wall or only centimeters from the hero's torso. Safe anchor, ray and endpoint collision checks, adjusted near/far planes and fallback views keep the feet in frame on sampled paths. The original shader's conditional ALPHA write made even the grass/ground material participate in the transparent pipeline; the terrain and trails now use an opaque depth-writing shader. Explicit conservative instance bounds, continuous opaque floor supports and consistent visible bridge elevation reduce disappearing and flickering terrain. Tiny float drift at exact bridge boundaries no longer makes an otherwise legal crossing intermittently block.
- Reduced repeated mesh creation through shared primitives, cached immutable companion animation libraries, reusable bowstring geometry, and batched static dungeon wall geometry. Hardened battle settlement/transition against repeated calls and stale animation callbacks, froze outgoing scene position writes during transitions and removed a persistent settings-listener leak on scene exit. This addresses credible crash and performance hazards without claiming that an unavailable Windows crash log identified a single cause.
- Native Windows graphical execution and the exact reported crash are not verified here. The available Godot headless display uses a dummy renderer. The real Godot scene, animation, collision and resource tests below are stronger than pure data checks but not a substitute for visual playtesting on the user's actual computer. The crash could not be reproduced during the repeated animated combat fixture; no claim that Windows can never crash.

## Verification

### Fresh earned playthroughs

Every run uses actual Godot scenes, genuine legal normal combat turns, collision-constrained routes, story interactions, authentic shop purchases and earned skill points, HP/MP supplies and paid inn rest. The pilot does **not** grant itself experience, gear, money, victory flags or repeated cleared-foe farming. The stress fixture below is separate and intentionally extends battle HP for animation testing.

| Multiclass build | Ending | Passing checks | Unique normal battles | Combat turns | Result |
|---|---|---:|---:|---:|---|
| Wizard / Sorcerer / Healer | Human crown | 1,989 | 113 | 523 | Completed at level 55 |
| Rogue / Assassin / Ranger | Demon throne | 1,933 | 113 | 460 | Completed at level 55 |
| Paladin / Ranger / Druid | Human crown | 2,178 | 113 | 659 | Completed at level 55 |

All three full runs reached the ending, covering both distinct final routes, with **6,100 additional passing assertions**, zero failed assertions and no defeated encounters. They witnessed the established revelations, actual allegiance decision, finale, persisted ending/guardian/puzzles on reload, opposite route locked and postgame access to previous regions. The final guardian took 8, 9 and 12 legal turns respectively. Each full run also verified literal stable confirmation buttons and the real Reedcross river lever. The initial combined pilot uncovered an actual float-precision edge case crossing the river bridge at x = -10; the map predicate was fixed and all three final runs traced legal walks through the three survey sites, real bridge crossings and return to town. The first pilot also exposed stale test assumptions about dismissing the newly authored stable welcome; the test now reads the actual welcome and chooses through the stable buttons instead of bypassing the scene.

### Exact candidate regression checks

The combined code candidate passed **12,408 assertions across 46 logical suites (47 group executions)**, all exit 0. Selected highlights:

| Test | Passing assertions |
|---|---:|
| Original cinematic and physical companion stable (including saved intro and old-save migration) | 39 |
| Reedcross chapter and separate river/portcullis progression | 90 |
| Real river routes, bridge crossings, cache and old map migrations | 46 |
| Normal and auto defeat, actual rest checkpoint, full recovery, no reward on loss | 21 |
| Camera and terrain sprint stress, including both river banks | 1,841 |
| Repeated actual fully animated Reliquary combat, bow geometry, safe return and interrupted timer | 211 |
| Physical thresholds and optional named NPC direction across all eleven frontier regions | 156 |
| All outdoor region boundaries, real landmark/cache routes and follower movement | 1,019 |
| Gear, weapon-body clearance and two-hand clearance | 2,741 / 588 / 532 |
| Companion and creature identity | 248 / 636 |
| All regional shops/inns and town interiors | 390 / 364 |
| Legacy demo, basic game run and Adventure 0.8 | 162 / 67 / 249 |

The camera tests traced 447 legal movement/orbit samples across Willowbrook, Reedcross, the new river and bridges, Reliquary east wing, Sahir and Galecrest. None of those sampled camera positions entered a blocker, and none left the hero's feet outside the camera frustum. The exact wall-overlap reproducer verified that the camera stayed on the runner's side of the wall.

The Reliquary stress loop loaded actual battle scenes twelve times in two cycles, exercised 60 fully animated legal turns across marsh enemies (including sentinel, leech, wisp, stalker and Keeper), completed an actual legal victory and tested an exit during a pending animation. The post-batching warmed return to the same Reliquary stayed at 3,953 objects, 119 resources and 1,078 nodes in both cycles with roughly 183 MiB tracked static memory; the final freed scene reached six nodes. The pre-batch diagnostic measured 1,464 live scene nodes. No crash occurred during that test; the original reported Windows crash remains unobserved.

### Clean package

Exact code candidate GitHub commit `2a1576db4b165044d57471bd53f23f4d13c7844d`, tree `84ff0544eb382a23a25dbd39795ae66233b4fc50`, was archived without generated import artifacts. The ZIP passed integrity checking, a clean separate Godot 4.8 editor import (exit 0) and title launch (exit 0). In the clean extracted code, the opening (39), river routes (46), checkpoint recovery (21) and animated combat stress (211) repeated successfully: another 317 checks. The final download adds documentation only. The pre-existing dummy-renderer material-null diagnostic appeared intermittently in some headless visual suites, not a game assertion or script failure. No native graphical Windows run or pixel-perfect validation is claimed.

If a native crash occurs again, Godot's project user-data folder contains a `journey-events.log` with recent scene/action breadcrumbs, along with its regular Godot log. On Windows, Godot's **Project → Open User Data Folder** is a convenient way to find them. The save format and previous-save backup remain intact.
