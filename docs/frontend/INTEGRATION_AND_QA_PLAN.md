# TARAWA — Integration and QA Plan

> **Version:** 1.0 — **Created:** 2026-12-06
> **Applies to:** Milestone 1 (Dec 14) and Milestone 2 (Dec 30).
> **Scope:** Flutter UI prototype with mock/in-memory data only.

---

## 1. Integration Principles

- `main` must always be demonstrable.
- No direct commits to `main`.
- One Issue → one branch → one Pull Request.
- The Lead owns shared architecture and integration.
- Feature members do not edit `lib/main.dart`, `lib/routes/**`, `lib/core/**`, or `lib/shared/**`.
- A PR that touches a shared file must be reviewed by the Lead before merge.
- Integration happens daily, not only at the end.
- A merge is not allowed if it breaks `flutter analyze` or a previously working demo path.

---

## 2. Branch and PR Rules

```text
main
└── feature/<area>-<short-task>   ← one Issue
```

Before starting:

```bash
git checkout main
git pull origin main
git checkout -b feature/<area>-<short-task>
```

Before opening a PR:

```bash
git fetch origin
git rebase origin/main
flutter analyze
flutter test
```

PR requirements:

- Title follows `feat(area): ...`, `fix(area): ...`, or `docs(area): ...`.
- Body uses `.github/PULL_REQUEST_TEMPLATE.md`.
- Links the Issue with `Closes #<number>`.
- Lists affected screens and any shared file touched.
- Includes screenshots at 360 / 768 / 1280.
- Confirms `flutter analyze` and `flutter test`.
- Stays focused: no unrelated refactors, formatting sweeps, or new dependencies.

**Size guidance:** aim for a PR that can be reviewed in 30–45 minutes. If it grows beyond one screen + its widgets, split it only if the Issue can be split safely; otherwise keep it focused and explain the size.

---

## 3. Integration Sequence

### M1 sequence (Dec 9–13)

1. Merge TAR-01, TAR-02, TAR-03 (foundation).
2. Merge TAR-04 (auth) and TAR-05 (dashboard).
3. Merge list screens: TAR-06, TAR-09, TAR-12, TAR-15.
4. Merge CRUD: TAR-07, TAR-10.
5. Merge water tests: TAR-17, TAR-18.
6. Run the 9-step demo flow.
7. Freeze on Dec 13.

### M2 sequence (Dec 15–26)

1. Merge TAR-08, TAR-11, TAR-13, TAR-14, TAR-16.
2. Merge TAR-19, TAR-20, TAR-21.
3. Merge TAR-22, TAR-23.
4. Merge TAR-24, TAR-25.
5. Run full navigation and data-relationship checks.
6. Merge TAR-26 integration fixes.
7. Freeze on Dec 29.

**Rule:** merge in dependency order. Do not merge a details screen before its list screen, and do not merge reports before tests and alerts exist.

---

## 4. Daily Merge Window

- **18:00–20:00** on working days.
- The Lead reviews PRs in dependency order.
- A PR opened after 20:00 may wait until the next day.
- During the Dec 13 and Dec 29 freezes, only P0/P1 fixes are merged.

---

## 5. Pull Request Review Checklist

### Scope

- [ ] The PR matches the linked Issue and its acceptance criteria.
- [ ] No unrelated files or features are included.
- [ ] No new dependency was added without approval.
- [ ] No shared file was modified without Lead coordination.

### Functionality

- [ ] Every visible button/link does something real.
- [ ] Create, edit, delete, and cancel work.
- [ ] Search, filters, and reset work.
- [ ] Validation shows clear Arabic messages below fields.
- [ ] Confirmation dialog appears before delete or a sensitive status change.
- [ ] Success/failure SnackBar or banner appears.
- [ ] Data changes appear immediately in lists and dashboard.

### States

- [ ] Loading state exists.
- [ ] Empty state exists with an action.
- [ ] No-results state exists for search/filter.
- [ ] Error state exists with retry.
- [ ] Missing ID is handled on details screens.

### Design and responsiveness

- [ ] Design tokens are used; no random colors or spacing.
- [ ] RTL layout is correct.
- [ ] Arabic text is not clipped.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] Touch targets are at least 48×48.
- [ ] Tables become cards on phones.

### Quality

- [ ] `flutter analyze` is clean.
- [ ] `flutter test` passes when tests exist.
- [ ] Screenshots at 360 / 768 / 1280 are attached.
- [ ] No debug prints or dead code.
- [ ] No commented-out blocks or temporary hacks.

---

## 6. Flutter Analysis and Testing Requirements

### Required before every PR

```bash
flutter pub get
flutter analyze
flutter test
```

Expected:

- `flutter analyze` → **No issues found**.
- `flutter test` → all tests pass (when tests exist).

