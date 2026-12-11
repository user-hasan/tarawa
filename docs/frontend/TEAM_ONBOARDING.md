# TARAWA — Team Onboarding Guide

> **Version:** 1.0 — **Date:** 2026-12-06
> **Audience:** third-year IT students joining the TARAWA frontend team.
> **Language:** Arabic is the working language; English is used for code, branches, commits, and technical terms.

This guide is the entry point for every team member. It explains the project, the rules, and the exact workflow from receiving an Issue to merging a Pull Request.

> **Fixed deadlines — do not change:**
> - **First doctor demonstration:** **2026-12-14** — approximately 50% working prototype.
> - **Final project delivery:** **2026-12-30** — complete features, integration, testing, and polish.
>
> The exact scope and the daily schedule are in [`MILESTONE_SCOPE.md`](MILESTONE_SCOPE.md) and [`EXECUTION_ROADMAP.md`](EXECUTION_ROADMAP.md). Do not claim a feature is done unless its PR is reviewed, merged, analyzed, and visually checked.

**Related documents:**

- [`TEAM_OWNERSHIP.md`](TEAM_OWNERSHIP.md) — who owns which files.
- [`UI_DEVELOPMENT_PLAN.md`](UI_DEVELOPMENT_PLAN.md) — design system, architecture, data contracts.
- [`ISSUE_BACKLOG.md`](ISSUE_BACKLOG.md) — the 26 tasks and acceptance criteria.
- [`TASK_DEPENDENCIES.md`](TASK_DEPENDENCIES.md) — execution order and blockers.
- [`EXECUTION_ROADMAP.md`](EXECUTION_ROADMAP.md) — the Dec 6–30 schedule and fixed deadlines.
- [`MILESTONE_SCOPE.md`](MILESTONE_SCOPE.md) — exact scope of each milestone and the Issue mapping.
- [`DAILY_TEAM_TRACKER.md`](DAILY_TEAM_TRACKER.md) — daily progress table and reporting template.
- [`INTEGRATION_AND_QA_PLAN.md`](INTEGRATION_AND_QA_PLAN.md) — integration sequence, review checklist, and QA.
- [`TEAM_READINESS_CHECKLIST.md`](TEAM_READINESS_CHECKLIST.md) — what is ready and what is pending.
- [`team/`](team/) — individual assignment documents.

---

## 1. What Is TARAWA?

**TARAWA | طراوة** is an academic Flutter prototype for a **Smart Agricultural & Environmental Monitoring System**. It focuses on **irrigation water quality monitoring** in **Ibb Governorate, Yemen**.

The prototype connects, in one workflow:

- Farmers and farms.
- Irrigation water sources.
- Field water tests.
- Laboratory results.
- Crops and their safety status.
- Alerts, reports, users, and settings.

TARAWA is currently **frontend-first**. The goal is to design and validate the user experience, the information architecture, and a modular Flutter structure before adding real persistence, backend services, sensors, or AI.

---

## 2. Research Problem and Project Objectives

### 2.1 Research problem

Irrigation water quality affects soil, crops, productivity, and the people who depend on farming. In practice, water-quality information is often fragmented:

- Water sources are not consistently documented or linked to farms.
- Field measurements are recorded irregularly and are hard to compare over time.
- Laboratory reports are separated from the farm and crop records they belong to.
- Potential pollution indicators may be noticed too late.
- There is no single view linking a source, its tests, its laboratory results, the irrigated crops, and any alerts.

This makes basic questions difficult: *Which source irrigates this farm? When was it last tested? What did the laboratory say? Is there a pattern that needs attention?*

### 2.2 Project objectives

1. Design a consistent visual identity for an agricultural and environmental monitoring system.
2. Build a responsive Flutter interface for phones, tablets, and desktop-sized screens.
3. Represent farmers, farms, water sources, water tests, laboratory results, crops, alerts, reports, users, and settings.
4. Link water-quality information to the farms and crops it affects.
5. Provide dashboards, lists, filters, detail pages, forms, and reports.
6. Use realistic mock data and in-memory state during the prototype phase.
7. Keep the architecture ready for future SQLite, backend, IoT, and AI integration.
8. Document ownership, workflow, and acceptance criteria so the team can collaborate without conflicts.
9. Validate the prototype through responsive UI review, `flutter analyze`, and manual testing.

