# pi5-openclaw-security-node

A hardened, 24/7 headless **Raspberry Pi 5 (8GB)** security monitoring and automation node running **OpenClaw** over a zero-public-exposure architecture. Built to demonstrate practical Linux host hardening, least-privilege service design, and automated SSH/system triage via Telegram.

## Architecture

    [MacBook Air] ──(Tailscale WireGuard / tailscale0)──> [Raspberry Pi 5: UFW Default-Deny]
                                                               │
                                                               ├── TCP 22 (SSH: ed25519 key-only, no root)
                                                               │
                                                               └── 127.0.0.1:18789 (Loopback-only)
                                                                     │
                                                               [OpenClaw Gateway (systemd + linger)]
                                                                     │
                                                                     ├── Read-Only Skill (pi-security-monitor)
                                                                     │     ├── pi-health-check.sh (disk, temp, uptime, units)
                                                                     │     └── ssh-log-triage.sh (journalctl via systemd-journal)
                                                                     │
                                                                     └── Outbound-Only Polling ──> [Telegram Bot (Admin Allowlist)]

## Security Controls Implemented

- **Zero Public Exposure:** No port forwarding or LAN-exposed services. UFW is set to default-deny incoming with SSH (`22/tcp`) restricted exclusively to `tailscale0`.
- **Loopback Service Binding:** OpenClaw Gateway (`Node v24.24.0`) binds strictly to `127.0.0.1:18789` and `[::1]:18789` under a persistent `systemd` user daemon (`Linger=yes`).
- **Hardened SSH Daemon:** Explicit drop-in (`/etc/ssh/sshd_config.d/99-hardening.conf`) disabling root login, password auth, keyboard-interactive auth, and X11 forwarding.
- **Least-Privilege Execution:** Confirmed zero `NOPASSWD` sudoers rules, trimmed service user from 18 default OS groups to 3 (`openclaw-pi`, `sudo`, `systemd-journal`), and locked credentials/keys to `700`/`600`.
- **Read-Only Alerting & SD Card Protection:** Scoped monitoring scripts run without `sudo` on a daily 8:00 AM CST Telegram digest; `journald` is capped at `100M` / `14day` to protect microSD endurance.

## Repository Structure

- `configs/` — Sanitized host hardening configs (`journald-size.conf`, `sshd-99-hardening.conf`)
- `skills/pi-security-monitor/` — Read-only host health & SSH log triage scripts + OpenClaw `SKILL.md`
- `docs/setup-log.md` — Full phase-by-phase build log with verified command outputs

## Roadmap

- [x] Phase 0: Hardware Assembly (Raspberry Pi 5 8GB, active cooling, 64GB microSD)
- [x] Phase 1: Headless OS, Node 24, OpenClaw `systemd` daemon & loopback binding
- [x] Phase 2: Tailscale mesh VPN, UFW lockdown (`tailscale0` only) & SSH hardening
- [x] Phase 3: Read-only health alerts, SSH log triage skill & daily Telegram digest
- [x] Phase 4: Least-privilege audit (group trimming, `700`/`600` perms, zero `NOPASSWD`)
- [x] Phase 5: Built pi5-command-center(https://github.com/tadasmik/pi5-command-center) on top of this node for live charts, file integrity checks, Docker QA sandboxing, and automated daily alerts.
