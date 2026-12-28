# Verdant Oath — The Bell Beneath the Woods

**Classic Edition · twelve-chapter campaign · two finale routes · Godot 4.6+ · GDScript · Original pixel artwork and retained credited CC0 rigs**

A turn-based fantasy RPG rendered in a fixed overhead classic pixel-art style, with twelve main-story chapters and two alternative finale routes: Willowbrook, Mirefen, Sahir, Kharholt, Canopy Reach, Nivehold, Galecrest, Underdeep, Cinderfall, Mournglen, Black March, and the Throne of Two Kings. Create a three-class hero, prepare in town, explore branching wilderness paths, recover hidden treasure, solve dungeon mechanisms and confront the guardians behind an altered covenant. The original 15–20 minute opening is now part of a larger alpha; the expanded campaign has not been timed in a human playtest.

[Classic Edition art and verification](docs/CLASSIC_EDITION.md) · [Start here](START_HERE.md)

Prior-edition screenshots (archival): [Willowbrook](docs/screenshots/0_9_town.png) · [Equipment](docs/screenshots/0_9_equipment.png) · [Companion skill tree](docs/screenshots/0_9_companion_tree.png).

## Thematic gear, companion field powers and four-limbed dragons

The starter town stays simple. From Reedcross onward, shops cover every weapon family and multiple armor silhouettes; advanced nonregional crafts arrive in Sahir and Kharholt. Named gear has equipment motifs, outfit patterns and elemental attacks where specified. Armor shop previews show the outfit on your character.

Use **Tab → Inventory** for Return Threads, Town Waystones, camp supplies and companion field powers. Companion trees now cost **80 bond points**, with slower XP growth; their final powers recharge only after a paid inn rest with that companion active. Existing learned skills remain saved. Sundering Roar is weapon-independent and appears under **Spells**.

Ordinary dialogue uses selected original static pixel portraits; cinematic conversations favor compact text and the actual scene. True dragons now have two hind legs plus two supporting wing-arms; drakes remain separate. Dragon Slash and Sacred Strike have expanded thematic effects.

[Changes, previews, balance and crash investigation](docs/THEMATIC_UPDATE.md)

## Twelve playable chapters and distinct skill effects

Continue your existing adventure. After restoring the Reliquary, report to Iona, then use **E at the Sahir caravan-road sign east of Reedcross’s square**. In Qasira, meet Safiya and investigate the three marked sites. Restoring the Emberglass guardian opens the northeastern Kharholt Pass. Both new towns have enterable shops and paid inns.

Learned techniques now include enemy-family bonuses, elemental attacks, armor breaks, multi-hit strikes, status effects and conditional finishers. **Dragon Slash doubles damage against draconic enemies; Deathmark has a 1% instant-KO chance on landed hits against non-bosses.** Hover battle skills and tree nodes for their effects. Full trees still cost 60 shared points; no level gates were added.

[Route guide, screenshots, validation and limitations](docs/FOUR_REGION_ALPHA.md) · [Skill effects reference](docs/SKILL_EFFECTS.md)

## Chapter 2 — Mirefen Marsh

This branch adds a tested continuation after the opening. Restore the Warden, return to Mira, choose a companion, then press **E at Willowbrook’s southern road exit** to reach Reedcross. Meet King Aldren, investigate with Iona, visit the regional shops, help Sella and Jory, and clear the Sunken Reliquary. Existing saves and all twelve class choices remain supported.

[Chapter guide, validation and limitations](docs/MILESTONE_MIRFEN_ALPHA.md) · [Reedcross](docs/screenshots/mirefen/reedcross.png) · [Reliquary](docs/screenshots/mirefen/reliquary_flooded.png)

## Chapter 5 — Canopy Reach

After restoring Vorr in Ironroot Bastion, follow the east trail to Leafhaven. Speak to Elowen, investigate three living wardstones, then enter the Temple of Verdant Fangs. Grow the three root bridges in sequence to cross actual gaps in the temple floor. Each altar has a chamber protector. Leafhaven has weapons, armor, supplies and paid recovery; the Thorncat bounty is optional. Silvana's restoration points toward the frozen records at Snowmere.

## Chapter 6 — Nivehold

From Leafhaven take the northern road toward Snowmere. Read the frozen expedition records and consult Archivist Eydis. In the Frostbound Citadel, warm your hands at shelter braziers, defeat chamber protectors and spend that warmth to thaw each switch. The three ice portcullises physically block passage until thawed. Skadi's preserved journal points to Galecrest and the sealed history of the crossings.

