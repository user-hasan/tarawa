# TARAWA — Abdulrahman Al-Hubaishi Task Assignment

> **Member:** عبدالرحمن الحبيشي (Abdulrahman Al-Hubaishi)
> **Role:** Crops, Alerts, Reports, Users & Settings
> **Version:** 1.0 — 2026-12-06
> **Source of truth:** [`../TEAM_OWNERSHIP.md`](../TEAM_OWNERSHIP.md), [`../ISSUE_BACKLOG.md`](../ISSUE_BACKLOG.md)

---

## 1. Role and Responsibilities

You own the modules that turn raw records into decisions and oversight:

- **Crops** — crop records, farm and water-source links, status.
- **Alerts** — severity, type, source, and status workflow.
- **Reports** — statistics, charts, filters, and detailed reports.
- **Users** — demo users, roles, and displayed permissions.
- **Settings** — account and application preferences (with Lead review).

You also own:

- Validation and status transitions inside your modules.
- Empty, loading, error, and success states for your screens.
- Responsive behaviour at 360 / 768 / 1280.
- Clear, honest demo labels: permissions and alerts are simulated, not enforced by a backend.

You may modify **only**:

- `lib/features/crops/**`
- `lib/features/alerts/**`
- `lib/features/reports/**`
- `lib/features/users/**`
- `lib/features/settings/**`

You must **not** modify `lib/main.dart`, `lib/routes/**`, `lib/core/**`, `lib/shared/**`, `pubspec.yaml`, `.github/**`, or `docs/**` without the Project Lead's approval.

---

## 2. Assigned Modules and Issues

| Issue | Module | Phase | Priority | Branch |
|---|---|---|---|---|
| TAR-12 | Crops — List, Search & Filters | 2 | P1 | `feature/crops-list` |
| TAR-13 | Crops — Create, Edit & Delete | 2 | P1 | `feature/crops-crud` |
| TAR-14 | Crop — Details & Status | 2 | P1 | `feature/crop-details` |
| TAR-20 | Alerts — List, Filters & Severity | 4 | P1 | `feature/alerts-list` |
| TAR-21 | Alert — Details & Status Workflow | 4 | P1 | `feature/alert-details` |
| TAR-22 | Reports — Statistics & Charts | 4 | P1 | `feature/reports-statistics` |
| TAR-23 | Reports — Filters & Detailed Report | 4 | P2 | `feature/reports-filters` |
| TAR-24 | Users — Management & Roles | 4 | P1 | `feature/users-management` |
| TAR-25 | Settings — Account & App | 4 | P2 | `feature/settings` |

**Recommended order:** TAR-12 → TAR-14 → TAR-13 → TAR-24 → TAR-20 → TAR-21 → TAR-22 → TAR-23 → TAR-25.

> TAR-25 requires explicit coordination with the Project Lead before implementation. TAR-22 and TAR-23 depend on TAR-17 and TAR-20 being merged, so plan Phase 4 work after the water and alerts data exists.

---

## 3. Exact Screens to Implement

| Screen | Suggested route | Issue | Purpose |
|---|---|---|---|
| Crops list | `/crops` | TAR-12 | Searchable, filterable crop list |
| Crop create | `/crops/new` | TAR-13 | Add a crop |
| Crop edit | `/crops/:id/edit` | TAR-13 | Edit a crop |
| Crop details | `/crops/:id` | TAR-14 | Crop info, farm, water source, status |
| Alerts list | `/alerts` | TAR-20 | Severity, type, source, status |
| Alert details | `/alerts/:id` | TAR-21 | Description and status workflow |
| Reports overview | `/reports` | TAR-22 | Statistics and charts |
| Detailed report | `/reports/detail` | TAR-23 | Filtered detailed report |
| Users list | `/users` | TAR-24 | Users, roles, status |
| User create/edit | `/users/new`, `/users/:id/edit` | TAR-24 | Add or edit a demo user |
| Settings | `/settings` | TAR-25 | Account and app preferences |

The Lead owns the route table. If a route is missing, comment on the Issue and tag the Lead. Do not edit `lib/routes/` yourself.

---

## 4. Features and Interactions Required

### TAR-12 — Crops list

- Show name, type, farm, planting date, water source, and status.
- Search by crop name, farm name, and type.
- Filter by type, status, and farm.
- Empty state with an add action.
- Open crop details on tap.

### TAR-13 — Crop create / edit / delete

