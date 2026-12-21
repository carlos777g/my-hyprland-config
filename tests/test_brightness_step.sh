#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
helper="$repo_root/dotfiles/.config/scripts/brightness-step.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export BACKLIGHT_ROOT="$tmp/backlight"
export BACKLIGHT_DEVICE=amdgpu_bl0
export SWAYOSD_CLIENT_BIN="$tmp/bin/swayosd-client"
export BRIGHTNESSCTL_BIN="$tmp/bin/brightnessctl"
export CLIENT_LOG="$tmp/client.log"
export BRIGHTNESS_LOG="$tmp/brightness.log"
mkdir -p "$BACKLIGHT_ROOT/$BACKLIGHT_DEVICE" "$tmp/bin"
touch "$CLIENT_LOG"
touch "$BRIGHTNESS_LOG"

cat >"$SWAYOSD_CLIENT_BIN" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$CLIENT_LOG"
if [[ ${CLIENT_FAIL:-0} == 1 ]]; then
  exit 7
fi
STUB
chmod +x "$SWAYOSD_CLIENT_BIN"

cat >"$BRIGHTNESSCTL_BIN" <<'STUB'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$BRIGHTNESS_LOG"
STUB
chmod +x "$BRIGHTNESSCTL_BIN"

write_level() {
  printf '%s\n' "$1" >"$BACKLIGHT_ROOT/$BACKLIGHT_DEVICE/brightness"
  printf '%s\n' "$2" >"$BACKLIGHT_ROOT/$BACKLIGHT_DEVICE/max_brightness"
}

clear_calls() {
  : >"$CLIENT_LOG"
  : >"$BRIGHTNESS_LOG"
}

client_calls() {
  wc -l <"$CLIENT_LOG" | tr -d ' '
}

run_helper() {
  if HELPER_OUTPUT=$(bash "$helper" "$@" 2>&1); then
    HELPER_STATUS=0
  else
    HELPER_STATUS=$?
  fi
}

assert_single_call() {
  local expected=$1
  [[ $(client_calls) == 1 ]] || return 1
  grep -Fxq -- "$expected" "$CLIENT_LOG"
}

assert_brightness_action() {
  local expected=$1
  [[ $(wc -l <"$BRIGHTNESS_LOG" | tr -d ' ') == 1 ]] || return 1
  grep -Fxq -- "--device amdgpu_bl0 set $expected" "$BRIGHTNESS_LOG" || return 1
  assert_single_call '--device amdgpu_bl0 --brightness +0'
}

failures=0
run_case() {
  local name=$1
  shift
  clear_calls
  unset CLIENT_FAIL || true
  if "$@"; then
    printf 'PASS %s\n' "$name"
  else
    printf 'FAIL %s\n' "$name" >&2
    failures=$((failures + 1))
  fi
}

test_upward_step_boundaries() {
  write_level 19 100
  run_helper up
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT ]] || return 1
  assert_brightness_action '2%+' || return 1

  clear_calls
  write_level 20 100
  run_helper up
  assert_brightness_action '5%+' || return 1

  clear_calls
  write_level 39 100
  run_helper up
  assert_brightness_action '5%+' || return 1

  clear_calls
  write_level 40 100
  run_helper up
  assert_brightness_action '10%+'
}

test_downward_step_boundaries() {
  write_level 19 100
  run_helper down
  assert_brightness_action '2%-' || return 1

  clear_calls
  write_level 20 100
  run_helper down
  assert_brightness_action '5%-' || return 1

  clear_calls
  write_level 39 100
  run_helper down
  assert_brightness_action '5%-' || return 1

  clear_calls
  write_level 40 100
  run_helper down
  assert_brightness_action '10%-'
}

test_floor_percentage_matches_waybar() {
  write_level 199 1000
  run_helper up
  assert_brightness_action '2%+' || return 1

  clear_calls
  write_level 200 1000
  run_helper up
  assert_brightness_action '5%+'
}

test_invalid_input_does_not_call_client() {
  write_level 50 100
  run_helper sideways
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT && $(client_calls) == 0 && ! -s $BRIGHTNESS_LOG ]] || return 1

  rm "$BACKLIGHT_ROOT/$BACKLIGHT_DEVICE/brightness"
  run_helper up
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT && $(client_calls) == 0 && ! -s $BRIGHTNESS_LOG ]] || return 1

  write_level 10 0
  run_helper up
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT && $(client_calls) == 0 && ! -s $BRIGHTNESS_LOG ]] || return 1

  write_level invalid 100
  run_helper down
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT && $(client_calls) == 0 && ! -s $BRIGHTNESS_LOG ]]
}

test_missing_client_is_quiet() {
  write_level 10 100
  SWAYOSD_CLIENT_BIN="$tmp/bin/not-installed" run_helper up
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT && $(client_calls) == 0 ]] || return 1
  grep -Fxq -- '--device amdgpu_bl0 set 2%+' "$BRIGHTNESS_LOG"
}

test_client_failure_is_quiet() {
  write_level 50 100
  export CLIENT_FAIL=1
  run_helper down
  [[ $HELPER_STATUS == 0 && -z $HELPER_OUTPUT ]] || return 1
  assert_brightness_action '10%-'
}

run_case 'upward step boundaries' test_upward_step_boundaries
run_case 'downward step boundaries' test_downward_step_boundaries
run_case 'floor percentage threshold' test_floor_percentage_matches_waybar
run_case 'invalid inputs skip the client quietly' test_invalid_input_does_not_call_client
run_case 'missing client is quiet' test_missing_client_is_quiet
run_case 'client/server failure is quiet' test_client_failure_is_quiet

if (( failures > 0 )); then
  printf '%s test(s) failed\n' "$failures" >&2
  exit 1
fi
