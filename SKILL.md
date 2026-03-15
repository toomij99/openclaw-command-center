---
name: command-center
version: 1.1.0
description: Mission control dashboard for OpenClaw - real-time session monitoring, LLM usage tracking, cost intelligence, and system vitals. View all your AI agents in one place.
metadata:
  openclaw:
    requires:
      node: ">=20"
    install:
      - id: start
        kind: shell
        command: "node lib/server.js"
        label: "Start Command Center (http://localhost:3333)"
---

# OpenClaw Command Center

Mission control for your AI workforce.

## Quick Start

```bash
npx clawhub@latest install command-center
cd skills/command-center
node lib/server.js
```

Dashboard runs at **http://localhost:3333**

Or install with the one-line installer:

```bash
curl -fsSL https://raw.githubusercontent.com/jontsai/openclaw-command-center/main/install.sh | bash
```

## Features

- **Session Monitoring** — Real-time view of all AI sessions with live updates via SSE
- **LLM Fuel Gauges** — Track Claude, Codex, and other model usage and quotas
- **System Vitals** — CPU, Memory, Disk, Temperature (iStatMenus-style)
- **Cron Jobs** — View and manage scheduled tasks
- **Cerebro Topics** — Automatic conversation topic organization
- **Cost Tracking** — Per-session costs, daily/weekly projections, savings estimates
- **Privacy Controls** — Hide sensitive topics, sessions, or hostname for demos
- **Tool Control Center** — Status, metrics, and controls for Opencode, Openclaw, and Claude CLI
- **Operators** — Auto-detected users from Slack, Telegram, Discord sessions
- **i18n** — English and Simplified Chinese (简体中文)

## Requirements

- Node.js ≥ 20.0.0
- OpenClaw (for session/cron data)

## Configuration

The dashboard auto-detects your OpenClaw workspace. Set `OPENCLAW_WORKSPACE` to override.

Copy `config/dashboard.example.json` → `config/dashboard.json` to customize.

### Authentication

| Mode         | Use Case                    | How to Enable                                      |
| ------------ | --------------------------- | -------------------------------------------------- |
| `none`       | Local development (default) | Default                                            |
| `token`      | Remote access               | `DASHBOARD_AUTH_MODE=token DASHBOARD_TOKEN=secret` |
| `tailscale`  | Team VPN                    | `DASHBOARD_AUTH_MODE=tailscale`                    |
| `cloudflare` | Cloudflare Access           | `DASHBOARD_AUTH_MODE=cloudflare`                   |
| `allowlist`  | IP-based                    | `DASHBOARD_AUTH_MODE=allowlist`                    |

```bash
DASHBOARD_AUTH_MODE=tailscale node lib/server.js
```

## API Reference

| Method | Endpoint                        | Description                        |
| ------ | ------------------------------- | ---------------------------------- |
| GET    | `/api/state`                    | Unified dashboard state (all data) |
| GET    | `/api/events`                   | SSE stream for real-time updates   |
| GET    | `/api/health`                   | Health check                       |
| GET    | `/api/sessions`                 | Paginated session list             |
| GET    | `/api/session?key=<key>`        | Single session detail              |
| GET    | `/api/cron`                     | Cron jobs                          |
| GET    | `/api/vitals`                   | System vitals                      |
| GET    | `/api/capacity`                 | Session capacity                   |
| GET    | `/api/memory`                   | Memory file stats                  |
| GET    | `/api/cerebro`                  | Cerebro topics                     |
| POST   | `/api/cerebro/topic/:id/status` | Update topic status                |
| GET    | `/api/operators`                | Operator list with session stats   |
| POST   | `/api/operators`                | Add/update operator                |
| GET    | `/api/agents`                   | Agent metrics                      |
| GET    | `/api/llm-usage`                | LLM quota usage                    |
| GET    | `/api/routing-stats`            | Task routing statistics            |
| GET    | `/api/cost-breakdown`           | Cost breakdown (24h)               |
| GET    | `/api/subagents`                | Active sub-agents                  |
| POST   | `/api/action`                   | Execute a quick action             |
| GET    | `/api/tools`                    | Tool Control Center status         |
| POST   | `/api/tools/action`             | Execute a tool action              |
| GET    | `/api/privacy`                  | Privacy settings                   |
| POST   | `/api/privacy`                  | Update privacy settings            |
| GET    | `/api/whoami`                   | Current auth user                  |
| GET    | `/api/jobs/*`                   | Jobs framework (see lib/jobs.js)   |

## Links

- [GitHub](https://github.com/jontsai/openclaw-command-center)
- [ClawHub](https://www.clawhub.ai/jontsai/command-center)
- [Documentation](https://github.com/jontsai/openclaw-command-center#readme)
