@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
if not exist project.godot (
 echo Please extract the whole Verdant Oath project before running this helper.
 pause
 popd
 exit /b 1
)
echo Verdant Oath - standalone graphics test
echo Close any running game or editor play session first. Your normal save is shared.
echo Import project.godot in Godot once before using this helper.
echo No drivers, downloads, or system settings will be changed.
set "ENGINE=%~1"
if not defined ENGINE (
 echo Select your existing Godot executable in the file picker.
 for /f "delims=" %%I in ('powershell.exe -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.OpenFileDialog; $d.Title='Select your installed Godot executable'; $d.Filter='Godot executable (*.exe)|*.exe'; if ($d.ShowDialog() -eq 'OK') { $d.FileName }"') do set "ENGINE=%%I"
)
if not defined ENGINE (
 echo No executable selected. You can also drag your Godot executable onto this file.
 pause
 popd
 exit /b 1
)
if not exist "%ENGINE%" (
 echo The selected Godot executable was not found.
 pause
 popd
 exit /b 1
)
echo.
echo [A] Compatibility / ANGLE - try this first on Windows ARM.
echo [D] Mobile / Direct3D 12 - alternative if ANGLE is unavailable.
echo [C] Original Compatibility / OpenGL - ordinary standalone play.
choice /c ADC /n /m "Choose A, D, or C (A in 20 seconds): " /t 20 /d A
if errorlevel 3 goto original
if errorlevel 2 goto d3d12
:angle
set "METHOD=gl_compatibility"
set "DRIVER=opengl3_angle"
goto play
:d3d12
set "METHOD=mobile"
set "DRIVER=d3d12"
goto play
:original
set "METHOD=gl_compatibility"
set "DRIVER=opengl3"
:play
set "LOG=%TEMP%\Verdant-Oath-%DRIVER%.log"
echo Launching %METHOD% / %DRIVER% outside the embedded editor.
echo Diagnostic log: "%LOG%"
"%ENGINE%" --path . --rendering-method %METHOD% --rendering-driver %DRIVER% --verbose --log-file "%LOG%"
set "RESULT=%ERRORLEVEL%"
echo.
echo Godot exit code: %RESULT%
echo If a driver reports unavailable, close this window and try another option.
echo If visual errors recur, the final relevant lines in "%LOG%" can help diagnose them.
pause
popd
exit /b %RESULT%
