#!/bin/bash
# Installs all extensions from extensions.txt into your local VS Code.
# Run this once after cloning the repo (or whenever extensions.txt changes).

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTENSIONS_FILE="$SCRIPT_DIR/extensions.txt"

if ! command -v code &> /dev/null; then
    echo "ERROR: 'code' command not found."
    echo "Make sure VS Code is installed and the 'code' CLI is in your PATH."
    echo "In VS Code: Cmd/Ctrl+Shift+P -> 'Shell Command: Install code command in PATH'"
    exit 1
fi

if [ ! -f "$EXTENSIONS_FILE" ]; then
    echo "ERROR: extensions.txt not found at $EXTENSIONS_FILE"
    exit 1
fi

echo "Syncing extensions from extensions.txt to local VS Code..."
echo ""

# Build a single code command with all --install-extension flags
args=()
while IFS= read -r ext || [ -n "$ext" ]; do
    [[ -z "$ext" || "$ext" == \#* ]] && continue
    echo "  + $ext"
    args+=(--install-extension "$ext")
done < "$EXTENSIONS_FILE"

echo ""
echo "Installing all extensions in one go..."
code "${args[@]}" --force

echo ""
echo "Done!"
