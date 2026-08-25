#!/bin/bash
# Install VS Code extensions at runtime (reads from extensions.txt)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXTENSIONS_FILE="$SCRIPT_DIR/extensions.txt"

if [ ! -f "$EXTENSIONS_FILE" ]; then
    echo "ERROR: extensions.txt not found at $EXTENSIONS_FILE"
    exit 1
fi

echo "Installing VS Code extensions from extensions.txt..."

while IFS= read -r ext || [ -n "$ext" ]; do
    # Skip blank lines and comments
    [[ -z "$ext" || "$ext" == \#* ]] && continue
    echo "Installing $ext..."
    /app/code-server/bin/code-server \
        --user-data-dir /config/data \
        --extensions-dir /config/extensions \
        --install-extension "$ext" --force || true
done < "$EXTENSIONS_FILE"

echo "All extensions installed!"