---

## 3. Current Prototype Scope

### 3.1 In scope

- Interactive Flutter UI for all planned modules.
- Responsive layouts at **360**, **768**, and **1280** pixels.
- Mock data and in-memory repositories.
- Create, read, update, and delete interactions.
- Search, filters, sorting, validation, dialogs, and loading/empty/error states.
- A feature-first architecture under `lib/`.
- Documentation and a GitHub-based team workflow.
- An organized asset system for future branding, icons, and illustrations.

### 3.2 Explicitly out of scope

- SQLite or any database.
- Backend, REST API, or real authentication.
- Real IoT sensor connectivity.
- Real AI or machine-learning processing.
- External laboratory system integration.
- Push notifications or production deployment.
- Adding third-party packages without the project lead's approval.

> Do not describe planned features as already implemented. The prototype must remain honest about what exists today.

---

## 4. What Is Implemented and What Is Planned

| Area | Status |
|---|---|
| Flutter project and Android host | ✅ Created |
| Project documentation under `docs/frontend/` | ✅ Created |
| 26 GitHub Issues and project labels | ✅ Created |
| Pull Request template | ✅ Created |
| Asset folder structure and naming guide | ✅ Created |
| Project banner (`assets/images/branding/tarawa_banner.webp`) | ✅ Added |
| Design system and theme | ✅ Done — TAR-01 (merged to `main`) |
| App shell, navigation, and routing | 🟨 Implemented on `feature/TAR-02-app-shell` (`8bb4fc2`), pushed — awaiting merge to `main` (TAR-02) |
| Domain models, mock data, and in-memory repositories | ⏳ Planned — TAR-03 |
| Authentication UI and mock session | ⏳ Planned — TAR-04 |
| Dashboard | ⏳ Planned — TAR-05 |
| Feature screens | ⏳ Planned — Phases 2–4 |
| SQLite / backend / IoT / AI | ❌ Outside the current scope |
| `lib/main.dart` | Entry point wired to the TAR-02 router/shell (Lead-owned) |

**Current reality:** TAR-01 design system is merged to `main`; TAR-02 shell/navigation/routing is implemented on `feature/TAR-02-app-shell` and pushed, awaiting merge. Feature screens are still placeholders and not yet implemented.

---

## 5. Application Modules

| Module | Purpose | Phase | Primary owner |
|---|---|---|---|
| Authentication | Demo login, session state, and access to the shell. | 1 | Project Lead |
| Dashboard | KPIs, water-quality summary, recent alerts, activity. | 1 | Project Lead |
| Farmers | Farmer profiles, contacts, linked farms. | 2 | Mohammed Al-Wajeeh |
| Farms | Farm records, owners, regions, areas, linked crops. | 2 | Mohammed Al-Wajeeh |
| Crops | Crop records, farm and water-source links, status. | 2 | Abdulrahman Al-Hubaishi |
| Water Sources | Wells, springs, canals, tanks, and other sources. | 3 | محمد شرف الدين (Mohammed Sharaf Al-Qadhi) |
| Water Tests | pH, salinity, turbidity, temperature, inspector, date. | 3 | محمد شرف الدين (Mohammed Sharaf Al-Qadhi) |
| Laboratory Results | Laboratory reports linked to water sources. | 3 | محمد شرف الدين (Mohammed Sharaf Al-Qadhi) |
| Alerts | Severity, type, source, and status workflow. | 4 | Abdulrahman Al-Hubaishi |
| Reports | Statistics, charts, filters, and detailed reports. | 4 | Abdulrahman Al-Hubaishi |
| Users | Demo users, roles, and displayed permissions. | 4 | Abdulrahman Al-Hubaishi |
| Settings | Account and application preferences (demo only). | 4 | Abdulrahman Al-Hubaishi with Lead review |

