# TARAWA — Execution Roadmap (Dec 6–30, 2026)

> **Version:** 1.0 — **Created:** 2026-12-06
> **Scope:** Flutter UI prototype with mock/in-memory data only.
> **Fixed deadlines:** First demonstration **2026-12-14** · Final delivery **2026-12-30**.
> **Source of truth:** [`TEAM_OWNERSHIP.md`](TEAM_OWNERSHIP.md), [`ISSUE_BACKLOG.md`](ISSUE_BACKLOG.md), [`MILESTONE_SCOPE.md`](MILESTONE_SCOPE.md).

---

## 1. Purpose

This roadmap converts the 26 GitHub Issues into a deadline-driven plan for a four-person team. It does not claim that any feature exists. It defines **what must be true** at each deadline, **who owns it**, and **what happens if a dependency slips**.

The plan is intentionally conservative:

- The first demonstration is a **coherent vertical slice**, not 50% of every screen.
- The final delivery completes the remaining modules and hardens the whole application.
- Anything that cannot be finished honestly is reported as incomplete, not marked done.

---

## 2. Fixed Milestones

| Milestone | GitHub Milestone | Due date | Target |
|---|---|---|---|
| **M1 — First Demonstration** | `TARAWA — First Demonstration (Dec 14, 2026)` | **2026-12-14** | ~50% working prototype with an end-to-end agricultural + water workflow |
| **M2 — Final Delivery** | `TARAWA — Final Delivery (Dec 30, 2026)` | **2026-12-30** | Complete remaining features, integration, testing, responsive polish |

Both milestones are open on GitHub. Every Issue belongs to exactly one milestone.

---

## 3. Team and Ownership

| Member | Role | Modules | M1 Issues | M2 Issues |
|---|---|---|---|---|
| **Abdulrahman Ali Al-Zubaidi** | Project Lead | Core, Theme, Shell, Navigation, Auth, Dashboard, Shared Components, Integration, QA | 1, 2, 3, 4, 5 | 26 |
| **Mohammed Al-Wajeeh** | Farmers & Farms | Farmers, Farms | 6, 7, 9, 10 | 8, 11 |
| **Abdulrahman Al-Hubaishi** | Crops, Alerts, Reports, Users, Settings | Crops, Alerts, Reports, Users, Settings | 12 | 13, 14, 20, 21, 22, 23, 24, 25 |
| **Mohammed Sharaf Al-Qadhi** | Water Monitoring | Water Sources, Water Tests, Lab Results | 15, 17, 18 | 16, 19 |

**Verified GitHub usernames:** `Dev-KAIDO` (Abdulrahman Al-Hubaishi), `mohmmed-Alkadi` (Mohammed Sharaf). Mohammed Al-Wajeeh's username is **not verified**; do not assign or invite until it is confirmed.

**Ownership rule:** no member edits another member's feature folder. Shared files are Lead-owned. See `TEAM_OWNERSHIP.md`.

---

## 4. Milestone 1 — Scope Summary

**13 Issues:**

`1, 2, 3, 4, 5, 6, 7, 9, 10, 12, 15, 17, 18`

**What the demonstration must show:**

1. Launch the application.
2. Navigate the responsive shell.
3. View the dashboard.
4. View and manage farmers (list, create, edit, delete).
5. View and manage farms (list, create, edit, delete).
6. View crops.
7. View registered water sources.
8. Enter or view a simulated water test.
9. Display test results and basic status indicators.

**What is deliberately excluded from M1:**

- Farmer details (Issue 8) — the farmers list and CRUD already demonstrate management; a separate details page is separable.
- Farm details (Issue 11) — the farms list and CRUD are enough for the first demo.
- Crops create/edit/details (13, 14) — the list is enough to show the crop module.
- Water source create/edit/details (16) — the list is enough to show registered sources; the test form uses existing sources.
- Lab results (19), alerts (20, 21), reports (22, 23), users (24), settings (25).
- Final integration and QA (26).

> M1 is **13 of 26 Issues (50%)**, which matches the “approximately 50%” target. It is not padded to look balanced.

