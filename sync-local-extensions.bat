@echo off
setlocal enabledelayedexpansion
:: Installs all extensions from extensions.txt into your local VS Code.
:: Run this once after cloning the repo (or whenever extensions.txt changes).

where code >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: 'code' command not found.
    echo Make sure VS Code is installed and the 'code' CLI is in your PATH.
    echo In VS Code: Ctrl+Shift+P -^> "Shell Command: Install code command in PATH"
    exit /b 1
)

set EXTENSIONS_FILE=%~dp0extensions.txt

if not exist "%EXTENSIONS_FILE%" (
    echo ERROR: extensions.txt not found at %EXTENSIONS_FILE%
    exit /b 1
)

echo Syncing extensions from extensions.txt to local VS Code...
echo.

:: Build a single code command with all --install-extension flags
set CMD=code

for /f "usebackq tokens=* eol=#" %%e in ("%EXTENSIONS_FILE%") do (
    if not "%%e"=="" (
        echo   + %%e
        set CMD=!CMD! --install-extension "%%e"
    )
)

echo.
echo Installing all extensions in one go...
%CMD% --force

echo.
echo Done!
