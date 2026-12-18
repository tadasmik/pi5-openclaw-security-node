# Self-Hosted AI Security & Automation Node
**Stack:** Raspberry Pi 5 (8GB) · Raspberry Pi OS Lite (64-bit) · Node.js 24 · OpenClaw · Tailscale · UFW · systemd · Telegram

## Overview
An always-on, hardened edge node running the OpenClaw Gateway on a Raspberry Pi 5. Designed as a dual-use defensive homelab monitor (automated SSH log triage, host health alerting) and private study/coding assistant, built with least-privilege execution and zero exposed public ports.

## Architecture
```mermaid
flowchart LR
    TG[Telegram Bot] <-->|Outbound TLS| GW[OpenClaw Gateway\n127.0.0.1:18789]
    Admin[Admin Laptop] -->|SSH via Tailscale Mesh| Pi[Raspberry Pi 5\nUFW: Deny Incoming]
    subgraph Pi [Raspberry Pi 5 - Hardened Linux Host]
        GW -->|Read-Only Skills| Logs[systemd-journald & Host Metrics]
    end
```

## Key Security & Design Decisions
| Decision | Implementation | Rationale |
| :--- | :--- | :--- |
| **Zero Public Exposure** | Tailscale mesh VPN + UFW default-deny incoming | Eliminates port forwarding and internet-facing attack surface. |
| **Loopback-Only Gateway** | OpenClaw bound to `127.0.0.1`, managed via `systemd` | Prevents lateral access on the local LAN; auto-restarts on failure. |
| **Key-Only SSH** | `PasswordAuthentication no`, `PermitRootLogin no` | Neutralizes credential stuffing and SSH brute-force attacks. |
| **Least-Privilege Agent** | Dedicated non-root user in `systemd-journal` group; no broad shell | Limits blast radius if a prompt or skill misbehaves. |
| **SD Card Longevity** | Capped `journald` disk usage + log rotation | Prevents storage exhaustion and flash wear on 24/7 microSD operation. |

## Verification & Testing
- **Network Isolation:** Verified with `ss -tulpn` and `sudo ufw status verbose` *(add `assets/ufw-ss-proof.png`)*.
- **Detection Pipeline:** Simulated failed SSH logins from a LAN host; confirmed `journalctl` capture and Telegram alert delivery *(add `assets/telegram-alert.png`)*.

## Lessons Learned & Trade-offs
- *Document 2–3 real snags you hit during setup and how you resolved them.*

## Roadmap
- [ ] Phase 1: Headless OS, Node 24, OpenClaw `systemd` daemon
- [ ] Phase 2: Tailscale mesh, UFW lockdown, host health alerts
- [ ] Phase 3: Read-only SSH log triage → Telegram digest
- [ ] Phase 4: Pi-hole DNS visibility / macOS computer-control node