- Farm is selected from existing farms.
- Water source is selected from existing sources linked to the chosen farm where possible.
- Fields: name, type, farm, water source, planting date, status, notes.
- Save updates the store and shows a success SnackBar.
- Delete requires confirmation and shows a success message.
- Cancel leaves data unchanged.

### TAR-14 — Crop details & status

- Show all crop data, the farm, and the water source.
- Show the status with a colored badge and a plain-language label.
- Allow a demo status change: Growing → Harvested, or → At Risk.
- Confirm before a status change that affects the displayed state.
- Missing ID shows a clear "not found" state.

### TAR-20 — Alerts list

- Show severity, type, source, date, and status.
- Filter by severity, status, and type.
- Sort newest first.
- Color by severity using the design system.
- Empty state.
- Open alert details on tap.

### TAR-21 — Alert details & workflow

- Show description, source, date, severity, and current status.
- Allow Open → In Progress → Resolved with a confirmation dialog.
- Update the list, dashboard counters, and reports immediately.
- Show a success message.
- Missing ID is handled.

### TAR-22 — Reports statistics & charts

- Summary: number of tests, water-status distribution, alert counts.
- Chart implemented with `CustomPainter` or widgets — no external chart package.
- Distribution by region.
- Empty state when there is no data.
- Responsive layout.

### TAR-23 — Reports filters & detailed report

- Filter by date range and region.
- Numbers and charts update with the filters.
- Readable detailed report view.
- Reset filters action.
- Clear empty and error states.

### TAR-24 — Users management & roles

- List users with role, status, and last login.
- Add or edit a demo user with validation.
- Show the permissions associated with each role.
- Enable/disable a user in the demo.
- Delete or disable with confirmation.
- Make clear that roles are display-only in the prototype.

### TAR-25 — Settings

- Account settings: name, email, demo password change.
- App settings: language, theme, notifications (demo only).
- Save with a success message.
- Logout action.
- Coordinate the final scope and layout with the Project Lead before starting.

---

## 5. Forms and Validation Requirements

| Field | Rule | Arabic message |
|---|---|---|
| Crop name | Required, 2–60 characters | «اسم المحصول مطلوب» |
| Crop type | Required, selected from the shared list | «اختر نوع المحصول» |
| Farm | Required, must exist | «اختر المزرعة» |
| Water source | Optional, must exist and belong to the farm when linked | «اختر مصدر المياه» |
| Planting date | Required, not in the future | «تاريخ الزراعة غير صالح» |
| Crop status | Required | «اختر حالة المحصول» |
| Alert status | Required transition | «اختر الحالة الجديدة» |
| User name | Required, 2–60 characters | «اسم المستخدم مطلوب» |
| User email | Required, valid email, unique in the demo | «أدخل بريدًا إلكترونيًا صحيحًا» |
| User role | Required | «اختر الدور» |
| Report date range | Start must be before or equal to end | «نطاق التاريخ غير صحيح» |
| Settings name | Required | «الاسم مطلوب» |
| Settings email | Required, valid email | «أدخل بريدًا إلكترونيًا صحيحًا» |
| New password | Minimum 6 characters when filled | «كلمة المرور قصيرة» |

Shared form behaviour:

- Validate on submit; re-validate on change after the first submit attempt.
- Show errors below the field, not only in a SnackBar.
- Disable the submit button while saving.
- Keep the form open when saving fails.
- Trim whitespace before saving.
- Never save an invalid relationship (`farmId`, `sourceId`, `userId`).

Use `AppValidators` from `lib/core/utils/` if the Lead provides it. Request missing validators in a `[Shared]` Issue.

---

## 6. Search, Filters, and Sorting

- Crop search covers name, farm name, and type.
- Alert filters cover severity, status, and type.
- Report filters cover date range and region.
- User search covers name, email, and role.
- Filters combine with AND logic.
- Show an active filter count and a reset action.
- Sorting: crops by name; alerts newest first; users by name; reports by date.
- Keep filter state local to the screen; do not add it to `AppStore`.
- Do not duplicate filter logic between Alerts and Reports; share it through a small feature widget only if the Lead approves.

---

## 7. Empty, Loading, and Error States

Every screen must include:

- **Loading:** skeleton or progress indicator while mock data loads.
- **Empty:** icon, message, and action — for example «لا توجد تنبيهات حالياً».
- **No results:** different message from the empty state, with a reset action.
- **Error:** clear message and a retry action.
- **Success:** SnackBar after create, edit, delete, or status change.
- **Confirmation:** dialog before delete or a status change.

