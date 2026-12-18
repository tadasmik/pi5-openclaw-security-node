---
name: pi-security-monitor
description: Read-only Raspberry Pi 5 host health check and SSH authentication log triage.
---

# Pi Security Monitor (Read-Only)

Use these local read-only scripts when asked for system health, host status, or SSH log triage:

1. **System Health Check:** Run `/home/openclaw-pi/bin/pi-health-check.sh`
   - Reports disk usage, CPU temperature, uptime, load average, failed systemd units, and OpenClaw gateway status.
   - Escalate clearly if status is `[ALERT]`.

2. **SSH Log Triage:** Run `/home/openclaw-pi/bin/ssh-log-triage.sh`
   - Summarizes accepted publickey logins and any failed or invalid SSH auth attempts over the last 24 hours.
   - Flag any unexpected source IPs or failed attempts with a brief triage recommendation.

## Guardrails
- Strictly read-only. Never run `sudo`, modify firewall/SSH configs, or restart services without explicit user approval.
