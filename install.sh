#!/usr/bin/env bash
set -euo pipefail

# fono-setup installer
# Detects distro, installs dependencies, Fono binary, configs, scripts, and OpenCode MCP.

REPO_URL="https://github.com/bogdanr/fono"
FONO_VERSION="${FONO_VERSION:-latest}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
LOCAL_BIN="$HOME/.local/bin"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*" >&2; }

detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO_ID="${ID:-unknown}"
        DISTRO_LIKE="${ID_LIKE:-$DISTRO_ID}"
    else
        DISTRO_ID="unknown"
        DISTRO_LIKE="unknown"
    fi
    info "Detected distro: $DISTRO_ID ($DISTRO_LIKE)"
}

detect_arch() {
    ARCH=$(uname -m)
    case "$ARCH" in
        x86_64)  FONO_ARCH="x86_64" ;;
        aarch64) FONO_ARCH="aarch64" ;;
        *)       error "Unsupported architecture: $ARCH"; exit 1 ;;
    esac
    info "Detected architecture: $FONO_ARCH"
}

install_deps_arch() {
    info "Installing dependencies via pacman..."
    sudo pacman -S --needed --noconfirm \
        alsa-lib portaudio ydotool wl-clipboard curl base-devel
}

install_deps_debian() {
    info "Installing dependencies via apt..."
    sudo apt-get update -qq
    sudo apt-get install -y -qq \
        libasound2 portaudio19-dev ydotool wl-clipboard curl build-essential
}

install_deps_fedora() {
    info "Installing dependencies via dnf..."
    sudo dnf install -y \
        alsa-lib portaudio-devel ydotool wl-clipboard curl gcc make
}

install_deps_opensuse() {
    info "Installing dependencies via zypper..."
    sudo zypper install -y \
        alsa-lib portaudio-devel ydotool wl-clipboard curl gcc make
}

install_deps() {
    case "$DISTRO_LIKE" in
        arch|manjaro|cachyos|endeavouros)
            install_deps_arch ;;
        debian|ubuntu|linuxmint|pop)
            install_deps_debian ;;
        fedora|rhel|centos|rocky|alma)
            install_deps_fedora ;;
        opensuse*|suse)
            install_deps_opensuse ;;
        *)
            warn "Unknown distro. Trying to install via apt..."
            install_deps_debian ;;
    esac
    ok "Dependencies installed"
}

install_fono() {
    if command -v fono &>/dev/null; then
        LOCAL_VER=$(fono --version 2>/dev/null || echo "unknown")
        info "Fono already installed (v$LOCAL_VER)"
        read -rp "Update to latest? [y/N] " update_choice
        if [[ "$update_choice" =~ ^[Yy]$ ]]; then
            info "Updating Fono..."
            fono update 2>/dev/null || {
                warn "Self-update failed, downloading latest..."
                download_fono_binary
            }
        fi
    else
        info "Fono not found, installing..."
        download_fono_binary
    fi
}

download_fono_binary() {
    local url
    if [ "$FONO_VERSION" = "latest" ]; then
        url="https://github.com/bogdanr/fono/releases/latest/download/fono-linux-${FONO_ARCH}"
    else
        url="https://github.com/bogdanr/fono/releases/download/${FONO_VERSION}/fono-linux-${FONO_ARCH}"
    fi

    info "Downloading Fono from: $url"
    curl -sSL "$url" -o /tmp/fono-bin
    chmod +x /tmp/fono-bin
    sudo mv /tmp/fono-bin /usr/local/bin/fono
    ok "Fono installed: $(fono --version 2>/dev/null || echo 'installed')"
}

setup_dirs() {
    mkdir -p "$CONFIG_DIR/fono"
    mkdir -p "$CONFIG_DIR/opencode"
    mkdir -p "$LOCAL_BIN"
    mkdir -p "$HOME/.local/state/fono"
    mkdir -p "$HOME/.local/share/fono"
}

