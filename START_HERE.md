# Verdant Oath — art & exploration playtest

This version retains all twelve planned main-story chapters, two distinct final routes and both endings, and adds original regional environments, creature redesigns, collectible equipment, mounted travel and optional exploration rewards. The existing save schema and storyline are retained.

## Open the game

1. Extract the entire ZIP into a new folder.
2. Open Godot (the existing project targets Godot 4.6 or newer; verification ran in Godot 4.8).
3. In the project manager, choose **Import**, then select the extracted **project.godot**.
4. Let Godot finish importing the assets. Open the project and press **F5** to play.
5. **Continue adventure** loads a compatible existing save. **New adventure** backs up the current save before starting fresh. This version preserves the original save-directory name.

## First playthrough tips

- Move with WASD, sprint with Shift, interact with E. Use arrow keys or right-mouse drag to orbit the camera. Escape opens the menu. **M** mounts or dismounts a rideable active companion outdoors (dire wolf, griffin, warhorse, or dragon at bond level 8). The spirit fox and golem grant the same travel speed without mounting. Narrow passages dismount you automatically; dungeons/indoors remain on foot.
- Choose a primary class and two distinct secondaries. Spend earned points in the class and weapon trees as you level. Learned skills and owned equipment are preserved.
- Visit the regional shops and inns; equip gear that suits your build. Healing potions, Moon Ethers and Royal Elixirs are useful preparation for guardians. You can return to a town and rest without repeating cleared dungeon guards or puzzles.
- Pay attention when a guardian telegraphs a heavy attack. **Defend** on the charged turn. Prepare through the inventory before a difficult encounter.
- Explore the routes and scenic landmarks on the map; open optional caches for gear, gold and supplies. Discoveries are one-time rewards listed in the journal. Speak with the local guide. The main story progresses through authored battles, mechanisms and quests rather than requiring repeated monster farming.
- At the final choice, consider both routes before confirming. After either ending, the world remains explorable. The Vesper Archive inn offers controlled postgame class reassignment.

This is an art-and-playability overhaul for the next real player review. Automated tests use actual Godot scenes, interactions, movement and combat state; studio exports of the game meshes were inspected in a separate renderer. No human Windows visual playthrough is claimed. An untested Windows executable is not included. See [the final verification report](docs/ART_OVERHAUL_QA.md) for tested routes, regression results and remaining human-playtest limitations, and [the development notes](docs/ART_OVERHAUL.md) for the art direction.
