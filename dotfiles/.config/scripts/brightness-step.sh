#!/usr/bin/env bash
set -euo pipefail

backlight_root=${BACKLIGHT_ROOT:-/sys/class/backlight}
backlight_device=${BACKLIGHT_DEVICE:-amdgpu_bl0}
swayosd_client=${SWAYOSD_CLIENT_BIN:-swayosd-client}
brightnessctl=${BRIGHTNESSCTL_BIN:-brightnessctl}

[[ $# == 1 ]] || exit 0
case $1 in
  up) direction=1 ;;
  down) direction=-1 ;;
  *) exit 0 ;;
esac

device_dir=$backlight_root/$backlight_device
[[ -r $device_dir/brightness && -r $device_dir/max_brightness ]] || exit 0
IFS= read -r brightness <"$device_dir/brightness" || exit 0
IFS= read -r max_brightness <"$device_dir/max_brightness" || exit 0
[[ $brightness =~ ^[0-9]+$ && $max_brightness =~ ^[0-9]+$ ]] || exit 0
(( max_brightness > 0 && brightness <= max_brightness )) || exit 0

visible_percent=$((brightness * 100 / max_brightness))
if (( visible_percent < 20 )); then
  step=2
elif (( visible_percent < 40 )); then
  step=5
else
  step=10
fi

if (( direction > 0 )); then
  brightness_delta=$step%+
else
  brightness_delta=$step%-
fi

if [[ $brightnessctl == */* ]]; then
  [[ -x $brightnessctl ]] || exit 0
elif ! command -v "$brightnessctl" >/dev/null 2>&1; then
  exit 0
fi

"$brightnessctl" --device "$backlight_device" set "$brightness_delta" >/dev/null 2>&1 || exit 0

if [[ $swayosd_client == */* ]]; then
  [[ -x $swayosd_client ]] || exit 0
elif ! command -v "$swayosd_client" >/dev/null 2>&1; then
  exit 0
fi

"$swayosd_client" --device "$backlight_device" --brightness +0 >/dev/null 2>&1 || true