## Chapter 7 — Galecrest Coast

Follow the coastal route from Snowmere and inspect Galecrest's three signal beacons. Stormwatch Spire has an asymmetric tower route, with three physical wind bridges and grounding rods. Align each bridge according to the recorded signals, then ground it to make the deck safe. Defending Thalor's charged strike exposes his armor. The sea-gate warning leads toward the Vesper Archive in Underdeep.

## Chapter 8 — Underdeep

Travel through the Vesper Archive and investigate the three registry fragments with Archivist Sable. Decode the witness phrases in the Hollow Crown Vault. Each phrase must be entered after its protector is defeated; a wrong glyph resets only its local phrase. The three witness screens open actual chamber routes. Speak to the Memory Keeper after the battle; the story revelation is stored only after witnessing the dialogue.

## Chapter 9 — Cinderfall

The witnessed Vesper revelation unlocks the relief camp of Cinderfall. Investigate three sites with Quartermaster Vesra and help Medic Reth. In the Ashen Crucible balance each chamber's pressure and flow, then release coolant to turn impassable magma into solid basalt. General Maelor's orders and the relief camp expose costs on both sides of the conflict.

## Chapter 10 — Mournglen

Investigate the three historical echoes with Caretaker Liora, then enter the Palace of Broken Oaths. Reconcile conflicting accounts by selecting the reconstruction supported by both records, not by choosing a faction. Each answered echo opens a real passage. After defeating the Oathbound Specter, return to the refuge to meet Seren.

## Chapter 11 — Black March

Seren’s witnessed conversation opens Black March. At the Obsidian Gate, examine and either repair or break each of three guarded wards. The choices open routes and persist; they may be reconsidered before the final oath. After defeating the Gate Champion, return to Avar and preview the two roads. The preview is reversible, and no final allegiance is set until explicit confirmation.

## Chapter 12 — Throne of Two Kings

The confirmed oath opens exactly one of the final strongholds. Supporting Aldren’s appeal leads to Vaelor’s Citadel of the Open Gate, where the hero releases forced tethers and binds voluntary anchors. Supporting Vaelor’s appeal leads to Capital Aurel and its Royal Keep, where court decrees are opened by presenting the appropriate evidence. Each has a distinct town, five room encounters, six wilderness encounters, unique ruler and boss phase, and its own epilogue. Neither choice is treated as the only righteous ending. Earlier ward decisions affect the crossing consequences; postgame preserves the chosen oath and permits continued exploration.

All twelve main-story chapters and both alternative finales are implemented and verified in Godot’s headless runtime. See [Start here](START_HERE.md) for a spoiler-free launch guide and [QA checkpoint](docs/COMPLETION_QA.md) for exact test evidence and remaining visual review. See [completion QA](docs/COMPLETION_QA.md) for test evidence and limitations.

## Equipment, materials and enterable towns

Clothing now changes the visible outfit; weapons use corrected grips, two-handed arm placement and a bow draw/release with arrows. Both towns have separate weapon, armor, item and paid-inn interiors. Enter marked house doors with **E**, then approach the counter. Inn rooms cost **12 gold in Willowbrook** and **24 in Reedcross**. Existing saves continue normally.

[Update details, images and limitations](docs/EQUIPMENT_WORLD_TOWNS.md) · [Bow](docs/screenshots/equipment_towns/bow_attack.png) · [Shop interior](docs/screenshots/equipment_towns/forest_weapons.png)

## Weapon stances and visible entrances

Bows now rest in one hand at the side until attacking. Two-handed weapons use a diagonal guard across the body; the regular sword grip is preserved. Building doors face the default camera. **Arrow keys rotate and tilt the camera**, alongside right-mouse drag. Armor textures are unchanged in this pass.

[Details and actual game captures](docs/STANCE_CAMERA_FIX.md)

## Launch

1. Download **Code → Download ZIP** from this repository and extract into a new folder.
2. In Godot 4.6 or newer, **Import** the extracted `project.godot`, then **Import & Edit**.
3. Let the models import, then press **F5** to run from the title screen.
4. **New adventure** includes class creation and the unequipped opening. **Continue adventure** preserves your current character. A new adventure backs up your previous save.

