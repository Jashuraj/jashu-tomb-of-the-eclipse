@echo off
title Jashu: Tomb of the Eclipse - Prototype Launcher
set "GODOT_EXE=D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT_EXE%" (
    echo Godot 4.7.2 not found at %GODOT_EXE%
    pause
    exit /b 1
)
set "PROJ_DIR=%~dp0"
if "%PROJ_DIR:~-1%"=="\" set "PROJ_DIR=%PROJ_DIR:~0,-1%"
start "" "%GODOT_EXE%" --path "%PROJ_DIR%" --rendering-method gl_compatibility
