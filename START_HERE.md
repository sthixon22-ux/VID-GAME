# Verdant Oath — Cinematic Story & New Path playtest

This version retains all twelve main-story chapters, both final routes, the regional art overhaul and collectibles. It adds an original prologue, Mira’s Bondyard escort and permanent companion scene, a separate Reedcross river wilderness, physical dungeon doors, explicit local directions, checkpoint recovery and stability fixes. This update adds clear status gauges, six combat-art unlocks in each weapon tree, an isolated developer world tour and Windows graphics troubleshooting. The existing storyline and save directory are retained. New cinematic story moments frame key discoveries, bosses and the consequences of the oaths.

## Open the game

1. Extract the entire ZIP into a new folder.
2. Open Godot (the existing project targets Godot 4.6 or newer; verification ran in Godot 4.8).
3. In the project manager, choose **Import**, then select the extracted **project.godot**.
4. Let Godot finish importing the assets. Open the project and press **F5** to play.
5. **Continue adventure** loads a compatible existing save. **New adventure** backs up the current save before starting fresh and shows the new prologue. Continue adventure migrates earlier combined-map Reedcross saves into the new town/river layout without resetting quests.

## Try the developer world tour

From the title screen, choose **Developer World Tour · no save changes**. Use the real level-55 sandbox character to visit any region, settlement, dungeon, major landmark, guardian or either ending. Press **F8** while exploring to open the tour destinations and exit menu. The tour is in-memory and disposable; it cannot save over your normal adventure, and exiting restores your original state. Closing the game during a tour also leaves the normal save intact. This development-only feature is enabled in editor/debug builds and not in a production export.

## First playthrough tips

- Move with WASD, sprint with Shift, interact with E. Use arrow keys or right-mouse drag to orbit the camera. Escape opens the menu. **M** mounts or dismounts a rideable active companion outdoors (dire wolf, griffin, warhorse, or dragon at bond level 8). The spirit fox and golem grant the same travel speed without mounting. Narrow passages dismount you automatically; dungeons/indoors remain on foot.
- Choose a primary class and two distinct secondaries. Spend earned points in the class and weapon trees as you level. Each weapon family now has six MOVE unlock nodes and separate PASSIVE nodes; learned attacks appear under **Weapon Skills** in battle once you equip the compatible weapon. Previously learned node IDs and owned equipment remain intact.
- The field HUD now has actual HP and MP gauges for the hero, and an HP gauge for the companion. Companions use ability cooldowns, not MP, so only real resources are shown.
- After the Hollow Warden, follow Mira to the Bondyard and choose your permanent companion in person. Speak with Elian at Willowbrook’s southern gate when ready to leave. At Reedcross, Iona sends you through the northern sluice-road gate to the river; return with three readings and use the actual lever to open the Reliquary.
- Visit the regional shops and inns; equip gear that suits your build. Healing potions, Moon Ethers and Royal Elixirs are useful preparation for guardians. You can return to a town and rest without repeating cleared dungeon guards or puzzles. Defeat restores HP, MP and your companion at the last successfully rested inn or Willowbrook camp.
- Pay attention when a guardian telegraphs a heavy attack. **Defend** on the charged turn. Prepare through the inventory before a difficult encounter.
- Explore the routes and scenic landmarks on the map; open optional caches for gear, gold and supplies. Discoveries are one-time rewards listed in the journal. Speak with the local guide. The main story progresses through authored battles, mechanisms and quests rather than requiring repeated monster farming.
- After defeating Silvana in Chapter 5, free the trapped mentor in the Temple of Verdant Fangs. Speak with him in Leafhaven, Canopy Reach, whenever you want to use your one-time full reassignment. Choose any three distinct classes and confirm to refund all earned class and weapon SP. You can decline and return later. Your level, belongings, companion and story remain intact; incompatible gear stays in your bag.
- During cinematic story scenes, E/Space advances dialogue and Esc skips the scene. The story interaction completes normally either way.
- At the final choice, consider both routes before confirming. After either ending, the world remains explorable. The Vesper Archive inn can provide the same one-time gift if you have not used it.

This is a story-and-stability update for real player review. Automated tests use actual Godot scenes, interactions, movement and combat state; studio exports of the game meshes were inspected in a separate renderer. No human Windows visual playthrough is claimed. An untested Windows executable is not included. See [the current verification notes](docs/CINEMATIC_REFINEMENT.md), [the prior weapon arts and tour notes](docs/PLAYTEST_UPGRADE.md), [Windows graphics troubleshooting](docs/WINDOWS_ARM_GRAPHICS.md), the prior [story and stability notes](docs/STORY_AND_STABILITY.md), and [art overhaul report](docs/ART_OVERHAUL_QA.md).
