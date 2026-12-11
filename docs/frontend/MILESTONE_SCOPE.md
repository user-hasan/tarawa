# TARAWA — Milestone Scope

> **Version:** 1.0 — **Created:** 2026-12-06
> **Milestone 1:** `TARAWA — First Demonstration (Dec 14, 2026)` — due **2026-12-14**
> **Milestone 2:** `TARAWA — Final Delivery (Dec 30, 2026)` — due **2026-12-30**
> **Rule:** each Issue belongs to exactly one milestone. No duplicate Issues. No user assignment.

---

## 1. Why This Split

The split is based on **demonstrability and dependencies**, not on equal workload:

- M1 must produce one coherent workflow: launch → shell → dashboard → farmers → farms → crops → water sources → water test → result status.
- M2 completes the modules that are not required to demonstrate that workflow.
- An Issue moves to M1 only if the demo cannot be coherent without it.
- An Issue moves to M2 if it is separable and does not block the M1 flow.

**Result:** M1 = 13 Issues (50%), M2 = 13 Issues (50%). This matches the “approximately 50%” target without pretending that unfinished work is complete.

---

## 2. Milestone 1 — Exact Scope

### 2.1 Included Issues

| # | Title | Owner | Why it is required for the demo |
|---|---|---|---|
| 1 | Design System & App Theme | Lead | Every demonstrated screen must use one visual identity. |
| 2 | App Shell, Navigation & Routing | Lead | The demo starts with the shell and navigation. |
| 3 | Domain Models, Mock Data & In-Memory Repositories | Lead | All screens read the same mock data and relationships. |
| 4 | Authentication UI & Mock Session | Lead | The demo launches through login into the shell. |
| 5 | Dashboard Overview & KPIs | Lead | The demo’s second stop after navigation. |
| 6 | Farmers — List, Search & Filters | Al-Wajeeh | Required to view and find farmers. |
| 7 | Farmers — Create, Edit & Delete | Al-Wajeeh | Required to “manage” farmers, not only view them. |
| 9 | Farms — List, Search & Filters | Al-Wajeeh | Required to view farms. |
| 10 | Farms — Create, Edit & Delete | Al-Wajeeh | Required to “manage” farms. |
| 12 | Crops — List, Search & Filters | Al-Hubaishi | Required to view agricultural crops. |
| 15 | Water Sources — List, Search & Filters | Sharaf | Required to view registered water sources. |
| 17 | Water Tests — List & New Test Form | Sharaf | Required to enter or view a simulated water test. |
| 18 | Water Test — Details & Result Status | Sharaf | Required to display test results and basic status indicators. |

### 2.2 Explicitly Excluded from M1

| # | Title | Reason for exclusion |
|---|---|---|
| 8 | Farmer — Details Page | The farmers list and CRUD already demonstrate management; a separate details page is separable. |
| 11 | Farm — Details Page | The farms list and CRUD already demonstrate management; details are valuable but separable. |
| 13 | Crops — Create, Edit & Delete | The demo only requires viewing crops. |
| 14 | Crop — Details & Status | The demo only requires viewing crops. |
| 16 | Water Sources — Create/Edit/Delete & Details | The demo only requires viewing registered sources; the test form uses existing sources. |
| 19 | Lab Results — List & Report Details | Not required for the first workflow; belongs to the full water-monitoring story. |
| 20 | Alerts — List, Filters & Severity | Not required for the first workflow. |
| 21 | Alert — Details & Status Workflow | Depends on 20; not required for M1. |
| 22 | Reports — Statistics & Charts | Depends on 17 and 20; not required for M1. |
| 23 | Reports — Filters & Detailed Report | Depends on 22; not required for M1. |
| 24 | Users — Management & Roles | Not required to demonstrate the agricultural/water workflow. |
| 25 | Settings — Account & App | Not required; also needs Lead scope approval. |
| 26 | Integration, Responsive QA & Analyze | Final integration is an M2 activity; M1 has its own Dec 13 rehearsal. |

### 2.3 M1 Minimum Demonstrable Scope

If an M1 Issue is at risk on Dec 12, the Lead may reduce its **demonstrated** scope without closing the Issue:

| Issue at risk | Safe fallback for the demo | What must not happen |
|---|---|---|
| 10 — Farms CRUD | Show farms list (9) in read-only mode; explain that create/edit/delete is in progress. | Do not claim farm CRUD works. Do not close Issue 10. |
| 18 — Water test details | Show the result column and status in the water tests list (17). | Do not claim a details page exists. Do not close Issue 18. |
| 12 — Crops list | Show the crop summary already available from mock data. | Do not remove the crops step from the demo without telling the doctor. |

**Important:** a fallback is a demonstration decision, not a completion claim. The Issue stays open and moves to M2 only with the Lead's approval.

### 2.4 M1 Acceptance Criteria

