@echo off
echo Running Blender Procedural Fish Builder & FBX Batch Exporter...
blender --background --python "%~dp0procedural_fish_builder.py"
pause
