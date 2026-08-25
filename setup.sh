#!/bin/bash
# Sets up the full Odoo dev environment:
#   1. Starts Docker (code-server, Odoo, PostgreSQL)
#   2. Installs extensions to local VS Code from extensions.txt
#   3. Copies settings to local VS Code
#   4. Opens the workspace

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTENSIONS_FILE="$SCRIPT_DIR/extensions.txt"


# ── Docker ────────────────────────────────────────────────────────────────────
echo "=== Starting Docker environment ==="

if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker not found. Install Docker Desktop and try again."
    exit 1
fi

cd "$SCRIPT_DIR"
docker compose up --build -d

# ── Local VS Code extensions ──────────────────────────────────────────────────
echo ""
echo "=== Installing extensions to local VS Code ==="

if ! command -v code &> /dev/null; then
    echo "WARNING: 'code' command not found — skipping local install."
    echo "To fix: Ctrl+Shift+P -> 'Shell Command: Install code command in PATH'"
else
    while IFS= read -r ext || [ -n "$ext" ]; do
        [[ -z "$ext" || "$ext" == \#* ]] && continue
        echo "  + $ext"
        code --install-extension "$ext" --force
    done < "$EXTENSIONS_FILE"
    echo "Local extensions installed."
fi

# ── Sync settings to local VS Code ───────────────────────────────────────────
echo ""
echo "=== Syncing settings to local VS Code ==="

if [[ "$OSTYPE" == "darwin"* ]]; then
    LOCAL_SETTINGS="$HOME/Library/Application Support/Code/User/settings.json"
else
    LOCAL_SETTINGS="$HOME/.config/Code/User/settings.json"
fi

mkdir -p "$(dirname "$LOCAL_SETTINGS")"
cp "$SCRIPT_DIR/vscode-config/settings.json" "$LOCAL_SETTINGS"
echo "Settings synced to $LOCAL_SETTINGS"

# ── Open workspace ────────────────────────────────────────────────────────────
echo ""
echo "=== Opening workspace in VS Code ==="
code "$SCRIPT_DIR/workspace"

echo ""
echo "=== All done! ==="
echo "  VS Code IDE : http://localhost:8080"
echo "  Odoo        : http://localhost:8069"
echo "  PostgreSQL  : localhost:5432"
