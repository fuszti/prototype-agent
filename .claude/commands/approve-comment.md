---
description: Approve a commenter draft and post it to Reddit. Usage: /approve-comment <plane-issue-id>
argument-hint: <plane-issue-id>
---

You are approving the latest commenter draft on Plane issue **$1** for posting
to Reddit.

1. Fetch the issue via `mcp__plane__get_issue` and locate the most recent
   comment whose body starts with `[commenter @ ...] DRAFT:`.
2. Show me the draft text in a fenced block. Ask me to confirm or edit.
3. After I confirm:
   - Set env var `COMMENTER_MODE=post`.
   - Invoke the `@commenter` subagent with the issue ID.
4. Verify the subagent posted a `[commenter @ ...] POSTED: <permalink>`
   confirmation comment, and that the URL is reachable.

If I edited the draft, pass the edited text through and tell the commenter to
save the diff to mem0 `commenter:tone`.
