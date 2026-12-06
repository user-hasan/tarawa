# TARAWA — Mohammed Sharaf Task Assignment

> **Member:** محمد شرف الدين (Mohammed Sharaf Al-Qadhi)
> **Role:** Water Monitoring
> **Version:** 1.0 — 2026-12-06
> **Source of truth:** [`../TEAM_OWNERSHIP.md`](../TEAM_OWNERSHIP.md), [`../ISSUE_BACKLOG.md`](../ISSUE_BACKLOG.md)

> **Name note:** `TEAM_OWNERSHIP.md` is the canonical source and records the Arabic name **محمد شرف الدين**. The English form above follows the assignment brief. Confirm the final display name with the Project Lead before it is used in public material.

---

## 1. Role and Responsibilities

You own the scientific heart of the prototype: **Water Monitoring**.

- Water sources — wells, springs, canals, tanks, and other sources.
- Water tests — pH, salinity, turbidity, temperature, inspector, and date.
- Laboratory results — reports linked to water sources.
- Water-quality indicators and their demo status.
- The honest disclaimer that ranges are illustrative and not scientifically certified.

You also own:

- Validation of numeric water indicators.
- Linking tests and lab results to the correct source and farm.
- Empty, loading, error, and success states for your screens.
- Responsive behaviour at 360 / 768 / 1280.

You may modify **only**:

- `lib/features/water_sources/**`
- `lib/features/water_tests/**`
- `lib/features/lab_results/**`

You must **not** modify `lib/main.dart`, `lib/routes/**`, `lib/core/**`, `lib/shared/**`, `pubspec.yaml`, `.github/**`, or `docs/**` without the Project Lead's approval.

---

## 2. Assigned Modules and Issues

| Issue | Module | Phase | Priority | Branch |
|---|---|---|---|---|
| TAR-15 | Water Sources — List, Search & Filters | 3 | P1 | `feature/water-sources-list` |
| TAR-16 | Water Sources — Create/Edit/Delete & Details | 3 | P1 | `feature/water-sources-crud` |
| TAR-17 | Water Tests — List & New Test Form | 3 | P1 | `feature/water-tests` |
| TAR-18 | Water Test — Details & Result Status | 3 | P1 | `feature/water-test-details` |
| TAR-19 | Lab Results — List & Report Details | 3 | P1 | `feature/lab-results` |

**Recommended order:** TAR-15 → TAR-16 → TAR-17 → TAR-18 → TAR-19.

> TAR-16, TAR-17, and TAR-19 all depend on TAR-15. Finish the source list first. TAR-17 must be merged before Reports (TAR-22) can start.

---

## 3. Exact Screens to Implement

| Screen | Suggested route | Issue | Purpose |
|---|---|---|---|
| Water sources list | `/water-sources` | TAR-15 | Searchable, filterable source list |
| Water source create | `/water-sources/new` | TAR-16 | Add a source |
| Water source edit | `/water-sources/:id/edit` | TAR-16 | Edit a source |
| Water source details | `/water-sources/:id` | TAR-16 | Source info + linked tests |
| Water tests list | `/water-tests` | TAR-17 | Tests with source, date, result |
| New water test | `/water-tests/new` | TAR-17 | Test form |
| Water test details | `/water-tests/:id` | TAR-18 | Indicators and demo status |
| Lab results list | `/lab-results` | TAR-19 | Reports with status |
| Lab result details | `/lab-results/:id` | TAR-19 | Full report |

The Lead owns the route table. If a route is missing, comment on the Issue and tag the Lead. Do not edit `lib/routes/` yourself.

---

## 4. Features and Interactions Required

### TAR-15 — Water sources list

- Show name, type, region, linked farm, status, and last test date.
- Search by name and region.
- Filter by type, status, and region.
- Empty state with an add action.
- Open source details on tap.
- Show a clear "not tested yet" label when no test exists.

### TAR-16 — Water sources create / edit / delete & details

- Create/edit form: name, type, region, linked farm, status, notes.
- Farm is selected from existing farms.
- Source type is selected from the shared enum.
- Details page shows the source information and its linked water tests.
- Delete requires confirmation and must handle linked tests and lab results.
- Success and failure messages are clear.
- Missing ID shows a clear "not found" state.

### TAR-17 — Water tests list & new test form

- List shows source, date, inspector, and result status.
- Form fields: source, pH, salinity, turbidity, temperature, test date, inspector.
- Numeric validation with reasonable demo ranges.
- The disclaimer «نطاقات تجريبية للعرض — غير معتمدة علميًا» is always visible on the form and result screens.
- Saving adds the test and updates the source's last-test date and status.
- Empty state.

### TAR-18 — Water test details & result status

- Show every indicator with its value, unit, and demo status color.
- Show the inspector, date, source, and linked farm.
- Repeat the demo disclaimer clearly.
- Navigation to the source and farm.
- Missing ID is handled.

### TAR-19 — Lab results list & report details

