# Windows / ARM graphics troubleshooting

The playtest screenshot reported Godot 4.7.2, a Compatibility/OpenGL renderer through Mesa on a Qualcomm Adreno X1-85 with Microsoft D3D12 underneath. Corrupted small text and the native process stopping during a scene load suggest a graphics compatibility problem is plausible, but the screenshot is not a native crash trace. No GPU driver installation, downgrade, paid app, or OS change is required for these checks.

This release disables 3D MSAA on Windows only to reduce multisample framebuffer allocation. The gameplay code also records local graphics and sanctuary load-stage breadcrumbs, and permanently cleared sanctuary opponents no longer allocate their procedural models upon reentry.

## Try alternate backends, separately

Close any running test game. Open PowerShell in the extracted project folder (where project.godot lives). Replace the example executable path with the actual Godot executable. These launch flags affect only the launched instance; they do not change installed graphics drivers or permanently modify the project. Use the same game save, and do not run two game instances simultaneously.

1. Try Compatibility through ANGLE (OpenGL ES translated to native D3D11):

    ```powershell
    & "C:\path\to\Godot.exe" --path . --rendering-method gl_compatibility --rendering-driver opengl3_angle --verbose --log-file "$PWD\verdant-angle.log"
    ```

    ANGLE must be supported by the actual engine distribution and its accompanying files. If it reports unavailable, do not install arbitrary DLLs; try the second option instead.

2. Try Mobile through Direct3D 12:

    ```powershell
    & "C:\path\to\Godot.exe" --path . --rendering-method mobile --rendering-driver d3d12 --verbose --log-file "$PWD\verdant-d3d12.log"
    ```

    Driver/renderer fallback is possible. Visual appearance can differ; verify the actual backend in the startup output and local journey-events.log.

3. To return to the existing Compatibility mode:

    ```powershell
    & "C:\path\to\Godot.exe" --path . --rendering-method gl_compatibility --rendering-driver opengl3 --verbose --log-file "$PWD\verdant-opengl.log"
    ```

For an editor launch rather than direct game launch, add --editor before --path; direct game launch is useful for isolating the editor/debugger.

## If the game stops again

- Copy the final lines of the relevant verdant-*.log (and any crash report). In the editor, expand Debugger > Errors; an Output panel showing zero is not proof that the debugger reported none.
- From Godot, Project > Open User Data Folder can locate journey-events.log. It includes actual detected rendering method/driver, GPU adapter, engine version, and sanctuary scene load-stage markers written locally. No telemetry is sent; share only the relevant lines.
- If a Windows native crash remains, Windows Reliability Monitor's application failure detail can provide the faulting module and exception code. Do not expose unrelated personal information.

Official Godot documentation:
- [Compiling for Windows: ANGLE and Windows ARM](https://docs.godotengine.org/en/4.7/engine_details/development/compiling/compiling_for_windows.html)
- [Godot renderers and fallback](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)
- [Windows D3D12 default for newly created projects from Godot 4.6](https://docs.godotengine.org/en/4.7/tutorials/migrating/upgrading_to_godot_4.6.html)

The test environment is headless Linux and cannot verify native Qualcomm or Mesa/ANGLE/D3D12 rendering. A passing scene stress test is evidence against a deterministic game-script failure, not proof of a native driver fix.