### Recommended before milestone sign-off

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build bundle
```

`flutter build bundle` is a fast compile check; it is not a release build.

### Test coverage priorities

- Repository CRUD and relationships (TAR-03).
- Route guard and session behavior (TAR-02, TAR-04).
- Dashboard calculations (TAR-05).
- Form validation (farmers, farms, crops, water tests, users).
- Filter logic (alerts, reports).

Do not add a test framework or package without the Lead's approval. Use the existing Flutter test setup.

---

## 7. Manual Regression Checklist

Run this after every significant merge and fully on Dec 13 and Dec 27–28.

### Navigation

- [ ] Launch → login → dashboard.
- [ ] Sidebar / Rail / Bottom Nav at 360 / 768 / 1280.
- [ ] Every navigation item opens the correct screen.
- [ ] Active item is highlighted.
- [ ] Back navigation works.
- [ ] Unknown route shows a clear page.
- [ ] Logout returns to login.

### Data flows

- [ ] Create a farmer → appears in the list and dashboard count.
- [ ] Edit a farmer → changes appear everywhere.
- [ ] Delete a farmer → confirmation and correct handling of linked farms.
- [ ] Create a farm with an owner → appears in the list and farmer details.
- [ ] Edit/delete a farm → linked records handled.
- [ ] View crops → farm and status are correct.
- [ ] View water sources → last test and status are correct.
- [ ] Create a water test → source status and last-test date update.
- [ ] View test result → indicators and status are correct.
- [ ] Dashboard numbers update after CRUD.
- [ ] Reports numbers update after test/alert changes.

### Forms and validation

- [ ] Empty required fields are rejected.
- [ ] Invalid phone/email/number/date are rejected.
- [ ] Error messages are clear and below the field.
- [ ] Submit is disabled while saving.
- [ ] Cancel does not change data.
- [ ] Keyboard does not cover the submit button on phone.

### States

- [ ] Loading state appears.
- [ ] Empty state appears with an action.
- [ ] No-results state appears after a filter.
- [ ] Error state appears with retry.
- [ ] Success message appears after save/delete.

### Responsive and RTL

- [ ] No overflow at 360 / 768 / 1280.
- [ ] Text wraps; no clipping.
- [ ] Tables become cards on phone.
- [ ] RTL alignment is correct.
- [ ] Touch targets are at least 48×48.
- [ ] Charts are readable at 360.

### Honesty

- [ ] No screen claims a feature that is not implemented.
- [ ] Water-quality ranges show the demo disclaimer.
- [ ] No “AI”, “IoT”, or “real lab” claim.
- [ ] No hardcoded data outside the mock seed.

---

## 8. December 13 Freeze and Rehearsal

### Morning — Bug fixing only

- Triage open defects as P0/P1/P2.
- Fix P0 and P1 only.
- No new features.
- No refactors.
- No dependency changes.

### Afternoon — Rehearsal

1. Run the 9-step demo script from `MILESTONE_SCOPE.md`.
2. Run it twice, on a clean launch.
3. Check 360 / 768 / 1280 during the rehearsal.
4. Record any failure with a screenshot.
5. Fix only demo-blocking defects.

### Evening — Sign-off

- [ ] Demo flow passes twice.
- [ ] `flutter analyze` clean.
- [ ] Screenshots captured.
- [ ] Fallback screenshots/video prepared.
- [ ] Known limitations listed.
- [ ] Freeze announced to the team.
- [ ] No unmerged feature branches that are expected in the demo.

### Freeze rules

- No new features after Dec 13 morning.
- No shared-file changes.
- No force-push.
- No merge without Lead approval.
- If a fix risks the demo, revert it.

---

## 9. December 27–29 Final QA Plan

### Dec 27 — Full regression

- Run the full manual regression checklist.
- Test every screen at 360 / 768 / 1280.
- Test RTL and Arabic text.
- Test all CRUD, filters, and status transitions.
- Log every defect with severity, screen, steps, and screenshot.

### Dec 28 — Fix and re-test

- Fix P0/P1 defects.
- Re-test the exact failing flow.
- Run `flutter analyze` and `flutter test`.
- Update screenshots for changed screens.
- Do not add new features.

### Dec 29 — Final freeze and rehearsal

- [ ] All 26 Issues are closed or explicitly deferred with a reason.
- [ ] Full demo runs twice without a crash.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] `flutter analyze` clean.
- [ ] `flutter test` passes.
- [ ] Final screenshots collected.
- [ ] Final demo script ready.
- [ ] Known limitations documented.
- [ ] Repository state recorded (commit hash).
- [ ] Freeze announced.

---

## 10. Bug Triage

| Severity | Definition | Examples | Target |
|---|---|---|---|
| **P0** | Demo blocker or crash | App crashes, login fails, navigation dead, data lost | Fix within 2 hours |
| **P1** | Major flow broken | CRUD fails, validation missing, screen overflows badly | Fix within 1 day |
| **P2** | Minor UI/UX issue | Spacing, label, minor clipping, inconsistent badge | Fix before milestone if time |
| **P3** | Cosmetic or future idea | Nice-to-have animation, extra polish | Defer to post-delivery |

Rules:

- P0/P1 block a milestone sign-off.
- P2 does not block unless it affects the demo.
- P3 does not block.
- Every fix needs a re-test of the original failing flow.

---

## 11. Merge Conflict Rules

- Rebase on `origin/main` before opening a PR.
- Resolve conflicts only in files you own.
- If the conflict is in a shared file, contact the Lead.
- Never discard a teammate's work to make a conflict disappear.
- Never force-push a shared branch.
- If a conflict is too large, stop and ask the Lead to sequence the merges.

---

## 12. Sign-off Checklist

### M1 sign-off (Dec 13)

- [ ] 13 M1 Issues merged or explicitly deferred.
- [ ] 9-step demo works twice.
- [ ] `flutter analyze` clean.
- [ ] No overflow on demonstrated screens.
- [ ] Screenshots ready.
- [ ] Fallback materials ready.
- [ ] Known limitations listed.

### M2 sign-off (Dec 29)

- [ ] 26 Issues merged or explicitly deferred.
- [ ] Full navigation works.
- [ ] No dead buttons.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] `flutter analyze` and `flutter test` pass.
- [ ] Final screenshots ready.
- [ ] Documentation updated.
- [ ] No database, backend, IoT, or AI introduced.
- [ ] Repository state recorded.

---

## 13. QA Evidence Format

For every verified screen, record:

```text
Screen:
Issue:
Width tested: 360 / 768 / 1280
Scenario: (list / create / edit / delete / filter / empty / error)
Result: pass / fail
Screenshot: (link or path)
Notes:
```

Keep evidence in the PR description or the daily tracker. Do not claim a pass without a screenshot or a written manual check.
