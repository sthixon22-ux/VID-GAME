# Campaign completion & QA checkpoint

Started 2026-12-26 (Arizona). Baseline is the Dec. 20 download, commit `2d2af737d8a527a89b1175968e94d606976cf388`, branch `feature/thematic-gear-and-companion-fields`. Work occurs only in `work/completion-and-qa`; keep main and the original download intact.

## User directive and ground truth

- Stabilize the current playable campaign before extending it. Real progression, balanced challenge without repetitive grinding, no reliance on the user to discover regressions.
- Read and preserve the [Master Design Document](design/PROJECT_MYTHIC_V1.md), [Campaign Bible](design/CAMPAIGN_BIBLE.md), and [Full Game Implementation Plan](design/FULL_GAME_IMPLEMENTATION.md). Existing newer direct design decisions supersede old prototype proposals (12 class choices, two secondaries, primary-only mythics, shared points, 10 normal victories per species, companion rules, earlier story intact, visible gear).
- Chapters 1–4 exist (Willowbrook, Mirefen, Sahir, Kharholt). Chapters 5–12 are not playable yet. Follow the distinct regional mechanics, story reveal in 8, encounter and political arc in 9–11, explicit allegiance and two full final destinations/bosses in 12. Do not conflate planning data with content.

## Baseline verification (Linux Godot 4.8)

Fresh import from the existing GitHub checkout succeeded. 19 existing suites exited 0:
`run presentation reliability demo progression layout shop_flow adventure8 progression9 hero_quaternius class_skins companion_art campaign_expansion mirefen_chapter equipment_towns frontier frontier_balance theme_update ironroot_combat_stress` (2,736 total reported assertions from the suite summaries). Headless renderer emitted inherited null-material diagnostics; no failing baseline assertions. These tests include fixtures with boosted levels, equipment and even edited boss outcomes, so they are **not** an earned campaign playthrough. No visual/native Windows performance claim.

## Pass 1 — Willowbrook

Fixed a real multiclass equipment bug: the Hollow Warden automatically replaced the equipped weapon with Sunsteel Sword, even for incompatible three-caster heroes and dagger-focused builds, or on replay after choosing stronger gear. Every hero still receives the unique reward, but only a compatible sword wielder whose current sword is no stronger gets the automatic upgrade; other builds keep their chosen equipment. A 15-assertion regression suite includes a non-sword caster, dagger specialist, normal sword upgrade, later gear and save/load. Original run and demo suites also pass (67 and 160 assertions).

New `tests/fresh_campaign.tscn` runs from the actual title/new-adventure screen through creation, town merchants, Mira, three guarded Moonleaf sites, sanctuary seals/puzzles, real normal battle against the Warden, first permanent bond, and the Reedcross exit. Collision paths are traced using the area's actual walkability and movement substeps. This is not a keyboard-timed visual playthrough: exploration is stepped programmatically and incidental contact encounters are suppressed while following the mandatory route; puzzle solutions are submitted through the existing state methods. No inflated levels, money, gear, or victory flags. 87 checks passed, six unique required encounters, 37 real battle rounds (~591 traced world units), reached Reedcross at level 3 with 473 gold; Warden took 20 rounds, four potion uses (one dropped), ended at 71 HP and 0 MP. This suggests the opening is feasible without grinding for the tested Paladin/Ranger/Druid build, but the boss length and class variety need further pacing checks.

## Pass 2 — Mirefen (same fresh hero, continuing the opening)

Extended the installed fresh-campaign harness to use normal town merchant purchases, paid inn rest, actual dialogue with Aldren and Iona, all three surveyed sites, a four-location medicine quest, five distinct causeway encounters, both Reliquary valves, the hidden cache, a normal sentinel battle and normal Keeper battle, report to Iona, save/reload and onward travel. No granted levels, money, gear, artificial outcomes or repeat encounters. The combined pass reached Sahir at level 7 with 1,131 gold after 13 unique battles, 73 rounds and about 1,227 traced world units. 202 checks passed; Keeper took 9 rounds, ending at 78 HP / 20 MP, with 9 potions. This is specific to the tested sword-based Paladin/Ranger/Druid path, not proof that all viable builds or Windows presentation are polished. Natural optional sidequests and actual equipment choices supported the progression. Existing headless null-material diagnostics remain.

## Pass 3 — frontier polish and interaction regression

The earned Sahir run exposed the first Emberglass vault exactly on the first mirror mechanism: pressing E opened a chest rather than the expected puzzle. All three vaults in both Emberglass and Ironroot shared their mechanism coordinates. Relocated the six chests to distinct room positions (same IDs and loot, so completed chests remain completed in old saves). This also prevents chests and mechanisms visually overlapping.

Added conservative collision footprints and camera blockers for large procedural boulders in Sahir/Kharholt; reserve every authored point (including enemies, travel, landmarks, treasure and waypoints) before placing scenery so existing paths remain accessible. Corrected companion level display to use the actual threshold, replaced misleading introductory "Adventure complete/postgame" text with chapter/continue language, and aligned the README with the current 80 bond point rule.

