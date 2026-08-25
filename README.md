# odoo-vscode-dev

A one-command Odoo 17 dev environment: Dockerized code-server + Odoo + PostgreSQL, plus scripts that mirror the same VS Code extensions and settings into your **local** VS Code so the container and desktop editors stay in sync.

`extensions.txt` is the single source of truth for extensions. Every script below reads from it.

---

## TL;DR — which script do I run?

| I want to… | Run |
|---|---|
| Bring up Docker **and** configure my local VS Code (full setup) | `setup.sh` / `setup.bat` |
| Only install the extension list into my local VS Code | `sync-local-extensions.sh` / `sync-local-extensions.bat` |
| (Runs automatically inside the container) install extensions in code-server | `install-extensions.sh` |

Pick the `.sh` on macOS/Linux, the `.bat` on Windows.

---

## Prerequisites

- **Docker Desktop** running (for anything that touches `docker compose`).
- **VS Code** installed locally, with the `code` CLI on your `PATH`.
  - In VS Code: `Ctrl+Shift+P` → *Shell Command: Install 'code' command in PATH*.
- Ports **8080** (code-server), **8069** (Odoo), and **5432** (Postgres) free.

---

## Scripts

### `setup.sh` / `setup.bat` — full environment bootstrap

The golden path. Run this after cloning the repo (or whenever you want to rebuild from scratch).

**What it does, in order:**
1. Verifies Docker is installed and runs `docker compose up --build -d` — brings up:
   - `vscode` — code-server on `http://localhost:8080` (password: `odoo`)
   - `odoo` — Odoo 17 on `http://localhost:8069`
   - `db` — PostgreSQL 15 on `localhost:5432` (user/pw: `odoo`/`odoo`)
2. Installs every extension in `extensions.txt` into your **local** VS Code via `code --install-extension … --force`.
3. Copies `vscode-config/settings.json` into your local VS Code user settings:
   - Windows: `%APPDATA%\Code\User\settings.json`
   - macOS: `~/Library/Application Support/Code/User/settings.json`
   - Linux: `~/.config/Code/User/settings.json`
4. Opens the `workspace/` folder in local VS Code.

**Run it:**

```bash
# macOS / Linux
./setup.sh
```

```bat
:: Windows
setup.bat
```

The Windows script also auto-locates `code.cmd` under `LOCALAPPDATA` / `ProgramFiles` if the `code` CLI isn't on `PATH`.

---

### `sync-local-extensions.sh` / `sync-local-extensions.bat` — extensions only

Use this when you just want to (re)install the extension list into local VS Code — no Docker, no settings copy. Good for re-syncing after `extensions.txt` changes.

**What it does:**
1. Checks that the `code` CLI is available (bails with a hint if not).
2. Reads `extensions.txt`, skipping blank lines and `#` comments.
3. Runs `code --install-extension <id> --force` for every entry.

**Run it:**

```bash
# macOS / Linux
./sync-local-extensions.sh
```

```bat
:: Windows
sync-local-extensions.bat
```

> Does **not** copy `vscode-config/settings.json`. If you also want settings synced without touching Docker, run the full `setup` script or copy it manually.

---

### `install-extensions.sh` — in-container extension install

You don't normally run this yourself. It's mounted into the `vscode` container at `/custom-cont-init.d/install-extensions.sh` (see `docker-compose.yml`) and executed by code-server's init system on container start.

**What it does:**
- Reads the same `extensions.txt` inside the container.
- For each entry, runs code-server's own binary against the container's persistent dirs:
  ```
  /app/code-server/bin/code-server \
      --user-data-dir /config/data \
      --extensions-dir /config/extensions \
      --install-extension <id> --force
  ```
- Idempotent: `--force` re-installs cleanly, `|| true` keeps the loop going if one extension fails.

**If you need to run it manually inside the container:**

```bash
docker exec -it odoo-vscode bash /custom-cont-init.d/install-extensions.sh
```

---

## Related files

| File | Purpose |
|---|---|
| `extensions.txt` | Single source of truth — the extension list every script reads. One extension ID per line; `#` for comments. |
| `vscode-config/settings.json` | Shared VS Code settings copied into both local VS Code (by `setup`) and the container (mounted read-only by `docker-compose.yml`). |
| `Dockerfile` | Builds on `linuxserver/code-server`, installs Odoo system deps, Node 20, a Python venv at `/opt/odoo-venv`, Playwright, and bakes the extensions list into the image. |
| `docker-compose.yml` | Defines the `vscode`, `odoo`, and `db` services on a shared bridge network. Mounts `workspace/custom-addons` into Odoo's `/mnt/extra-addons`. |
| `workspace/` | Your working directory. Opened automatically by `setup`. Put custom Odoo addons under `workspace/custom-addons/`. |

---

## Common tasks

**Add a new extension for everyone:**

1. Add its ID to `extensions.txt`.
2. Run `sync-local-extensions.sh` / `.bat` to install it locally.
3. Rebuild the container so it's baked into the image: `docker compose up --build -d`.

**Tear it all down:**

```bash
docker compose down          # stop containers, keep volumes
docker compose down -v       # also delete Postgres + Odoo data volumes
```

**Reach the services:**

- VS Code (browser): <http://localhost:8080> (password: `odoo`)
- Odoo: <http://localhost:8069>
- Postgres: `localhost:5432` (user `odoo`, password `odoo`)
