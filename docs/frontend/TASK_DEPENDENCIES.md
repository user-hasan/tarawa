# TARAWA — Task Dependencies & Execution Order

> **Version:** 1.0 — **Date:** 2026-12-06
> **Scope:** frontend prototype only — mock data, in-memory state, no backend.
> **Source of truth:** [`ISSUE_BACKLOG.md`](ISSUE_BACKLOG.md), [`TEAM_OWNERSHIP.md`](TEAM_OWNERSHIP.md).

This document explains **what must be merged before what**, so nobody starts a screen that depends on a missing model, route, or shared component.

---

## 1. Dependency Rules in One Paragraph

`TAR-01` (theme) is the root. `TAR-02` (shell/routing) and `TAR-03` (models/store) depend on it. `TAR-04` (auth) depends on all three. `TAR-05` (dashboard) depends on auth and the store. Feature work starts only after Phase 1 is merged: Farmers first, then Farms, then Crops and Water Sources, then Alerts and Reports, then Users and Settings, and finally Integration. Shared files are never edited by feature members.

---

## 2. Full Dependency Table

| ID | Task | Owner | Phase | Depends on | Blocks |
|---|---|---|---|---|---|
| TAR-01 | Design System & App Theme | Lead | 1 | — | TAR-02, TAR-03 |
| TAR-02 | App Shell, Navigation & Routing | Lead | 1 | TAR-01 | TAR-04, all feature screens |
| TAR-03 | Domain Models, Mock Data & Repositories | Lead | 1 | TAR-01 | TAR-04, all feature screens |
| TAR-04 | Authentication UI & Mock Session | Lead | 1 | TAR-01, TAR-02, TAR-03 | TAR-05 |
| TAR-05 | Dashboard Overview & KPIs | Lead | 1 | TAR-01–TAR-04 | TAR-26 |
| TAR-06 | Farmers — List, Search & Filters | Mohammed Al-Wajeeh | 2 | TAR-01, TAR-02, TAR-03 | TAR-07, TAR-08, TAR-09 |
| TAR-07 | Farmers — Create, Edit & Delete | Mohammed Al-Wajeeh | 2 | TAR-06 | TAR-26 |
| TAR-08 | Farmer — Details Page | Mohammed Al-Wajeeh | 2 | TAR-06 | TAR-26 |
| TAR-09 | Farms — List, Search & Filters | Mohammed Al-Wajeeh | 2 | TAR-01–TAR-03, TAR-06 | TAR-10, TAR-11, TAR-12, TAR-15 |
| TAR-10 | Farms — Create, Edit & Delete | Mohammed Al-Wajeeh | 2 | TAR-09 | TAR-26 |
| TAR-11 | Farm — Details Page | Mohammed Al-Wajeeh | 2 | TAR-09 | TAR-26 |
| TAR-12 | Crops — List, Search & Filters | Abdulrahman Al-Hubaishi | 2 | TAR-01–TAR-03, TAR-09 | TAR-13, TAR-14 |
| TAR-13 | Crops — Create, Edit & Delete | Abdulrahman Al-Hubaishi | 2 | TAR-12 | TAR-26 |
| TAR-14 | Crop — Details & Status | Abdulrahman Al-Hubaishi | 2 | TAR-12 | TAR-26 |
| TAR-15 | Water Sources — List, Search & Filters | Mohammed Sharaf | 3 | TAR-01–TAR-03, TAR-09 | TAR-16, TAR-17, TAR-19, TAR-20 |
| TAR-16 | Water Sources — Create/Edit/Delete & Details | Mohammed Sharaf | 3 | TAR-15 | TAR-26 |
| TAR-17 | Water Tests — List & New Test Form | Mohammed Sharaf | 3 | TAR-15 | TAR-18, TAR-22 |
| TAR-18 | Water Test — Details & Result Status | Mohammed Sharaf | 3 | TAR-17 | TAR-26 |
| TAR-19 | Lab Results — List & Report Details | Mohammed Sharaf | 3 | TAR-15 | TAR-26 |
| TAR-20 | Alerts — List, Filters & Severity | Abdulrahman Al-Hubaishi | 4 | TAR-01–TAR-03, TAR-15 | TAR-21, TAR-22 |
| TAR-21 | Alert — Details & Status Workflow | Abdulrahman Al-Hubaishi | 4 | TAR-20 | TAR-26 |
| TAR-22 | Reports — Statistics & Charts | Abdulrahman Al-Hubaishi | 4 | TAR-17, TAR-20 | TAR-23 |
| TAR-23 | Reports — Filters & Detailed Report | Abdulrahman Al-Hubaishi | 4 | TAR-22 | TAR-26 |
| TAR-24 | Users — Management & Roles | Abdulrahman Al-Hubaishi | 4 | TAR-01–TAR-03 | TAR-25 |
| TAR-25 | Settings — Account & App | Abdulrahman Al-Hubaishi + Lead | 4 | TAR-24 | TAR-26 |
| TAR-26 | Integration, Responsive QA & Analyze | Lead + everyone | 5 | All tasks | — |