copy_configs() {
    info "Copying Fono config..."
    if [ ! -f "$CONFIG_DIR/fono/config.toml" ]; then
        cp "$SCRIPT_DIR/configs/fono/config.toml" "$CONFIG_DIR/fono/config.toml"
        ok "Fono config installed"
    else
        warn "Fono config exists, skipping (backup: config.toml.bak)"
        cp "$CONFIG_DIR/fono/config.toml" "$CONFIG_DIR/fono/config.toml.bak"
        cp "$SCRIPT_DIR/configs/fono/config.toml" "$CONFIG_DIR/fono/config.toml"
    fi

    info "Copying OpenCode config..."
    if [ ! -f "$CONFIG_DIR/opencode/opencode.json" ]; then
        cp "$SCRIPT_DIR/configs/opencode/opencode.json" "$CONFIG_DIR/opencode/opencode.json"
        ok "OpenCode config installed"
    else
        warn "OpenCode config exists, merging MCP section..."
        # Backup existing
        cp "$CONFIG_DIR/opencode/opencode.json" "$CONFIG_DIR/opencode/opencode.json.bak"

        # Check if fono MCP is already configured
        if ! grep -q '"fono"' "$CONFIG_DIR/opencode/opencode.json" 2>/dev/null; then
            # Add fono MCP entry using python if available, else warn
            if command -v python3 &>/dev/null; then
                python3 -c "
import json, sys
with open('$CONFIG_DIR/opencode/opencode.json') as f:
    cfg = json.load(f)
cfg.setdefault('mcp', {})['fono'] = {
    'type': 'local',
    'command': ['fono-mcp-wrapper']
}
with open('$CONFIG_DIR/opencode/opencode.json', 'w') as f:
    json.dump(cfg, f, indent=2)
    f.write('\n')
"
                ok "Added fono MCP to existing OpenCode config"
            else
                warn "python3 not found. Add this to opencode.json manually:"
                echo '  "mcp": { "fono": { "type": "local", "command": ["fono-mcp-wrapper"] } }'
            fi
        else
            info "Fono MCP already configured in OpenCode"
        fi
    fi

    # Copy CLAUDE.md if it doesn't exist or user approves
    if [ ! -f "$CONFIG_DIR/opencode/CLAUDE.md" ] || [ ! -f "$HOME/CLAUDE.md" ]; then
        if [ ! -f "$HOME/CLAUDE.md" ]; then
            cp "$SCRIPT_DIR/configs/opencode/CLAUDE.md" "$HOME/CLAUDE.md"
            ok "Voice preset (CLAUDE.md) installed"
        fi
    fi
}

copy_scripts() {
    info "Installing scripts to $LOCAL_BIN..."

    cp "$SCRIPT_DIR/scripts/fono-mcp-wrapper.sh" "$LOCAL_BIN/fono-mcp-wrapper"
    cp "$SCRIPT_DIR/scripts/fono-dictate.sh" "$LOCAL_BIN/fono-dictate"
    cp "$SCRIPT_DIR/scripts/fono-assistant.sh" "$LOCAL_BIN/fono-assistant"
    chmod +x "$LOCAL_BIN/fono-mcp-wrapper" "$LOCAL_BIN/fono-dictate" "$LOCAL_BIN/fono-assistant"

    ok "Scripts installed to $LOCAL_BIN"

    # Ensure ~/.local/bin is in PATH
    if ! echo "$PATH" | grep -q "$LOCAL_BIN"; then
        warn "$LOCAL_BIN not in PATH"
        echo "Add to your shell rc:"
        echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    fi
}

setup_hyprland() {
    local hypr_config="$CONFIG_DIR/hypr/bindings.lua"
    if [ ! -f "$hypr_config" ]; then
        warn "Hyprland config not found at $hypr_config"
        return
    fi

    if grep -q "fono-dictate" "$hypr_config" 2>/dev/null; then
        info "Fono keybindings already in Hyprland config"
        return
    fi

    read -rp "Add Fono keybindings (F7/F8) to Hyprland config? [y/N] " hypr_choice
    if [[ "$hypr_choice" =~ ^[Yy]$ ]]; then
        cat >> "$hypr_config" << 'EOF'

-- Fono voice dictation (from fono-setup).
o.bind("F7", "Fono dictation", "fono-dictate")
o.bind("F8", "Fono assistant", "fono-assistant")
EOF
        ok "Keybindings added to Hyprland config"
    fi
}

print_summary() {
    echo ""
    echo -e "${GREEN}════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}  fono-setup installed successfully!${NC}"
    echo -e "${GREEN}════════════════════════════════════════════════${NC}"
    echo ""
    echo "  Next steps:"
    echo "  1. Add your OpenRouter API key:"
    echo "       fono keys add openrouter"
    echo ""
    echo "  2. Configure OpenCode MCP:"
    echo "       fono agent-setup opencode"
    echo ""
    echo "  3. Ensure ~/.local/bin is in your PATH:"
    echo "       export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
    echo "  4. Restart your session (or reboot)"
    echo ""
    echo "  Hotkeys (if configured):"
    echo "    F7  - Toggle dictation (speak, auto-paste)"
    echo "    F8  - Toggle voice assistant"
    echo "    Esc - Cancel recording"
    echo ""
    echo "  Uninstall: ./uninstall.sh"
    echo -e "${GREEN}════════════════════════════════════════════════${NC}"
}

main() {
    echo -e "${BLUE}fono-setup installer${NC}"
    echo ""

    detect_distro
    detect_arch
    install_deps
    install_fono
    setup_dirs
    copy_configs
    copy_scripts
    setup_hyprland
    print_summary
}

main "$@"
