# Battery Notifications Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add charging and battery-threshold notifications, a clear charging color in Waybar, and document the behavior.

**Architecture:** Keep Waybar 0.12's existing battery module as the 10-second polling source. Its `on-update` hook invokes a short Bash helper that reads battery/adapter sysfs values, stores the prior snapshot under the user runtime directory, and sends only state transitions and threshold crossings with `dunstify`. Hyprland starts Dunst for the session.

**Tech Stack:** Bash, Linux power-supply sysfs, Waybar 0.12 JSONC/CSS, Dunst/dunstify, shell-based tests.

**Spec:** `docs/superpowers/specs/2026-12-20-battery-notifications-design.md`

## Global Constraints

- Use Debian 13 repository packages already installed; do not add repositories or install packages.
- Do not change the Waybar layout or unrelated power/idle behavior.
- Notify at 85% only while charging, and at 30%/10% only while discharging.
- Notify once per crossing; do not repeat on every Waybar update.
- Keep state in `$XDG_RUNTIME_DIR`; first run initializes a baseline without historical alerts.
- Keep active configuration and repository dotfiles synchronized.

## Review Focus

- Missing or malformed sysfs entries must exit quietly without corrupting prior state — test absent battery and adapter fixtures in Task 1.
- A Waybar update at the same percentage must not repeat a notification — test consecutive identical snapshots in Task 1.
- A polling step that skips over a threshold must still notify — test multi-percent crossings in Task 1.
- Charging/discharging transitions and threshold directions must not be confused — test both directions and all requested levels in Task 1.
- Dunst or `dunstify` may not be ready at startup — test a failed notification command does not prevent state updates, and verify Dunst autostart in Task 2.

---

### Task 1: Battery state and threshold notification helper

**Files:**
- Create: `dotfiles/.config/scripts/battery-notify.sh`
- Create: `tests/test_battery_notify.sh`

**Interfaces:**
- Consumes: sysfs entries below `POWER_SUPPLY_ROOT` (`type`, `status`, `capacity`, `online`); defaults to `/sys/class/power_supply`.
- Produces: short-lived exit-zero helper; test overrides `POWER_SUPPLY_ROOT`, `BATTERY_NOTIFY_STATE_FILE`, and `DUNSTIFY_BIN` without changing production paths.
- State snapshot contains adapter-online, battery-status, and capacity; writes atomically after processing.

- [x] **Step 1: Write shell tests with temporary power-supply fixtures and a fake `dunstify`**

  Cover baseline without alerts; adapter plug/unplug; crossing 85% upward while charging; crossing 30% and 10% downward while discharging; skipped-over percentages; unchanged updates; and missing-device input.

- [x] **Step 2: Run `bash tests/test_battery_notify.sh` and confirm the new cases fail because the helper is missing**

- [x] **Step 3: Implement `dotfiles/.config/scripts/battery-notify.sh`**

  Discover one battery and online-capable adapter from sysfs `type` files, compare current values with the last snapshot, notify only on transitions/crossings, and use the fakeable environment overrides defined above. Treat notification command failure as non-fatal and do not write partial state when required input is invalid.

- [x] **Step 4: Run `bash tests/test_battery_notify.sh` and `bash -n dotfiles/.config/scripts/battery-notify.sh tests/test_battery_notify.sh`**

  Expected: all transition tests pass and both scripts parse.

- [x] **Step 5: Commit the helper and tests**

  ```bash
  git add dotfiles/.config/scripts/battery-notify.sh tests/test_battery_notify.sh
  git commit -m "Add battery transition notification helper"
  ```

### Task 2: Connect the helper to Hyprland and Waybar

**Files:**
- Modify: `dotfiles/.config/hypr/hyprland.conf`
- Modify: `dotfiles/.config/waybar/config.jsonc`
- Modify: `dotfiles/.config/waybar/style.css`
- Modify: `/home/car/.config/hypr/hyprland.conf`
- Modify: `/home/car/.config/waybar/config.jsonc`
- Modify: `/home/car/.config/waybar/style.css`
- Copy: `dotfiles/.config/scripts/battery-notify.sh` to `/home/car/.config/scripts/battery-notify.sh`
- Modify: `tests/test_battery_notify.sh`

**Interfaces:**
- Consumes: the helper from Task 1 at `$HOME/.config/scripts/battery-notify.sh`.
- Produces: Hyprland starts Dunst once per session; Waybar invokes the helper every 10 seconds; charging state has an explicit green CSS rule.

- [x] **Step 1: Extend tests to assert Dunst autostart, Waybar interval/on-update, and `.charging` styling**

- [x] **Step 2: Run `bash tests/test_battery_notify.sh` and confirm these configuration assertions fail**

- [x] **Step 3: Add `exec-once = dunst`, set battery interval to 10 seconds and `on-update` to the helper, and style `#battery.charging` green in both active and repository configs**

  Copy the helper into the active config tree. Preserve current module placement, formats, icons, and other CSS states.

- [x] **Step 4: Run `bash tests/test_battery_notify.sh`, validate the Waybar JSONC with `python3 -m json.tool`, and verify Hyprland config errors are empty**

- [x] **Step 5: Commit the session integration**

  ```bash
  git add dotfiles/.config/hypr/hyprland.conf dotfiles/.config/waybar/config.jsonc dotfiles/.config/waybar/style.css tests/test_battery_notify.sh
  git commit -m "Wire battery notifications into Hyprland and Waybar"
  ```

### Task 3: Document battery notifications and verify the full change

**Files:**
- Create: `docs/bateria.md`
- Modify: `README.md`
- Test: `tests/test_battery_notify.sh`

**Interfaces:**
- Consumes: user-facing behavior and paths from Tasks 1–2.
- Produces: Spanish guide linked from README, covering Dunst startup, notification conditions, threshold behavior, runtime state, and troubleshooting.

- [x] **Step 1: Add documentation assertions for the three thresholds, connect/disconnect alerts, green charging style, and README link**

- [x] **Step 2: Run `bash tests/test_battery_notify.sh` and confirm the documentation assertions fail**

- [x] **Step 3: Write `docs/bateria.md` and link it from `README.md`**

- [x] **Step 4: Run the full suite, shell syntax checks, JSON validation, `git diff --check`, and local Markdown-link validation**

- [x] **Step 5: Commit the documentation and complete verification**

  ```bash
  git add README.md docs/bateria.md tests/test_battery_notify.sh
  git commit -m "Document battery notification behavior"
  ```

- [x] **Step 6: Apply the active Hyprland/Waybar changes and verify Dunst notifications and charging state in-session**

- [x] **Step 7: Push the completed commits to `main` after tests and repository status are confirmed clean**