- List: report number, source, date, laboratory, status.
- Search and filter by status and laboratory.
- Details page shows indicators and results.
- Distinguish Pending / Completed / Flagged with badges.
- Empty state.

---

## 5. Forms and Validation Requirements

| Field | Rule | Arabic message |
|---|---|---|
| Source name | Required, 2–60 characters | «اسم المصدر مطلوب» |
| Source type | Required | «اختر نوع المصدر» |
| Region | Required | «اختر المنطقة» |
| Linked farm | Optional; must exist | «اختر المزرعة» |
| Source status | Required | «اختر حالة المصدر» |
| Test source | Required; must exist | «اختر مصدر المياه» |
| pH | Required, 0–14, max 2 decimals | «قيمة pH يجب أن تكون بين 0 و14» |
| Salinity | Required, ≥ 0 | «الملوحة يجب أن تكون صفرًا أو أكثر» |
| Turbidity | Required, ≥ 0 | «العكارة يجب أن تكون صفرًا أو أكثر» |
| Temperature | Required, reasonable demo range (0–60 °C) | «أدخل درجة حرارة صحيحة» |
| Test date | Required, not in the future | «تاريخ الفحص غير صالح» |
| Inspector | Required, 2–60 characters | «اسم القائم بالفحص مطلوب» |
| Lab status | Required | «اختر حالة التقرير» |

Shared form behaviour:

- Validate on submit; re-validate on change after the first submit attempt.
- Show errors below the field, not only in a SnackBar.
- Disable the submit button while saving.
- Keep the form open when saving fails.
- Trim whitespace before saving.
- Parse numbers safely; never crash on empty or non-numeric input.

Use `AppValidators` from `lib/core/utils/` if the Lead provides it. Request missing validators in a `[Shared]` Issue.

> **Scientific honesty:** the ranges are demo-only. Do not present them as official WHO, national, or laboratory standards anywhere in the UI or documentation.

---

## 6. Search, Filters, and Sorting

- Source search covers name and region.
- Source filters cover type, status, and region.
- Test list can be filtered by source and result status.
- Lab results can be filtered by status and laboratory.
- Filters combine with AND logic.
- Show an active filter count and a reset action.
- Sorting: sources by name; tests newest first; lab results newest first.
- Keep filter state local to the screen; do not add it to `AppStore`.

---

## 7. Empty, Loading, and Error States

Every screen must include:

- **Loading:** skeleton or progress indicator while mock data loads.
- **Empty:** icon, message, and action — for example «أضف أول مصدر مياه».
- **No results:** different message from the empty state, with a reset action.
- **Error:** clear message and a retry action.
- **Success:** SnackBar after create, edit, delete, or save.
- **Confirmation:** dialog before delete.

A source with no tests must show an explicit "no tests yet" state, not a blank section.

---

## 8. Responsive Design Requirements

- Test at **360**, **768**, and **1280**.
- Lists: table on desktop, cards on phone.
- Test form: one column on phone, two on tablet/desktop where appropriate.
- Test details: stacked indicators on phone, grid on desktop.
- No horizontal overflow; long values wrap.
- Touch targets are at least 48×48.
- RTL layout must be correct.
- Numeric fields must remain usable with the keyboard open.

---

## 9. Expected Reusable Components

### 9.1 Use these Lead-owned shared components

| Component | Use in your screens |
|---|---|
| `AppPageHeader` | Page title and primary action |
| `AppSearchField` | Source and lab search |
| `AppFilterBar` | Filters and reset |
| `AppCard` | Source, test, and lab cards |
| `AppStatusBadge` | Source, test, and lab status |
| `AppEmptyState` | Empty and no-results states |
| `AppLoading` | Loading states |
| `AppErrorState` | Error states |
| `AppConfirmDialog` | Delete confirmation |
| `AppSnackBar` | Success and failure messages |
| `AppTextField` | Form inputs, including numeric fields |
| `AppButton` | Actions |
| `AppResponsiveTable` | Desktop table + mobile cards |
| `AppDateFormatter` | Test and report dates |
| `AppSectionHeader` | Details sections |
| `AppStatCard` | Indicator summaries |

### 9.2 Feature-specific widgets you own

- `WaterSourceCard`, `WaterSourceTable`, `WaterSourceForm`, `WaterSourceSummaryHeader`, `SourceTestList`.
- `WaterTestCard`, `WaterTestTable`, `WaterTestForm`, `WaterIndicatorGrid`, `WaterStatusBadge`, `DemoRangeNotice`.
- `LabResultCard`, `LabResultTable`, `LabResultDetails`, `LabStatusBadge`.

Do not duplicate a shared component. If something is missing, open a `[Shared]` Issue and coordinate with the Lead.

---

## 10. Suggested File and Folder Structure