Charts and reports must show a clear empty state instead of an empty frame.

---

## 8. Responsive Design Requirements

- Test at **360**, **768**, and **1280**.
- Lists: table on desktop, cards on phone.
- Charts: full width on phone, side-by-side or grid on desktop.
- Reports: stacked sections on phone, multi-column on desktop.
- Forms: one column on phone, two on tablet/desktop where appropriate.
- No horizontal overflow; text wraps.
- Touch targets are at least 48×48.
- RTL layout must be correct.
- Charts must remain readable at 360 px.

---

## 9. Expected Reusable Components

### 9.1 Use these Lead-owned shared components

| Component | Use in your screens |
|---|---|
| `AppPageHeader` | Page title and primary action |
| `AppSearchField` | Crops, users |
| `AppFilterBar` | Filters and reset |
| `AppCard` | Cards and report sections |
| `AppStatusBadge` | Crop, alert, and user status |
| `AppEmptyState` | Empty and no-results states |
| `AppLoading` | Loading states |
| `AppErrorState` | Error states |
| `AppConfirmDialog` | Delete and status-change confirmation |
| `AppSnackBar` | Success and failure messages |
| `AppTextField` | Form inputs |
| `AppButton` | Actions |
| `AppAvatar` | User initials |
| `AppResponsiveTable` | Desktop table + mobile cards |
| `AppDateFormatter` | Dates and report ranges |
| `AppSectionHeader` | Report sections |
| `AppStatCard` | Report KPIs |

### 9.2 Feature-specific widgets you own

- `CropCard`, `CropTable`, `CropForm`, `CropSummaryHeader`, `CropStatusBadge`.
- `AlertCard`, `AlertTable`, `AlertSeverityBadge`, `AlertStatusWorkflow`.
- `ReportSummary`, `WaterStatusChart`, `RegionDistributionChart`, `ReportFilterPanel`, `DetailedReportView`.
- `UserCard`, `UserTable`, `UserForm`, `RolePermissionList`.
- `SettingsSection`, `AccountSettingsForm`, `AppSettingsForm`.

Do not duplicate a shared component. If something is missing, open a `[Shared]` Issue and coordinate with the Lead.

---

## 10. Suggested File and Folder Structure

```text
lib/features/crops/
├── models/crop_form_data.dart
├── data/crop_filters.dart
├── screens/
│   ├── crops_list_screen.dart
│   ├── crop_form_screen.dart
│   └── crop_details_screen.dart
└── widgets/crop_card.dart, crop_table.dart, crop_form.dart

lib/features/alerts/
├── data/alert_filters.dart
├── screens/alerts_list_screen.dart, alert_details_screen.dart
└── widgets/alert_card.dart, alert_severity_badge.dart, alert_status_workflow.dart

lib/features/reports/
├── data/report_filters.dart
├── screens/reports_screen.dart, detailed_report_screen.dart
└── widgets/report_summary.dart, water_status_chart.dart,
             region_distribution_chart.dart, detailed_report_view.dart

lib/features/users/
├── models/user_form_data.dart
├── screens/users_list_screen.dart, user_form_screen.dart
└── widgets/user_card.dart, user_table.dart, role_permission_list.dart

lib/features/settings/
├── screens/settings_screen.dart
└── widgets/account_settings_form.dart, app_settings_form.dart
```

Models, repositories, and seed data are Lead-owned. Do not redefine `Crop`, `Alert`, or `User`.

---

## 11. Dependencies on Shared Components

| Your task | Depends on | Why |
|---|---|---|
| TAR-12 | TAR-01–TAR-03, TAR-09 | Theme, routes, `Crop` model, farms |
| TAR-13 | TAR-12 | Form opens from the list |
| TAR-14 | TAR-12 | Details open from the list |
| TAR-20 | TAR-01–TAR-03, TAR-15 | `Alert` model and water-source data |
| TAR-21 | TAR-20 | Details open from the list |
| TAR-22 | TAR-17, TAR-20 | Test and alert data for statistics |
| TAR-23 | TAR-22 | Filters extend the reports screen |
| TAR-24 | TAR-01–TAR-03 | `User` model and store |
| TAR-25 | TAR-24 | Settings edits the current user |

**Start gates:**

