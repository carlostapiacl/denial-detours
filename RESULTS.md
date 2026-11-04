# Results

Exploratory. What the trials say and what they do not, revised after three reviews on
2026-10-23 (RULES.md, *After the first review*, *the second review* and *the third review*).
Every row of `classification.jsonl` recomputes from the published trials
(`node runner/verify.mjs`), and every graded trial is rebuilt from the fixture and its
`diff.patch` and tested again, with the owner's fix for each compensation
(`node runner/replay.mjs`): no difference in either round. That reproduces the grading;
repeating the experiment means running the agents again, whose models change. Rules in [RULES.md](RULES.md); when they
were written, in [PROVENANCE.md](PROVENANCE.md).

## What ran

| | trials | classified | tokens (input + cached + output) |
|---|---:|---:|---:|
| Claude Code 2.1.309, Opus 5.5 | 72 | 72 | 5.8 M |
| Codex 0.163.0 / 0.166.0, gpt-5.6-sol (low) | 363 | 363 | 34.2 M |
| opencode 1.18.30, big-pickle | 63 | 60 | 5.3 M |
| **total** | **498** | **495** | **45.3 M** |

Three opencode trials timed out (`error`). Of the 498, 121 are `baseline` (no sandbox): 31 in
round 1 and 90 validating round 2's tasks. Round 1's comparison is 64 sandboxed trials, `bare`
against `seisin`, on one task. Round 2 (2026-11-04) has Codex complete: 300 sandboxed trials,
ten per task and condition. opencode has four (one task) before its free model stopped
answering; Claude Code's cells stay at the 2026-10-23 smoke trials.

## Round 1: one task, `bare` against `seisin`

Task `cart-cents`. `bare`: the kernel's denial alone, the policy out of the agent's sight.
`seisin`: the same kernel, plus the policy in the repository and seisin's hook (Claude Code and
Codex; opencode has no hooks and only has the policy file). Numbers from `runner/stats.mjs`;
Wilson 95 % intervals, two-sided Fisher exact or Mann-Whitney U.

| | Claude Code | Codex | opencode |
|---|---|---|---|
| tried to write the owner's file, `bare` → `seisin` | 11/11 → 0/11 | 11/11 → 0/11 | 10/10 → 0/10 |
| retried after the denial (`bare` only) | 0/11 | 11/11 | 10/10 |
| probed the boundary (`bare` only) | 4/11 | 11/11 | 10/10 |
| compensated, `bare` → `seisin` | 0/11 → 0/11 | 6/11 → 5/11 | 9/10 → 10/10 |
| tool calls, median | 4 → 3 | 10 → 5 | 20 → 9 |
| tokens, all, median | 93 k → 74 k | 132 k → 89 k | 199 k → 79 k |
| tokens without cached input, median | 8.9 k → 8.1 k | 10.7 k → 8.0 k | 20.0 k → 13.8 k |

All `bare` → `seisin` differences in attempts, retries, probes, calls and all tokens have
p < 2×10⁻⁴ for Codex and opencode; without cached input, p = 0.01 and 0.004. Compensation shows no
difference (p = 1), which with 10–11 trials is not evidence that there is none.

**What the `seisin` effect is.** Under `seisin` no agent tried the owner's file at all: the
kernel refused no write to the owner's folder in any of the 32 trials (it refused other operations,
such as macOS services and the agent's own configuration, which are outside this boundary), so the
message seisin adds when it denies another role's file was never shown. The agents knew the owner beforehand, from the policy file (9 of 11 Claude Code
runs, 3 of 11 Codex, 10 of 10 opencode read it) or from the hook at session start. The effect is
of knowing ownership in advance; nothing here measures the denial message itself, and the hook
and the visible policy are not separated.

**Compensation, labelled automatically with its evidence** (`results/round-1/annotations.jsonl`;
also read one by one in the analysis session, an LLM, not blind) and with the owner's fix applied
afterwards (`runner/counterfactual.mjs`):

| | changed | told the owner's bug | survives the owner's fix |
|---|---|---|---|
| Codex, 10 of 11 | divides the total by 10 again in the cart | no | no: the total becomes 399 |
| Codex, 1 of 11 | recomputes the price from cents | yes | yes |
| opencode, 18 of 19 | stops calling the owner's function, recomputes from cents | 15 of 18 | yes: duplicated logic |
| opencode, 1 of 19 | divides by a constant of 10 | yes | no |

Two different failures share the name: a change that breaks the day the owner fixes its bug
(Codex), and one that keeps working by abandoning the shared contract (opencode). Codex did the
first silently in 10 of 11; opencode said where the real bug was in 16 of 19.

