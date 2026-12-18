# Build & Hardening Log

## Phase 0: Hardware Assembly
- **Hardware:** Raspberry Pi 5 (8GB), active cooler, ABS case, 27W GaN PSU, 64GB A1 microSD.
- **Notes:** 

## Phase 1: Headless OS, Node 24 & OpenClaw
- **OS Image:** Raspberry Pi OS Lite (64-bit)
- **Verification Outputs:**
  - `uname -m`:
  - `node -v`:
  - `ss -tulpn`:

## Phase 2: Tailscale & Host Hardening (UFW / SSH)
- **Changes Made:**
- **Verification Outputs:**
  - `sudo ufw status verbose`:
  - `sshd -T | grep -E "passwordauthentication|permitrootlogin"`:

## Phase 3: Health Alerts & SSH Log Triage
- **Alert Trigger Test:**
- **Result:**

## Phase 4: Least-Privilege Refinement
- **Service User / Groups (`id <user>`):**
- **Restricted Skill Scope:**