---

## 5. Milestone 2 — Scope Summary

**13 Issues:**

`8, 11, 13, 14, 16, 19, 20, 21, 22, 23, 24, 25, 26`

**What the final delivery must show:**

- Farmer details with linked farms.
- Farm details with linked crops and water sources.
- Full crop management and crop status.
- Water source create/edit/delete and details.
- Laboratory results.
- Alerts list and alert status workflow.
- Reports statistics, charts, filters, and detailed report.
- Users, roles, and demo permissions.
- Settings and logout.
- Full integration, responsive QA, regression testing, and final polish.

---

## 6. Execution Principles

- **Mock only:** local in-memory data; no SQLite, backend, API, IoT, or AI.
- **Arabic RTL first:** every screen must be readable and usable in RTL.
- **Responsive:** 360 / 768 / 1280 are mandatory review widths.
- **Working flows over decoration:** a smaller coherent flow beats many unfinished screens.
- **Small PRs:** one Issue per branch and PR; review daily.
- **Shared files are frozen early:** after Dec 9, only the Lead changes `main.dart`, `routes/`, `core/`, and `shared/`.
- **Evidence over claims:** an Issue is done only when its PR is reviewed, merged, analyzed, and visually checked.

---

## 7. Milestone 1 — Daily Schedule (Dec 6–14)

### Dec 6 (Sun) — Kickoff and access verification

| Field | Detail |
|---|---|
| **Expected outcome** | Every member can clone, run, and analyze the project; roles and deadlines are confirmed; the two milestones are visible on GitHub. |
| **Responsible** | Lead; all members |
| **Issues** | None (preparation) |
| **Dependencies** | Repository access; verified GitHub usernames |
| **Definition of completion** | `flutter pub get` and `flutter analyze` succeed on each machine; each member confirms access and reads the onboarding guide. |
| **Risks / blockers** | Mohammed Al-Wajeeh's username is not verified; invitations and assignments remain blocked. |

### Dec 7 (Mon) — Technical alignment and readiness

| Field | Detail |
|---|---|
| **Expected outcome** | Shared decisions are written down: branch names, mock data schema, shared component list, screen map, design tokens, and M1 demo script. |
| **Responsible** | Lead; all members |
| **Issues** | Review 1, 2, 3, 6, 9, 12, 15 |
| **Dependencies** | Dec 6 access check |
| **Definition of completion** | Each member comments on their Issues with questions and confirms their branch plan; no feature PR is opened yet. |
| **Risks / blockers** | Scope creep; unclear mock data fields; disagreement on shared component names. |

### Dec 8 (Tue) — Foundation A: theme and data contracts

| Field | Detail |
|---|---|
| **Expected outcome** | TAR-01 tokens and ThemeData are usable; TAR-03 models, enums, repositories, and seed structure are in progress. |
| **Responsible** | Lead |
| **Issues** | 1, 3 |
| **Dependencies** | Dec 7 decisions |
| **Definition of completion** | Theme tokens compile and are used by a sample widget; models and repositories compile; `flutter analyze` is clean. |
| **Risks / blockers** | Seed relationship errors; trying to build every model before the shell. |

### Dec 9 (Wed) — Foundation B: shell, routes, store; merge 1–3

| Field | Detail |
|---|---|
| **Expected outcome** | Responsive shell with Sidebar / Rail / Bottom Nav; central routes; placeholder pages; `AppStore` and in-memory repositories; seed data loaded. |
| **Responsible** | Lead |
| **Issues** | 2, 3 |
| **Dependencies** | 1 |
| **Definition of completion** | Navigation works at 360 / 768 / 1280; placeholders open; `flutter analyze` is clean; PRs for 1, 2, 3 are merged. |
| **Risks / blockers** | Route guard needs auth; use a temporary mock session until TAR-04 lands. Shared files must not be touched by feature members. |
| **Status (2026-12-11)** | TAR-02 shell/routes/placeholders implemented and pushed on `feature/TAR-02-app-shell` (`8bb4fc2`), **awaiting merge into `main`** (not merged). `AppStore`, in-memory repositories, and seed data belong to TAR-03 and are not done. Rail labels are icon-only below 840px and extended from 840px; `/login` is a demo entry only until TAR-04. |

