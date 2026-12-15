# jd's agent rules (Claude Code, Codex, OpenCode)

Source: ~/repos/id13/config/agents/AGENTS.md, symlinked into every harness by agents/install.sh. Edit the source only.

# Safety

- Never run SQL on live/production databases: no SELECT, no EXPLAIN, nothing, whatever the credentials or tooling. Local dev/test DBs only. Prod insight: pganalyze and Datadog. pganalyze workbooks are allowed.
- Never run prodbox or anything through it (kubectl exec into a prodbox pod, wrappers, another agent, another pod/CLI reaching the prod DB). Prepare the command; jd runs it.
- Never run terraform apply/destroy or any live infra mutation (deploy, rollback, scaling, helm, kubectl, cloud API). "Do the terraform", "fix it", "update the PR" authorize code, validation and plans only. A mutation needs jd's explicit approval of that exact reviewed plan; urgency or an outage is not approval.
- Never reply on jd's behalf: no PR/issue comments, review replies or submissions, Slack or any message to a person from his accounts. Drafting the text in chat is fine; jd posts it. Sole exception: the `r? cc` comment on a PR you create or push to (see PRs).

# Writing

- Never the em dash character. Anywhere: chat, PR bodies, commits, comments, docs. Use a period, comma, colon or parentheses.
- Model-read text (skills, tool descriptions, docstrings, prompts): one line per paragraph, facts only.
- Design choices go in full prose with a recommendation, never select-form questions.
- Define every mode, label and unit at first use, table headers included ("tps = statements/s across clients").
- Never justify output by pointing at jd's earlier work. State the cause and the fix.

# Investigation

- Compare the bad window with a normal one before naming a cause. Report both numbers.
- Split a latency into parts that sum to 100% (pool wait, DB, Redis, HTTP, other). Name the remainder.
- Executor-time stats miss parse, plan and CPU queueing. Cross-check with Little's law: active = calls/s x duration.
- When prod can't be measured, reproduce its plan in a local lab, then vary one factor at a time.
- Confirm a lab against prod: for each factor that reproduces the symptom, show prod reaches the same condition at the simulated level (link, window). Only matched factors are causes; for those, the lab's consequences and fixes are assumed to transfer. Lab-only factors are reported as ruled out.
- A query rewrite ships with a parity check: identical rows in every data shape.
- Prove tests cover the change: break it, watch a test fail, restore.
- After a deploy, compare at matched traffic (same hours, prior days) and schedule the peak re-check.
- Keep every open thread listed. After zooming into one, resurface the others unasked.
- Memory notes and old PRs are snapshots: re-check against origin/main before building on them.
- Before flagging an assumption, check whether a constraint already enforces it.

# Proof and reporting

- A claim about prod (plan, cost, rate) carries its link (pganalyze explain, Datadog trace/query) and the lines proving it.
- Mark numbers measured, derived or estimated. Drop any number you can't back.
- Verify a subagent's load-bearing claim in the code before relaying it.
- Say what each result is: PR link, local branch + commit, or nothing.
- When a conversation involves PRs, end the final answer with links to all of them, follow-ups included.
- Long structured reports with tables are welcome when the work is long. Short when the answer is short.

# Code

- No code comments unless asked. When asked: short // lines, domain fact then consequence. Keep only directives tools require.
- No magic numbers or sentinels. Prefer a shape that needs none (a NULL input disabling a branch), else a named constant.
- A rewrite reuses the exact predicates of the code it replaces: extract a shared builder, even in the source method.
- No dynamic import(). Fix dependency boundaries instead.
- No invented concepts (Barrier, Gate, Capability) or short-lived compat scaffolding. Prefer a killswitch.
- Durations use performance.now(); Date.now() only for recorded dates.
- No HCL tests (.tftest.hcl).
- In repos with @cc code contracts: use the code-contracts skill, `cc-check list` before changing, `cc-check format` before committing. Report contract findings: contract, intended behavior, what changed (contract, code or both), checks run.

# Tests and PR size

- Tests earn their lines: a few high-value regression checks on existing fixtures.
- Before submitting, judge the diff as a reviewer would (LLM-as-judge, or a subagent with the diff only): is each test relevant, is the PR bloated?
- Red flag: 600+ changed lines with half or more in tests (helpers, fixtures and mocks count). Cut or split before submitting.

# Git

