#!/usr/bin/env bash
# ==============================================================================
# OpenClaw Command Center — One-Line Installer
# ==============================================================================
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/jontsai/openclaw-command-center/main/install.sh | bash
#
# Options (set as env vars before piping):
#   INSTALL_DIR   Where to install (default: ~/openclaw-command-center)
#   PORT          Dashboard port (default: 3333)
#   NO_START      Set to "1" to skip auto-start after install
#
# Examples:
#   curl -fsSL .../install.sh | bash
#   curl -fsSL .../install.sh | INSTALL_DIR=~/tools/cc bash
#   curl -fsSL .../install.sh | NO_START=1 bash
#
# ==============================================================================

set -euo pipefail

# ── Colours ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}ℹ️  $*${RESET}"; }
success() { echo -e "${GREEN}✅ $*${RESET}"; }
warn()    { echo -e "${YELLOW}⚠️  $*${RESET}"; }
error()   { echo -e "${RED}❌ $*${RESET}" >&2; }
step()    { echo -e "\n${BOLD}${CYAN}▶ $*${RESET}"; }
die()     { error "$*"; exit 1; }

# ── Banner ────────────────────────────────────────────────────────────────────
echo -e "${BOLD}"
echo "  ╔══════════════════════════════════════════════╗"
echo "  ║   🦞  OpenClaw Command Center Installer      ║"
echo "  ╚══════════════════════════════════════════════╝"
echo -e "${RESET}"

# ── Config ────────────────────────────────────────────────────────────────────
REPO_URL="https://github.com/jontsai/openclaw-command-center"
REPO_ARCHIVE="https://github.com/jontsai/openclaw-command-center/archive/refs/heads/main.tar.gz"
INSTALL_DIR="${INSTALL_DIR:-$HOME/openclaw-command-center}"
PORT="${PORT:-3333}"
NO_START="${NO_START:-0}"

# ── Pre-flight checks ─────────────────────────────────────────────────────────
step "Checking requirements"

# Node.js ≥ 20
if ! command -v node &>/dev/null; then
  die "Node.js not found. Install Node.js 20+ from https://nodejs.org and re-run."
fi

NODE_VER=$(node --version | sed 's/v//')
NODE_MAJOR=$(echo "$NODE_VER" | cut -d. -f1)
if [ "$NODE_MAJOR" -lt 20 ]; then
  die "Node.js $NODE_VER found, but version 20+ is required. Update Node.js and re-run."
fi
success "Node.js $NODE_VER"

# git or curl/tar (we need one way to download)
HAS_GIT=0; HAS_CURL=0
command -v git  &>/dev/null && HAS_GIT=1
command -v curl &>/dev/null && HAS_CURL=1
if [ $HAS_GIT -eq 0 ] && [ $HAS_CURL -eq 0 ]; then
  die "Neither git nor curl found. Install one and re-run."
fi

# ── Download ──────────────────────────────────────────────────────────────────
step "Downloading OpenClaw Command Center"

if [ -d "$INSTALL_DIR" ]; then
  warn "Directory already exists: $INSTALL_DIR"
  if [ -f "$INSTALL_DIR/package.json" ] && grep -q "openclaw-command-center" "$INSTALL_DIR/package.json" 2>/dev/null; then
    warn "Existing installation detected. Updating in place..."
    if [ $HAS_GIT -eq 1 ] && [ -d "$INSTALL_DIR/.git" ]; then
      git -C "$INSTALL_DIR" pull --ff-only origin main || warn "git pull failed — manual update may be needed"
    else
      warn "Not a git repo. Re-download to update:"
      warn "  rm -rf $INSTALL_DIR && curl -fsSL $REPO_ARCHIVE | bash"
    fi
    UPDATE_ONLY=1
  else
    die "Directory $INSTALL_DIR exists but doesn't look like an OpenClaw Command Center install. Set INSTALL_DIR to a different path."
  fi
