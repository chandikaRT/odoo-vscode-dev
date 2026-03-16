@echo off
setlocal enabledelayedexpansion
:: Sets up the full Odoo dev environment:
::   1. Starts Docker (code-server, Odoo, PostgreSQL)
::   2. Waits for code-server to finish installing extensions
::   3. Syncs those extensions to local VS Code

set SCRIPT_DIR=%~dp0
set CONTAINER=odoo-vscode

:: ── Docker ───────────────────────────────────────────────────────────────────
echo === Starting Docker environment ===

where docker >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Docker not found. Install Docker Desktop and try again.
    exit /b 1
)

cd /d "%SCRIPT_DIR%"
docker compose up --build -d

:: ── Wait for code-server to be ready ────────────────────────────────────────
echo.
echo === Waiting for code-server to be ready ===

:wait_loop
docker exec %CONTAINER% /app/code-server/bin/code-server --extensions-dir /config/extensions --list-extensions >nul 2>&1
if %errorlevel% neq 0 (
    set /p =.<nul
    timeout /t 3 /nobreak >nul
    goto wait_loop
)
echo.

:: Give install-extensions.sh time to finish running inside the container
echo Waiting for extension installation to complete...
timeout /t 10 /nobreak >nul

:: ── Sync extensions to local VS Code ────────────────────────────────────────
echo.
echo === Syncing extensions from code-server to local VS Code ===

where code >nul 2>&1
if %errorlevel% neq 0 (
    echo WARNING: 'code' command not found -- skipping local sync.
    echo To fix: Ctrl+Shift+P -^> "Shell Command: Install code command in PATH"
    goto done
)

:: Dump extension list from container to a temp file
set TMPFILE=%TEMP%\vscode-extensions-%RANDOM%.txt
docker exec %CONTAINER% /app/code-server/bin/code-server --extensions-dir /config/extensions --list-extensions > "%TMPFILE%" 2>nul

:: Build a single code command from the list
set CMD=code
for /f "usebackq tokens=* eol= " %%e in ("%TMPFILE%") do (
    if not "%%e"=="" (
        echo   + %%e
        set CMD=!CMD! --install-extension "%%e"
    )
)
del "%TMPFILE%"

%CMD% --force
echo Local extensions synced.

:done
echo.
echo === All done! ===
echo   VS Code IDE : http://localhost:8080
echo   Odoo        : http://localhost:8069
echo   PostgreSQL  : localhost:5432
