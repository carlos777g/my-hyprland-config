#!/usr/bin/env bash
set -euo pipefail

wallpaper_dir="${HOME}/images/wallpapers"

if [[ ! -d "$wallpaper_dir" ]]; then
    printf 'Wallpaper directory not found: %s\n' "$wallpaper_dir" >&2
    exit 1
fi

# The WebP in this collection wedges Hyprpaper 0.8.4's wallpaper IPC; keep it
# out of the random set while retaining the JPEG and PNG backgrounds.
mapfile -d '' -t wallpapers < <(find "$wallpaper_dir" -maxdepth 1 -type f ! -iname '*.webp' -print0)
if ((${#wallpapers[@]} == 0)); then
    printf 'No wallpaper files found in: %s\n' "$wallpaper_dir" >&2
    exit 1
fi

selected="${wallpapers[RANDOM % ${#wallpapers[@]}]}"

start_hyprpaper() {
    if ! pgrep -x hyprpaper >/dev/null 2>&1; then
        nohup hyprpaper >/dev/null 2>&1 </dev/null &
    fi

    for _ in {1..50}; do
        if timeout 2s hyprctl hyprpaper listactive >/dev/null 2>&1; then
            return 0
        fi
        sleep 0.2
    done

    return 1
}

if ! start_hyprpaper; then
    printf 'hyprpaper did not become ready; wallpaper was not changed.\n' >&2
    exit 1
fi

if timeout 5s hyprctl hyprpaper wallpaper ",${selected},cover"; then
    exit 0
fi

# Recover once if Hyprpaper 0.8.4 wedges while replacing a wallpaper.
printf 'hyprpaper stopped responding; restarting it to apply %s\n' "$selected" >&2
pkill -x hyprpaper 2>/dev/null || true
for _ in {1..25}; do
    if ! pgrep -x hyprpaper >/dev/null 2>&1; then
        break
    fi
    sleep 0.2
done

if start_hyprpaper && timeout 5s hyprctl hyprpaper wallpaper ",${selected},cover"; then
    exit 0
fi

printf 'hyprpaper could not apply wallpaper after restart: %s\n' "$selected" >&2
exit 1
