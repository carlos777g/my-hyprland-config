#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hypr_config="$repo_root/dotfiles/.config/hypr/hyprland.conf"
waybar_config="$repo_root/dotfiles/.config/waybar/config.jsonc"
swayosd_config="$repo_root/dotfiles/.config/swayosd/config.toml"
shortcuts_doc="$repo_root/docs/atajos.md"
brightness_helper="$repo_root/dotfiles/.config/scripts/brightness-step.sh"

[[ -f $swayosd_config ]] || { printf 'Missing SwayOSD config: %s\n' "$swayosd_config" >&2; exit 1; }

python3 - "$swayosd_config" "$waybar_config" <<'PY'
import json
import sys
import tomllib

with open(sys.argv[1], "rb") as source:
    settings = tomllib.load(source)["server"]
assert settings["top_margin"] == 0.85
assert settings["show_percentage"] is True
assert settings["max_volume"] == 150
assert set(settings) == {"top_margin", "show_percentage", "max_volume"}

with open(sys.argv[2], encoding="utf-8") as source:
    waybar = json.load(source)
backlight = waybar["backlight"]
assert backlight["on-scroll-up"] == "$HOME/.config/scripts/brightness-step.sh up"
assert backlight["on-scroll-down"] == "$HOME/.config/scripts/brightness-step.sh down"
assert "scroll-step" not in backlight

audio = waybar["pulseaudio"]
assert audio["on-scroll-up"] == "swayosd-client --output-volume +2 --max-volume 150"
assert audio["on-scroll-down"] == "swayosd-client --output-volume -2 --max-volume 150"
assert "scroll-step" not in audio
PY

grep -Fq 'exec-once = swayosd-server' "$hypr_config"
grep -Fq 'exec-once = dunst' "$hypr_config"
grep -Fq 'bind = , XF86AudioRaiseVolume, exec, swayosd-client --output-volume +2 --max-volume 150' "$hypr_config"
grep -Fq 'bind = , XF86AudioLowerVolume, exec, swayosd-client --output-volume -2 --max-volume 150' "$hypr_config"
grep -Fq 'bind = , XF86AudioMute, exec, swayosd-client --output-volume mute-toggle --max-volume 150' "$hypr_config"
grep -Fq 'bind = , XF86MonBrightnessUp, exec, $HOME/.config/scripts/brightness-step.sh up' "$hypr_config"
grep -Fq 'bind = , XF86MonBrightnessDown, exec, $HOME/.config/scripts/brightness-step.sh down' "$hypr_config"
grep -Fq 'brightnessctl=${BRIGHTNESSCTL_BIN:-brightnessctl}' "$brightness_helper"
grep -Fq 'set "$brightness_delta"' "$brightness_helper"
grep -Fq '"$swayosd_client" --device "$backlight_device" --brightness +0' "$brightness_helper"
! grep -Fq -- '--min-brightness' "$brightness_helper"

for expected in '0–19%' '20–39%' '40–100%' 'duración fija' 'SwayOSD'; do
  grep -Fq "$expected" "$shortcuts_doc"
done

printf '%s\n' 'PASS SwayOSD config and control routes'
