# Bug Fixing Template

One file per non-trivial bug in `docs/bugs/<id>.md`. The Debugger must reach a
**root cause with evidence** before changing code.

```
# Bug: <short title>   (id: <YYYYMMDD-n>)

## Report
- Reported by: <QA / player / me>
- Severity: blocker / major / minor / polish
- Affected puzzle/feature:

## Reproduction
- Steps:
  1. ...
- Actual result:
- Expected result:
- Reproducible? always / sometimes / once

## Is this a bug or intended deception?
- Relevant puzzle spec: <link>
- Verdict: BUG / WORKING AS DESIGNED

## Diagnosis (no fixes yet)
- Hypotheses considered:
  - H1 ... 
  - H2 ...
- Evidence (logs / code refs / tests):
- Confirmed root cause:

## Fix
- Minimal change:
- Files touched:
- Why this is the smallest correct fix:

## Verification
- Repro now passes? 
- Regression check (related cases):
- QA re-test verdict:

## Status
[ ] Fixed & verified   [ ] Not a bug   [ ] Needs design decision
```
