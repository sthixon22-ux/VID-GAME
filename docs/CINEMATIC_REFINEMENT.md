# Verdant Oath — Cinematic Story & New Path update

## What changed

- **Chapter 5, Temple of Verdant Fangs:** defeat the Fang Keeper, then follow the call from the captive in the living-root cage beside the guardian chamber. Interact with its green latch. Mentor Taran returns to Leafhaven (Canopy Reach), near the southern square. Find him there whenever you want to change your build. The rescue is optional, and you may revisit the cleared temple later.
- **A single, deliberate full respec:** select any three distinct classes (one primary and two secondaries). Preview the new level-appropriate stats and weapon proficiencies. All earned shared skill points are returned; every previously purchased class and weapon tree node is cleared. No level, XP, companion, quest, gold, or item ownership is lost. Gear incompatible with the new roles is unequipped and retained. Confirm explicitly or defer without spending the gift. The former Vesper Archive postgame option uses the same one-time entitlement, not a second reset. Older saves load without losing progression and may return to the temple after Chapter 5.
- **Story cinematics:** the actual hero, terrain, guardian and NPCs are framed by a separate cinematic camera with establishing shots, alternating character close-ups, gentle motion, chapter titles and letterbox bars. The older royal seal is a physical original prop at the relevant line, and major victories leave the subdued guardian visible for its aftermath. New connective dialogue explains the old covenant, why each region matters and which destination follows. The major guardians and critical town encounters receive these shots; story text retains the established reveal order and both endings. No borrowed music or newly acquired assets are used.
- **Controls and return:** E / Space / Enter advances; the Skip scene button or Esc completes the existing dialogue interaction. The previous camera and exploration controls resume, and seen cinematic IDs persist. Normal re-entry does not replay completed cinematics. Tour play remains in memory without saving over the regular adventure.
- **Developer World Tour:** a new destination takes the tour hero straight to Mentor Taran, so the actual new menu can be explored without first clearing Chapter 5 in normal play.

## Verification

The combined code candidate has Git tree `5ea2e3da6e78e8ff1f28f0ec493f76e400461044`, published as `f11561959321169267ff761405779b05610a5128` on the isolated development branch. The complete 54-suite regression run passed **13,660 assertions, zero failures**; this includes 35 new respec checks, 50 cinematic checks, updated postgame and tour permissions, the terrain/camera sprint and dungeon exit/heal/re-entry stress suites, and prior systems. A separately extracted exact archive passed ZIP integrity, clean Godot 4.8 import, and title launch. Re-ran respec (35), cinematic (50), and tour controls (13) with zero failures on that fresh import.

### Full earned campaign results

| Journey | Assertions | Normal fights | Rounds | Final level | Result |
| --- | ---: | ---: | ---: | ---: | --- |
| Wizard / Sorcerer / Healer | 1,984 | 113 | 520 | 55 | Human Crown, passed |
| Rogue / Assassin / Ranger | 1,936 | 113 | 470 | 55 | Demon Throne, passed |
| Rogue → Wizard via Taran | 2,039 | 113 | 445 | 55 | Human Crown, passed |

Each full journey completed with zero failed assertions and no repeated enemy farming. Both unique endings, epilogues, saved/reloaded postgame, and mutually exclusive finale routes were verified. The third journey used newly earned progression, not a fabricated fixture: at level 20, the hero returned to the cleared temple, freed Taran, deferred the actual reviewed menu, reopened it, confirmed Wizard/Sorcerer/Healer, recovered exactly 40 total earned shared skill points, bought compatible gear with earned gold, allocated the points again, and finished the full campaign. The consumed gift and exact 110 lifetime points remained conserved after the actual ending. This represents **19,619 passing assertions** across 54 regression suites and three full routes, excluding the separate repeat checks of the clean archive.

The test environment is Linux headless Godot 4.8; existing dummy renderer reports about null materials remain, and are not a native visual playtest. Actual scene loading, camera state, geometry, menu buttons, dialogue callbacks, combat, saves and movement are exercised, but native Windows/Qualcomm GPU presentation and the earlier device-specific crash are not established as fully resolved. No money spent. No change to the original/source branch or deployed game.