---

## 6. Current Flutter Architecture

TARAWA follows a **feature-first** architecture:

```text
lib/
├── core/
│   ├── constants/          # shared constants
│   ├── theme/              # colors, spacing, text styles, ThemeData
│   ├── utils/              # validators, formatters, responsive helpers
│   └── widgets/            # basic reusable widgets
├── shared/
│   ├── layouts/            # AppShell, Sidebar, TopBar, BottomNav (planned structure — see implementation note below)
│   ├── components/         # components shared by more than one feature
│   └── mock_data/          # the single mock seed source
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── farmers/
│   ├── farms/
│   ├── crops/
│   ├── water_sources/
│   ├── water_tests/
│   ├── lab_results/
│   ├── alerts/
│   ├── reports/
│   ├── users/
│   └── settings/
├── routes/                 # central route table (Lead-owned)
└── main.dart               # entry point only (Lead-owned)
```

> **TAR-02 implementation note (2026-12-11):** the shell is implemented as one consolidated file at `lib/features/shell/app_shell.dart` (plus `app_logo.dart`), not under `shared/layouts/`. The demo login entry page lives at `lib/features/login/login_page.dart` until TAR-04. Both locations are Lead-owned.

Each feature should eventually contain:

```text
lib/features/<feature>/
├── models/                 # feature models, when needed
├── data/                   # repositories / data access for the feature
├── screens/                # full screens and pages
└── widgets/                # feature-specific widgets
```

### 6.1 Dependency rules

- `features/*` may depend on `core/` and `shared/`, **never the reverse**.
- `core/` must not import any feature.
- `shared/` must not import a specific feature.
- A feature must not import another feature's screens or private widgets. Share through `shared/components` or `core/widgets`.
- The data layer must not import Flutter widgets.
- `main.dart`, `routes/`, `core/theme/`, and `shared/` are owned by the Project Lead.

### 6.2 State and data

- `AppStore extends ChangeNotifier` holds lists, CRUD operations, and session state.
- `AppScope extends InheritedNotifier<AppStore>` exposes the store to the widget tree.
- Each feature uses an **abstract repository** (for example, `FarmerRepository`) rather than raw data.
- The current implementation is an **in-memory repository** backed by `lib/shared/mock_data/mock_seed.dart`.
- Later, a SQLite or API repository can implement the same contract without rewriting screens.
- Loading delays belong in the mock data layer (`Future.delayed`), not inside widgets.

---

## 7. Design System and UI/UX Requirements

### 7.1 Colors

| Token | Hex | Use |
|---|---|---|
| `primary` | `#1B5E3A` | Deep Agricultural Green — identity, primary buttons, links |
| `primaryDark` | `#124029` | Pressed states and contrast |
| `primaryLight` | `#E6F0EA` | Light active backgrounds |
| `secondary` | `#4CAF50` | Fresh Green — secondary emphasis, positive indicators |
| `secondaryLight` | `#E8F5E9` | Success chip backgrounds |
| `background` | `#FAF8F3` | Warm Off-White application background |
| `surface` | `#FFFFFF` | Cards and dialogs |
| `surfaceAlt` | `#F3F0E8` | Alternating rows and sections |
| `textPrimary` | `#263238` | Primary text |
| `textSecondary` | `#6B7280` | Secondary text and labels |
| `border` | `#E4E0D6` | Borders and dividers |
| `success` | `#2E7D32` | Success state |
| `warning` | `#EF6C00` | Warning state |
| `danger` | `#C62828` | Danger state |
| `info` | `#1565C0` | Informational state |
| `disabled` | `#BDBDBD` | Disabled controls |

### 7.2 Typography

- Use the platform default font (Roboto / system) so Arabic and English work without extra assets.
- Do not use `letterSpacing` with Arabic text.
- Sizes: display 32/700, headline 24/600, title 20/600, subtitle 16/600, body 16/400, body small 14/400, button 14/600, label 12/500.

