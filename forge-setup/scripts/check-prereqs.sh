#!/usr/bin/env bash
# Checks Forge development prerequisites on Linux or macOS.
# Default: report status only.
# --install: install missing items. Run this only after the user approves.

set -u
INSTALL=0
[ "${1:-}" = "--install" ] && INSTALL=1

ok()   { printf '[OK]      %s\n' "$1"; }
miss() { printf '[MISSING] %s\n' "$1"; }

load_nvm() {
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  # shellcheck disable=SC1091
  [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
}

load_nvm

# NVM
if command -v nvm >/dev/null 2>&1; then
  ok "NVM $(nvm --version)"
else
  miss "NVM"
  if [ "$INSTALL" -eq 1 ]; then
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
    load_nvm
  fi
fi

# Node 22
if command -v node >/dev/null 2>&1 && node -v | grep -q '^v22\.'; then
  ok "Node $(node -v)"
else
  miss "Node 22 (found: $(node -v 2>/dev/null || echo none))"
  if [ "$INSTALL" -eq 1 ] && command -v nvm >/dev/null 2>&1; then
    nvm install 22 && nvm use 22
  fi
fi

# npm
if command -v npm >/dev/null 2>&1; then
  ok "npm $(npm -v)"
else
  miss "npm (installed with Node)"
fi

# git
if command -v git >/dev/null 2>&1; then
  ok "$(git --version)"
else
  miss "git (install with your system package manager; not installed by this script)"
fi

# Forge CLI
if command -v forge >/dev/null 2>&1; then
  ok "Forge CLI $(forge --version 2>/dev/null | head -n1)"
else
  miss "Forge CLI"
  if [ "$INSTALL" -eq 1 ] && command -v npm >/dev/null 2>&1; then
    npm install -g @forge/cli
  fi
fi

# Login state (informational only; never prints tokens)
if command -v forge >/dev/null 2>&1; then
  echo "--- forge whoami ---"
  forge whoami 2>&1 | head -n 5 || true
fi
