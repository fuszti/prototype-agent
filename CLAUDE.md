# prototype-agent — project contract

This repository orchestrates a scheduled multi-agent system that mines Reddit for
SaaS demand signals, tracks ideas in self-hosted Plane.so, and ships approved MVPs
to Coolify. Every agent is a Claude Code subagent invoked headlessly via cron.

## Source-of-truth split

- **Plane** is the only source of truth for *per-idea* state — title, evidence,
  scores, status, and the inter-agent comment thread.
- **mem0** is the only source of truth for *cross-run agent memory* — dedup keys,
  rubrics, tone patterns, post-mortems. Never put idea-specific facts in mem0.
- **Git** holds the orchestrator (this repo) and per-MVP code (separate repos
  under `mvps/<slug>/` as submodules).

If a fact is "about an idea", it goes in a Plane comment. If a fact is "what an
agent learned", it goes in mem0.

## Agent contract

Every comment an agent writes on a Plane issue starts with the prefix:

```
[<agent> @ <run-id>] <body>
```

`run-id` is supplied as the `RUN_ID` env var by `scripts/lib/claude-headless.sh`.

Every mem0 write includes metadata `{agent, run_id, namespace}` so traces in
Langfuse can be cross-referenced.

## Plane state machine

`Scouted → Triaged → Researched → Approved → Building → Deployed → GTM → Archived`

Allowed transitions per agent:
- `scout`: creates issues in `Scouted`
- `triage`: `Scouted → Triaged | Archived`
- `market-research`: `Triaged → Researched`
- *(human approval)*: `Researched → Approved`
- `dev`: `Approved → Building → Deployed`
- `gtm`: `Deployed → GTM`
- `monitor`: any → `Archived` (on cleanup)

Agents must refuse to act on issues outside their allowed states.

## mem0 namespaces

| Namespace | Owner agents |
|---|---|
| `scout:seen` | scout |
| `triage:rubric` | triage, monitor |
| `research:topics` | market-research, gtm |
| `commenter:tone` | commenter |
| `dev:lessons` | dev |
| `gtm:winning-angles` | gtm, monitor |
| `monitor:thresholds` | monitor |
| `shared:glossary` | any |

## Permission gates

- The **commenter** agent never posts to Reddit autonomously. It drafts a comment
  on the Plane issue. A human runs `/approve-comment <issue>` to authorise the
  posting; only then does the commenter call the Reddit-write MCP.
- The **dev** agent never deploys autonomously. A human runs
  `/promote-to-mvp <issue>` after reviewing the research.

These gates are enforced by `.claude/settings.json` permissions: Reddit-write
and Coolify-deploy tools are **not** in `acceptEdits`.

## Failure handling

- Headless invocations have a 20-minute watchdog (`scripts/lib/claude-headless.sh`).
- On any tool error, the agent logs to `logs/runs/<date>/<agent>.log` and exits
  non-zero so cron's MAILTO surfaces it.
- The `monitor` agent runs every 30 minutes and posts a digest to a pinned
  "Ops" Plane issue.
