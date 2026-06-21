# Workflows

## A. Idea → App Store (one-time, the big loop)

1. **Vision lock** — `product-lead`: write `docs/vision.md`, `docs/scope.md`,
   `docs/roadmap.md`. Decide MVP v1 scope (single-player, offline, ~10–15
   hand-crafted puzzles, no accounts/ads/IAP).
2. **Look & feel** — `art-director`: define the visual system + tokens in
   `docs/art/`.
3. **Puzzle design** — `puzzle-designer`: design the first act's puzzles into
   `docs/puzzles/`.
4. **Validate** — `logic-validator`: approve each puzzle (fair + solvable) before
   anything is built.
5. **UX shell** — `ui-ux`: spec the screens/flows that host the puzzles.
6. **Architecture + plan** — `tech-lead`: design the data-driven puzzle engine,
   write an APPROVED plan in `docs/plans/`.
7. **Build** — `builder`: implement strictly from the approved plan.
8. **Break it** — `qa`: adversarial testing; PASS/FAIL.
9. **Fix** — `debugger`: root-cause then minimal fix (only if QA FAIL). Back to 8.
10. **Release prep** — `release`: run `docs/checklists/app-store-readiness.md`,
    privacy/permissions/metadata/screenshots/rejection-risk. READY/NOT READY.
11. **You submit.** TestFlight first, then App Store.
12. **Grow** — `content-expansion`: add puzzles post-launch (still via validator
    + QA).

Loop 3→9 per puzzle/feature. Don't run them all at once.

## B. Daily development loop (repeatable, small)

1. **Pick one thing** from the roadmap (one puzzle or one feature). Solo dev =
   one work item at a time.
2. **Plan** — if it's non-trivial code, get a `tech-lead` plan; if it's a puzzle,
   get `puzzle-designer` + `logic-validator` done first.
3. **Build** — `builder` from the approved plan only.
4. **Test** — `qa` tries to break it.
5. **Fix** — `debugger` if needed (diagnose → fix → re-QA).
6. **Log** — note status in the feature/puzzle file; update roadmap.
7. **Stop at a clean state.** Never end the day mid-build with no notes.

Rule of thumb: **one planning agent + one building agent active at a time.**
Never have two agents editing code in the same session.

## C. Which agent do I use? (decision rule)

Ask: *what kind of work is this right now?*

- Deciding what/why/scope/priority → **product-lead**
- Inventing a puzzle or trick → **puzzle-designer**
- Checking a puzzle is fair/solvable → **logic-validator**
- Color/type/spacing/motion/"does it look premium" → **art-director**
- Screen layout, flow, states, accessibility → **ui-ux**
- "How should this be built?" / architecture / plan → **tech-lead**
- Writing real code from an approved plan → **builder**
- Something is broken/crashing/misbehaving → **debugger**
- "Try to break it" / pre-release testing → **qa**
- Privacy/permissions/metadata/screenshots/submit → **release**
- Adding more puzzles after launch → **content-expansion**

Tie-breakers:
- Don't know *what* to build yet → product-lead.
- Know what, not *how* → tech-lead.
- Know how (approved plan exists) → builder.
- It compiles but acts wrong → debugger (not builder).
- It works but might be unfair/broken for users → qa.

## D. Phase separation (hard rules)

- **Plan ≠ Build ≠ Debug ≠ QA ≠ Release.** Different agents, different sessions.
- Builder needs `PLAN APPROVED`. No plan → no build.
- Debugger needs an evidenced root cause before any fix.
- A puzzle needs `logic-validator` APPROVED before it's built.
- QA can't fix; Builder/Debugger can't pass their own QA.
- Only you click Submit.