### Dec 10 (Thu) — Parallel feature start

| Field | Detail |
|---|---|
| **Expected outcome** | First list screens exist for farmers, farms, crops, and water sources; login screen is implemented. |
| **Responsible** | Al-Wajeeh (6, 9), Al-Hubaishi (12), Sharaf (15), Lead (4) |
| **Issues** | 6, 9, 12, 15, 4 |
| **Dependencies** | 1, 2, 3 merged |
| **Definition of completion** | Each list renders mock data; basic search/filter works; PRs are open; `flutter analyze` is clean. |
| **Risks / blockers** | Missing shared components; inconsistent use of `AppStore`; PRs that touch shared files. |

### Dec 11 (Fri) — Forms and dashboard

| Field | Detail |
|---|---|
| **Expected outcome** | Farmer CRUD, farm CRUD, water test list/form, and dashboard are implemented. |
| **Responsible** | Al-Wajeeh (7, 10), Sharaf (17), Lead (5) |
| **Issues** | 7, 10, 17, 5 |
| **Dependencies** | 6, 9, 15, 4 |
| **Definition of completion** | CRUD works; validation messages appear; dashboard numbers come from `AppStore`; PRs are open. |
| **Risks / blockers** | TAR-10 is the heaviest M1 Issue; farm ownership and linked-record handling can consume the day. |

### Dec 12 (Sat) — Completion and integration

| Field | Detail |
|---|---|
| **Expected outcome** | Water test details/status are implemented; all 13 M1 Issues are merged; the 9-step demo flow works end to end. |
| **Responsible** | All members; Lead integrates |
| **Issues** | 18 + carryovers from 7, 10, 4, 5 |
| **Dependencies** | All M1 Issues |
| **Definition of completion** | Demo flow runs twice without a crash; no overflow at 360 / 768 / 1280; `flutter analyze` clean; screenshots collected. |
| **Risks / blockers** | Late PRs; merge conflicts; shared-file edits; missing empty/error states. |

### Dec 13 (Sun) — Freeze and rehearsal

| Field | Detail |
|---|---|
| **Expected outcome** | No new features. Only P0/P1 bug fixes. Full rehearsal with the final demo script. |
| **Responsible** | Lead; all members |
| **Issues** | Bug fixes only |
| **Definition of completion** | Demo script rehearsed twice; known issues documented; freeze announced; fallback screenshots/video prepared. |
| **Risks / blockers** | A late “small fix” destabilizes the build; unresolved P0 bugs. |

### Dec 14 (Mon) — First doctor demonstration

| Field | Detail |
|---|---|
| **Expected outcome** | A coherent demonstration of the 9-step workflow using mock data. |
| **Responsible** | Lead presents; all members support |
| **Issues** | M1 Issues |
| **Dependencies** | Dec 13 sign-off |
| **Definition of completion** | Demonstration delivered; feedback recorded; incomplete items listed honestly. |
| **Risks / blockers** | Emulator/device failure; network unavailable; a demo path depends on data that was not seeded. |

---

## 8. Milestone 2 — Daily Schedule (Dec 15–30)

### Dec 15–16 (Tue–Wed) — Farm, crop, and water-source completion

| Field | Detail |
|---|---|
| **Expected outcome** | Farmer details (8), farm details (11), crop CRUD/details (13, 14), and water source CRUD/details (16) are implemented. |
| **Responsible** | Al-Wajeeh (8, 11), Al-Hubaishi (13, 14), Sharaf (16) |
| **Dependencies** | 6, 9, 12, 15 from M1 |
| **Definition of completion** | PRs merged; relationships display correctly; `flutter analyze` clean. |
| **Risks / blockers** | Al-Hubaishi carries two Issues in parallel; Al-Wajeeh may be free after 11 and should help with cross-module QA. |

### Dec 17–18 (Thu–Fri) — Laboratory results and alerts

