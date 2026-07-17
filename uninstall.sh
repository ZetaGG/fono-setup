#!/usr/bin/env bash
set -euo pipefail

# fono-setup uninstaller
# Removes scripts, configs, and optionally Fono binary.

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }

CONFIG_DIR="$HOME/.config"
LOCAL_BIN="$HOME/.local/bin"
SCRIPT_NAME="fono-setup"

remove_scripts() {
    info "Removing scripts from $LOCAL_BIN..."
    rm -f "$LOCAL_BIN/fono-mcp-wrapper"
    rm -f "$LOCAL_BIN/fono-dictate"
    rm -f "$LOCAL_BIN/fono-assistant"
    ok "Scripts removed"
}

remove_configs() {
    read -rp "Remove Fono config (~/.config/fono/)? [y/N] " fono_choice
    if [[ "$fono_choice" =~ ^[Yy]$ ]]; then
        rm -rf "$CONFIG_DIR/fono"
        ok "Fono config removed"
    else
        info "Keeping Fono config"
    fi

    read -rp "Remove OpenCode CLAUDE.md voice preset (~/.config/opencode/CLAUDE.md)? [y/N] " claude_choice
    if [[ "$claude_choice" =~ ^[Yy]$ ]]; then
        rm -f "$CONFIG_DIR/opencode/CLAUDE.md"
        rm -f "$HOME/CLAUDE.md"
        ok "Voice preset removed"
    fi
}

remove_hyprland_bindings() {
    local hypr_config="$CONFIG_DIR/hypr/bindings.lua"
    if [ -f "$hypr_config" ] && grep -q "fono-dictate" "$hypr_config" 2>/dev/null; then
        read -rp "Remove Fono keybindings from Hyprland config? [y/N] " hypr_choice
        if [[ "$hypr_choice" =~ ^[Yy]$ ]]; then
            # Remove lines containing fono-dictate and fono-assistant
            sed -i '/fono-dictate/d; /fono-assistant/d; /Fono voice dictation/d' "$hypr_config"
            ok "Keybindings removed from Hyprland config"
        fi
    fi
}

remove_fono_binary() {
    if command -v fono &>/dev/null; then
        read -rp "Remove Fono binary (/usr/local/bin/fono)? [y/N] " fono_bin_choice
        if [[ "$fono_bin_choice" =~ ^[Yy]$ ]]; then
            sudo rm -f /usr/local/bin/fono
            ok "Fono binary removed"
        fi
    fi
}

main() {
    echo -e "${BLUE}fono-setup uninstaller${NC}"
    echo ""

    remove_scripts
    remove_configs
    remove_hyprland_bindings
    remove_fono_binary

    echo ""
    echo -e "${GREEN}Uninstall complete.${NC}"
    echo "Note: ~/.local/share/fono/ (history data) was NOT removed."
    echo "Remove manually if desired: rm -rf ~/.local/share/fono/"
}

main "$@"
