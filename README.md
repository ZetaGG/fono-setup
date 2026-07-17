# fono-setup

One-command install for [Fono](https://github.com/bogdanr/fono) voice dictation + OpenCode MCP integration on Linux.

## What this installs

- **Fono** binary (if not already installed)
- **Config files** for Fono and OpenCode MCP
- **Host scripts** for F7/F8 hotkeys (dictation + voice assistant)
- **MCP wrapper** for OpenCode integration
- **Hyprland keybindings** (optional, during install)

## Quick install

```bash
git clone https://github.com/bogdanr/fono-setup.git
cd fono-setup
./install.sh
```

Or one-liner:

```bash
curl -sSL https://raw.githubusercontent.com/bogdanr/fono-setup/main/install.sh | bash
```

## Supported distros

| Distro | Package manager |
|--------|----------------|
| Arch / CachyOS / Manjaro / EndeavourOS | pacman |
| Ubuntu / Debian / Linux Mint / Pop!_OS | apt |
| Fedora / RHEL / CentOS / Rocky / Alma | dnf |
| openSUSE | zypper |

## Post-install setup

### 1. Add your OpenRouter API key

```bash
fono keys add openrouter
```

### 2. Enable MCP server

```bash
fono use mcp-server on
```

### 3. Configure OpenCode MCP

```bash
fono agent-setup opencode
```

This writes the MCP config to `~/.config/opencode/opencode.json` and injects the voice preset into your project's `CLAUDE.md`.

### 4. Ensure PATH includes ~/.local/bin

```bash
# Add to ~/.bashrc or ~/.zshrc
export PATH="$HOME/.local/bin:$PATH"
```

### 5. Restart your session

Log out and back in, or reboot.

## Hotkeys

| Key | Action |
|-----|--------|
| **F7** | Toggle dictation (speak, auto-paste via Ctrl+V) |
| **F8** | Toggle voice assistant (press to talk, release to process) |
| **Esc** | Cancel recording |

## How it works

### Dictation (F7)

1. Press F7 → starts recording via Fono daemon
2. Speak your text
3. Fono transcribes (local Whisper model) and copies to clipboard
4. Script detects clipboard change and sends Ctrl+V via ydotool

### Voice Assistant (F8)

1. Press F8 → starts audio capture
2. Speak your question
3. Release F8 → Fono sends to LLM (OpenRouter or local) and speaks the response

### MCP Integration

OpenCode connects to Fono via stdio using the wrapper script:

```
OpenCode → fono-mcp-wrapper → fono mcp serve → voice tools
```

Available MCP tools:
- `fono.speak` - Text-to-speech
- `fono.listen` - Free-form voice capture
- `fono.confirm` - Bounded choice voice capture
- `fono.screen` - Screenshot capture
- `fono.summarize` - Notification summarization

## Configuration

### Fono config

Edit `~/.config/fono/config.toml`:

```toml
[general]
languages = ["es"]  # Your language

[hotkeys]
dictation = "F7"
assistant = "F8"
cancel = "Escape"

[stt]
backend = "local"  # or "openai", "groq"

[assistant]
backend = "openrouter"
```

### OpenCode MCP config

Edit `~/.config/opencode/opencode.json`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "fono": {
      "type": "local",
      "command": ["fono-mcp-wrapper"]
    }
  }
}
```

## Troubleshooting

### "fono: command not found"

Ensure `/usr/local/bin` is in your PATH, or reinstall:

```bash
./install.sh
```

### F7/F8 not working

1. Check Fono daemon is running: `fono doctor`
2. Check scripts exist: `ls ~/.local/bin/fono-*`
3. Check keybindings: `grep fono ~/.config/hypr/bindings.lua`
4. Check audio devices: `ls /dev/snd/`

### MCP not connecting

1. Enable MCP: `fono use mcp-server on`
2. Test manually: `echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | fono mcp serve`
3. Check OpenCode config: `cat ~/.config/opencode/opencode.json`

### ydotool permission denied

Add your user to the `input` group:

```bash
sudo usermod -aG input $USER
```

Or run with `sudo` (not recommended for daily use).

## Uninstall

```bash
./uninstall.sh
```

Or manually:

```bash
rm ~/.local/bin/fono-mcp-wrapper
rm ~/.local/bin/fono-dictate
rm ~/.local/bin/fono-assistant
```

## License

MIT