| Field | Detail |
|---|---|
| **Expected outcome** | Lab results list/details (19), alerts list (20), and alert status workflow (21) are implemented. |
| **Responsible** | Sharaf (19), Al-Hubaishi (20, 21) |
| **Dependencies** | 15 from M1; 20 before 21 |
| **Definition of completion** | Filters and status transitions work; dashboard counters update; PRs merged. |
| **Risks / blockers** | Alert status workflow touches dashboard counters; coordinate with the Lead. |

### Dec 19–20 (Sat–Sun) — Reports

| Field | Detail |
|---|---|
| **Expected outcome** | Report statistics/charts (22) and filters/detailed report (23) are implemented without external chart packages. |
| **Responsible** | Al-Hubaishi |
| **Dependencies** | 17 and 20 merged |
| **Definition of completion** | Charts render at 360 / 768 / 1280; filters update numbers; empty state exists; PRs merged. |
| **Risks / blockers** | Chart readability on phones; date-range validation; scope creep into PDF export (out of scope). |

### Dec 21–22 (Mon–Tue) — Users and settings

| Field | Detail |
|---|---|
| **Expected outcome** | Users management/roles (24) and settings (25) are implemented. |
| **Responsible** | Al-Hubaishi; Lead reviews 25 |
| **Dependencies** | 24 before 25 |
| **Definition of completion** | Demo users and role permissions display; settings save; logout works; PRs merged. |
| **Risks / blockers** | TAR-25 scope must be approved by the Lead; do not imply real permission enforcement. |

### Dec 23–24 (Wed–Thu) — Cross-module integration

| Field | Detail |
|---|---|
| **Expected outcome** | All remaining Issues are merged; navigation and data relationships work across modules; P0/P1 defects are fixed. |
| **Responsible** | All members; Lead integrates |
| **Dependencies** | All M2 feature Issues |
| **Definition of completion** | Every screen is reachable; no dead buttons; no known P0 defects; `flutter analyze` clean. |
| **Risks / blockers** | Late merges; conflicting shared changes; regression in M1 flows. |

### Dec 25–26 (Fri–Sat) — Buffer and documentation

| Field | Detail |
|---|---|
| **Expected outcome** | Catch up on slipped work; update documentation and screenshots; no new scope. |
| **Responsible** | All members |
| **Dependencies** | Dec 23–24 integration |
| **Definition of completion** | No open P0/P1 Issues; documentation reflects the actual implementation. |
| **Risks / blockers** | Using the buffer for new features instead of stabilization. |

### Dec 27–28 (Sun–Mon) — Full regression and responsive QA

| Field | Detail |
|---|---|
| **Expected outcome** | Full regression at 360 / 768 / 1280; RTL check; validation, empty/error states, CRUD, filters, and navigation verified. |
| **Responsible** | Lead; all members |
| **Dependencies** | All features merged |
| **Definition of completion** | Regression checklist completed; defects logged and triaged; `flutter analyze` and `flutter test` pass. |
| **Risks / blockers** | Discovering late architectural defects; insufficient time for fixes. |

### Dec 29 (Tue) — Final freeze and rehearsal

| Field | Detail |
|---|---|
| **Expected outcome** | Final build frozen; final rehearsal; screenshots and demo script ready. |
| **Responsible** | Lead |
| **Dependencies** | Dec 27–28 QA |
| **Definition of completion** | Sign-off checklist complete; no unmerged changes; fallback materials ready. |
| **Risks / blockers** | Last-minute changes; environment differences. |

### Dec 30 (Wed) — Final delivery

| Field | Detail |
|---|---|
| **Expected outcome** | Final academic demonstration and delivery. |
| **Responsible** | Lead presents; all members support |
| **Dependencies** | Dec 29 freeze |
| **Definition of completion** | Final demo delivered; repository state documented; known limitations stated honestly. |
| **Risks / blockers** | Device/emulator failure; missing final screenshots. |

---

## 9. Workload Summary

