@echo off
setlocal EnableExtensions DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
set "EXE="
if defined BLENDER_EXE if exist "%BLENDER_EXE%" set "EXE=%BLENDER_EXE%"
if not defined EXE for /f "delims=" %%I in ('where blender.exe 2^>nul') do if not defined EXE set "EXE=%%I"
if not defined EXE for /f "delims=" %%I in ('dir /b /ad /o-n "%ProgramFiles%\Blender Foundation\Blender *" 2^>nul') do if not defined EXE if exist "%ProgramFiles%\Blender Foundation\%%I\blender.exe" set "EXE=%ProgramFiles%\Blender Foundation\%%I\blender.exe"
if not defined EXE (
  echo Blender not found. Set BLENDER_EXE to the full path of blender.exe.
  goto failed
)
echo Found "%EXE%"
"%EXE%" --background --factory-startup --python-exit-code 1 --python-expr "import bpy; print(bpy.app.version_string); print(bpy.ops.export_scene.gltf.get_rna_type().name)"
if errorlevel 1 goto failed
if /i "%~1"=="check" goto passed
set "OUT=%~dp0..\.local\stall-%RANDOM%-%RANDOM%"
if exist "%OUT%" goto failed
echo Output "%OUT%"
"%EXE%" --background --factory-startup --python-exit-code 1 --python "%~dp0build.py" -- "%OUT%"
if errorlevel 1 goto failed
"%EXE%" --background --factory-startup --python-exit-code 1 --python "%~dp0verify.py" -- "%OUT%\HarborStall.glb"
if errorlevel 1 goto failed
echo Open "%OUT%\Preview.png" to review.
:passed
popd
if "%~1"=="" pause
exit /b 0
:failed
echo Check failed. Keep the log and review the error above.
popd
if "%~1"=="" pause
exit /b 1