- [ ] The 9-step demo flow works end to end.
- [ ] All 13 M1 Issues are merged and closed with evidence.
- [ ] `flutter analyze` is clean.
- [ ] No overflow at 360 / 768 / 1280 on demonstrated screens.
- [ ] RTL and Arabic text are correct.
- [ ] Mock data relationships are valid.
- [ ] Every visible button on a demonstrated screen does something real.
- [ ] Screenshots are attached to the PRs.
- [ ] The demo script is rehearsed twice.

---

## 3. Milestone 1 — Demonstration Script

| Step | What to show | Issues that provide evidence |
|---|---|---|
| 1 | Launch the application and reach the login screen. | 1, 2, 4 |
| 2 | Log in and navigate the responsive shell (Sidebar / Rail / Bottom Nav). | 2, 4 |
| 3 | Open the dashboard and read KPIs from mock data. | 3, 5 |
| 4 | Open farmers, search/filter, create a farmer, edit, delete. | 6, 7 |
| 5 | Open farms, search/filter, create a farm linked to a farmer, edit, delete. | 9, 10 |
| 6 | Open crops and show the crop list with farm and status. | 12 |
| 7 | Open water sources and show type, region, linked farm, status, last test. | 15 |
| 8 | Open water tests and enter a simulated test for a source. | 17 |
| 9 | Show the test result and basic status indicators. | 17, 18 |

**Demo rule:** every number and record shown must come from the shared mock data/store, not from hardcoded values inside a screen.

---

## 4. Milestone 2 — Exact Scope

### 4.1 Included Issues

| # | Title | Owner | Why it is in the final delivery |
|---|---|---|---|
| 8 | Farmer — Details Page | Al-Wajeeh | Completes the farmer record and shows linked farms. |
| 11 | Farm — Details Page | Al-Wajeeh | Completes the farm record and shows linked crops/water sources. |
| 13 | Crops — Create, Edit & Delete | Al-Hubaishi | Completes crop management. |
| 14 | Crop — Details & Status | Al-Hubaishi | Completes crop status visibility. |
| 16 | Water Sources — Create/Edit/Delete & Details | Sharaf | Completes source management and source details. |
| 19 | Lab Results — List & Report Details | Sharaf | Completes the water-monitoring story. |
| 20 | Alerts — List, Filters & Severity | Al-Hubaishi | Adds the decision-support layer. |
| 21 | Alert — Details & Status Workflow | Al-Hubaishi | Completes alert handling. |
| 22 | Reports — Statistics & Charts | Al-Hubaishi | Adds analytics. |
| 23 | Reports — Filters & Detailed Report | Al-Hubaishi | Completes reporting. |
| 24 | Users — Management & Roles | Al-Hubaishi | Completes administration. |
| 25 | Settings — Account & App | Al-Hubaishi + Lead review | Completes account/app preferences. |
| 26 | Integration, Responsive QA & Analyze | Lead + everyone | Final integration, regression, and polish. |

### 4.2 M2 Acceptance Criteria

- [ ] All 26 Issues are merged and closed with evidence.
- [ ] Every screen is reachable through navigation.
- [ ] No dead buttons.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] Loading / empty / error / success states exist on data screens.
- [ ] Search, filters, CRUD, and validation work.
- [ ] Dashboard and reports update after data changes.
- [ ] `flutter analyze` is clean.
- [ ] `flutter test` passes when tests exist.
- [ ] Final screenshots and documentation are ready.
- [ ] No database, backend, API, IoT, or AI was introduced.

---

## 5. Issue-to-Milestone Mapping (All 26)