Godot is the only runtime dependency. No account, external API, paid asset or plugin is required. The application name remains unchanged so existing saves are found.

## Controls

| Input | Action |
|---|---|
| WASD / Shift | Move / sprint |
| Arrow keys | Alternative directional movement (fixed north-up view) |
| Touch an enemy | Red ! signals contact; mastered species offer a mode choice first. A moving rear approach to an unaware ordinary enemy may earn a first strike. |
| E | Interact with the nearby yellow !: talk, gather, shop, puzzle or enter/leave |
| Tab | Inventory: healing potions, MP ether and companion rations |
| Escape | Pause menu / close page or modal |
| I / K / C / J | Equipment / class trees / companion / journal |
| R near camp | Restore hero HP/MP and companion HP, including after defeat |
| F5 / F9 outdoors | Save / load; editor F5 launches the game |
| E / Space / Enter | Advance dialogue |
| Mouse / Tab + Enter | Menu controls; scroll longer panels |

Exploration has a compact bottom status strip, a font-independent gold exclamation mark at nearby interactions, and a bottom-right minimap. Battle meters are in short edge panels and gameplay overlays are hidden during cinematic dialogue. In normal combat, a qualified unaware-enemy first strike happens before the first turn, deals bounded nonlethal damage, and grants no separate reward. Purple dots mark Moonleaf, red dots mark roaming monsters, gold marks town services and blue marks shrine/active skyglass objectives. Quest details and controls live in the journal and pause menu. Settings include battle speed, minimal animations, camera motion/sensitivity and audio levels.

## Character and equipment

All twelve classes are selectable, with distinct six-stat baselines and growth. Your character receives **60% primary + 20% secondary 1 + 20% secondary 2** for HP, MP, attack, defense, agility and dexterity, rounded once after combining base and growth at the current level. Creation previews the current combination at levels 1 and 10. Secondary order does not change stats; primary designation does. **One optional full reassignment becomes available after Chapter 5.** Rescue the trapped mentor in the Temple of Verdant Fangs, then speak to him in Leafhaven, Canopy Reach. Choose any three distinct classes and confirm to refund every earned class and weapon skill point. Decline and return later; the Vesper Archive inn after either ending shares the same one-use entitlement. Owned gear, level, companions and story progress remain; newly incompatible equipment returns to the bag. Only primary-class mythics are available.

Weapon proficiencies are the union of all three classes. Plate armor still requires a Warrior or Paladin primary. Only the primary class's learned mythic is usable. Each class and each of fourteen weapon families has a separate twelve-node, **60-point tree** mixing thematic stat passives and learned combat arts. Earn two shared skill points per level (including two at creation), so completing one tree consumes all points earned through level 30. **Only points and prerequisite paths gate nodes; there are no level or victory gates.** Spending points on one tree limits the others. Class passives and weapon proficiency capstones remain learned until the deliberate one-time reset; weapon passives apply while the matching weapon is equipped. Each weapon family has six attack unlocks and separate passive nodes. Holy Light and Thunder Strike are examples of learned, MP-consuming combat arts.

Begin with no equipment, 120 gold, three potions, one ether and one companion ration. Enter the western weapon shop and buy a compatible weapon. The eastern house sells armor; the northern houses contain supplies and the inn. **Owning a weapon unlocks combat; speaking to Mira and buying armor are optional.** The shop equips purchases automatically and protects only the cheapest compatible first weapon's price from optional spending.

Eight independent slots are owned permanently. Every shop item, including armor, accessories and supplies, has a rotating model preview on hover or keyboard focus. Inspecting an item never purchases or equips it. Gear changes update stats and visible equipment.

**Greatswords, axes, spears, bows, staves, claws, scythes and warhammers use both hands.** Equipping one stows your shield without deleting it. Shield equipment and shield abilities stay unavailable until you switch back to a one-handed weapon. Their attack, agility, dexterity, HP or MP bonuses compensate for that tradeoff. These values remain subject to playtesting.

Willowbrook’s weapon shop sells **Iron Sword, Twin Daggers and Oak Staff**; its armor shop sells **Traveler’s Clothing and Traveler’s Pendant**. Potions, ethers and companion treats are sold in the separate item shop. All valid three-class combinations can use at least one of these weapons. Other equipment remains in the data for rewards, owned gear and future shops; it cannot be purchased here. Every shop item has a preview.

## Adventure and side quests

