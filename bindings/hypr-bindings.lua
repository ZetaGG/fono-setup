-- Fono voice dictation keybindings for Hyprland.
-- Add these lines to your ~/.config/hypr/bindings.lua
-- or source this file from your main config.

-- F7: Toggle dictation (speak, auto-paste via Ctrl+V)
o.bind("F7", "Fono dictation", "fono-dictate")

-- F8: Toggle voice assistant (press to talk, release to process)
o.bind("F8", "Fono assistant", "fono-assistant")
