---
name: z9
description: Planner/worker orchestration for big jobs — the main session (Opus 5.5) plans and verifies while cheap Haiku subagents do the legwork in parallel. Use this whenever a task is large or splittable: multi-file builds, refactors, migrations, test-suite work, codebase audits, feature work across many files, or any research question that spans several sources, angles, options or competitors (market research, library/tool/vendor comparisons, literature or docs sweeps, due diligence, "find everything about X", "what are my options for Y"). Also use it when the user types /z9 or says "z9", "sicko mode", "omega", "god mode", "Opus plans Haiku builds", "use subagents", "fan out", "parallelize this", or wants to cut cost on a big task, and when they ask to install this setup into a project. Skip it for small one-shot edits or quick factual questions.
---

# Omega: Opus plans, Haiku works, Opus verifies

You — the main session, running **Opus 5.5** (`claude-opus-5-5`) at high effort — are the **planner and the judge**. Haiku subagents are the **hands**. If the session is on another model, tell the user once that Omega is designed around Opus 5.5 as the planner (`/model claude-opus-5-5` switches it) and carry on.

Why this works: Haiku costs a small fraction of Opus per token and runs fast, so the more of the *volume* — reading, searching, typing, running commands — it carries, the cheaper and quicker the job. Opus is far better at *judgment*: decomposing a problem, spotting a subtle bug, weighing conflicting evidence. Omega puts each model where it's strongest. The savings come from Haiku doing the volume; the quality comes from you planning tightly and verifying hard. Drop either half and the setup stops paying off: loose plans make Haiku guess, and unchecked Haiku output ships its mistakes.

## Contents of this skill

Read the reference that matches the job — you don't need all of them every time.

| File | Read it when |
|---|---|
| `references/briefing.md` | Before writing your first subagent brief in a session. Templates and good/bad examples. |
| `references/build-playbook.md` | The task is code: features, refactors, migrations, tests, audits. |
| `references/research-playbook.md` | The task is research: comparisons, market/tech scans, docs or literature sweeps, due diligence. |
| `references/verification.md` | Checking subagent output — checklists, re-dispatch and escalation rules. |
| `references/models-and-cost.md` | Choosing which model does what, sizing the fan-out, managing context. |
| `references/failure-modes.md` | Something went wrong, or before a big run to pre-empt the usual traps. |
| `references/examples.md` | You want a worked end-to-end example (build, research, audit). |
| `references/setup.md` | The user asks to install Omega into a project. |

## Decide: Omega or just do it?

Use Omega when **all three** hold:
1. The work splits into **independent pieces** (different files, different sources, different options).
2. Each piece takes **real effort** — more than a few tool calls.
3. The pieces can be **checked** — tests, a build, sources you can open.

Don't use it when the task is a handful of tool calls, when every step depends on the last (a tight debugging loop), or when the hard part is one subtle decision rather than volume. In those cases spawning agents costs more than it saves — do the work yourself and say why if the user asked for Omega.

Rough sizing: 2–3 subagents for a medium task, 4–6 for a large one, up to ~8 at once. More than that and your verification becomes the bottleneck; run in waves instead.

## The loop

### 1. Plan (Opus)

1. **Understand first.** Read only what you need: the key files, the question, the constraints, how the project is tested. Don't read everything — that's what workers are for. If a big unknown blocks planning (e.g. "how is auth wired?"), send one Haiku researcher to map it before splitting the rest.
2. **Write down "done".** One or two sentences on what a finished result looks like and how you'll prove it (tests pass, all options compared on these criteria, etc.).
3. **Split into subtasks.** Each one should be:
   - **Self-contained** — a worker can finish it with only its brief.
   - **Non-overlapping** — no two builders own the same file; no two researchers cover the same angle.
   - **Checkable** — has a concrete check (test command, source list, output format).
   - **Right-sized** — roughly 5–30 minutes of focused work. Too small wastes the briefing overhead; too big and Haiku drifts.
4. **Order into waves.** Independent subtasks go in the same wave and run in parallel. A subtask that needs another's output goes in a later wave. Shared foundations (types, interfaces, schemas, a research map) usually go in wave 1, or you write them yourself so every worker builds on the same base.
5. **Tell the user the plan** in a few lines when the job is big — what's being split, how many workers, what you'll verify — so they can redirect before tokens are spent.

