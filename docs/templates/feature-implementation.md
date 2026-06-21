# Feature Implementation Template

One file per feature. Lives in `docs/plans/<feature>.md`. The flow is:
**Product Lead → (Art/UX as needed) → Tech Lead plan → Builder → QA → Debugger (if needed).**

```
# Feature: <name>

## 1. Product brief (Product Lead)
- Problem / why it exists:
- How it serves "don't trust the app":
- In scope:
- Out of scope:
- Acceptance criteria (player-observable):
  - [ ] ...
- MVP decision: IN / OUT

## 2. UX + Art (UI/UX, Art Director) — if visual
- Flow / states:
- Tokens used (no new ones):
- Accessibility notes (Dynamic Type, VoiceOver, reduced motion, tap targets):

## 3. Build plan (Tech Lead)  ← required before any code
- Files to create/touch:
- Data model / engine contract:
- Ordered steps:
  1. ...
- Test checkpoints:
- Risks:
- Status: [ ] PLAN APPROVED

## 4. Build (Builder) — only after PLAN APPROVED
- Implemented steps:
- Deviations from plan (+ reason):
- Build result: compiles? tests?

## 5. QA (QA)
- Cases run + verdict per case:
- Findings (severity + repro):
- Verdict: PASS / FAIL

## 6. Debug (Debugger) — only if QA FAIL
- Root cause (evidenced):
- Fix + verification:

## Done when
- [ ] Acceptance criteria met
- [ ] QA PASS
- [ ] No new permissions/deps/scope
```