| # | Title | Phase | Owner | Milestone | Reason |
|---|---|---|---|---|---|
| 1 | Design System & App Theme | 1 | Lead | M1 | Foundation for every screen. |
| 2 | App Shell, Navigation & Routing | 1 | Lead | M1 | Demo starts with navigation. |
| 3 | Domain Models, Mock Data & Repositories | 1 | Lead | M1 | Shared data for all screens. |
| 4 | Authentication UI & Mock Session | 1 | Lead | M1 | Demo launch flow. |
| 5 | Dashboard Overview & KPIs | 1 | Lead | M1 | Required demo step. |
| 6 | Farmers — List, Search & Filters | 2 | Al-Wajeeh | M1 | View farmers. |
| 7 | Farmers — Create, Edit & Delete | 2 | Al-Wajeeh | M1 | Manage farmers. |
| 8 | Farmer — Details Page | 2 | Al-Wajeeh | M2 | Separable; the list + CRUD cover the demo. |
| 9 | Farms — List, Search & Filters | 2 | Al-Wajeeh | M1 | View farms. |
| 10 | Farms — Create, Edit & Delete | 2 | Al-Wajeeh | M1 | Manage farms. |
| 11 | Farm — Details Page | 2 | Al-Wajeeh | M2 | Separable; list + CRUD cover the demo. |
| 12 | Crops — List, Search & Filters | 2 | Al-Hubaishi | M1 | View crops. |
| 13 | Crops — Create, Edit & Delete | 2 | Al-Hubaishi | M2 | Not required to view crops. |
| 14 | Crop — Details & Status | 2 | Al-Hubaishi | M2 | Not required for the first workflow. |
| 15 | Water Sources — List, Search & Filters | 3 | Sharaf | M1 | View water sources. |
| 16 | Water Sources — Create/Edit/Delete & Details | 3 | Sharaf | M2 | List is enough for the demo. |
| 17 | Water Tests — List & New Test Form | 3 | Sharaf | M1 | Enter/view a simulated test. |
| 18 | Water Test — Details & Result Status | 3 | Sharaf | M1 | Show results and status. |
| 19 | Lab Results — List & Report Details | 3 | Sharaf | M2 | Completes water monitoring. |
| 20 | Alerts — List, Filters & Severity | 4 | Al-Hubaishi | M2 | Decision-support layer. |
| 21 | Alert — Details & Status Workflow | 4 | Al-Hubaishi | M2 | Depends on 20. |
| 22 | Reports — Statistics & Charts | 4 | Al-Hubaishi | M2 | Depends on 17 and 20. |
| 23 | Reports — Filters & Detailed Report | 4 | Al-Hubaishi | M2 | Depends on 22. |
| 24 | Users — Management & Roles | 4 | Al-Hubaishi | M2 | Administration. |
| 25 | Settings — Account & App | 4 | Al-Hubaishi + Lead | M2 | Administration; needs scope approval. |
| 26 | Integration, Responsive QA & Analyze | 5 | Lead + all | M2 | Final integration and QA. |

**Counts:** M1 = 13, M2 = 13, total = 26. No Issue is in both. No Issue is excluded.

> **Implementation status (2026-12-11):** Issue 2 (TAR-02) is implemented and pushed on branch `feature/TAR-02-app-shell` (commit `8bb4fc2`) and is **awaiting merge into `main`** — it is not merged yet. Approved implementation decisions: the shell is consolidated in `lib/features/shell/app_shell.dart`; `/login` is a demo entry only (no credential form) until TAR-04; the Navigation Rail is icon-only at 600–839px and extended from 840px; TAR-02 visual verification at 360/768/1280 was manual and accepted without stored screenshots.

---

## 6. Cross-Milestone Dependencies

| M2 Issue | Depends on M1 Issue(s) | Risk if M1 slips |
|---|---|---|
| 8 Farmer details | 6 | Farmer details cannot open without the farmers list. |
| 11 Farm details | 9 | Farm details cannot open without the farms list. |
| 13 Crops CRUD | 12, 9 | Crop forms need farms and the crop list. |
| 14 Crop details | 12 | Details cannot open without the crop list. |
| 16 Water source CRUD/details | 15 | Source forms/details need the source list. |
| 19 Lab results | 15 | Lab reports need a source. |
| 20 Alerts list | 15 | Alerts reference water sources. |
| 21 Alert details | 20 | Details need the alerts list. |
| 22 Reports statistics | 17, 20 | Statistics need tests and alerts. |
| 23 Report filters | 22 | Filters extend the reports screen. |
| 24 Users | 1, 2, 3 | Users need theme, shell, and store. |
| 25 Settings | 24 | Settings edits the current user. |
| 26 Integration | All | Final QA needs every feature. |

**No M1 Issue depends on an M2 Issue.** This is the key property that makes the split safe.

---

## 7. Exclusions (Both Milestones)

The following are outside the project scope and must not be introduced:

- SQLite or any persistent database.
- Backend services, REST APIs, or real authentication.
- Real IoT sensor connectivity.
- Real AI or machine-learning processing.
- Real laboratory system integration.
- Push notifications, payments, or production deployment.
- New third-party packages without the Lead's approval.
- PDF export, email sending, or external file storage.

Water-quality ranges are **illustrative demo ranges**, not official health or scientific standards.

---

## 8. Milestone Change Procedure

An Issue may move between milestones only when:

1. The Lead approves the move.
2. The reason is recorded in this document and in the Issue.
3. The move does not create a duplicate Issue.
4. The move does not violate a dependency.
5. The daily tracker reflects the change.

**Forbidden:**

- Moving an Issue to M1 only to balance the workload.
- Closing an Issue without merged evidence.
- Marking a partial screen as complete.
- Placing one Issue in both milestones.

---

## 9. Verification Checklist

- [x] Exactly two milestones exist.
- [x] M1 due date is 2026-12-14.
- [x] M2 due date is 2026-12-30.
- [x] All 26 Issues have a milestone.
- [x] M1 contains 13 Issues.
- [x] M2 contains 13 Issues.
- [x] No Issue is in both milestones.
- [x] No Issue is unassigned to a milestone.
- [x] No Issue is assigned to a GitHub user.
- [x] M1 has no dependency on an M2 Issue.
- [x] The demo flow maps to M1 Issues.
- [x] Exclusions are explicit.