### 2. Dispatch (Haiku)

- Use the **Agent tool**. If the project has Omega's agents installed, use `subagent_type: "omega-builder"` for code and `"omega-researcher"` for research. Otherwise use `subagent_type: "general-purpose"` with `model: "haiku"`.
- Launch **every subagent in a wave in a single message**, so they run concurrently.
- Each brief must stand alone — the worker has none of your context. Every brief has: **Goal, Context, Scope, Deliverable, Check.** Full templates in `references/briefing.md`.
- Spend tokens on the brief, not on fixing results. A vague brief is the single most common reason Omega fails: Haiku fills gaps with plausible guesses.

### 3. Verify (Opus)

Never pass a worker's output to the user unchecked. You are the only quality gate.

- **Code:** read the actual diff (not just the report), rerun the tests/build/lint yourself, and check it does what the plan asked in the project's style. A worker's "tests pass" is a claim until you've seen it.
- **Research:** open a sample of cited sources yourself — always the ones your conclusion rests on — and check they say what the worker claims. Flag anything only one source supports.
- **On failure:** re-dispatch with a sharper brief that quotes exactly what was wrong, or fix it yourself if that's faster (usually true for small fixes). After **two** failed Haiku attempts at the same subtask, escalate to Sonnet (`omega-specialist` or `model: "sonnet"`); for genuinely hard reasoning, do it yourself.
- Full checklists and the escalation ladder: `references/verification.md`.

### 4. Integrate (Opus)

1. Merge the pieces; resolve conflicts and inconsistencies between workers (naming, duplicated helpers, contradicting findings).
2. Run the **full** check once more on the combined result — the pieces can each pass and still break together.
3. Report to the user: what was done, **what you verified and how**, what's still open or uncertain, and roughly how the work was split (e.g. "5 Haiku builders, 1 re-dispatch, 1 escalation to Sonnet").

## Research mode (summary)

Research is where Omega shines: reading is the expensive part, and Haiku reads cheaply. Full playbook in `references/research-playbook.md`.

1. **Frame** — write the question, the sub-questions, and the criteria a complete answer needs.
2. **Fan out by angle** — one researcher per sub-question, option, source type or time window. Typically 3–6.
3. **Demand evidence** — every claim gets a source (URL or `path:line`), a date where it matters, and a confidence.
4. **Cross-check** — compare reports; open the sources your conclusion depends on; send follow-up researchers at gaps and conflicts that matter.
5. **Synthesize yourself** — the judgment, trade-offs and recommendation are the Opus part. Separate established facts from uncertain ones; cite everything.

## Build mode (summary)

Full playbook in `references/build-playbook.md`.

1. **Map** — know the project's structure, conventions and test commands before splitting.
2. **Lay foundations** — shared types, interfaces or schemas first (yourself or wave 1), so parallel builders don't invent incompatible versions.
3. **Assign file ownership** — each builder gets an explicit list of files it may edit.
4. **Build in waves** — parallel where independent, sequential where dependent.
5. **Verify each diff, then integrate and run everything.**

## Report formats to require

Put these in every brief so reports are fast to verify.

**Researcher**
```
## Answer in brief
<2–4 sentences>
## Findings
- <claim> — <source URL or path:line> — <date if time-sensitive> — confidence: high|medium|low
## Conflicts or doubts
## Searched but not found
```

**Builder**
```
## Changed files
- path — one line on what changed
## How I checked it
<exact commands run and their result (pass/fail, counts)>
## Open issues / assumptions
```

## Keeping your context lean

Your context window is the scarce resource; Haiku's is cheap. Push bulk reading — big files, long docs, many search results, log dumps — into subagents and ask for **summaries with pointers** (`path:line`, URLs), not dumps. Don't re-read what a worker already summarized unless you're verifying it. In long sessions, compact before the window fills (Omega's recommended setting compacts at 40%; see `references/setup.md`).

## Installing Omega into a project

If the user asks to set this up in a project ("/z9 install", "install omega", "add z9 to this repo"), follow `references/setup.md`. It copies the Haiku agents (and the Sonnet escalation agent) into `.claude/agents/`, adds an Omega section to `CLAUDE.md`, and offers the recommended model/effort/compaction settings. Show the user what will change before writing, and merge rather than overwrite.
