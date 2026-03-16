#!/bin/bash
# Sets up the full Odoo dev environment:
#   1. Starts Docker (code-server, Odoo, PostgreSQL)
#   2. Waits for code-server to finish installing extensions
#   3. Syncs those extensions to local VS Code

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTAINER="odoo-vscode"

# ── Docker ────────────────────────────────────────────────────────────────────
echo "=== Starting Docker environment ==="

if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker not found. Install Docker Desktop and try again."
    exit 1
fi

cd "$SCRIPT_DIR"
docker compose up --build -d

# ── Wait for code-server to be ready ─────────────────────────────────────────
echo ""
echo "=== Waiting for code-server to be ready ==="

until docker exec "$CONTAINER" /app/code-server/bin/code-server \
    --extensions-dir /config/extensions --list-extensions &>/dev/null; do
    printf "."
    sleep 3
done
echo ""

# Give install-extensions.sh time to finish running inside the container
echo "Waiting for extension installation to complete..."
sleep 10

# ── Sync extensions to local VS Code ─────────────────────────────────────────
echo ""
echo "=== Syncing extensions from code-server to local VS Code ==="

if ! command -v code &> /dev/null; then
    echo "WARNING: 'code' command not found — skipping local sync."
    echo "To fix: Ctrl+Shift+P -> 'Shell Command: Install code command in PATH'"
else
    mapfile -t extensions < <(
        docker exec "$CONTAINER" /app/code-server/bin/code-server \
            --extensions-dir /config/extensions --list-extensions 2>/dev/null
    )

    args=()
    for ext in "${extensions[@]}"; do
        [[ -z "$ext" ]] && continue
        echo "  + $ext"
        args+=(--install-extension "$ext")
    done

    if [ ${#args[@]} -gt 0 ]; then
        code "${args[@]}" --force
        echo "Local extensions synced."
    else
        echo "No extensions found in code-server."
    fi
fi

echo ""
echo "=== All done! ==="
echo "  VS Code IDE : http://localhost:8080"
echo "  Odoo        : http://localhost:8069"
echo "  PostgreSQL  : localhost:5432"