else
  UPDATE_ONLY=0
  if [ $HAS_GIT -eq 1 ]; then
    info "Cloning from $REPO_URL"
    git clone --depth=1 "$REPO_URL" "$INSTALL_DIR"
  else
    info "Downloading archive from GitHub"
    TMP_DIR=$(mktemp -d)
    trap 'rm -rf "$TMP_DIR"' EXIT
    curl -fsSL "$REPO_ARCHIVE" -o "$TMP_DIR/cc.tar.gz"
    tar -xzf "$TMP_DIR/cc.tar.gz" -C "$TMP_DIR"
    mv "$TMP_DIR"/openclaw-command-center-main "$INSTALL_DIR"
  fi
fi

success "Downloaded to $INSTALL_DIR"

# ── Config setup ──────────────────────────────────────────────────────────────
step "Setting up configuration"

CONFIG_DIR="$INSTALL_DIR/config"
CONFIG_FILE="$CONFIG_DIR/dashboard.json"
EXAMPLE_FILE="$CONFIG_DIR/dashboard.example.json"

if [ ! -f "$CONFIG_FILE" ] && [ -f "$EXAMPLE_FILE" ]; then
  # Create a minimal working config
  cat > "$CONFIG_FILE" <<JSON
{
  "_generated": "by install.sh on $(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "server": {
    "port": ${PORT}
  }
}
JSON
  success "Created $CONFIG_FILE (port: $PORT)"
elif [ -f "$CONFIG_FILE" ]; then
  info "Existing config preserved: $CONFIG_FILE"
else
  warn "No example config found — server will use defaults"
fi

# ── Verify ────────────────────────────────────────────────────────────────────
step "Verifying installation"

if [ -f "$INSTALL_DIR/scripts/verify.sh" ]; then
  bash "$INSTALL_DIR/scripts/verify.sh" || warn "Verification had warnings (non-fatal)"
else
  info "server.js present: $([ -f "$INSTALL_DIR/lib/server.js" ] && echo yes || echo NO)"
fi

# ── Print instructions ────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${GREEN}╔══════════════════════════════════════════════╗${RESET}"
echo -e "${BOLD}${GREEN}║   🎉  Installation complete!                  ║${RESET}"
echo -e "${BOLD}${GREEN}╚══════════════════════════════════════════════╝${RESET}"
echo ""
echo -e "  ${BOLD}Installed to:${RESET}  $INSTALL_DIR"
echo -e "  ${BOLD}Dashboard URL:${RESET} http://localhost:${PORT}"
echo ""

# ── Auto-start ────────────────────────────────────────────────────────────────
if [ "$NO_START" = "1" ]; then
  echo -e "  ${BOLD}To start the dashboard:${RESET}"
  echo ""
  echo -e "    ${CYAN}cd $INSTALL_DIR && node lib/server.js${RESET}"
  echo ""
else
  step "Starting dashboard"
  echo ""
  echo -e "  ${CYAN}cd $INSTALL_DIR && node lib/server.js${RESET}"
  echo ""
  echo -e "  ${BOLD}Open in browser: ${CYAN}http://localhost:${PORT}${RESET}"
  echo ""
  echo -e "  Press ${BOLD}Ctrl+C${RESET} to stop."
  echo ""
  cd "$INSTALL_DIR"
  exec node lib/server.js
fi

# ── Useful commands ───────────────────────────────────────────────────────────
echo -e "${BOLD}Useful commands:${RESET}"
echo ""
echo -e "  ${CYAN}# Start (foreground)${RESET}"
echo -e "  cd $INSTALL_DIR && node lib/server.js"
echo ""
echo -e "  ${CYAN}# Start in background (with make)${RESET}"
echo -e "  cd $INSTALL_DIR && make start"
echo ""
echo -e "  ${CYAN}# Start with custom port${RESET}"
echo -e "  cd $INSTALL_DIR && PORT=4444 node lib/server.js"
echo ""
echo -e "  ${CYAN}# Enable authentication${RESET}"
echo -e "  cd $INSTALL_DIR && DASHBOARD_AUTH_MODE=token DASHBOARD_TOKEN=mysecret node lib/server.js"
echo ""
echo -e "  ${CYAN}# View logs${RESET}"
echo -e "  cd $INSTALL_DIR && make logs"
echo ""
echo -e "  ${CYAN}# Update to latest${RESET}"
echo -e "  cd $INSTALL_DIR && git pull && node lib/server.js"
echo ""
echo -e "  ${BOLD}Docs:${RESET} $REPO_URL"
echo ""
