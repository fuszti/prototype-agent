---
description: On-demand summary of the idea funnel and agent health.
---

Produce a concise status report:

1. List counts of Plane issues per state (Scouted, Triaged, Researched,
   Approved, Building, Deployed, GTM, Archived).
2. List the top 5 issues by `score` that are still `Researched` (i.e.
   awaiting promotion).
3. List MVPs deployed in the last 7 days with their `mvp_url`.
4. Summarise agent runs in the last 24h: counts and any errors from
   `logs/runs/<today>/*.log`.
5. Pull the latest Ops digest from the pinned Plane Ops issue and show its
   most recent comment.

Keep the report under 400 words. Markdown tables where useful.
