@echo off
setlocal enabledelayedexpansion
:: Sets up the full Odoo dev environment:
::   1. Starts Docker (code-server, Odoo, PostgreSQL)
::   2. Installs extensions to local VS Code from extensions.txt
::   3. Copies settings to local VS Code
::   4. Opens the workspace

set SCRIPT_DIR=%~dp0
set EXTENSIONS_FILE=%SCRIPT_DIR%extensions.txt
set SETTINGS_SRC=%SCRIPT_DIR%vscode-config\settings.json
set SETTINGS_DST=%APPDATA%\Code\User\settings.json

:: ── Find VS Code executable (bypass shell integration) ───────────────────────
set CODE_EXE=code
if exist "%LOCALAPPDATA%\Programs\Microsoft VS Code\bin\code.cmd" (
    set CODE_EXE=%LOCALAPPDATA%\Programs\Microsoft VS Code\bin\code.cmd
) else if exist "%ProgramFiles%\Microsoft VS Code\bin\code.cmd" (
    set CODE_EXE=%ProgramFiles%\Microsoft VS Code\bin\code.cmd
)

:: ── Docker ───────────────────────────────────────────────────────────────────
echo === Starting Docker environment ===

where docker >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker not found. Install Docker Desktop and try again.
    exit /b 1
)

cd /d "%SCRIPT_DIR%"
docker compose up --build -d

:: ── Local VS Code extensions ─────────────────────────────────────────────────
echo.
echo === Installing extensions to local VS Code ===

if not exist "%EXTENSIONS_FILE%" (
    echo ERROR: extensions.txt not found.
    goto settings
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "$code='%CODE_EXE%'; $file='%EXTENSIONS_FILE%'; Get-Content $file | Where-Object { $_ -notmatch '^\s*#' -and $_.Trim() -ne '' } | ForEach-Object { $ext=$_.Trim(); Write-Host '  +' $ext; & $code --install-extension $ext --force }"
echo Local extensions installed.

:: ── Sync settings to local VS Code ───────────────────────────────────────────
:settings
echo.
echo === Syncing settings to local VS Code ===
powershell -NoProfile -Command "Copy-Item -LiteralPath '%SETTINGS_SRC%' -Destination '%SETTINGS_DST%' -Force"
echo Settings synced to %SETTINGS_DST%

:: ── Open workspace ────────────────────────────────────────────────────────────
echo.
echo === Opening workspace in VS Code ===
"%CODE_EXE%" "%SCRIPT_DIR%workspace"

:done
echo.
echo === All done! ===
echo   VS Code IDE : http://localhost:8080
echo   Odoo        : http://localhost:8069
echo   PostgreSQL  : localhost:5432