Speak to Mira for the Moonleaf quest. Take the north road through Whisperwood, cross Sunstream at the bridge and continue through Sunmeadow Plains to the shrine. Defeat the three Moonleaf guards, gather their plants and return to Mira before entering the sanctuary. The expanded outdoor footprint is roughly three times the previous area, with a distinct village and a longer winding route.

Town errands can be accepted independently:

| Villager | Request | Reward |
|---|---|---|
| Captain Rowan, southwest of camp | Defeat four Forest Goblins | 55 gold + 65 XP |
| Artisan Nessa, southeast | Collect three skyglass clusters in the plains | 60 gold + 70 XP |
| Keeper Oren, west | Defeat both sanctuary Mosslings | 45 gold + 55 XP |

Return to the giver to claim each reward once. Earlier collected materials and victories count. Dexterity can add bonus gold to these rewards. Progress is saved and shown in the journal.

Below the shrine, defeat the two chamber guardians and solve their inscriptions: align the western symbol dials and play the eastern bell sequence. Wrong bell notes reset only that sequence. Cleansing both solved seals opens the guardian corridor. The pilgrim's cache restores your party and supplies potions. **Defend** when the Hollow Warden charges. Return its living ember to Mira to finish the story and choose a permanent companion.

## Battles and companions

Combat remains fully turn based: Attack, Weapon Skills, Spells, Items, Defend and Companion. Agility determines initiative. Seeded dexterity checks determine dodges and bonus gold. Spells use MP; status effects, regeneration, marks, roots, stuns, bleed and shield chemistry remain functional. Visuals are separate from the deterministic simulator.

Enemies patrol and nearby outdoor enemies approach the hero. Contact starts combat without pressing E. **Ten normal victories for that species** unlock a choice between normal combat and Auto-Battle on contact. The preview shows a current-state forecast and an estimated win rate from 24 simulated seeds; this estimate is not a guarantee. Previewing consumes nothing. Auto resolves in exploration with the same simulator, spends HP/MP/potions/companion HP, can lose, and grants normal XP/gold/drop rolls only on victory. Auto wins do not increase normal mastery. The Warden must be fought normally. Cancel/return gives a brief contact grace period. Defeat returns you to camp for recovery.

The wolf is a temporary loan. After the main quest, preview and permanently choose Dire Wolf, Griffin, Dragon, Warhorse, Spirit Fox or Golem. One companion is active, using automated Attack/Support/Defend behavior, persistent HP, XP and a dedicated eight-node skill page. Each full companion tree costs 80 bond points, earned separately at two per companion level, and teaches three unique abilities. Attack/Support/Defend automatically selects a learned matching ability when useful and off cooldown; otherwise the companion uses its basic behavior. Every permanent choice grants the same travel-speed bonus. The optional village-board Warden echo unlocks a second and final permanent bond.

| Companion | Hero bond bonus | Learned specialties |
|---|---|---|
| Dire Wolf | Attack +3, critical chance +6 percentage points | Bleeding bites, attack howl |
| Griffin | Attack +3, dexterity +6 | Piercing dives, dexterity blessing |
| Dragon | MP +12, attack +3 | Fire breath, MP restoration |
| Spirit Fox | MP +12, healing power +5 | Healing, regeneration, spirit magic |
| Golem | HP +18, defense +4 | Stuns, defensive wards |
| Warhorse | HP +18, agility +5 | Charging attacks, agility blessing |

Later bond nodes strengthen these hero bonuses. Bond bonuses are reflected in the displayed stat block and remain for the encounter if the companion falls; its actions stop while incapacitated. Switching companions clamps HP/MP to the new capacities without granting a free heal. Hero physical critical hits deal 1.5× damage; critical chance is capped at 60%.

## Saves

Schema 4 uses `user://hero.json`, a validated temporary write and a `.previous` recovery copy. It stores classes/roles, skills/mastery, equipment, consumables, side quests, partial puzzles, story/position, companion records, monster mastery and gold. Earlier schema files receive a versioned backup. Starting over creates `hero.backup.json`. Unreadable unrecoverable or newer-schema saves are preserved rather than silently overwritten.

Existing 0.7/0.8 saves retain learned nodes, unspent points, chosen classes and progress (past cheaper investments are grandfathered), with stats recalculated under the blend and incompatible two-handed/shield pairs normalized by stowing the shield. Old outdoor positions move safely to town because the map changed. Already restored guardians remain restored. A new adventure is recommended to experience the complete revised opening, but is not required to load your character.

