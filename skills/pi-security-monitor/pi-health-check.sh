#!/usr/bin/env bash
set -euo pipefail

DISK_WARN=80
TEMP_WARN=75

DISK_PCT=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
DISK_FREE=$(df -h / | awk 'NR==2 {print $4}')
TEMP_C=$(awk '{printf "%.1f", $1/1000}' /sys/class/thermal/thermal_zone0/temp)
TEMP_INT=${TEMP_C%.*}
UPTIME_STR=$(uptime -p)
LOAD_AVG=$(awk '{print $1, $2, $3}' /proc/loadavg)
FAILED_SYS=$(systemctl --failed --no-legend --no-pager | wc -l)
FAILED_USR=$(systemctl --user --failed --no-legend --no-pager | wc -l)
GW_STATE=$(systemctl --user is-active openclaw-gateway || true)

STATUS="OK"
ALERTS=()

if [ "$DISK_PCT" -ge "$DISK_WARN" ]; then
  STATUS="ALERT"
  ALERTS+=("Disk usage high: ${DISK_PCT}% (${DISK_FREE} free)")
fi
if [ "$TEMP_INT" -ge "$TEMP_WARN" ]; then
  STATUS="ALERT"
  ALERTS+=("CPU temp high: ${TEMP_C}C")
fi
if [ "$FAILED_SYS" -gt 0 ] || [ "$FAILED_USR" -gt 0 ]; then
  STATUS="ALERT"
  ALERTS+=("Failed systemd units: system=${FAILED_SYS}, user=${FAILED_USR}")
fi
if [ "$GW_STATE" != "active" ]; then
  STATUS="ALERT"
  ALERTS+=("openclaw-gateway state: ${GW_STATE}")
fi

echo "=== Pi 5 Health Check [${STATUS}] ==="
echo "Host: $(hostname) | Time: $(date '+%Y-%m-%d %H:%M %Z')"
echo "Uptime: ${UPTIME_STR} | Load: ${LOAD_AVG}"
echo "Disk (/): ${DISK_PCT}% used (${DISK_FREE} free)"
echo "CPU Temp: ${TEMP_C}C"
echo "Failed Services: system=${FAILED_SYS}, user=${FAILED_USR}"
echo "OpenClaw Gateway: ${GW_STATE}"

if [ "${#ALERTS[@]}" -gt 0 ]; then
  echo "--- ALERTS ---"
  printf ' - %s\n' "${ALERTS[@]}"
fi
