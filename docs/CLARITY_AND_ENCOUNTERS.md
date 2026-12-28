# Verdant Oath — Clear View & First Strike

## Playtest findings and corrections

The three player screenshots demonstrate that the old battle status panel covered most of the upper-left arena, and the entire combat/exploration HUD remained visible under story dialogue. In Reedcross a live portrait was white and its speaker label was missing. The wider report was that words and world visuals became unreliable the longer the Windows play session continued.

**Battle and cinematic clarity.** The battle gauges now occupy two small edge panels: hero HP/MP each approximately 149 × 26 logical pixels, companion HP 302 × 26, enemy HP 314 × 26. The combat log and commands occupy small lower corners; the central stage remains open. Cinematic text occupies 134 logical pixels of the 720-high window, with a reduced title bar, no portrait square, and all combat/exploration HUD layers, minimap and floating labels suppressed. Ordinary dialogue occupies 154 pixels; known speakers use the existing original static portraits, and unillustrated speakers have a named text line rather than a blank portrait. Exact previous visibility restores on closing or skipping. Long authored story lines were checked inside the actual panel.

**Field feedback.** Original, cached gold exclamation-mark icons appear above nearby actionable targets (doors, chests, NPCs, quest objects). They do not depend on a font atlas and hide while a modal or cinematic is active. The normal E control remains. Red exclamation-mark icons signal enemy contact before the normal battle transition. Their brief visual display is not forced into headless testing, but the actual marker node and transition are tested.

**First strike.** A moving rear approach to an ordinary enemy that has not noticed the hero can produce a single opening strike for at most 18% of its maximum HP; it is nonlethal and occurs before turn one. Front, stationary and alerted contact do not qualify. Scripted bosses are excluded; auto-battle mastery and victory requirements remain intact. A legitimately respawned enemy may be surprised again, but the transient token cannot be reused, farmed for separate reward, or carried into a different encounter. Choosing auto-battle or leaving the offer discards it. The normal battle displays the actual damage and opening feedback.

**Rendering and long-session stability.** Earlier dialogue allocated a live 3D render target and recreated full speaker models as lines changed. The dialogue now uses cached imported static textures or text-only for unillustrated speakers, eliminating the white viewport path and repeated render/actor allocation; cinematics use the real scene actor. Invisible inventory/companion previews stop rendering, and hovering the same weapon preserves its model. Existing font settings are shared with 3D signs. Local diagnostics record scene loads and debug-build resource counts once a real minute without storing player text or changing the save. The log remains bounded and local.

For Windows ARM, a bundled **Play Verdant Oath - Standalone Graphics.cmd** helper offers direct standalone play using the user's installed Godot executable. Try ANGLE first (A), then Mobile/Direct3D 12 (D) if needed, with original OpenGL (C) as a fallback. No OS or driver changes, downloads or purchases. [Windows graphics troubleshooting](WINDOWS_ARM_GRAPHICS.md) covers manual commands and local logs. An upstream [Godot ARM OpenGLOn12 issue](https://github.com/godotengine/godot/issues/106853) makes an alternate backend worth testing, but does not establish the cause for this particular Qualcomm device.

## Verification

Exact combined candidate `67fd33bf0c4d0e16e87acf089247dad21e253278`, Git tree `e1795e0b0047d454a11115b7535af823a212e5c6`. Its archive passed ZIP integrity, a clean Godot 4.8 editor import and title launch. The separately extracted archive passed all four focused suites: compact cinematic HUD **121**, field cues **59**, local diagnostics **9**, and long-session render-lifetime **3,438** checks. The latter exercised **720 dialogue lines, eight animated real boss victories, 120 dialogue completions** and repeated region/menu transitions; warm counts were unchanged (2,572 nodes / 7,408 objects / 194 resources; static memory 383.033 to 383.035 MiB). Normal save bytes stayed identical throughout the Tour. These are actual scene, layout-bound and resource-lifetime tests, not a native screenshot comparison or Windows graphics-driver validation. Existing headless dummy-renderer messages are not evidence of a gameplay regression.

All **58 regression suites passed, totaling 17,307 assertions, zero failures**, including existing terrain and camera sprint checks (1,841), sanctuary healing/re-entry stress (87), shop flow (729), postgame roles (11), respec (35), and the new focused suites. The test harnesses execute actual scene logic and verify sizes/visibility; the cloud renderer is headless. The native graphical display could not be initialized.

Both fresh earned campaigns finished all 12 chapters with no failed assertions, no defeats and no repeat farming:

| Route | Assertions | Normal battles | Rounds | Final level |
|---|---:|---:|---:|---:|
| Caster, Human Crown | 1,984 | 113 | 520 | 55 |
| Dagger, Demon Throne | 1,936 | 113 | 470 | 55 |

Both distinct epilogues, persisted ending and postgame, alternate-route gating and prior-world access passed. Total **21,227 passing assertions** (58 suites plus two full campaigns; separate archive reruns excluded). The ordinary campaign harness exercises normal battle flow without artificially awarding first strikes, and the focused field-cue suite covers a real rear-contact battle entry.

No money spent. The original/source branches and deployed game are unchanged. This is an importable Godot project for creator review, not an untested Windows executable. Windows ARM native visual corruption remains unverified, so the standalone backend option and local diagnostics are included to reduce the burden of reproducing it.

