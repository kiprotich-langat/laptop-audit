#!/usr/bin/env bash
# laptop-audit.sh — read-only laptop hardware inspection for Fedora/Linux
# Creates a timestamped report in the current user's home directory.
set -u

STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$HOME/laptop-audit-$STAMP.txt"

section() {
  printf '\n\n===== %s =====\n' "$1" | tee -a "$OUT"
}

run() {
  local title="$1"; shift
  section "$title"
  "$@" 2>&1 | tee -a "$OUT" || true
}

{
  echo "LAPTOP HARDWARE AUDIT"
  echo "Date: $(date -Is)"
  echo "Host: $(hostname)"
  echo "Kernel: $(uname -r)"
  echo "OS: $(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-Linux}")"
  echo
  echo "NOTE: This script only reads hardware/system information. It does not format,"
  echo "partition, write to disks, run stress tests, or change firmware settings."
  echo "Review the report before sharing it publicly."
} | tee "$OUT"

if command -v inxi >/dev/null 2>&1; then
  run "SYSTEM OVERVIEW (inxi)" inxi -Fxxxz
else
  run "CPU" lscpu
  run "MEMORY SUMMARY" free -h
  run "PCI DEVICES (graphics, network, etc.)" lspci -nnk
fi

run "MEMORY MODULE DETAILS" bash -c '
  if command -v dmidecode >/dev/null 2>&1; then
    sudo -n dmidecode --type memory 2>/dev/null ||
      echo "dmidecode unavailable or needs privileges; run: sudo dmidecode --type memory"
  else
    echo "dmidecode not installed"
  fi
'

run "STORAGE DEVICES (no filesystem contents)" lsblk -o NAME,SIZE,MODEL,TRAN,FSTYPE,ROTA
run "FILESYSTEM SPACE" df -hT

section "DISK HEALTH (SMART)"
if command -v smartctl >/dev/null 2>&1; then
  while read -r dev type; do
    [ -n "$dev" ] || continue
    echo "--- $dev ($type) ---" | tee -a "$OUT"
    if [ "$type" = "disk" ]; then
      sudo -n smartctl -a "$dev" 2>&1 |
        sed -E 's/^(Serial Number:).*/\1 [REDACTED]/I' |
        tee -a "$OUT" ||
        echo "SMART query unavailable; try: sudo smartctl -a $dev" | tee -a "$OUT"
    fi
  done < <(lsblk -dnpo NAME,TYPE 2>/dev/null)
else
  echo "smartctl not installed. On Fedora: sudo dnf install smartmontools" | tee -a "$OUT"
fi

section "BATTERY"
found_battery=0
for bat in /sys/class/power_supply/BAT*; do
  [ -e "$bat" ] || continue
  found_battery=1
  echo "--- $(basename "$bat") ---" | tee -a "$OUT"
  for field in manufacturer model_name status capacity cycle_count energy_now energy_full energy_full_design charge_full charge_full_design; do
    if [ -r "$bat/$field" ]; then
      printf '%s: %s\n' "$field" "$(cat "$bat/$field")" | tee -a "$OUT"
    fi
  done
done
[ "$found_battery" -eq 1 ] || echo "No battery information exposed by firmware/kernel." | tee -a "$OUT"

section "GRAPHICS AND DISPLAY"
if command -v lspci >/dev/null 2>&1; then
  lspci -nnk | grep -A3 -Ei 'VGA|3D|Display' | tee -a "$OUT" || true
fi
if command -v xrandr >/dev/null 2>&1; then
  xrandr --current 2>&1 | tee -a "$OUT" || true
else
  echo "xrandr unavailable (normal in some Wayland/live sessions)." | tee -a "$OUT"
fi

section "NETWORK ADAPTERS"
if command -v nmcli >/dev/null 2>&1; then
  nmcli -f DEVICE,TYPE,STATE,CONNECTION device status 2>&1 | tee -a "$OUT"
fi
if command -v rfkill >/dev/null 2>&1; then
  rfkill list 2>&1 | tee -a "$OUT"
fi

section "THERMAL SENSORS"
if command -v sensors >/dev/null 2>&1; then
  sensors 2>&1 | tee -a "$OUT"
else
  echo "lm_sensors not installed; temperature readings unavailable." | tee -a "$OUT"
fi

section "RECENT KERNEL HARDWARE WARNINGS (filtered)"
if command -v journalctl >/dev/null 2>&1; then
  sudo -n journalctl -k -b -p warning --no-pager -n 60 2>&1 |
    sed -E 's/[[:alnum:]_.+-]+@[[:alnum:]_.-]+/[USER]@ [HOST]/g' |
    tee -a "$OUT" ||
    echo "Kernel log requires privileges; try: sudo journalctl -k -b -p warning --no-pager -n 60" | tee -a "$OUT"
fi

section "END"
echo "Report saved to: $OUT" | tee -a "$OUT"
echo "This report cannot verify physical condition, keyboard keys, dead pixels, ports, speakers, webcam, or hinge condition."
