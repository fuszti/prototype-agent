# prototype-agent

A scheduled multi-agent system, driven by Claude Code (Max sub), that mines
Reddit for SaaS demand signals, tracks ideas in self-hosted **Plane.so**, ships
approved MVPs to **Coolify**, and drafts a GTM plan. Cross-run agent memory
lives in self-hosted **mem0**; observability via OTel → self-hosted
**Langfuse**.

> Detailed plan: see `/root/.claude/plans/i-want-to-build-resilient-fiddle.md`
> (planning artefact) and `CLAUDE.md` (the runtime contract).

## Architecture

```
Cron (on Coolify VPS) ──► claude -p (headless, Max sub)
                              │
                              ├──► subagents (.claude/agents/*.md)
                              │       scout, triage, market-research,
                              │       commenter, dev, gtm, monitor
                              │
                              ├──► MCP servers (config/mcp.json)
                              │       Reddit, Plane, mem0, GitHub, Coolify
                              │
                              └──► OTel → Langfuse (self-hosted on Coolify)
```

- **Plane** = per-idea state (issues + comments + custom fields).
- **mem0** = cross-run agent learnings (dedup, rubrics, tone, post-mortems).
- **MVPs** = separate GitHub repos, included as submodules under `mvps/`.

## Repo layout

```
.claude/
  settings.json                # OTel + permissions + hooks
  agents/                      # 7 subagent definitions
  commands/                    # /approve-comment, /promote-to-mvp, /digest
  hooks/post-tool-use.sh       # mirrors events into logs/
  skills/                      # vendored community skills (submodules)
config/
  subreddits.yml               # scout seed list
  plane.yml                    # workspace + state + custom-field IDs
  mem0.yml                     # namespaces and retention
  mcp.json                     # MCP server registry
scripts/
  run-{scout,triage,market-research,gtm,monitor}.sh
  halt.sh                      # kill-switch
  lib/claude-headless.sh       # 20m watchdog, RUN_ID, OTel env
infra/
  coolify/{plane,mem0,langfuse}.yaml
  crontab                      # checked-in schedule
mvps/                          # one git submodule per Approved idea
logs/runs/<date>/<agent>.log
```

## State machine (Plane)

`Scouted → Triaged → Researched → Approved → Building → Deployed → GTM → Archived`

- `Researched → Approved` is a **human gate**: run `/promote-to-mvp <id>`.
- `Researched` Reddit reply drafts only post after `/approve-comment <id>`.

## Bring-up checklist

1. **Provision a VPS** with Coolify, Docker, cron, and the Claude Code CLI
   (logged in to your Max account).
2. **Deploy infra services** in Coolify, in order:
   - `infra/coolify/plane.yaml` — set `PLANE_DOMAIN`, `PLANE_DB_PASSWORD`,
     `PLANE_SECRET_KEY`, `PLANE_MINIO_SECRET`.
   - `infra/coolify/mem0.yaml` — set `MEM0_DOMAIN`, `MEM0_DB_PASSWORD`,
     `MEM0_API_KEY`. After first boot:
     `docker exec mem0-ollama ollama pull nomic-embed-text`.
   - `infra/coolify/langfuse.yaml` — set `LANGFUSE_DOMAIN`,
     `LANGFUSE_DB_PASSWORD`, `LANGFUSE_NEXTAUTH_SECRET`, `LANGFUSE_SALT`.
3. **Plane setup:** create the workspace, the project, the workflow states
   matching `CLAUDE.md`, the custom fields, and a pinned "Ops" issue. Copy
   IDs into `config/plane.yml`.
4. **Secrets file:** write `/etc/prototype-agent/secrets.env` with
   `REDDIT_*`, `PLANE_API_*`, `MEM0_API_*`, `GITHUB_PERSONAL_ACCESS_TOKEN`,
   `COOLIFY_BASE_URL`, `COOLIFY_TOKEN`, `OTEL_EXPORTER_OTLP_ENDPOINT`,
   `ALERT_WEBHOOK_URL`. Mode `0600`, owned by the cron user.
5. **Vendor skills:**
   ```sh
   git submodule add https://github.com/coreyhaines31/marketingskills .claude/skills/marketing
   git submodule add https://github.com/awesome-skills/code-review-skill .claude/skills/code-review
   ```
6. **Smoke test** each agent by hand:
   ```sh
   PROJECT_DIR=/opt/prototype-agent ./scripts/run-scout.sh
   ```
   Tail `logs/runs/$(date +%F)/scout.log` and check Plane.
7. **Install cron:** `crontab infra/crontab`.

## Phase status

- [x] Phase 1 scaffold: agents, commands, configs, scripts, Coolify manifests.
- [ ] Phase 1 live: Plane/mem0/Langfuse deployed; first end-to-end
      `Scouted → Researched`.
- [ ] Phase 2: live MVP build + Coolify deploy via `/promote-to-mvp`.
- [ ] Phase 3: GTM weekly + monitor digests + alert webhooks.

## Kill-switch

`./scripts/halt.sh` disarms cron and kills any in-flight headless `claude`
processes. Restore with `crontab /tmp/prototype-agent.crontab.bak`.
