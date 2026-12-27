# Verdant Oath — art overhaul verification

The original completed story branch is unchanged. This is the subsequent original visual and exploration pass inspired by the town → wilderness → dungeon → guardian structure of classic JRPGs. No paid assets/services, proprietary extracted game art, or copyrighted music recreation were used.

## What is ready for player review

- All twelve main-story chapters, thirteen possible towns, both distinct finale routes/endings, and postgame retained.
- Original region-specific town buildings, shop signs, local shop specialties, interior decoration, landmark geometry, foliage/rocks, dungeon mosaics, carved walls, bridges/terrain and distinct wilderness/boss stages. The physical boundary and legal walking route agree on every visited region. The minimap follows the geographic layout.
- Redesigned original early creatures and spirits, sculpted animated constructs, four-limbed wyverns, individual enemy/boss and permanent companion designs, and original improved gear silhouettes. Retained the approved hero face/body foundation and native skeletal animations. All twelve weapon families, shields and accessories have distinct original forged profiles and fit tested skeletal attachment points.
- Finite, optional, named scenic discovery rewards and cache locations, with unique exploration gear separate from guardian story rewards. No new required grind, no new paid assets.
- [M] outdoor mounting on dire wolf, griffin, warhorse or dragon after bond level 8; spirit fox and golem receive the same baseline travel enhancement without mounting. Actual seated pose tracks the animated saddle without changing the player's logical ground position. Held gear is stowed for mounting and visible again on dismount. Narrow terrain dismounts safely; interiors and dungeons remain on foot. No riding or companion selection bypasses a story gate.

## Actual fresh campaigns

All tests use real Godot scenes, collision-constrained movement, actual encounters, legal turns, earned XP/gold/gear, native shops/inns, and actual narrative/puzzle interactions. The pilot uses finite owned healing items and normal paid rest. It does not award itself levels, money, inventory or victories, or repeat a cleared foe to farm XP. These are automated playtests, not a human's native Windows playthrough or full-speed cinematic recording.

| Build / chosen ending | Checks | Unique fights | Turns | Result |
|---|---:|---:|---:|---|
| Wizard / Sorcerer / Healer — human crown | 1,970 | 113 | 523 | Complete, no failed assertions; level 55; ending and reload verified |
| Rogue / Assassin / Ranger — demon throne | 1,914 | 113 | 460 | Complete, no failed assertions; level 55; ending and reload verified |
| Paladin / Ranger / Druid — human crown | 2,159 | 113 | 659 | Complete, no failed assertions; level 55; ending and reload verified |

All three completed campaigns verified the opposite route remains blocked and previous regions remain accessible in postgame. The caster and dagger campaigns were started after the main art/environment, alternate arenas, and early combat-resource fixes. Later changes focused on physical-map cleanup, mount art/poses, weapon contact, shop labels and finite optional loot. Those later changes are covered by targeted regression suites and the later fresh sword run.

A prior caster run actually lost to the second Reed Stalker in Chapter 2. That was not counted as a success. The real resource/turn selection problem was fixed: compare immediate potion healing against weaker spells while accounting for incoming threat; spend finite healing/mana/companion items between fights and use earned inn rest if needed. No enemy HP/attack reductions were introduced. The next caster, dagger and sword runs each completed the full campaign without a defeated encounter or repeated fight. Vaelor took 8 rounds for the full caster build, Aldren 9 rounds for the dagger build, and Vaelor 12 rounds for the sword build. The three campaigns add 6,043 passing assertions to the targeted regression coverage.

## Regression and visual checks

Across 40 logical suites (41 group results), 10,050 regression assertions passed with zero unresolved assertion failures. Representative and targeted results:

| Suite | Passed |
|---|---:|
| Original creature identity and native animation attachment | 636 |
| Regional architecture, wilderness/guardian arenas, discovery rewards and local stock | 121 |
| All thirteen outdoor maps: boundaries, traversable landmarks/cache routes, follower route | 993 |
| Mounted travel (all six companion options, both hero body variants) | 78 |
| Actual M-key mounting and enterable shop integration in three outdoor regions | 21 |
| All catalog weapon, shield and charm geometries and palm anchors | 2,741 |
| Live one-handed body clearance, including dual daggers, across sampled action clips | 588 |
| Live two-handed weapon envelope and both grip anchors, including final-tier variants | 532 |
| Fitted wardrobe and blended skinned robe hem | 120 |
| Companion native animation, geometry, preview camera and ability dispatch | 248 |
| Presentation / class skin / approved hero rig | 63 / 209 / 209 |
| Equipment and towns (group 0) | 390 |
| Equipment and towns (group 1) | 364 |
| Shop preview and compatibility (successful retry) | 728 |
| Adventure 0.8 (successful retry) | 248 |
| Base / layout / reliability / progression / progression 0.9 / demo | 67 / 6 / 19 / 287 / 136 / 160 |
| Opening guardian reward | 15 |
| Mirefen / frontier / frontier balance / frontier polish | 76 / 164 / 24 / 142 |
| Ironroot animated combat stress / thematic equipment | 40 / 139 |
| Campaign expansion / Canopy / Nivehold / Galecrest | 14 / 39 / 52 / 53 |
| Underdeep / Cinderfall / Mournglen / Black March | 50 / 53 / 47 / 49 |
| Finale / postgame role controls / combat supplies | 108 / 15 / 6 |

Two regressions uncovered during the latest pass and fixed: local-shop specialty star originally preceded the item name and broke the existing reliable keyboard/preview lookup (successful retry 728); a denied pre-endgame class-role query inadvertently initialized newly added discovery defaults, changing a saved hero dictionary on a rejected action (non-mutating authorization check, successful Adventure 0.8 retry 248). The earlier full-body diagnostic uncovered real body-envelope intersections in the old two-handed swing trajectories; that is why they were redesigned, instead of accepting passing left/right-hand IK alone.

## Visual review and exact package

The native Godot display backend on this computer was unavailable: attempts to start a local, network-isolated virtual display could not bind local/unix sockets. Visual review instead exported actual original/imported Godot 3D geometry into CPU Blender: companion and redesigned wyvern/guardian, fifteen weapon examples, variant settlement building shapes, and all four mounted rider/companion pairs. The mounted static geometry review captured the live skeleton post-modifier pose and applied the actual skin weights; there were no skipped skinned rider or mount surfaces. It raised visible leg/wing clearance issues, which were corrected. Materials were simplified in some diagnostic model exports; these are separate-renderer studio inspections, **not** actual gameplay screenshots. Automated geometric tests conservatively check body capsules and grips at sampled frames, not an exhaustive pixel-perfect or per-triangle certification. The pre-existing headless dummy-renderer material-null diagnostic occasionally appears; it was not a failed game assertion. Actual native Windows graphical performance and all player-driven camera angles remain for human playtesting.

The final code candidate, commit `1cf35a7f67f8b1fb6e142e470053076868810f92` (tree `f1506ac613293e135f969bf5101865fadc014361`), was archived, ZIP integrity checked, and independently extracted. Clean Godot 4.8 editor import and title-scene launch each exited successfully. In that extracted project, mounting (78 checks), actual mount-key and interior transitions (21), two-handed clearance (532), forged catalog gear (2,741), postgame role permissions (15), and combat supplies (6) all passed again. The final release adds only these documentation updates to the tested code tree. All required game assets are stored in the project; no gameplay download or paid service is required.
