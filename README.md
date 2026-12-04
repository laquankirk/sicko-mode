# SICKO MODE 🌵 `/z9`

**Opus plans, Haiku works, Opus verifies.** Soundtrack: [SICKO MODE](https://www.youtube.com/watch?v=6ONRf7h3Mdk)

A [Claude Code](https://claude.com/claude-code) skill for big coding and research jobs. The main session (**Opus 5.5**) plans the work, hands the bulk of it to cheap, fast **Haiku** subagents running in parallel, then checks every result before it reaches you. **Sonnet** steps in when a Haiku worker gets stuck.

```
              ┌──────────── Opus 5.5 (main session) ────────────┐
              │  1. PLAN    split into independent subtasks      │
              │  2. BRIEF   goal · context · scope · deliverable │
              └───────┬───────────────┬───────────────┬──────────┘
                      ▼               ▼               ▼
               Haiku worker     Haiku worker     Haiku worker      ← run in parallel
              (omega-builder / omega-researcher)
                      │               │               │
              ┌───────▼───────────────▼───────────────▼──────────┐
              │  3. VERIFY  read diffs · rerun tests · open      │
              │             sources · re-dispatch or escalate ───┼──► Sonnet (omega-specialist)
              │  4. INTEGRATE  merge · full suite · synthesize   │
              └──────────────────────────────────────────────────┘
```

## Why

- **Cheaper.** Haiku costs a small fraction of Opus per token. When Haiku does the bulk reading, searching and typing, a large job uses far fewer Opus tokens.
- **Faster.** Independent pieces run in parallel instead of one after another.
- **Still high quality.** Opus does the parts that need judgment: breaking down the problem, defining contracts, checking results, weighing conflicting evidence and writing the final answer. Nothing from a worker reaches you until Opus has checked it.

Real savings are smaller than the raw per-token price gap, because planning and verification still run on Opus. They are largest on jobs with a lot of volume: broad research, codebase mapping, migrations and test suites. For small tasks the skill tells Claude to skip Omega and just do the work.

## What's inside

```
z9/
├── SKILL.md                       # the core loop: plan → dispatch → verify → integrate
├── references/
│   ├── briefing.md                # how to brief subagents; templates; good vs bad examples
│   ├── research-playbook.md       # research mode: angles, source tiers, evidence grading, synthesis
│   ├── build-playbook.md          # build mode: split strategies, file ownership, waves, recipes
│   ├── verification.md            # code & research checklists, escalation ladder, correction briefs
│   ├── models-and-cost.md         # which model does what, fan-out sizing, context management
│   ├── failure-modes.md           # 18 common failures with prevention and fixes
│   ├── examples.md                # worked examples: feature build, tech research, security audit
│   └── setup.md                   # how Claude installs Omega into a project
└── assets/
    ├── agents/
    │   ├── omega-builder.md       # Haiku — implements one scoped subtask
    │   ├── omega-researcher.md    # Haiku — researches one lane, cites every claim
    │   └── omega-specialist.md    # Sonnet — escalations
    ├── claude-md-section.md       # Omega rules to add to a project's CLAUDE.md
    └── settings.json              # recommended project settings
```

## Install

**For all your projects (personal skill):**

```bash
git clone https://github.com/zaydhammad-pixel/sicko-mode.git
```

```bash
mkdir -p ~/.claude/skills && cp -R sicko-mode/z9 ~/.claude/skills/z9
```

**For one project only:** copy the `z9` folder into the project at `.claude/skills/z9`.

Restart Claude Code (or start a new session), and `/z9` will show up as a skill.

### Optional: install the agents and settings into a project

From inside a project, ask Claude:

> /z9 install in this project

Claude will show you the changes, then:
- copy `omega-builder`, `omega-researcher` and `omega-specialist` into `.claude/agents/`
- add the Omega section to `CLAUDE.md`
- offer to merge the recommended settings into `.claude/settings.json`

| Setting | Value | Why |
|---|---|---|
| `model` | `claude-opus-5-5` | Opus 5.5 does the planning and checking |
| `effortLevel` | `xhigh` | more thorough planning and checking (use `high` to save time/cost) |
| `env.CLAUDE_AUTOCOMPACT_PCT_OVERRIDE` | `"40"` | compacts early so the planner's context stays focused (`"60"` for big tasks) |

The skill works without these. If the agents aren't installed, Claude uses general-purpose subagents running Haiku.

## Use

The skill triggers on its own for big or splittable tasks. You can also ask for it by name:

```
/z9 migrate all our class components in src/components to hooks
```

```
/z9 compare Supabase, Neon and PlanetScale for our app — we need branching, row-level security and EU hosting
```

```
/z9 audit the API for auth and input-validation issues before launch
```

**Build mode:** Opus maps the project, records the baseline test results, writes the shared types and contracts, and gives each Haiku builder its own set of files. Builders work in parallel waves. Opus reviews every diff, reruns the checks, and runs the full suite at the end.

**Research mode:** Opus frames the question and splits it into lanes (one per option, sub-question or source type, plus a devil's advocate). Haiku researchers come back with findings, a source for every claim, and a confidence level. Opus opens the key sources to check them, chases down conflicts with follow-up rounds, and writes the final answer with citations.

## Requirements

- Claude Code with subagent support. Model aliases (`haiku`, `sonnet`) resolve to the latest versions available on your account.
- Access to Opus 5.5 for the main session (recommended). Omega still runs on other models, but it was designed for Opus 5.5 as the planner.

## Inspiration

Based on the "Opus plans, Haiku executes" pattern that Anthropic's own docs describe for Haiku subagents, here expanded into a complete workflow for both coding and research.

## License

MIT, see [LICENSE](LICENSE).
