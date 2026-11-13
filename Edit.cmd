@echo off
cd /d "%~dp0"
start "Godot Editor" "tools\godot\Godot_v4.7.2-stable_win64.exe" --editor --path "%~dp0rooftop-pursuit"