### 7.3 Spacing, radius, and elevation

- Spacing scale: `4, 8, 12, 16, 24, 32, 48`.
- Radius: `8` small fields, `12` buttons/inputs, `16` cards, `24` dialogs/bottom sheets.
- Elevation: `0–2` only. Light card shadow; no heavy gradients or shadows.
- Border width: `1px` using the `border` color.

### 7.4 Status colors

| State | Token | Examples |
|---|---|---|
| Success | `success` | Active farm, good water test, completed report |
| Warning | `warning` | Needs attention, medium alert, pending report |
| Danger | `danger` | Potential pollution, critical alert, non-compliant source |
| Neutral | `textSecondary` | Unknown / not recorded |
| Info | `info` | General notes and information |

> Water-quality ranges in the prototype are **illustrative UI ranges only**. They are not official health or scientific standards. Always show the disclaimer: «نطاقات تجريبية للعرض — غير معتمدة علميًا».

### 7.5 Responsive rules

| Range | Width | Navigation |
|---|---|---|
| Compact | `< 600` | Floating bottom bar (5 items) + frosted curved Drawer for the rest |
| Medium | `600–1023` | Navigation Rail + Top Bar (icon-only at 600–839; extended with labels from 840px) |
| Expanded | `≥ 1024` | Fixed Sidebar + Top Bar + content area |

- No overflow at **360**, **768**, or **1280**.
- Grids move from 1 → 2 → 3/4 columns.
- Tables become card lists on phones.
- Touch targets are at least `48×48`.
- Text must not be clipped.
- Use `SafeArea` and `SingleChildScrollView` when needed.
- Default to RTL with the ability to support LTR.
- TAR-02 visual verification at 360 / 768 / 1280 was manual and accepted by the Lead; no official screenshots are stored in the repository for this stage.
- The TAR-02 `/login` page is a demo entry only (single button, no credential form) until real authentication lands in TAR-04; the disabled demo-profile menu item is intentionally unavailable for now.

### 7.6 Mandatory UI states

Every data screen must support:

1. **Loading** — skeleton or progress indicator, not a blank screen.
2. **Empty** — icon, message, and an action such as «أضف أول مزارع».
3. **Error** — clear message and a retry action.
4. **Success** — SnackBar or banner after add/edit/delete.
5. **Confirmation** — dialog before delete or a sensitive status change.

---

## 8. Coding Standards

- Use **Dart null safety**; avoid unjustified `!`.
- File names: `snake_case.dart`. Class names: `PascalCase`.
- Widgets: `PascalCase`; private widgets start with `_`.
- Prefer `const` constructors where possible.
- Keep screens focused; extract reusable pieces into `widgets/`.
- Do not hardcode colors, spacing, or text styles; use `core/theme` tokens.
- Do not duplicate the same widget across features; move it to `shared/components` after coordination.
- Every visible button must do something real. No dead buttons or accidental placeholders.
- Do not add a package without the Project Lead's approval and a separate Issue.
- Do not edit `main.dart`, `routes/`, `core/theme/`, `shared/`, `pubspec.yaml`, or Android settings without approval.
- Run `flutter format .` (or format the files you changed) before submitting.
- Run `flutter analyze` and fix all new issues.
- Comments should explain **why**, not restate the code.
- Keep Arabic user-facing text clear and consistent.

---

## 9. Mock Data Approach

- **One source of truth:** `lib/shared/mock_data/mock_seed.dart`.
- Do not duplicate seed data inside screens or widgets.
- IDs are stable strings: `farmer-001`, `farm-001`, `ws-001`, `wt-001`, `lab-001`, `crop-001`, `alert-001`, `user-001`.
- Relationships must be valid: every `ownerId`, `farmId`, and `sourceId` points to an existing record.
- Dates are `DateTime` values; display them through a shared formatter.
- Minimum seed size: 8 farmers, 10 farms, 10 crops, 6 water sources, 12 water tests, 8 lab results, 10 alerts, 4 users.
- Distribute statuses so that success, warning, danger, and neutral states are all visible.
- CRUD changes remain in memory and reset when the app restarts. This is intentional for the prototype.
- Water-quality ranges are demo-only and must be labeled as such.

