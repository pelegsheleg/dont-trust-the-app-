# Agent Development System — "Don't Trust the App"

A practical multi-agent workflow for a solo dev building a premium, minimal iOS
puzzle game where **the app itself is unreliable.** Built to run with Claude Code
subagents.

## The 11 agents

| # | Agent (`name`) | Does | Plans or Builds | Gate it enforces |
|---|----------------|------|-----------------|------------------|
| 1 | `product-lead` | Vision, scope, priorities | Plan | Protects MVP scope |
| 2 | `puzzle-designer` | Invents puzzles + deceptions | Plan | Variety + fair tells |
| 3 | `logic-validator` | Proves puzzles fair/solvable | Plan | No build until APPROVED |
| 4 | `art-director` | Visual system + tokens | Plan | Premium, no "AI slop" |
| 5 | `ui-ux` | Flows, screens, accessibility | Plan/scaffold | Honest interaction model |
| 6 | `tech-lead` | Architecture + build plans | Plan | `PLAN APPROVED` before code |
| 7 | `builder` | Writes production code | Build | Builds only from a plan |
| 8 | `debugger` | Root-cause then fix | Build | No fix before evidence |
| 9 | `qa` | Tries to break the game | Test | Fails unfair/broken work |
| 10 | `release` | App Store readiness/gate | Review | Privacy/permissions/risk |
| 11 | `content-expansion` | Scales puzzles post-launch | Plan | No new code/scope |

Each agent's full spec (purpose, when to use, allowed / not allowed, inputs,
outputs, prompt body, example) lives in `.claude/agents/<name>.md` — these are
real Claude Code subagents you can invoke by name.

## How to invoke
In Claude Code, ask for an agent by name, e.g.
> "Use the **puzzle-designer** agent to design puzzle #4."
Then
> "Use the **logic-validator** agent to validate it."

Run them **one phase at a time** (see `workflows.md`). Never have two agents
editing code in the same session.

## Folder structure

```
gameForIOS/
├─ .claude/
│  └─ agents/                 # the 11 real subagents (invoke by name)
│     ├─ product-lead.md
│     ├─ puzzle-designer.md
│     ├─ logic-validator.md
│     ├─ art-director.md
│     ├─ ui-ux.md
│     ├─ tech-lead.md
│     ├─ builder.md
│     ├─ debugger.md
│     ├─ qa.md
│     ├─ release.md
│     └─ content-expansion.md
├─ docs/
│  ├─ AGENT-SYSTEM.md         # this file (index)
│  ├─ workflows.md            # big loop, daily loop, decision rule, phase rules
│  ├─ pitfalls.md             # mistakes to avoid
│  ├─ vision.md               # (product-lead writes)
│  ├─ scope.md                # MVP in/out (product-lead)
│  ├─ roadmap.md              # ordered backlog (product-lead)
│  ├─ architecture.md         # (tech-lead)
│  ├─ decisions/              # short decision records
│  ├─ art/                    # style guide + tokens (art-director)
│  ├─ ux/                     # flows + screen specs (ui-ux)
│  ├─ puzzles/                # one file per puzzle (designer + validator)
│  ├─ plans/                  # approved build plans (tech-lead)
│  ├─ bugs/                   # diagnosis notes (debugger)
│  ├─ qa/                     # QA reports
│  ├─ release/                # metadata, privacy answers, screenshots plan
│  ├─ templates/
│  │  ├─ handoff.md
│  │  ├─ feature-implementation.md
│  │  ├─ bug-fix.md
│  │  └─ puzzle-validation.md
│  └─ checklists/
│     └─ app-store-readiness.md
└─ src/  (or the Xcode project)   # code — Builder/Debugger only
```

## The core rules (non-negotiable)
1. Plan ≠ Build ≠ Debug ≠ QA ≠ Release — separate agents, separate sessions.
2. Builder builds **only** from a `PLAN APPROVED` plan.
3. Puzzles need `logic-validator` APPROVED before they're built.
4. Debugger states an **evidenced root cause** before any fix.
5. QA's job is to **break** it; QA can't fix; Builder can't pass its own QA.
6. v1 stays single-player, offline, no accounts/ads/IAP, minimal permissions.
7. Only the developer hits Submit.

## Start here
1. Read `workflows.md` (section A) for the full idea→submission path.
2. Run `product-lead` to fill `vision.md` / `scope.md` / `roadmap.md`.
3. Then `art-director`, then your first puzzle via `puzzle-designer` +
   `logic-validator`, and continue down section A.
```
