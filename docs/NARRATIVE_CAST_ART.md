# Narrative cast revision

This pass separates ordinary human/humanoid story art from the player character's
customizable armor template. The 33 named non-combat people, including Mira and
the crowned, blue-and-gold robed King Aldren, have their own original silhouettes,
faces, costumes and three painted directional views. The fourth direction mirrors
the painted right profile. Nine original civilian/service archetypes are used
with clothing-only palette shifts appropriate to the actual thirteen towns.
Four original royal combat designs have their own armor, weapons, capes and
wide attack/cast poses, including crown-wearing armored King Aldren, Vaelor, the
Royal Guard and Crown Magus. All story data, old animation rigs, quest gates,
physical actor placements and combat mechanics remain intact.

The image assets were created as original detailed transparent fantasy JRPG
sprite sheets. Character identities, body profiles and costume colors derive from
the existing campaign design, not copied game artwork. The production textures
were cropped and downsampled with carefully separated full-body views and
nearest-neighbor pixel sampling; the generated bitmap art is the actual runtime
source. The final wide royal attack sprites keep the full sword, spear and staff
tips in-frame without shrinking the actor. The source packers are included and
no external API is used at runtime.

Dialogue portraits are cached crops of the actual corresponding named actor's
source face and outfit. Unknown speakers still use text-only dialogue. Citizen
roles are small visual-only residents on walkable side areas, kept clear of
quest targets, named story actors and store entrances. They do not add collision,
new quest triggers, or additional dialogue. Region colors vary cloth while
retaining original face/hair/skin, details and jewelry.

Validation: fresh Godot import; 784 focused narrative cast checks, zero failures.
The test inspects each painted full-body directional cell, cached portraits,
live Willowbrook, Reedcross and eleven frontier towns, regional civilian palette
differences, actual Aldren and Vaelor boss battle source/action wiring, and
normal-save isolation. Native Windows GPU presentation is not claimed from the
headless engine tests. No money was spent.
