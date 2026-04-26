---
description: Promote a Researched idea to MVP build & Coolify deploy. Usage: /promote-to-mvp <plane-issue-id>
argument-hint: <plane-issue-id>
---

You are promoting Plane issue **$1** to an MVP build.

1. Fetch the issue. Confirm state is `Researched`. Show me:
   - Title
   - Wedge (from market-research comment)
   - Complexity score
   - Source link
2. Ask me to confirm before continuing. Show the slug you would use
   (`mvp-<kebab-from-title>`).
3. After I confirm:
   - Move state to `Approved` via `mcp__plane__update_issue`.
   - Invoke the `@dev` subagent with the issue ID.
4. Stream the dev agent's progress. On completion, show me the live URL and
   the GitHub repo link.

If I want to abort mid-build, run `/halt`.
