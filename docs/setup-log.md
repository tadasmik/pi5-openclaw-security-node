# Build & Hardening Log

## Phase 0: Hardware Assembly
- **Hardware:** Raspberry Pi 5 (8GB), active cooler, ABS case, 27W GaN PSU, 64GB A1 microSD.
- **Notes:** Assembled hardware; imaged 64GB microSD with Raspberry Pi OS Lite (64-bit).

## Phase 1: Headless OS, Node 24 & OpenClaw
- **OS Image:** Raspberry Pi OS Lite (64-bit), headless, Raspberry Pi Connect disabled, SSH key-only auth (`ed25519`) configured at imaging.
- **SD Card Protection:** Added `/etc/systemd/journald.conf.d/size.conf` (`SystemMaxUse=100M`, `MaxRetentionSec=14day`) — saved in `configs/journald-size.conf`.
- **Persistence:** Enabled `systemd` user lingering (`Linger=yes`) so the gateway survives SSH logout and reboots.
- **Verification Outputs:**
  - `uname -m`: `aarch64`
  - `node -v`: `v24.24.0`
  - `ss -tulpn`:

        tcp   LISTEN 0      511   127.0.0.1:18789   0.0.0.0:*   users:(("MainThread",pid=1450,fd=97))
        tcp   LISTEN 0      511       [::1]:18789      [::]:*   users:(("MainThread",pid=1450,fd=98))

  - `systemctl --user status openclaw-gateway --no-pager -l -n 0`:

        ● openclaw-gateway.service - OpenClaw Gateway
             Loaded: loaded (/home/openclaw-pi/.config/systemd/user/openclaw-gateway.service; enabled; preset: enabled)
             Active: active (running) since Fri 2026-12-18 00:06:04 CST
           Main PID: 1450 (MainThread)
             CGroup: /user.slice/user-1000.slice/user@1000.service/app.slice/openclaw-gateway.service
                     └─gateway
                       ├─1450 /usr/bin/node --max-old-space-size=4031 /usr/lib/node_modules/openclaw/dist/index.js gateway --port 18789
                       ├─1491 /usr/bin/node /usr/lib/node_modules/openclaw/dist/infra/directory-watch-host.worker.js 1450
                       └─1621 /usr/bin/node /usr/lib/node_modules/openclaw/dist/process/spawn-broker/worker.js

## Phase 2: Tailscale & Host Hardening (UFW / SSH)
- **Changes Made:**
  - Installed Tailscale and authenticated `openclaw-pi` onto private tailnet.
  - Configured UFW to default-deny all incoming traffic and allow SSH (`22/tcp`) exclusively over `tailscale0` (blocking LAN and public SSH).
  - Added `/etc/ssh/sshd_config.d/99-hardening.conf` disabling password auth, keyboard-interactive auth, root login, and X11 forwarding — saved in `configs/sshd-99-hardening.conf`.
- **Verification Outputs:**
  - `sudo ufw status verbose`:

        Status: active
        Logging: on (low)
        Default: deny (incoming), allow (outgoing), disabled (routed)
        New profiles: skip

        To                         Action      From
        --                         ------      ----
        22/tcp on tailscale0       ALLOW IN    Anywhere
        22/tcp (v6) on tailscale0  ALLOW IN    Anywhere (v6)

  - `sudo sshd -T` (key hardening directives):

        permitrootlogin no
        pubkeyauthentication yes
        passwordauthentication no
        kbdinteractiveauthentication no
        x11forwarding no

## Phase 3: Health Alerts & SSH Log Triage
- **Alert Trigger Test:**
- **Result:**

## Phase 4: Least-Privilege Refinement
- **Service User / Groups (`id <user>`):**
- **Restricted Skill Scope:**