---

## 3. Dependency Graph

```text
TAR-01 Theme
├── TAR-02 Shell / Routing
│   └── TAR-04 Auth
└── TAR-03 Models / Mock Data / Store
    └── TAR-04 Auth
        └── TAR-05 Dashboard

Phase 1 complete
│
├── TAR-06 Farmers List
│   ├── TAR-07 Farmers CRUD
│   ├── TAR-08 Farmer Details
│   └── TAR-09 Farms List
│       ├── TAR-10 Farms CRUD
│       ├── TAR-11 Farm Details
│       ├── TAR-12 Crops List
│       │   ├── TAR-13 Crops CRUD
│       │   └── TAR-14 Crop Details
│       └── TAR-15 Water Sources List
│           ├── TAR-16 Water Sources CRUD & Details
│           ├── TAR-17 Water Tests
│           │   └── TAR-18 Water Test Details
│           ├── TAR-19 Lab Results
│           └── TAR-20 Alerts List
│               └── TAR-21 Alert Details
│
├── TAR-24 Users
│   └── TAR-25 Settings
│
└── TAR-22 Reports (needs TAR-17 + TAR-20)
    └── TAR-23 Report Filters

All tasks
└── TAR-26 Integration, Responsive QA & Analyze
```

---

## 4. Critical Path

```text
TAR-01 → TAR-03 → TAR-06 → TAR-09 → TAR-15 → TAR-17 → TAR-20 → TAR-22 → TAR-26
```

Any delay on this path delays the final integration. Protect it:

- Merge TAR-01, TAR-02, and TAR-03 early.
- Merge TAR-06 and TAR-09 before crops and water work starts.
- Merge TAR-15 and TAR-17 before alerts and reports.
- Do not let a member hold a critical-path PR for cosmetic changes.

---

## 5. Parallel Work Tracks

After Phase 1 is merged, three tracks can run in parallel:

| Track | Owner | Tasks |
|---|---|---|
| **Farm records** | Mohammed Al-Wajeeh | TAR-06 → TAR-07/08 → TAR-09 → TAR-10/11 |
| **Crops** | Abdulrahman Al-Hubaishi | TAR-12 → TAR-13/14 |
| **Water** | Mohammed Sharaf | TAR-15 → TAR-16/17/18/19 |

Then:

| Track | Owner | Tasks |
|---|---|---|
| **Alerts & Reports** | Abdulrahman Al-Hubaishi | TAR-20 → TAR-21 → TAR-22 → TAR-23 |
| **Users & Settings** | Abdulrahman Al-Hubaishi | TAR-24 → TAR-25 |

> Abdulrahman Al-Hubaishi owns two tracks. He should finish Crops before Alerts/Reports/Users/Settings, and not open more than one PR at a time.

---

## 6. Phase Gates

A phase is complete only when **all** its tasks are merged into `main` and `flutter analyze` is clean.

### Gate 1 — Foundation

