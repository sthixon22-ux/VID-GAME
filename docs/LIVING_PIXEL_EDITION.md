# Verdant Oath — Living Pixel Edition

Revision prompted by the December 27 playtest: the Classic Edition sprites and landscapes were too simple, the companion looked upright or oddly rotated when defeated, armor upgrades needed more visible character, and the interface should be inspired by classic fantasy RPGs without resembling another game’s buttons. The original Zenonia imagery informed palette, silhouette and rich environmental detail; all new artwork is original and authored for this project.

## Design and gameplay boundaries

- Detailed pixel-painted four-direction monster and companion artwork, with animations that remain visually separate from battle math. The early goblin, briar mossling, warden and bristleback represent very different forms, not a recolored generic character. Companions have stable grounded incapacitated poses and revive when restored by actual combat supplies.
- Distinct armor silhouettes, motifs and palettes across equipment names and tiers; weapon previews and sprites are adapted to the existing equipment system. No new stats or item names were required to make upgrading more rewarding visually.
- Richly varied painted trees and natural palette, terrain variants, regional wilderness and dungeon panoramas, and irregular flower/stone ground clusters. Rootbound Sanctuary replaces giant repeated foliage floor emblems and floating blue primitive cones with muted weathered flagstones and illustrated crystal lanterns.
- Ordinary monsters in the woodland, river, sanctuary, reliquary and shared frontier maps use bounded patrols and deliberate idle pauses. The collision-authoring source and encounter identifiers remain unchanged. Outdoor foes may approach an alerted hero within their leash; dungeon guards stay in their authored rooms. The encounter alert and existing unaware first-strike logic retain their original meaning.
- Original faceted leaf-clasp brass/enamel button states replace the glossy capsule motif. The battle corner meters have no scroll gutter; a companion at zero HP is explicitly Down, not Active.
- The Master Plan, core turn-based rules, twelve chapters, all equipment data, class and weapon progression, earned rewards, both endings, save schema, user-data directory and isolated world tour remain intact. No money spent.

## Verification limitations

The actual Godot scene tests verify textures, state transitions, legal patrols, controls, pathfinding, battle behavior, recovery and scene/resource lifetimes. The authored production artwork was inspected directly, but the cloud environment cannot start a native graphical display; this is not a verified Windows GPU visual playthrough.

