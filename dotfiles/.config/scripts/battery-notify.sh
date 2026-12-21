#!/usr/bin/env bash
set -euo pipefail

power_root=${POWER_SUPPLY_ROOT:-/sys/class/power_supply}
dunstify_bin=${DUNSTIFY_BIN:-dunstify}
paplay_bin=${PAPLAY_BIN:-paplay}
sound_file=${BATTERY_NOTIFY_SOUND_FILE:-/usr/share/sounds/freedesktop/stereo/message.oga}

if [[ -n ${BATTERY_NOTIFY_STATE_FILE:-} ]]; then
  state_file=$BATTERY_NOTIFY_STATE_FILE
elif [[ -n ${XDG_RUNTIME_DIR:-} ]]; then
  state_file=$XDG_RUNTIME_DIR/hyprland-battery-notify.state
else
  exit 0
fi

[[ -d $power_root ]] || exit 0
command -v flock >/dev/null 2>&1 || exit 0

if [[ $dunstify_bin == */* ]]; then
  notify_available=0
  [[ -x $dunstify_bin ]] && notify_available=1
else
  notify_available=0
  command -v "$dunstify_bin" >/dev/null 2>&1 && notify_available=1
fi

battery_dir=
adapter_seen=0
adapter_online=0
for device_dir in "$power_root"/*; do
  [[ -d $device_dir && -r $device_dir/type ]] || continue
  IFS= read -r device_type <"$device_dir/type" || true
  case $device_type in
    Battery)
      if [[ -z $battery_dir && -r $device_dir/status && -r $device_dir/capacity ]]; then
        battery_dir=$device_dir
      fi
      ;;
    *)
      if [[ -r $device_dir/online ]]; then
        adapter_seen=1
        IFS= read -r online_value <"$device_dir/online" || true
        [[ $online_value == 0 || $online_value == 1 ]] || exit 0
        if [[ $online_value == 1 ]]; then
          adapter_online=1
        fi
      fi
      ;;
  esac
done

[[ -n $battery_dir && $adapter_seen == 1 ]] || exit 0

IFS= read -r battery_status <"$battery_dir/status" || exit 0
IFS= read -r capacity <"$battery_dir/capacity" || exit 0
battery_status=${battery_status,,}
[[ $capacity =~ ^[0-9]{1,3}$ ]] || exit 0
(( capacity >= 0 && capacity <= 100 )) || exit 0
case $battery_status in
  charging|discharging|full|"not charging") ;;
  *) exit 0 ;;
esac

state_dir=$(dirname "$state_file")
[[ -d $state_dir ]] || exit 0
exec 9>"${state_file}.lock" || exit 0
flock -n 9 || exit 0

write_state() {
  local tmp_file
  tmp_file=$(mktemp "${state_file}.tmp.XXXXXX") || return 1
  if ! printf '%s|%s|%s\n' "$adapter_online" "$battery_status" "$capacity" >"$tmp_file"; then
    rm -f -- "$tmp_file"
    return 1
  fi
  if ! mv -f -- "$tmp_file" "$state_file"; then
    rm -f -- "$tmp_file"
    return 1
  fi
}

notify() {
  local urgency=$1 title=$2 body=$3
  if [[ -f $sound_file ]]; then
    if [[ $paplay_bin == */* ]]; then
      [[ -x $paplay_bin ]] && "$paplay_bin" --volume=32768 "$sound_file" >/dev/null 2>&1 || true
    elif command -v "$paplay_bin" >/dev/null 2>&1; then
      "$paplay_bin" --volume=32768 "$sound_file" >/dev/null 2>&1 || true
    fi
  fi
  (( notify_available == 1 )) || return 0
  "$dunstify_bin" -a "Hyprland battery" -u "$urgency" "$title" "$body" || true
}

if [[ ! -r $state_file ]]; then
  write_state || exit 0
  exit 0
fi

IFS='|' read -r previous_online previous_status previous_capacity <"$state_file" || exit 0
[[ $previous_online == 0 || $previous_online == 1 ]] || exit 0
[[ $previous_capacity =~ ^[0-9]{1,3}$ ]] || exit 0
(( previous_capacity >= 0 && previous_capacity <= 100 )) || exit 0

if [[ $previous_online == 0 && $adapter_online == 1 ]]; then
  case $battery_status in
    charging) connection_message="Conectado a corriente; cargando al ${capacity}%." ;;
    full) connection_message="Conectado a corriente; batería cargada al ${capacity}%." ;;
    *) connection_message="Conectado a corriente; batería al ${capacity}%." ;;
  esac
  notify low "Alimentación conectada" "$connection_message"
elif [[ $previous_online == 1 && $adapter_online == 0 ]]; then
  notify low "Alimentación desconectada" "Usando batería (${capacity}%)."
fi

if [[ $battery_status == charging ]] && (( previous_capacity < 85 && capacity >= 85 )); then
  notify low "Batería al 85%" "La batería llegó al ${capacity}% mientras carga."
fi

if [[ $battery_status == discharging ]]; then
  if (( previous_capacity > 30 && capacity <= 30 )); then
    notify normal "Batería baja" "La batería llegó al ${capacity}% (umbral: 30%)."
  fi
  if (( previous_capacity > 10 && capacity <= 10 )); then
    notify critical "Batería crítica" "La batería llegó al ${capacity}% (umbral: 10%)."
  fi
fi

write_state || exit 0
