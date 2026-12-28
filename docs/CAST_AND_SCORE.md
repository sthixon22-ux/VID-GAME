# Verdant Oath — Cast and Score update

This revision responds to the December 27 Living Pixel Edition playtest. The player liked the monster and companion art but found the equipment screen's combination of a highly rendered head and chunky body unconvincing. It replaces the human art direction while retaining the approved creatures and scenery.

## Design constraints

- Human characters should look like coherent, original illustrated fantasy sprites from head to foot, including armor and weapon silhouettes. Gear should feel rewarding, remain recognizable in different directions, and honor player appearance choices.
- Story-critical people have identifiable art, including Mira's adventuring armor and King Aldren's royal attire and later battle armor. Ordinary residents use a limited family of role-based designs with appropriate regional variation.
- The young bonded dragon is deliberately smaller when accompanying the hero; the golem remains imposing. Mounted silhouettes remain suitable for riding. Companion nicknames are display names, never species identifiers or gameplay flags.
- A new original instrumental score replaces the earlier themes, with existing music volume, effects, mute and scene-lifecycle controls retained.
- The Master Plan, turn-based combat, story branches, progression, equipment stats, enemy and companion species identities, and approved monster art are not rewritten. Existing saves remain compatible. No money spent.

## Verification

Record live-scene checks and limitations in the final release. Headless Godot scene tests verify resources, actor poses, state and gameplay, but do not constitute a native Windows GPU visual playthrough.

The final integrated revision passed 19 focused live-scene suites plus the real-time headless score suite (16,380 total checks). The old Mira portrait-size fixture was updated to verify her new matching authored portrait, while the unchanged Wolf and Hollow Warden portraits remain checked at their original resolution. All suites passed; no script parse or resource-loading failures were observed.

- Actual pictured loadout: Knight’s Harness, Steel Helm, Dragonbone Greatsword, Steel Greaves, Steel Sabatons, Sunstone Pendant. All four equipment-preview directions, every visible corner, distinct changed gear, individual armor slots, 30 separately painted chest designs in both body variants, and all 86 weapons' attack-tip clearance were checked.
- Live cast audit: 784 checks, all 13 towns, both royal fight identities and their actual attack poses; 33 named narrative figures, nine ordinary role designs, four royal combat designs.
- Companion naming/scale: 86 checks, both permanent bond choices, optional names, explicit rename, earlier unnamed save migration, restore/revive, actual mount/dismount, common-scale previews.
- Score: 55 checks using actual Ogg playback, real-time native looping, crossfade, mute, volume, and resource cleanup. [Details and original score](ORIGINAL_SCORE.md).
- Art coverage: 5,300 checks across 28 areas and 14 boss stages. 3,801 living-field patrol checks. 3,558 render-lifetime checks included 720 dialogue lines, eight actual boss fights and 120 callbacks. Warmed sample: 1,961 nodes, 6,129 objects, 227 resources remained identical; static memory 306.584 to 306.586 MiB.
- Complete opening demo, both finale fixtures, weapon art and collision clearance, companion art, checkpoint recovery, HUD, cue and world-tour controls also passed.

This is still a Godot project ZIP, not a packaged Windows executable. Import the entire ZIP using Godot's Project Manager. Existing save schema and authored battle/story data remain unchanged. The only new save field is optional companion nickname metadata.
