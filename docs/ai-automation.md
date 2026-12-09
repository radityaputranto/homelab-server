# AI & Automation — radityaserver

## Hermes Agent (CLI)
- **Config:** `/root/.hermes/config.yaml`
- **Model:** `hermes-combo` (custom provider)
- **Provider:** `custom` → `http://127.0.0.1:20128/v1` (9router)
- **Profile:** `default` (`~/.hermes/profiles/default/`)
- **Skills:** `autonomous-ai-agents`, `creative`, `email`, `media`, `note-taking`, `productivity`, `research`, `social-media`, `software-development`, `web`
- **No restart policy:** Agent session preserved across tasks

## 9router AI Gateway
- **Binary:** `/usr/local/bin/9router`
- **Port:** 20128 (`/v1` OpenAI-compatible)
- **Service:** `9router.service` (systemd)
- **Models:** 58 available
  - Cloudflare: `cf/...`
  - Nvidia: `nvidia/deepseek-ai/deepseek-v4-flash`, `nvidia/nemotron-3.5-bolt-e4b`
  - OctoMetrics: `oc/nemotron-3.5-lightning-free`, `oc/flint-40b-free`
  - Mee.Future: `mmf/mimo-auto`
- **Used by:** Hermes agent, Hermes3D (via adapter)

## Hermes API Server
- **Port:** 8642 (`/v1` OpenAI-compatible)
- **Service:** `hermes-serve.service` (systemd)
- **Auth:** `HERMES_DASHBOARD_SESSION_TOKEN` (from `/root/.hermes/.env`)
- **Purpose:** Backend for hermes-adapter

## Hermes Adapter (WS Gateway)
- **Port:** 18789 (WebSocket)
- **Source:** `/opt/data/hermes3d/server/hermes-gateway-adapter.js`
- **Env:** `HERMES_API_URL=http://127.0.0.1:8642`, `HERMES_MODEL=hermes-combo`
- **Protocol:** Hermes3D gateway protocol (connect.challenge → connect → hello-ok)
- **Used by:** Hermes3D Studio (port 3000) via Studio proxy

## Hermes3D Virtual Office
- **Source:** `/opt/data/hermes3d/` (commit `beb7629`)
- **Docker:** `hermes3d:latest` (multi-stage, Node 20 alpine)
- **Port:** 3000 (host network)
- **Auth:** Cookie `studio_access` = 64-char hex token
- **Gateway:** `ws://127.0.0.1:18789` (adapter) via Studio proxy `/api/gateway/ws`
- **Public:** `https://radityaserver.tail33e23f.ts.net/office` (Tailscale HTTPS)
- **Features:** 3D/2D office, multi-agent monitoring, chat, agent cards

## Antigravity CLI
- **Binary:** `/root/.local/bin/agy` (v1.1.28)
- **Model:** Gemini 3.7 Flash (Medium)
- **Config:** `~/.gemini/antigravity-cli/settings.json`
- **Workspaces:** `/root`, `/home/raditya`
- **Status:** Quota exhausted (429 RESOURCE_EXHAUSTED, reset ~6 days)

## n8n Workflow Automation
- **URL:** `https://n8n.raditya.biz.id` (Cloudflare Tunnel)
- **Port:** 5678 (internal)
- **DB:** Postgres (db-n8n)
- **Timezone:** Asia/Jakarta
- **Webhook:** `https://n8n.raditya.biz.id/`
- **Status:** Running, 0 workflows, 1 user

## Cron Automation (Hermes)
- **Scheduler:** Built-in Hermes cron (`/root/.hermes/cron/`)
- **Jobs file:** `jobs.json` (currently empty)
- **History:** `executions.db` (SQLite)
- **Status:** 0 active jobs
- **Note:** `cronjob_manage` unavailable in cron session → stop via `[SILENT]` marker

## Model Usage
| Task | Model | Provider |
|------|-------|----------|
| Chat (this) | `hermes-combo` | 9router (custom) |
| Code/analysis | `hermes-combo` | 9router |
| Antigravity | Gemini 3.7 Flash | Google |
| n8n | — | — |

## Flow: Hermes3D → Agent
```
Browser → Tailscale HTTPS (443)
       → Hermes3D Studio (3000) + cookie auth
       → Studio Proxy (/api/gateway/ws)
       → Hermes Adapter (18789, WS)
       → Hermes API Server (8642, REST)
       → 9router (20128, 58 models)
       → Hermes Agent (hermes-combo)
```
