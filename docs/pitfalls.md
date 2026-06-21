# Mistakes to Avoid When Using These Agents

Practical traps for a solo dev driving many agents.

1. **Building without an approved plan.** Builder improvising architecture is how
   you get spaghetti. Always: tech-lead plan → `PLAN APPROVED` → builder.

2. **Letting two agents touch code at once.** One building agent per session.
   Parallel edits cause conflicts and lost context. Plan in parallel, build
   serially.

3. **Skipping the Logic Validator.** A clever-feeling puzzle that's actually
   unsolvable or has an accidental shortcut will tank your reviews. No puzzle
   ships unvalidated.

4. **Debugger guessing fixes.** Shotgun "try this" changes hide the real cause
   and create new bugs. Reproduce → evidence → root cause → minimal fix.

5. **Confusing intended deception with bugs.** The app lies on purpose. Always
   check the puzzle spec before "fixing" weird behavior — and tell App Review.

6. **Scope creep disguised as polish.** Multiplayer, accounts, ads, IAP, daily
   streaks "while I'm here" = a v1 that never ships. Product Lead cuts hard.

7. **Adding permissions/SDKs casually.** Every permission and analytics SDK is a
   rejection and privacy-label liability. v1 collects no data, asks for nothing.

8. **Asking one agent to do everything.** A mega-prompt that designs, builds,
   tests and ships produces mush. Use the right narrow agent per step.

9. **No handoff notes.** The next agent (or future you) loses all context. Use
   the handoff template; end every session at a clean, documented state.

10. **Treating QA as a rubber stamp.** QA must try to break it: rapid taps,
    background/relaunch mid-puzzle, VoiceOver, reduced motion. A confusing
    puzzle is a FAIL, not a quirk.

11. **"AI slop" drift.** Generic gradients, emoji, childish copy, three accent
    colors. Art Director's do/don't list exists to prevent exactly this.

12. **Submitting without the review note.** Reviewers may read intentional fake
    errors/timers as a broken or deceptive app. Explain the concept in App
    Review notes, and never mimic real iOS system dialogs.

13. **Hard-coding puzzles in code.** Keep puzzles data-driven so Content
    Expansion can add them without engineering. Hard-coded puzzles block growth.

14. **Ending the day mid-build.** Always stop at a compiling, documented state
    with status logged in the feature/puzzle file.