```text
lib/features/water_sources/
├── models/water_source_form_data.dart
├── data/water_source_filters.dart
├── screens/
│   ├── water_sources_list_screen.dart
│   ├── water_source_form_screen.dart
│   └── water_source_details_screen.dart
└── widgets/water_source_card.dart, water_source_table.dart,
             water_source_form.dart, source_test_list.dart

lib/features/water_tests/
├── models/water_test_form_data.dart
├── data/water_test_filters.dart
├── screens/
│   ├── water_tests_list_screen.dart
│   ├── water_test_form_screen.dart
│   └── water_test_details_screen.dart
└── widgets/water_test_card.dart, water_test_form.dart,
             water_indicator_grid.dart, demo_range_notice.dart

lib/features/lab_results/
├── data/lab_result_filters.dart
├── screens/
│   ├── lab_results_list_screen.dart
│   └── lab_result_details_screen.dart
└── widgets/lab_result_card.dart, lab_result_details.dart
```

Models, repositories, and seed data are Lead-owned. Do not redefine `WaterSource`, `WaterTest`, or `LabResult`.

---

## 11. Dependencies on Shared Components

| Your task | Depends on | Why |
|---|---|---|
| TAR-15 | TAR-01–TAR-03, TAR-09 | Theme, routes, `WaterSource` model, farms |
| TAR-16 | TAR-15 | Form and details open from the list |
| TAR-17 | TAR-15 | Test form needs a source |
| TAR-18 | TAR-17 | Details open from the test list |
| TAR-19 | TAR-15 | Lab reports belong to a source |

**Start gates:**

- Do not start TAR-15 until TAR-01, TAR-02, TAR-03, and TAR-09 are merged.
- Do not start TAR-17 until TAR-15 is merged.
- TAR-17 must be merged before TAR-22 (Reports) starts.

---

## 12. Git Branch Naming

```text
feature/water-sources-list
feature/water-sources-crud
feature/water-tests
feature/water-test-details
feature/lab-results
```

One branch per Issue. Create it from the latest `main`, rebase before opening the PR, and delete it after merge.

---

## 13. Testing Requirements

- `flutter analyze` must report no new issues.
- `flutter test` must pass when tests exist.
- Manual checks:
  - Create, edit, and delete a water source.
  - Try deleting a source with linked tests and confirm the documented rule.
  - Create a test with valid values.
  - Try empty, non-numeric, out-of-range, and future-date values.
  - Confirm the source's last-test date and status update.
  - Open test and lab details.
  - Filter sources, tests, and lab results; reset filters.
  - Confirm the demo disclaimer appears on the form and result screens.
  - Try missing IDs.
- Test at 360 / 768 / 1280.
- Check RTL, numeric keyboard behaviour, overflow, and clipping.
- Attach screenshots to the PR.

---

## 14. Pull Request Submission Requirements

- Use `.github/PULL_REQUEST_TEMPLATE.md`.
- Link the Issue with `Closes #<number>`.
- Describe what changed and why in two or three sentences.
- List affected screens and any shared file touched (normally none).
- Attach screenshots at 360 / 768 / 1280.
- Confirm `flutter analyze` and `flutter test`.
- Request review from the Project Lead.
- Do not merge your own PR.

---

## 15. Acceptance Criteria

### TAR-15

- [ ] Name, type, region, farm, status, and last test are shown.
- [ ] Search and filters work and can be reset.
- [ ] Empty state with an add action.
- [ ] Details navigation works.
- [ ] "Not tested yet" is explicit.

### TAR-16

- [ ] Create/edit form validates name, type, region, and farm.
- [ ] Details show linked tests.
- [ ] Delete confirms and handles linked records.
- [ ] Success/failure messages are clear.
- [ ] Missing ID is handled.

### TAR-17

- [ ] Test list shows source, date, inspector, and result.
- [ ] Form validates all numeric fields.
- [ ] Demo range notice is visible.
- [ ] Saving updates the source status and last-test date.
- [ ] Empty state exists.

### TAR-18

- [ ] All indicators are shown with units and status colors.
- [ ] The demo disclaimer is visible.
- [ ] Source and farm navigation works.
- [ ] Missing ID is handled.

### TAR-19

- [ ] Report number, source, date, laboratory, and status are shown.
- [ ] Search and filters work.
- [ ] Details show indicators and results.
- [ ] Pending / Completed / Flagged are visually distinct.
- [ ] Empty state exists.

---

## 16. Definition of Done

- [ ] Works with mock data from `mock_seed`, with no duplicated data.
- [ ] Every visible button and link does something real.
- [ ] Validation works with clear Arabic messages.
- [ ] Loading / Empty / No-results / Error / Success states exist.
- [ ] Responsive at 360 / 768 / 1280 with no overflow.
- [ ] Design tokens are used; no random colors or spacing.
- [ ] The demo-range disclaimer is present wherever water quality is judged.
- [ ] `flutter analyze` reports no new issues.
- [ ] `flutter test` passes.
- [ ] No new dependencies.
- [ ] Screenshots attached to the PR.
- [ ] PR reviewed and approved.
- [ ] Issue closed with `Closes #<number>`.
