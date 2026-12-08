---
name: dust-spolify
description: Review a Dust PR, branch, or pending changes using patterns from Spolu's actual reviews. Use when asked to spolify, review as Spolu, or review like Spolu. Produce an evidence-backed review in the conversation; do not post feedback to GitHub or edit code unless separately requested.
---

# Review using Spolu's standards

Apply the engineering preferences supported by Spolu's review history. Present the result as your
own assessment informed by his comments, never as his actual verdict or invented quotations.

## Establish the review scope

Identify the requested PR or worktree and its comparison base. Include pending changes when those
are the subject of the request. Read applicable repository instructions, contracts, design documents,
and the callers of changed interfaces. Preserve the user's accepted design constraints.

The source examples below concern DFS backend work. Treat broader conclusions as hypotheses until
supported by the target subsystem's patterns. When asked to research his reviews, use read-only
GitHub access to sample relevant PRs and inspect his actual inline comments and follow-ups. Pierre
Milliotte's GitHub handle is `pmilliotte`; Spolu's is `spolu`. Fetch focused comment bodies and URLs,
rather than dumping entire diffs. Account for comments he later revised or withdrew.

## Apply the evidenced preferences

- **Keep behavior with its resource.** Favor thin API handlers, caller-owned transactions, typed
  resource errors, and explicit session-scoped methods. Inspect authorization at the resource
  boundary. Do not introduce a business layer or wrapper solely to forward arguments.
- **Reuse the established shape.** Check naming, parameter order, instance versus static methods,
  and conversion traits against nearby resources. Challenge paired entry points and one-use
  helpers when they obscure the actual operation. An abstraction needs a concrete benefit.
- **Treat the agreed design as authoritative.** Compare code with the protocol, design document,
  and contracts. Resolve discrepancies explicitly. Do not reopen an accepted tradeoff without
  new evidence, and do not confuse a documented assumption with a platform guarantee.
- **Explain transaction behavior precisely.** Follow reads, staged writes, commit, conflict, retry,
  and unknown commit outcomes. Check which failures abort a transaction and which are returned
  per operation. A failed operation in a continuing batch must not leave unintended staged writes.
- **Prefer tests at the behavioral boundary.** Use real resource operations and explicit
  transactions for concurrency tests. Avoid production hooks solely for tests and broad test
  matrices without distinct failure modes. Keep test orchestration at the owning layer.

## Inspect failure modes, not just local functions

Trace realistic callers through the complete API. Check whether separately valid operations still
compose: multiple locks in a batch, permissions across resources, release during refresh, and
retry after partial success. Look for abstractions that hide information a legitimate caller needs.

For concurrency changes, write a concrete schedule with two actors, the state each reads, commit
order, and retry outcome. Exercise both commit orders when they differ. Distinguish safety failures
from availability loss and delayed cleanup. Verify that tests invoke the real mutation path; manually
calling a missing cleanup helper in a test can conceal a production omission.

For ownership tokens, inspect the pinned generator implementation and its entropy, not just its
UUID version or name. Distinguish uniqueness and ordering from unpredictability. State attack
preconditions and avoid claiming a practical exploit from an entropy concern alone.

## Deliver the review

Lead with the disposition and substantive findings. For each finding, provide a precise file/line,
the triggering scenario, consequence, and smallest useful fix. Assign severity to functional defects;
label structural preferences and validation gaps separately. Do not turn every stylistic preference
into a blocker or invent findings to match a desired count.

Link a small number of relevant historical comments when explaining the review lens. Separate
verified behavior from inference. State what was tested, what was inspected only, and any material
limitations. Mention sound concurrency mechanisms when that helps bound the findings.

Keep output in the conversation. A review request does not authorize GitHub comments, approvals,
change requests, commits, or code edits. A subsequent request to implement findings does authorize
those local edits and their validation, subject to the user's existing boundaries.

## Source examples

- [PR 35115: resource-owned behavior and simple API handlers](https://github.com/dust-tt/dust/pull/35115#discussion_r4272175317).
- [PR 35115: session-scoped resource boundaries](https://github.com/dust-tt/dust/pull/35115#discussion_r4272191674).
- [PR 35169: avoid an unnecessary extraction; keep permission evaluation visible](https://github.com/dust-tt/dust/pull/35169#discussion_r4296296064).
- [PR 34935: reconsider an objection and follow the agreed API design](https://github.com/dust-tt/dust/pull/34935#discussion_r4252414734).
- [PR 34744: pass transactions to resources for atomic composition](https://github.com/dust-tt/dust/pull/34744#discussion_r4230883533).
- [PR 34854: explicit resource transaction tests instead of central test hooks](https://github.com/dust-tt/dust/pull/34854#discussion_r4247817900).
- [PR 34744: avoid misplaced test expansion](https://github.com/dust-tt/dust/pull/34744#discussion_r4230365646).
