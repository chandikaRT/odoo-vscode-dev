#!/bin/bash
# Install VS Code extensions at runtime

echo "Installing VS Code extensions..."

EXTENSIONS=(
    "Odoo.odoo"
    "trinhanhngoc.vscode-odoo"
    "ms-python.python"
    "ms-python.debugpy"
    "ms-python.pylint"
    "esbenp.prettier-vscode"
    "redhat.vscode-xml"
    "DotJoshJohnson.xml"
    "dbaeumer.vscode-eslint"
    "eamodio.gitlens"
    "ms-azuretools.vscode-docker"
    "ckolkman.vscode-postgres"
    "redhat.vscode-yaml"
    "wholroyd.jinja"
    "VisualStudioExptTeam.vscodeintellicode"
    "christian-kohler.path-intellisense"
    "formulahendry.auto-rename-tag"
    "CoenraadS.bracket-pair-colorizer-2"
    "oderwat.indent-rainbow"
    "shardulm94.trailing-spaces"
    "gruntfuggly.todo-tree"
    "PKief.material-icon-theme"
)

for ext in "${EXTENSIONS[@]}"; do
    echo "Installing $ext..."
    /app/code-server/bin/code-server --install-extension "$ext" --force || true
done

echo "All extensions installed!"