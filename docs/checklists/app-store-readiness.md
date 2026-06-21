# App Store Readiness Checklist (v1)

Run by the **App Store Release Agent** before TestFlight and before submission.
Mark each PASS / FAIL. Any FAIL = NOT READY.

## Build
- [ ] App builds in Release config on a real device
- [ ] Launches clean, no debug logs/overlays in Release
- [ ] No crashes on cold start, background/foreground, low memory
- [ ] Works offline (airplane mode) — it must, there's no server
- [ ] Correct version + build number bumped
- [ ] Minimum iOS target set and tested on the oldest supported device

## Privacy & data
- [ ] App Privacy = **Data Not Collected** (and it's actually true)
- [ ] No analytics / crash / ad / tracking SDKs bundled
- [ ] No `NSUserTrackingUsageDescription` / ATT prompt (not needed)
- [ ] Privacy Policy URL present if required by your account settings
- [ ] Account deletion N/A (no accounts) — confirm no login anywhere

## Permissions
- [ ] Info.plist has **zero** usage-description strings you don't use
- [ ] No camera / mic / location / contacts / photos / notifications in v1
- [ ] Entitlements/capabilities minimal (no push, no iCloud unless needed)

## Metadata
- [ ] App name + subtitle on-brand, not misleading
- [ ] Description does not claim features the app lacks
- [ ] Description/notes clarify the app *intentionally* shows fake UI/errors
- [ ] Keywords relevant, no competitor/brand abuse
- [ ] Age rating questionnaire completed honestly
- [ ] Support URL + marketing URL valid (or support URL only)
- [ ] Category chosen (Games > Puzzle)

## Assets
- [ ] App icon: all sizes, no transparency, no Apple-like UI mimicry
- [ ] Screenshots for required device sizes, real in-app frames
- [ ] Screenshots don't look like genuine system errors/broken app
- [ ] No placeholder/lorem text or debug content in any asset

## Review-risk mitigations (specific to this game)
- [ ] **Review note explains the "unreliable app" concept** so reviewers don't
      flag intentional fake errors/timers as bugs or deception of the user
- [ ] No fake Apple system alerts / no impersonating iOS dialogs
- [ ] No content implying the device is actually malfunctioning
- [ ] No deceptive purchase/subscription patterns (none exist in v1)
- [ ] Demo/walkthrough provided if any puzzle is non-obvious to a reviewer

## Final
- [ ] QA verdict = PASS on the submitted build
- [ ] TestFlight smoke test on a clean device done
- [ ] Verdict: READY / NOT READY  → only the developer hits Submit
```