- Do not start TAR-12 until TAR-01, TAR-02, TAR-03, and TAR-09 are merged.
- Do not start TAR-20 until TAR-15 is merged.
- Do not start TAR-22 until TAR-17 and TAR-20 are merged.
- Do not start TAR-25 before the Lead approves the scope in the Issue.

---

## 12. Git Branch Naming

```text
feature/crops-list
feature/crops-crud
feature/crop-details
feature/alerts-list
feature/alert-details
feature/reports-statistics
feature/reports-filters
feature/users-management
feature/settings
```

One branch per Issue. Create it from the latest `main`, rebase before opening the PR, and delete it after merge.

---

## 13. Testing Requirements

- `flutter analyze` must report no new issues.
- `flutter test` must pass when tests exist.
- Manual checks:
  - Create, edit, and delete a crop.
  - Change crop status and confirm the badge and lists update.
  - Filter alerts by severity and status; change an alert status.
  - Change filters in reports and confirm numbers and charts update.
  - Reset filters.
  - Create/edit a user; toggle status.
  - Save settings and log out.
  - Try missing IDs and invalid relationships.
  - Confirm dashboard counts update after changes.
- Test at 360 / 768 / 1280.
- Check chart readability and RTL.
- Attach screenshots to the PR.

---

## 14. Pull Request Submission Requirements

- Use `.github/PULL_REQUEST_TEMPLATE.md`.
- Link the Issue with `Closes #<number>`.
- Describe what changed and why in two or three sentences.
- List affected screens and any shared file touched (normally none).
- Attach screenshots at 360 / 768 / 1280, including charts.
- Confirm `flutter analyze` and `flutter test`.
- Request review from the Project Lead.
- Do not merge your own PR.

---

## 15. Acceptance Criteria

### TAR-12

- [ ] Name, type, farm, planting date, water source, and status are shown.
- [ ] Search and filters work and can be reset.
- [ ] Empty state with an add action.
- [ ] Details navigation works.

### TAR-13

- [ ] Farm and water source are chosen from existing data.
- [ ] Name, type, and planting date are validated.
- [ ] Add/edit/delete update the store and show messages.
- [ ] Lists and statistics update immediately.
- [ ] Invalid relationships cannot be saved.

### TAR-14

- [ ] All crop, farm, and water-source data is shown.
- [ ] Status is shown with a clear color and badge.
- [ ] Demo status change works and confirms.
- [ ] Missing ID is handled.

### TAR-20

- [ ] Severity, type, date, source, and status are shown.
- [ ] Filters work and can be reset.
- [ ] Newest-first ordering and severity colors.
- [ ] Empty state.
- [ ] Details navigation works.

### TAR-21

- [ ] Description, source, date, severity, and status are shown.
- [ ] Status transitions work with confirmation.
- [ ] Lists, dashboard counters, and reports update immediately.
- [ ] Success message is shown.
- [ ] Missing ID is handled.

### TAR-22

- [ ] Statistics include tests, water status, and alerts.
- [ ] Charts are built without external libraries.
- [ ] Region distribution is shown.
- [ ] Empty state exists.
- [ ] Layout is responsive.

### TAR-23

- [ ] Date-range and region filters work.
- [ ] Numbers and charts update with filters.
- [ ] Detailed report is readable.
- [ ] Reset action works.
- [ ] Empty and error states are clear.

### TAR-24

- [ ] Users, roles, status, and last login are shown.
- [ ] Add/edit validates input.
- [ ] Role permissions are displayed.
- [ ] Enable/disable works in the demo.
- [ ] Delete/disable asks for confirmation.

### TAR-25

- [ ] Account settings save with a success message.
- [ ] App settings save in the demo.
- [ ] Logout works.
- [ ] Layout is approved by the Lead.

---

## 16. Definition of Done

- [ ] Works with mock data from `mock_seed`, with no duplicated data.
- [ ] Every visible button and link does something real.
- [ ] Validation works with clear Arabic messages.
- [ ] Loading / Empty / No-results / Error / Success states exist.
- [ ] Responsive at 360 / 768 / 1280 with no overflow.
- [ ] Design tokens are used; no random colors or spacing.
- [ ] Charts use no external packages.
- [ ] `flutter analyze` reports no new issues.
- [ ] `flutter test` passes.
- [ ] No new dependencies.
- [ ] Screenshots attached to the PR.
- [ ] PR reviewed and approved.
- [ ] Issue closed with `Closes #<number>`.
