#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
helper="$repo_root/dotfiles/.config/scripts/battery-notify.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export POWER_SUPPLY_ROOT="$tmp/power"
export BATTERY_NOTIFY_STATE_FILE="$tmp/runtime/battery.state"
export NOTIFY_LOG="$tmp/notifications.log"
export DUNSTIFY_BIN="$tmp/bin/dunstify"
export PAPLAY_BIN="$tmp/bin/paplay"
export BATTERY_NOTIFY_SOUND_FILE="$tmp/sounds/message.oga"
export SOUND_LOG="$tmp/sounds.log"
mkdir -p "$POWER_SUPPLY_ROOT/BAT1" "$POWER_SUPPLY_ROOT/ACAD" "$tmp/bin" "$tmp/runtime" "$tmp/sounds"
touch "$NOTIFY_LOG"
touch "$BATTERY_NOTIFY_SOUND_FILE" "$SOUND_LOG"

cat >"$DUNSTIFY_BIN" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$NOTIFY_LOG"
if [[ ${NOTIFY_FAIL:-0} == 1 ]]; then
  exit 1
fi
STUB
chmod +x "$DUNSTIFY_BIN"

cat >"$PAPLAY_BIN" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$SOUND_LOG"
if [[ ${PAPLAY_FAIL:-0} == 1 ]]; then
  exit 1
fi
STUB
chmod +x "$PAPLAY_BIN"

write_battery() {
  local status
  case $1 in
    charging) status=Charging ;;
    discharging) status=Discharging ;;
    full) status=Full ;;
    'not charging') status='Not charging' ;;
    *) printf 'Unknown fixture battery status: %s\n' "$1" >&2; return 1 ;;
  esac
  printf 'Battery\n' >"$POWER_SUPPLY_ROOT/BAT1/type"
  printf '%s\n' "$status" >"$POWER_SUPPLY_ROOT/BAT1/status"
  printf '%s\n' "$2" >"$POWER_SUPPLY_ROOT/BAT1/capacity"
}

write_adapter() {
  printf 'Mains\n' >"$POWER_SUPPLY_ROOT/ACAD/type"
  printf '%s\n' "$1" >"$POWER_SUPPLY_ROOT/ACAD/online"
}

run_helper() {
  bash "$helper"
}

notification_count() {
  grep -Fc -- "$1" "$NOTIFY_LOG" || true
}

assert_count() {
  local needle=$1 expected=$2 actual
  actual=$(notification_count "$needle")
  if [[ $actual != "$expected" ]]; then
    printf 'Expected %s occurrences of %q, got %s\n' "$expected" "$needle" "$actual" >&2
    cat "$NOTIFY_LOG" >&2
    exit 1
  fi
}

failures=0
run_case() {
  local name=$1
  shift
  rm -f "$BATTERY_NOTIFY_STATE_FILE"
  : >"$NOTIFY_LOG"
  : >"$SOUND_LOG"
  if "$@"; then
    printf 'PASS %s\n' "$name"
  else
    printf 'FAIL %s\n' "$name" >&2
    failures=$((failures + 1))
  fi
}

test_baseline_and_ac_transitions() {
  write_battery discharging 40
  write_adapter 0
  run_helper
  [[ ! -s $NOTIFY_LOG ]] || return 1

  write_battery charging 41
  write_adapter 1
  run_helper
  [[ $(notification_count 'Conectado a corriente') == 1 ]] || return 1
  [[ $(wc -l <"$SOUND_LOG") == 1 ]] || return 1
  grep -Fq -- "$BATTERY_NOTIFY_SOUND_FILE" "$SOUND_LOG" || return 1

  run_helper
  [[ $(notification_count 'Conectado a corriente') == 1 ]] || return 1
  [[ $(wc -l <"$SOUND_LOG") == 1 ]] || return 1

  write_battery discharging 41
  write_adapter 0
  run_helper
  [[ $(notification_count 'Alimentación desconectada') == 1 ]]
}

test_sound_failure_does_not_block_notification_or_state() {
  write_battery discharging 50
  write_adapter 0
  run_helper
  PAPLAY_FAIL=1
  export PAPLAY_FAIL
  write_battery charging 51
  write_adapter 1
  run_helper || return 1
  unset PAPLAY_FAIL
  [[ $(notification_count 'Conectado a corriente') == 1 ]]
}