---

## 10. Git and GitHub Workflow

```text
Issue → Branch → Implementation → Local checks → Pull Request → Review → Merge
```

### 10.1 Rules

- `main` is the stable, demonstrable branch.
- **Never commit directly to `main`.**
- One Issue per task; one branch per task.
- Link the Issue in the Pull Request: `Closes #<number>`.
- At least one review is required; shared/core changes require the Project Lead.
- `flutter analyze` must pass before review.
- Include screenshots at 360 / 768 / 1280.
- Do not modify files you do not own.
- Do not delete or rewrite someone else's work.
- Do not create duplicate Issues; search first.
- Do not assign Issues to GitHub users unless their usernames are verified.

### 10.2 Branch naming

```text
feature/<area>-<short-task>
fix/<area>-<short-bug>
docs/<short-topic>
```

Examples:

```text
feature/farmers-list
feature/farms-crud
feature/water-tests
feature/reports-statistics
fix/farmers-search-empty-state
docs/team-onboarding
```

### 10.3 Commit messages

```text
feat(farmers): add searchable farmer list
feat(water-tests): validate pH input range
fix(dashboard): prevent overflow on compact width
docs(frontend): add team onboarding guide
```

---

## 11. Clone and Run the Project

### 11.1 Prerequisites

- Flutter SDK compatible with Dart `^3.13.7` (the project was developed with Flutter 3.47.x).
- Android Studio or VS Code with the Flutter extension.
- Android SDK and an emulator or physical device.
- Git.
- Access to the private repository `user-hasan/tarawa`.

Verify:

```bash
flutter --version
flutter doctor
```

### 11.2 Clone and run

```bash
git clone https://github.com/user-hasan/tarawa.git
cd tarawa
flutter pub get
flutter analyze
flutter run
```

If the repository is already cloned:

```bash
git checkout main
git pull
flutter pub get
flutter analyze
flutter run
```

### 11.3 Notes

- No backend URL, API key, or `.env` file is required.
- No database setup is required.
- No IoT or AI service is required.
- Android is the configured host platform; other platforms are not yet validated.
- If assets look stale after a rename or replacement, run `flutter clean` then `flutter pub get`.

---

## 12. Select and Work on an Assigned Issue

1. Open the GitHub Issues list.
2. Filter by your area, phase, or priority.
3. Read the **entire** Issue: goal, scope, implementation checklist, expected files, dependencies, acceptance criteria, testing, and branch name.
4. Confirm that all dependencies are merged into `main`. If not, do not start; comment on the Issue and wait.
5. Comment on the Issue to say you are starting, for example: «سأبدأ العمل على هذه المهمة».
6. Create your branch from the latest `main`.
7. Implement only the Issue scope. If you discover extra work, open a new Issue or ask the Lead.
8. Run local checks and attach screenshots.
9. Open a Pull Request and request review.

> If you cannot start because a shared component or route is missing, comment on the Issue and tag the Lead. Do not create a duplicate shared component.

---

## 13. Create a Feature Branch

```bash
git checkout main
git pull origin main
git checkout -b feature/<area>-<short-task>
```

Examples:

```bash
git checkout -b feature/farmers-list
git checkout -b feature/water-tests
git checkout -b feature/reports-statistics
```

Keep your branch up to date:

```bash
git fetch origin
git rebase origin/main
```

Resolve conflicts only in files you own. If the conflict is in a shared file, contact its owner.

---

## 14. Submit a Pull Request

1. Push your branch:

   ```bash
   git push -u origin feature/<area>-<short-task>
   ```

2. Open a Pull Request on GitHub.
3. Use the repository template `.github/PULL_REQUEST_TEMPLATE.md`.
4. Fill in:
   - Description of what changed and why.
   - `Closes #<issue-number>`.
   - Type of change.
   - Feature/folder and affected screens.
   - Shared files touched (normally none).
   - Screenshots for 360 / 768 / 1280.
   - The full checklist.
