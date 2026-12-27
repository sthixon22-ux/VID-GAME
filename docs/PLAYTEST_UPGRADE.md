# Verdant Oath — HUD, Weapon Arts & World Tour

The third player review requested actual visible HP/MP meters, more genuine weapon attacks, a developer-only world tour, and fixes for corrupted small text and a freeze/crash on returning to the Rootbound Sanctuary after healing. This is a continuation of the same twelve-chapter project, preserving the established story, companion selection, travel rules, checkpoints and both endings. No paid assets or services were used, and prior downloadable releases were preserved. The full story, including both endings, was separately described to the player.

## HUD and readability

- Exploration has high-contrast real hero HP/MP and companion HP gauges, exact numeric labels, companion name and bond level/active status, a larger readable current objective, clear gold/control hints and the corner map. Gauges track current game state, legal healing, leveling, companion status and inn recovery. There is no fabricated companion MP pool: these creatures use ability cooldowns, not mana.
- Battle shows separate hero HP/MP, companion HP and enemy HP meters, round/status information, and a larger enemy-family/skill hint rather than the small corrupted line in the screenshot.
- Critical labels use the built-in Godot face with a private grayscale rasterized FontFile (no RGB subpixel positioning, MSDF or shadow artifacts). New meter labels and objective text use 18+ px, map/title and graph labels are also larger. This mitigates the plausible font-atlas/scaling issue shown on the player's device; native Adreno rendering has not been reproduced here.

## Weapon combat arts

All **14 weapon and shield trees** retain the original 12 nodes, prerequisites, 60-point completion cost, proficiency/Freedom nodes, existing unlock IDs and full-tree explicit stat totals. Each has six real move-only nodes, with 69 new active arts and 15 retained. MOVE nodes give an actual attack, not extra passive stats; stat-only bonuses have been reallocated to the existing PASSIVE nodes. The two previous hidden passives on converted move nodes (flow damage +4 and shield impact bash stun +20%) have been removed.

The Greatsword family now unlocks Wide Cleave, Half-Sword Thrust, Hilt Counter, Cyclone Blade, Falling Execution and Titanfall Edge. Sword's Dragon Slash and existing master technique names remain. Each family is meaningful rather than a relabelled generic attack: distinct power/cost/cooldown, relevant guard/stagger/status/armor-break/charge-counter mechanics, appropriate legal checks, actual animation and effects. Mastery, gear compatibility, class skill points, and old learned node IDs remain intact. The new attacks appear in the real combat Weapon Skills menu when the corresponding compatible equipment is equipped.

## Developer World Tour (editor/debug builds only)

Choose Developer World Tour on the title screen, then travel to any of the actual authored maps, landmarks and dungeon interiors, or directly fight the guardians including both rulers and the optional Warden Echo. Revisit the opening cinematic, watch either ending, explore postgame and visit the Vesper inn for class reassignment using an isolated level-55 test hero. Press F8 to reopen the tour menu from a settled scene; Exit Tour restores the previous normal adventure. In-memory touring cannot overwrite the normal save, and closing the game does not persist the sandbox's artificial levels/flags/gear. Normal play has no F8 teleport or developer bypass, and a production release export does not show the tour.

## Sanctuary reentry and Windows crash investigation

The player's screenshots identify Godot **4.7.2**, Compatibility/OpenGL 4.6 using Mesa through Microsoft D3D12 on a Qualcomm Adreno X1-85. The Output shows the debugging process stopped (not a native exception), while the Debugger has a count, so neither the exact crash nor its faulting module can be inferred. The new build disables multisample framebuffer allocation on Windows only and adds startup graphics backend and individual sanctuary load-stage breadcrumbs to the local journey-events.log. Cleared mosslings now retain their required encounter indices with inexpensive hidden placeholders instead of rebuilding six full rigged actors unnecessarily; scene transitions have one-shot guards. The actual repeated exit → Willowbrook → paid inn rest → return into sanctuary stress test uses legal movement, actual reentry and scene reload, not mock scene assertions alone.

See WINDOWS_ARM_GRAPHICS.md for supported alternative direct-run rendering backends (ANGLE if supported by the engine; Mobile/D3D12 alternate; return to Compatibility). These do not require paid software or installing/replacing drivers. The previous native Windows crash could not be reproduced in this headless Linux Godot environment, so the native hardware repair is not claimed as certain.

## Verification

Integrated regression, fresh complete campaigns and clean package checks are in progress. Final results will be recorded here before the download is delivered.