## Development and validation

Import before testing:

```bash
godot --headless --path . --editor --import --quit
```

Tests create/replace saves; isolate each run from your personal data:

```bash
for suite in run presentation reliability demo progression layout shop_flow adventure8 progression9 hero_quaternius class_skins companion_art campaign_expansion mirefen_chapter equipment_towns frontier frontier_balance theme_update ironroot_combat_stress; do
  XDG_DATA_HOME=/tmp/verdant-test-$suite godot --headless --path . res://tests/$suite.tscn
done
```

The suites cover deterministic combat, the actual creation-to-ending/postgame flow, all twelve starts and 1,320 class permutations, equipment/hand rules, healing, side rewards, contact/Auto-Battle choices, partial puzzle saves and layout. Tests accelerate time and teleport; they do not establish human playtime or final visual quality. See [the four-region report](docs/FOUR_REGION_ALPHA.md) for current results and limitations; [the 0.9 report](docs/DEMO_0_9.md) records the earlier opening milestone.

With a display, capture the new areas, models, previews and puzzles at a separate save location:

```bash
XDG_DATA_HOME=/tmp/verdant-review godot --path . --rendering-method gl_compatibility --audio-driver Dummy res://tools/review_capture.tscn -- /tmp/verdant-review-images
```

Combat lives in `combat.gd`, data/rules in `data/` and `game_rules.gd`, persistence/economy in `state.gd`/`save_store.gd`, and presentation in the battle, character and world scripts. Original model/texture build scripts are included under `tools/`; no asset generation is needed to play. See [asset credits](assets/README.md), [the master overview](docs/design/PROJECT_MYTHIC_V1.md) and [roadmap](ROADMAP.md).

## Known limits

This is an expanded playable demo, not a finished commercial release. The art pass replaces primitive companions/enemies/weapons and adds armor detail, natural human hero proportions and facial topology, cutout foliage, layered ridgelines and material maps, but remains a work in progress. Hero geometry derives from the credited CC0 MakeHuman base and motion uses the credited CC0 KayKit rig; companions use simpler segmented animation. Terrain is mostly flat, followers can cut corners, armor may clip in some poses, and portraits do not match customization dynamically.

A timed Windows playtest, audio listening, deeper balance/accessibility review and controller support remain outstanding. There is no level-50 campaign, mounted/flight traversal, crafting/selling, multi-enemy battle system, voice acting or full-game postgame campaign. Desktop UI uses a 1280×720 logical canvas with scaling and scrollable overflow.

## Art-development comparison (review only)

Open `art_lab/comparison.tscn` and press **F6** to compare the current hero against the downloaded Quaternius and anime VRM pipelines. F5 still runs the game. The lab includes six motion previews, facial-expression controls, outfit parts and an animated wolf comparison; production art and all twelve class choices remain unchanged. See [the lab instructions](art_lab/README.md) and [visual audit/recommendation](art_lab/reports/VISUAL_AUDIT.md).

## Approved Quaternius hero

The selected Quaternius character is now the playable hero. Open `project.godot` and press **F5** for the game; use **F6** on `art_lab/comparison.tscn` only for the comparison. All 12 primary classes and any two distinct secondary classes remain selectable. Existing saves keep their class, equipment and progression data. The current free wardrobe has two authored outfits; fitted plate/robe sets and weapon-specific animation polish remain future work. See [integration details and licenses](docs/QUATERNIUS_HERO.md).

## Male/female class appearance

**New Adventure → Create Your Hero → Character: Male / Female.** Choose any of the 12 primary classes to preview its matching look; your two secondary classes remain unrestricted. There are 24 class looks using shared authored Quaternius bodies/outfits with custom class textures and crests. Body choice saves with the hero and does not change stats. [View all looks and details](docs/CLASS_SKINS.md).

## Companion art update

The temporary wolf and all six permanent companions now have animated rigs and updated materials in exploration, menus and battles. Wolf/fox/horse/dragon use licensed Quaternius foundations; griffin and stone guardian include original derivative geometry. Existing saves and companion skill trees remain compatible. **F5 → Continue Adventure** shows your current companion's new model automatically. [Preview all six](docs/screenshots/companions/gallery.jpg) · [sources, implementation and limitations](docs/COMPANION_ART.md).