New `frontier_polish` regression: **128 assertions passed** for solid boulders, all reserved locations, separated vault/interaction positions, live puzzle UI, companion XP and opening-completion wording. Existing frontier (162), theme_update (139), ironroot_combat_stress (40) also passed. Linux headless only; attempting a local Xorg dummy display did not establish listening sockets, so rendered review is still pending. The full earned retest then uncovered a second genuine issue: the dungeon exit was triggered by any position with z>1, not by proximity to the door. Approaching the western mechanism from its north side unexpectedly ejected the hero to the wilderness. Restrict the exit and prompt to a small radius of the real entrance, and verify a north-side approach at x=-18 opens the puzzle without leaving. Updated frontier_polish: 134 assertions passed. A later fresh run showed the opening sanctuary had a similarly brittle z-only boundary: a player entering the sign's interaction range from below could miss the exit. It now has a consistent prompt and radius from its actual sign, tested from z=-1.1. Updated frontier_polish: 135 assertions passed.

A real earned save after the accidental Emberglass exit was resumed without modifying the hero. After navigating the collision grid along tile centers, that route completed Sahir normally (Namarra, 13 rounds, 71 resumed assertions). In Kharholt, exhausting supplies across six distinct wilderness enemies caused a genuine defeat on the final Storm Roc; paid inn recovery and purchased supplies from the actual defeat save then completed it and Ironroot, including the valve puzzles and final guardian (139 recovery checks passed; Vorr 36 rounds, level 16 and 4,329 gold after bounty). That confirms recovery and the complete authored sequence, but it is not a clean no-defeat full pass. The full harness now makes a justified paid rest/restock before fighting with depleted supplies, uses tile-centered movement and is running from a fresh start. No enemy stats have been lowered on assumption. Test a more efficient tactical build and possibly improve excessively lengthy boss phases after measuring them.

## Pass 4 — continuous, clean four-region route

After the above fixes, a fresh game from the actual title menu with a single Paladin/Ranger/Druid character completed all four authored chapters successfully: **576 checks, zero failures, 33 normal encounters, 213 battle rounds, zero defeats or repeated encounters, level 16, 4,478 gold**, roughly 3,279 units traced using collision-constrained movement. The route completed real dialogue, puzzles, equipment purchases, side quests, ordinary paid recovery and save/reload across all four regions. No artificial levels, money, weapons, or wins; not a real-time keyboard/visual/Windows test. The Kharholt restock after the fourth unique wilderness encounter prevented the previous supply-related defeat; Vorr defeated in 19 rounds (not the 36-round exhausted/recovery trial). No blanket HP nerf is warranted from the initial trial alone.

Boss round counts: Warden 20, Reliquary Keeper 9, Namarra 13, Vorr 19. The authored dungeon 5 planning band (31–39) is not consistent with the tested natural level 16; tune the next region to the actual progression/power curve rather than forcing 15 levels of grinding. No new region is playable yet. Next validate distinct caster and dagger builds and visual/Windows as possible, then proceed to Leafhaven and the Temple of Verdant Fangs. The current branch is a tested four-chapter checkpoint, not the completed twelve-dungeon campaign.

## Next, in this order

1. The original four regions now pass the connected earned route. Retain this regression and extend it alongside new chapters. Record updated battle pacing and test alternate builds without artificially granting levels, items, money or victories.
2. Add a caster and dagger-focused fresh route and test resource scarcity, all four regions, defeat/recovery, saved continuation and legal traversal. Address real failures; implement pacing changes only on evidence. The Warden taking 20 rounds is a candidate to test rather than blindly nerf.
3. Render and visually inspect when a display-enabled runtime is available, and verify Windows export on appropriate hardware. Current environment has headless Godot 4.8 but no active display or Windows executable verification. Keep null-material diagnostics distinct from a gameplay crash.
4. Once existing four regions pass the earned route and meaningful QA, implement Chapter 5 (Canopy Reach / Leafhaven / Temple of Verdant Fangs, living-vine paths) as the next full region, then subsequent chapters in sequence. Generalize current region code/data rather than cloning fragile hardcoded logic. Each region must have actual town, services, local quests, distinct encounters and dungeon, boss, save and onward travel before calling it playable.

## Run

```sh
godot --headless --editor --path . --import --quit
XDG_DATA_HOME=/tmp/verdant-fresh godot --headless --path . res://tests/fresh_campaign.tscn
XDG_DATA_HOME=/tmp/verdant-warden godot --headless --path . res://tests/warden_reward.tscn
```

Use a fresh, separate test data directory for each invocation; tests create game saves. Godot 4.8 reimports tracked metadata; do not commit unrelated imported-file churn. The game's existing target is Godot 4.6+.
