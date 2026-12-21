#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
hypr_config="$repo_root/dotfiles/.config/hypr/hyprland.conf"
waybar_config="$repo_root/dotfiles/.config/waybar/config.jsonc"

grep -Fq 'bind = , XF86MonBrightnessUp, exec, brightnessctl --device=amdgpu_bl0 --exponent=2 set 2%+' "$hypr_config"
grep -Fq 'bind = , XF86MonBrightnessDown, exec, brightnessctl --device=amdgpu_bl0 --exponent=2 set 2%-' "$hypr_config"

python3 - "$waybar_config" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as source:
    backlight = json.load(source)["backlight"]

assert backlight["device"] == "amdgpu_bl0"
assert backlight["on-scroll-up"] == "brightnessctl --device=amdgpu_bl0 --exponent=2 set 2%+"
assert backlight["on-scroll-down"] == "brightnessctl --device=amdgpu_bl0 --exponent=2 set 2%-"
assert "scroll-step" not in backlight
PY

printf '%s\n' 'PASS exponential 2% brightness controls in Hyprland and Waybar'