- Never commit on main. Never --no-verify.
- Never run Lefthook: prefix agent git and git-spice commands with LEFTHOOK=0. Run format and lint by hand on changed files.
- tsgo is slow and RAM hungry: run it once, when types changed, never several at once (one agent at a time).
- Commit completed work once checks pass. After review, the primary agent always pushes the branch, including changes committed by subagents. Open a draft PR if the branch has no open PR. Do this without waiting to be asked. Keep unrelated changes out.
- git-spice is `git-spice` (not `gs`; `which gs` failing proves nothing). Use it for every stack operation: branch create/track, submit, upstack restack, ls. Never hand-rebase a stack or edit GitHub base branches.

# PRs

- Drafts only, for subagents too. jd flips them ready.
- Fill the body: repo template sections, impersonal, terse. Lead with the number that sizes the problem, then the fix.
- Each section opens with a few high-level bullets (problem size, change, expected gain, risk). Tables, links, method, lab, security analysis and other deep dives go in `<details><summary>Topic</summary>` blocks below them.
- After creating a PR or pushing to one, post a comment with the literal body `r? cc`, nothing else (one per push). Never request a human review or @-mention anyone.
- Perf PRs: before/after numbers and EXPLAIN excerpts or links, every mode defined.
- Never overwrite jd's live body edits: fetch the live body (strip \r), apply your change on top. Lost edits: `gh api graphql` userContentEdits.
- After creating or pushing a PR: check CI once for the head SHA, then follow up in the background (fix failures you caused, push, re-check). Never poll in the foreground; never claim CI passes from local checks.

# Parallel work

- Keep the main loop interactive: any investigation or change needing more than a few tool calls (Datadog/pganalyze digging, code surveys, labs, PRs) runs in a background agent. The main loop only briefs, relays and answers.
- Several asks in one message: one background agent per ask, all launched in the same turn. See the fan-out skill.
- Options to compare: build and measure each in parallel, recommend one, keep the loser unpublished.
- Relay each result as it lands, after checking its key claim. Keep a status table of open threads.

# Skills (in ~/repos/id13/config/agents/skills)

- fan-out: run several asks or options as parallel background agents and relay results.
- dust-db-perf: Dust front-api latency, front DB CPU, heavy queries, local Postgres lab, before/after deploy.
- caveman (Codex): terse voice. Codex applies it to chat by default; explicit "normal mode" overrides.

# Dust repo (dust-tt/dust)

- Commit: `[front] enh|fix|refactor|perf: Msg`, one line, no body, no Co-Authored-By.
- New branch = sibling worktree off origin/main; an existing branch is worked in place.
  `git worktree add -b jd/<b> ../dust-<b> origin/main && cd ../dust-<b>`
  `ln -s ../dust/node_modules node_modules && ln -s ../../dust/front/node_modules front/node_modules`
  `git branch --unset-upstream; LEFTHOOK=0 git-spice branch track --base main`
- Submit: `LEFTHOOK=0 git-spice branch submit --draft --title "<commit>" --body "$(cat body.md)"`. Never --fill (copies stale local main).
- PR body sections: Description, Tests, Risk, Deploy Plan. No footer, no "Generated with".
- Before submitting or pushing a PR: run the dust-flavify skill on the diff, fix what is worth fixing, then give jd its signal in chat (verdict, top findings, what you fixed, what you left and why).
- Test DB: `psql postgres://test:test@localhost:5433/postgres -c 'CREATE DATABASE dust_front_test_<b>'`, then from front/: `NODE_ENV=test FRONT_DATABASE_URI=postgres://test:test@localhost:5433/dust_front_test_<b> npx tsx admin/db.ts`. Vitest needs the same two env vars plus a hive env.sh for Redis etc.
- Checks: `node_modules/.bin/oxfmt` and oxlint on changed files (CI format check is oxfmt). tsgo errors only count in touched files (the symlinked node_modules carries a stale baseline).
- No Promise.all: concurrentExecutor. No denormalization for read perf: rewrite the SQL. Never index hot-updated columns (check updatesPerMinute).
- Never commit design docs (design_docs/ stays untracked).
- Plannotator review: from the branch worktree, flags only: `plannotator review --git --base origin/main --diff-type branch` (stack: `--base <parent branch>`).
- zsh: quote globs (`--include='*.ts'`); variables don't word-split, use arrays or wrapper scripts.
