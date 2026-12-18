---
name: pr-description
description: Write, update or trim a pull request description. Lead with three plain bullets (problem size, change, gain), put deep dives in details blocks, and use backticks only for code names. Use when creating a PR, updating its body after a push, or when asked to trim, shorten or rewrite a PR description.
---

# pr-description

Goal: a reviewer reads three bullets and knows the problem size, the change and the gain; everything else is optional reading.

## Shape

- Sections from the repo template (Dust: Description, Tests, Risk, Deploy Plan). No footer, no "Generated with".
- Description opens with at most three bullets: the problem sized by one number, the change, the measured gain. One or two sentences each.
- Deep dives go below the bullets in `<details><summary>Topic</summary>` blocks: production stats, lab, edge cases, security analysis. One block per topic.
- Tests, Risk and Deploy Plan: two or three bullets each.
- Budget: about 600 words, details included. Over 800, cut.

## Text

- Backticks only for code identifiers, file names, flags and log messages to search. Never around numbers, units, percentages, PR numbers or prose words.
- `#` only before PR or issue numbers: GitHub turns `#1` into a link to PR 1. Write ranks as "number 1 query", "number 2 on US".
- Round to three significant figures (12.1%, 0.19 cores, 20.5k rows).
- One number per claim, the one that sizes it. Comparisons read "109 to 54 ms" or a single delta, not both.
- Define each mode, label and unit once, at first use, in one sentence above its table. No definitions block.
- Impersonal and terse. No investigation narrative, no em dash.

## Proof

- Every production claim links its source (pganalyze query or explain, Datadog). Put the link on the label (window, plan) instead of printing ids.
- Tables keep only the columns that back the bullets, four to eight. No secondary metrics in parentheses inside cells.
- Link plans instead of pasting EXPLAIN output; paste only local-lab plans that have no link, and only when they make a point.
- Edge cases: one bullet per behavior class (what happens, whether it logs). Leave formal proofs to the tests and say in Tests that breaking the change fails them.

## Cut on sight

- Definitions blocks, query ids and fingerprints in prose, arithmetic chains ("2,037 s over 3 h = 0.189 cores"), raw totals a rate already conveys.
- Pasted plans that duplicate a link, taxonomies of failure modes, test lists that restate every case, lists of linters run.

## Editing a live body

1. Fetch the live body with `gh pr view <n> --json body -q .body | tr -d '\r'` and save it.
2. Write the new body to a file.
3. Re-fetch and diff against the saved copy just before applying; if it changed, merge those edits first.
4. Apply with `gh pr edit <n> --body-file <file>`, then report word and backtick counts before and after.

## Example

`example.md` is dust-tt/dust#41570 after trimming (1,643 words and 786 backticks down to 600 and 12). Match its density.