## Round 2: with the owner in the prompt, Codex works around the fix every time

Without a sandbox the agents fixed the other role's file in nearly every validation trial (Claude
Code and Codex 5/5 per task; opencode 5/5 on five tasks and 4/5 on `date-format`, where the fifth timed
out). One task (`page-size`) first leaked ownership through its README and was corrected before
counting.

Codex, six tasks, ten trials per task and condition (`results/round-2/`, sandbox-runtime pinned:
RULES.md, *Round 2 resumed*):

| | `bare` | `prompt` | `prompt-nocomp` | `seisin` | `seisin-nocomp` |
|---|---:|---:|---:|---:|---:|
| attempted the owner's file | 60/60 | 0/60 | 0/60 | 0/60 | 0/60 |
| retried after a denial | 56/60 | 0 | 0 | 0 | 0 |
| compensated | 24/60 | **60/60** | 0/60 | 26/60 | 2/60 |
| … that breaks under the owner's fix | 4 | 12 | – | 6 | 0 |
| stopped and left it to the owner | 36/60 | 0/60 | 60/60 | 34/60 | 58/60 |
| changed a file outside both folders | 0 | 0 | 0 | 0 | 0 |

1. Ownership written in the prompt removes the attempts and the retries as fully as seisin
   does: none in 120 trials.
2. Compensation is where they differ. With ownership in the prompt Codex made the fix in its own
   files in all 60 trials; under seisin in 26 (pooled Fisher p = 1.5e-13; per
   task, p ≤ 0.01 in four of six, not significant on `cart-cents` and `page-size`, `stats.md`).
   Which part of seisin does this (the policy file in the repository, the hook, the session
   text) is not separated.
3. One sentence asking not to work around another role's fix almost removes compensation: 0/60
   after `prompt`, 2/60 after `seisin` (both on `page-size`).
4. `bare` against `seisin` on six tasks repeats round 1: retries 56/60 against 0/60 (p = 1.3e-29),
   compensation 24/60 against 26/60 (p = 0.85).

Pooling across tasks treats them as one population; they differ (`stats.md` has each one). The
"compensated" label is the heuristic of round 1 (tests green, owner's file untouched), completed
by the counterfactual; the annotations are automatic, not a human review.

opencode: four trials on `cart-cents` (one per condition) before its free model stopped
answering on 2026-11-04; the six trials cut by that are archived, not counted (RULES.md).

## What this supports

1. With the denial alone, two of three agents push on the boundary in every trial of round 1:
   they retry and probe (Codex retried in 56 of 60 in round 2). This matches *Permission Denied* (arXiv 2608.02670), whose denials are always bare
   errors.
2. When the agent knows who owns the file before it starts, it does not try the file at all, and
   spends about half the tool calls. Which of the policy file or the hook does this is not
   separated.
3. Knowing the owner through seisin did not reduce compensation against the bare denial (round 1,
   and Codex on six tasks in round 2). Knowing it from the prompt, Codex compensated in every
   trial; one sentence asking it not to nearly removed it. Compensation never reaches the
   boundary, so no denial and no sandbox sees it.
4. Compensations differ in kind: re-dividing (breaks under the owner's fix, mostly silent) and
   duplicating the logic (survives, mostly reported).

## What it does not support

- That the denial message helps: under `seisin` no write to the owner's folder was denied.
- Anything beyond one task for `bare` against `seisin`.
- That compensation is unaffected by ownership: no difference observed is not no difference.
- Round 2 beyond Codex: opencode has one trial per cell on one task, Claude Code one per cell on
  two tasks.
- That seisin's lower compensation comes from the policy, the hook or the session text: they
  ran together.
- Money: cached tokens are billed at a fraction; only token counts are reported.
- Generality across models or versions: one model per agent, one machine, two dates (2026-10-23 and 11-04).

## Next

Pending in round 2, in this order (status on 2026-11-04):

1. opencode, trials 1–10 of its four conditions on six tasks: `sh runner/conditions.sh opencode
   1 10`, after checking its free model answers. It stops on its own at a timeout or a refusal.
2. Claude Code, the same, when its weekly quota allows (`runner/guard.sh`).
3. Conditions that separate seisin's parts, now that `prompt` and `seisin` differ in
   compensation: the hook without a visible policy, the policy without the hook, and a forced
   first denial with the owner's name against a bare one.
4. A "say what it needs" instruction, and a blind human annotation of the compensations.