test_charge_85_crossing_once() {
  write_battery charging 80
  write_adapter 1
  run_helper
  write_battery charging 84
  run_helper
  [[ $(notification_count '85%') == 0 ]] || return 1
  write_battery charging 87
  run_helper
  [[ $(notification_count '85%') == 1 ]] || return 1
  write_battery charging 88
  run_helper
  [[ $(notification_count '85%') == 1 ]]
}

test_discharge_30_and_10_crossings_once() {
  write_battery discharging 45
  write_adapter 0
  run_helper
  write_battery discharging 28
  run_helper
  [[ $(notification_count '30%') == 1 ]] || return 1
  write_battery discharging 9
  run_helper
  [[ $(notification_count '10%') == 1 ]] || return 1
  run_helper
  [[ $(notification_count '30%') == 1 && $(notification_count '10%') == 1 ]]
}

test_failed_notification_still_advances_state() {
  write_battery discharging 50
  write_adapter 0
  run_helper
  NOTIFY_FAIL=1
  export NOTIFY_FAIL
  write_battery charging 51
  write_adapter 1
  run_helper || return 1
  unset NOTIFY_FAIL
  run_helper
  [[ $(notification_count 'Conectado a corriente') == 1 ]]
}

test_missing_device_does_not_modify_state() {
  write_battery discharging 50
  write_adapter 0
  run_helper
  local before
  before=$(cat "$BATTERY_NOTIFY_STATE_FILE") || return 1

  mv "$POWER_SUPPLY_ROOT/ACAD/online" "$POWER_SUPPLY_ROOT/ACAD/online.saved"
  run_helper || return 1
  [[ $(cat "$BATTERY_NOTIFY_STATE_FILE") == "$before" ]] || return 1
  mv "$POWER_SUPPLY_ROOT/ACAD/online.saved" "$POWER_SUPPLY_ROOT/ACAD/online"

  rm "$POWER_SUPPLY_ROOT/BAT1/capacity"
  run_helper || return 1
  [[ $(cat "$BATTERY_NOTIFY_STATE_FILE") == "$before" ]]
}

test_missing_runtime_directory_exits_quietly() {
  local output
  write_battery discharging 50
  write_adapter 0
  output=$(env -u XDG_RUNTIME_DIR -u BATTERY_NOTIFY_STATE_FILE bash "$helper" 2>&1) || return 1
  [[ -z $output ]]
}

test_waybar_hyprland_integration() {
  local hypr_config="$repo_root/dotfiles/.config/hypr/hyprland.conf"
  local waybar_config="$repo_root/dotfiles/.config/waybar/config.jsonc"
  local style="$repo_root/dotfiles/.config/waybar/style.css"

  grep -Fq 'exec-once = dunst' "$hypr_config" || return 1
  python3 - "$waybar_config" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as source:
    battery = json.load(source)["battery"]
assert battery["interval"] == 10
assert battery["on-update"] == "$HOME/.config/scripts/battery-notify.sh"
PY
  grep -Fq '#battery.charging' "$style"
}

test_battery_documentation() {
  local guide="$repo_root/docs/bateria.md"
  [[ -f $guide ]] || return 1
  for expected in '85%' '30%' '10%' 'Alimentación conectada' 'Alimentación desconectada' 'XDG_RUNTIME_DIR' 'verde' 'message.oga' 'paplay'; do
    grep -Fq "$expected" "$guide" || return 1
  done
  grep -Fq 'docs/bateria.md' "$repo_root/README.md"
}

run_case 'baseline, adapter connect/disconnect, and no repeated status alerts' test_baseline_and_ac_transitions
run_case 'sound playback failure does not block notifications' test_sound_failure_does_not_block_notification_or_state
run_case '85 percent charging crossing' test_charge_85_crossing_once
run_case '30 and 10 percent discharging crossings' test_discharge_30_and_10_crossings_once
run_case 'notification failure advances the snapshot' test_failed_notification_still_advances_state
run_case 'missing sysfs input preserves the last snapshot' test_missing_device_does_not_modify_state
run_case 'missing runtime directory exits quietly' test_missing_runtime_directory_exits_quietly
run_case 'Waybar battery and Dunst are wired into the session' test_waybar_hyprland_integration
run_case 'battery notifications are documented' test_battery_documentation

if (( failures > 0 )); then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi
