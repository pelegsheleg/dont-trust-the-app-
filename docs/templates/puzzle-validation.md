# Puzzle Creation & Validation Template

One file per puzzle in `docs/puzzles/<id>.md`.
Flow: **Puzzle Designer writes §1 → Logic Validator writes §2 → only then build.**

```
# Puzzle <id>: <title>

## 1. Design (Puzzle Designer)
- Act / position:
- Difficulty (1–5):
- Deception type(s) used: <fake-timer / contradicting-label / decoy-button /
  fake-system-message / color-lie / inverted-instruction / ...>
- (Variety check: not the same type as the previous puzzle)

### What the app SAYS (the instruction)
<the visible, simple instruction>

### How the app LIES
<the deception>

### The HIDDEN REAL RULE
<what actually wins>

### The FAIR TELL
<the observable clue a smart first-timer could notice — REQUIRED>

### Intended solution path
1. ...

### Failure states (and what each teaches)
- If player does X → Y, lesson: ...

### Intended "aha"
<one sentence>

## 2. Validation (Logic Validator)  ← required before build
- Fair tell present and visible enough? yes/no — where:
- Intended-solution walkthrough confirmed: yes/no
- Wrong path #1 + game response:
- Wrong path #2 + game response:
- Unintended solutions found? :
- Softlock / dead-end possible? :
- Difficulty placement sane? :
- VERDICT: APPROVED / NEEDS-FIX / REJECTED
- Notes for designer (if not approved):

## 3. Status
[ ] Approved for build   [ ] Back to designer
```
