---
name: fan-out
description: Run several independent asks, levers or options at once with background agents, then relay verified results as they land. Use when one message holds more than one ask ("do 1, 3 and 4", "evaluate each in //", "in // fix X", "try (a) and (b)"), or when comparing implementation options.
---

# fan-out

1. Split: one background agent per ask. Each option to compare gets its own agent; the loser is never published.
2. Shared rules: write one rules file in the scratchpad (worktree recipe, test DB, checks, commit and PR format, hard rules) and point every brief at it. Briefs then carry session facts only.
3. Brief (the agent knows nothing else):
   - Goal in one sentence.
   - Inputs: ids, fingerprints, trace ids, file:line, windows (UTC), ports of local labs.
   - What is already known or ruled out, with numbers; tell it to verify, not copy.
   - Numbered questions or steps.
   - Deliverable: draft PR (branch name, body spec) or report. Say "no PR" when it is a trial.
   - Report shape: numbers with sources, estimates marked, artifact stated (PR link, local branch + commit, or none).
4. Launch all agents in one turn. Tell the user in one table what each answers and what it produces.
5. On each return:
   - Check its load-bearing claim in the code or data before relaying.
   - Relay in a few lines: result, numbers, artifact, open decision.
   - Keep a status table of every thread; resurface open decisions.
6. Close: status table, open decisions in prose with a recommendation, links to all PRs.

Pitfalls:
- git-spice lock contention between agents: retry after a few seconds.
- Several agents running tsgo at once exhausts RAM: tell agents to run it once, scoped.
- Agents briefed from memory copy stale patterns: name the source of truth on origin/main.
- Two PRs editing the same file in parallel can each pass CI and break main once both merge: re-check the second against fresh main before it merges.