5. Request review from the Project Lead and, when possible, another member.
6. Do not merge your own PR without approval.

### 14.1 PR title examples

```text
feat(farmers): add searchable farmer list
feat(water-tests): add new test form with validation
fix(reports): reset filters correctly
docs(frontend): add team onboarding package
```

---

## 15. Code Review and Merging

### 15.1 Reviewer checklist

- The change matches the linked Issue and acceptance criteria.
- No unrelated files or features are included.
- No shared architecture was changed without approval.
- Every visible button works.
- Search, filters, CRUD, validation, and dialogs work.
- Loading, empty, error, and success states exist.
- No overflow at 360 / 768 / 1280.
- Design tokens are used; no random colors or spacing.
- `flutter analyze` is clean.
- Screenshots are attached.
- No new dependencies.

### 15.2 Merging

- At least one approval is required.
- Shared/core changes require the Project Lead's approval.
- The author addresses all review comments.
- Merge only after approval and a passing `flutter analyze`.
- Delete the feature branch after merge (optional but recommended).
- Do not rewrite `main` history.

> The repository is private and on a free GitHub plan, so branch protection may not be enforceable. The team must follow the rules manually until protection or CI is available.

---

## 16. Test and Validate Changes

### 16.1 Required checks

```bash
flutter analyze
flutter test
```

- `flutter analyze` must report **No issues found**.
- Run `flutter test` when tests exist. Add a small test when you change shared data logic.

### 16.2 Manual checks

- Open every screen you changed.
- Test every button, link, form, filter, and dialog.
- Test validation with empty and invalid values.
- Test add, edit, delete, and cancel.
- Test loading, empty, error, and success states.
- Test at **360**, **768**, and **1280** widths.
- Check RTL text, clipping, overflow, and touch target sizes.
- Confirm that data changes appear immediately in lists and the dashboard.
- Confirm that mock data resets correctly after restart.

### 16.3 Evidence for the PR

- Screenshots at 360 / 768 / 1280.
- A short note about what was tested.
- Any known limitation or follow-up Issue.

---

## 17. Communication and First Week

- Discuss technical details in the Issue, not in private chats.
- Report blockers early.
- Send a short weekly update: what was done, what is next, what is blocked.
- Do not change the design system or navigation without the Lead's approval.
- Ask before adding a dependency, a shared component, or a new route.

### First-week checklist for every member

- [ ] Read this guide.
- [ ] Read `TEAM_OWNERSHIP.md`, `UI_DEVELOPMENT_PLAN.md`, and your individual task file.
- [ ] Clone the repository and run `flutter pub get` and `flutter analyze`.
- [ ] Confirm access to the GitHub repository.
- [ ] Find your assigned Issues and read their acceptance criteria.
- [ ] Wait for Phase 1 dependencies before starting feature work.
- [ ] Introduce yourself in the relevant Issue or team channel.
- [ ] Ask the Lead any question that blocks you.

---

## 18. Glossary

| Term | Meaning |
|---|---|
| **Issue** | A GitHub task with a goal, scope, and acceptance criteria. |
| **Branch** | A separate line of work; never work directly on `main`. |
| **Pull Request (PR)** | A request to merge your branch into `main` after review. |
| **Merge** | Combining an approved branch into `main`. |
| **Rebase** | Replaying your commits on top of the latest `main`. |
| **Mock data** | Realistic fake data used during the prototype phase. |
| **Widget** | A Flutter UI building block. |
| **Route** | A named screen path such as `/farmers`. |
| **Repository** | A data-access contract; the current implementation is in-memory. |
| **ChangeNotifier** | A Flutter class that notifies listeners when state changes. |
| **InheritedNotifier** | A widget that exposes a notifier to the widget tree. |
| **Responsive** | A layout that adapts to phone, tablet, and desktop widths. |
| **RTL** | Right-to-left layout, required for Arabic. |
| **Definition of Done** | The checklist that must be true before a task is considered complete. |