| Member | M1 Issues | M2 Issues | Total |
|---|---|---|---|
| Abdulrahman Al-Zubaidi | 5 | 1 | 6 |
| Mohammed Al-Wajeeh | 4 | 2 | 6 |
| Abdulrahman Al-Hubaishi | 1 | 8 | 9 |
| Mohammed Sharaf Al-Qadhi | 3 | 2 | 5 |
| **Total** | **13** | **13** | **26** |

**Interpretation:**

- The Lead is the critical path in M1; any foundation delay cascades to everyone.
- Al-Wajeeh has the heaviest M1 feature load (four Issues in three working days).
- Al-Hubaishi has the heaviest M2 load (eight Issues), but more calendar time.
- Sharaf has capacity in M2 to support integration and QA.

---

## 10. Critical Path

### M1 critical path

```text
TAR-01 → TAR-03 → TAR-06 → TAR-09 → TAR-15 → TAR-17 → TAR-18
```

Parallel branch: `TAR-02 → TAR-04 → TAR-05`.

### M2 critical path

```text
TAR-20 → TAR-21
TAR-17 + TAR-20 → TAR-22 → TAR-23
TAR-24 → TAR-25
All → TAR-26
```

**Rule:** protect the critical path. A cosmetic change must never delay a critical-path PR.

---

## 11. Risks and Mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| Foundation (1–3) slips past Dec 9 | All feature work slips | Lead prioritizes 1–3; freeze shared architecture after Dec 9; feature members prepare only. |
| Al-Wajeeh's four M1 Issues are too many | Farms demo incomplete | Fallback: demo farms read-only if 10 is not ready; move 10 to M2 only with Lead approval and honest reporting. |
| Al-Hubaishi has eight M2 Issues | Reports/users/settings slip | Follow the sequence strictly; Sharaf and Al-Wajeeh support with QA and shared widgets; if 23 is at risk, keep 22 and report 23 as deferred, never as done. |
| Missing shared components | Duplicate work and conflicts | Lead publishes the component list on Dec 7; members request `[Shared]` Issues. |
| Merge conflicts in shared files | Lost work | Only the Lead edits shared files; members rebase daily; never copy the whole project over the repo. |
| Mohammed Al-Wajeeh's username unverified | Cannot assign/invite | Keep work local and PR-based; verify username before assignment. |
| No branch protection / CI | Unreviewed changes reach `main` | Manual rule: no direct commits to `main`; Lead reviews every PR. |
| Exam/other commitments | Lost days | Use Dec 12 afternoon, Dec 13, and Dec 25–26 as buffers. |
| Demo environment failure | Bad demonstration | Prepare screenshots/video and a second device/emulator. |
| Scope creep | Missed deadlines | Anything not in M1/M2 becomes a new Issue after Dec 30. |

---

## 12. Definition of Done

### M1 — First Demonstration

- [ ] All 13 M1 Issues are merged and closed with evidence.
- [ ] The 9-step demo flow works end to end with mock data.
- [ ] `flutter analyze` is clean.
- [ ] No overflow at 360 / 768 / 1280 on the demonstrated screens.
- [ ] RTL and Arabic text are correct.
- [ ] Screenshots are collected.
- [ ] The demo script is rehearsed twice.
- [ ] Incomplete items are listed honestly.

### M2 — Final Delivery

- [ ] All 26 Issues are merged and closed with evidence.
- [ ] Every screen is reachable through navigation.
- [ ] No dead buttons.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] Loading / empty / error / success states exist.
- [ ] `flutter analyze` and `flutter test` pass.
- [ ] Final screenshots and documentation are ready.
- [ ] No database, backend, IoT, or AI was introduced.

---

## 13. Change Control

- The deadlines are fixed and must not be changed.
- A milestone change requires the Lead's explicit approval and a comment on the Issue.
- An Issue may move from M1 to M2 only if:
  1. Its dependency is not merged, or
  2. It cannot be completed honestly by Dec 12, and
  3. The move is recorded in `MILESTONE_SCOPE.md` and the daily tracker.
- Do not mark an Issue complete to make a milestone look finished.
- Do not add new features before Dec 30 unless they replace an equal-scope item.