- [x] TAR-01 merged.
- [ ] TAR-02 merged. (Implemented and pushed on `feature/TAR-02-app-shell` — awaiting merge; do not mark merged yet.)
- [ ] TAR-03 merged.
- [x] TAR-04 merged (PR #30; login-validation completion follow-up).
- [ ] TAR-05 merged.
- [ ] Lead announces Phase 1 complete in the team channel.
- [ ] Feature members may now create branches.

> **TAR-02 implementation note (2026-12-11):** implemented and pushed on `feature/TAR-02-app-shell` (`8bb4fc2`), awaiting merge into `main`. Approved decisions: shell consolidated in `lib/features/shell/app_shell.dart`; `/login` is a demo entry only (no authentication) until TAR-04; Navigation Rail is icon-only at 600–839px and extended from 840px.

### Gate 2 — Core records

- [ ] TAR-06, TAR-07, TAR-08 merged.
- [ ] TAR-09, TAR-10, TAR-11 merged.
- [ ] TAR-12, TAR-13, TAR-14 merged.
- [ ] Farmer → Farm → Crop relationships are visible in the UI.

### Gate 3 — Water monitoring

- [ ] TAR-15, TAR-16 merged.
- [ ] TAR-17, TAR-18 merged.
- [ ] TAR-19 merged.
- [ ] A water test updates its source's last-test date and status.

### Gate 4 — Decisions & oversight

- [ ] TAR-20, TAR-21 merged.
- [ ] TAR-22, TAR-23 merged.
- [ ] TAR-24, TAR-25 merged.
- [ ] Alerts appear on the dashboard and in reports.

### Gate 5 — Integration

- [ ] TAR-26 complete.
- [ ] All screens reachable.
- [ ] No dead buttons.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] `flutter analyze` clean.
- [ ] Final screenshots collected.

---

## 7. Merge Order for Shared Components

Shared components are Lead-owned. If a member needs one, the order is:

1. Member opens a `[Shared]` Issue with the component name, purpose, and screens that need it.
2. Lead approves the scope.
3. Lead implements or extends the component in `core/widgets` or `shared/components`.
4. Lead merges it into `main`.
5. Member rebases and uses it.

Do **not** create a private copy of a shared component inside a feature folder.

---

## 8. Blocked-By Reference

| If you are blocked by… | Do this |
|---|---|
| Missing route | Comment on the Issue, tag the Lead, wait for TAR-02 or a route PR. |
| Missing model or repository | Comment on TAR-03, tag the Lead, wait for the merge. |
| Missing shared component | Open a `[Shared]` Issue; do not duplicate it. |
| Missing farm or source data | Wait for TAR-09 or TAR-15; do not invent local seed data. |
| Conflicting edit in a shared file | Stop, contact the file owner, rebase after their merge. |
| Unclear acceptance criterion | Ask on the Issue before writing code. |

---

## 9. Per-Member Execution Order

### Project Lead

1. TAR-01
2. TAR-02
3. TAR-03
4. TAR-04
5. TAR-05
6. Review feature PRs
7. TAR-26 after all features are merged

### Mohammed Al-Wajeeh

1. TAR-06
2. TAR-08
3. TAR-07
4. TAR-09
5. TAR-11
6. TAR-10

### Abdulrahman Al-Hubaishi

1. TAR-12
2. TAR-14
3. TAR-13
4. TAR-24
5. TAR-20
6. TAR-21
7. TAR-22
8. TAR-23
9. TAR-25 (after Lead approval)

### Mohammed Sharaf

1. TAR-15
2. TAR-16
3. TAR-17
4. TAR-18
5. TAR-19

---

## 10. Rules That Prevent Rework

- Do not start a task whose dependency is not merged.
- Do not copy a model or repository into a feature folder.
- Do not invent seed data inside a screen.
- Do not add a route without the Lead.
- Do not add a dependency without an approved Issue.
- Rebase on `origin/main` before opening a PR.
- One Issue, one branch, one PR.
- If a dependency slips, report it early instead of starting blocked work.