---

## 19. Core Working Rule

**Build the interface first. Keep the data mocked. Keep the architecture clean. Do not claim features that are not implemented.**

If you are unsure, ask on the Issue. A short question is always cheaper than a large merge conflict.

---

## 20. Deadlines, Local Development, and Daily Reporting

### 20.1 Fixed deadlines

| Milestone | Due date | Target |
|---|---|---|
| **First doctor demonstration** | **2026-12-14** | A coherent, integrated prototype covering the shell, dashboard, farmers, farms, crops list, water sources, water tests, and result status. |
| **Final project delivery** | **2026-12-30** | Remaining features, integration, regression testing, responsive improvements, and final polish. |

- The deadlines are fixed.
- Do not move an Issue between milestones without the Lead's approval.
- Do not mark partial work as complete to make a milestone look finished.
- The full schedule is in [`EXECUTION_ROADMAP.md`](EXECUTION_ROADMAP.md).

### 20.2 Local development and branch workflow

All members work locally on their own computers. The shared GitHub repository is the integration point.

1. **Clone once:**
   ```bash
   git clone https://github.com/user-hasan/tarawa.git
   cd tarawa
   flutter pub get
   ```
2. **Pull the latest `main` before starting a task:**
   ```bash
   git checkout main
   git pull origin main
   ```
3. **Create a separate feature branch for each Issue:**
   ```bash
   git checkout -b feature/<area>-<short-task>
   ```
4. **Implement and test locally.**
5. **Run `flutter analyze`** and fix every new issue.
6. **Commit meaningful changes** with a clear message:
   ```bash
   git add <files>
   git commit -m "feat(farmers): add searchable farmer list"
   ```
7. **Push the feature branch:**
   ```bash
   git push -u origin feature/<area>-<short-task>
   ```
8. **Open a Pull Request** linked to the Issue with `Closes #<number>`.
9. **The Project Lead reviews the changes.**
10. **Merge only after acceptance.**

**Rules:**

- Never work directly on `main`.
- Never overwrite another member's work by copying the entire project over the repository.
- Keep Pull Requests focused and reasonably small.
- Do not modify shared files without coordination with the Lead.
- The Project Lead owns shared architecture and integration.
- Resolve merge conflicts carefully; never discard a teammate's work.
- No unreviewed changes may enter `main`.

### 20.3 Daily reporting

Each member posts a short update **before 21:00** every working day, in the team channel or as an Issue comment:

```text
Date:
Completed:
Current Issue / branch:
Planned next:
Blockers:
PR link:
```

- Say “no blocker” explicitly when there is none.
- Include the Issue number and branch name.
- Do not report “done” without a merged PR.
- The Lead records the update in [`DAILY_TEAM_TRACKER.md`](DAILY_TEAM_TRACKER.md).

### 20.4 Escalation of blockers

| Situation | Action |
|---|---|
| Blocker older than 4 working hours | Comment on the Issue, tag the Lead, describe what was tried. |
| Dependency not merged | Do not start; comment on the Issue and tag the Lead. |
| Shared file needs a change | Open a `[Shared]` Issue; do not edit the file. |
| PR has no review for 24 hours | Ping the Lead in the daily update. |
| Two members need the same file | Stop; ask the Lead to split or sequence the work. |
| Milestone deadline at risk | Raise it immediately; the Lead decides the fallback. |
| P0 defect (crash/demo blocker) | Notify the Lead within 2 hours. |

### 20.5 What “done” means

An Issue is done only when:

- The branch is based on the latest `main`.
- The PR is linked with `Closes #<number>`.
- `flutter analyze` is clean.
- `flutter test` passes when tests exist.
- The screen works at 360 / 768 / 1280.
- RTL and Arabic text are correct.
- Loading / empty / error / success states exist.
- Screenshots are attached.
- The Lead reviewed and merged the PR.
- The Issue is closed.

Files being created is **not** evidence of completion.
