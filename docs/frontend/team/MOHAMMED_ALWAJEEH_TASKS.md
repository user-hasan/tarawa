# TARAWA — Mohammed Al-Wajeeh Task Assignment

> **Member:** محمد الوجيه (Mohammed Al-Wajeeh)
> **Role:** Farmers & Farms
> **Version:** 1.0 — 2026-12-06
> **Source of truth:** [`../TEAM_OWNERSHIP.md`](../TEAM_OWNERSHIP.md), [`../ISSUE_BACKLOG.md`](../ISSUE_BACKLOG.md)

---

## 1. Role and Responsibilities

You own the two modules that every other module depends on for relationships: **Farmers** and **Farms**.

- Farmer list, search, filters, and details.
- Farmer create, edit, and delete.
- Farm list, search, filters, and details.
- Farm create, edit, and delete.
- Selecting a farmer as the farm owner.
- Showing the farms linked to a farmer and the crops/water sources linked to a farm.
- Input validation for names, phones, emails, regions, and areas.
- Empty, loading, error, and success states for your screens.
- Responsive behaviour at 360 / 768 / 1280.

You may modify **only**:

- `lib/features/farmers/**`
- `lib/features/farms/**`

You must **not** modify `lib/main.dart`, `lib/routes/**`, `lib/core/**`, `lib/shared/**`, `pubspec.yaml`, `.github/**`, or `docs/**` without the Project Lead's approval.

---

## 2. Assigned Modules and Issues

| Issue | Module | Phase | Priority | Branch |
|---|---|---|---|---|
| TAR-06 | Farmers — List, Search & Filters | 2 | P1 | `feature/farmers-list` |
| TAR-07 | Farmers — Create, Edit & Delete | 2 | P1 | `feature/farmers-crud` |
| TAR-08 | Farmer — Details Page | 2 | P1 | `feature/farmer-details` |
| TAR-09 | Farms — List, Search & Filters | 2 | P1 | `feature/farms-list` |
| TAR-10 | Farms — Create, Edit & Delete | 2 | P1 | `feature/farms-crud` |
| TAR-11 | Farm — Details Page | 2 | P1 | `feature/farm-details` |

**Recommended order:** TAR-06 → TAR-08 → TAR-07 → TAR-09 → TAR-11 → TAR-10.

> TAR-07 and TAR-08 both depend on TAR-06. TAR-10 and TAR-11 both depend on TAR-09. Finish the list screen first so the rest of the team can navigate.

---

## 3. Exact Screens to Implement

| Screen | Suggested route | Issue | Purpose |
|---|---|---|---|
| Farmers list | `/farmers` | TAR-06 | Searchable, filterable farmer list |
| Farmer create | `/farmers/new` | TAR-07 | Add a new farmer |
| Farmer edit | `/farmers/:id/edit` | TAR-07 | Edit an existing farmer |
| Farmer details | `/farmers/:id` | TAR-08 | Contact info + linked farms |
| Farms list | `/farms` | TAR-09 | Searchable, filterable farm list |
| Farm create | `/farms/new` | TAR-10 | Add a new farm |
| Farm edit | `/farms/:id/edit` | TAR-10 | Edit an existing farm |
| Farm details | `/farms/:id` | TAR-11 | Farm info + owner + linked crops and water sources |

The Lead owns the route table. If a route is missing, comment on the Issue and tag the Lead. Do not edit `lib/routes/` yourself.

---

## 4. Features and Interactions Required

### TAR-06 — Farmers list

- Responsive list: table on wide screens, cards on phones.
- Show name, phone, region, number of linked farms, and status.
- Search by name, phone, or region.
- Filter by region and status.
- Reset filters action.
- Row/card tap opens farmer details.
- Add button opens the create form.
- Empty state with an add action.
- Result count and a clear "no results" message when filters exclude everything.

### TAR-07 — Farmer create / edit / delete

- Create form: full name, phone, email (optional), region, notes.
- Edit form pre-filled with the existing values.
- Save updates `AppStore` immediately and shows a success SnackBar.
- Delete asks for confirmation, then removes the farmer and shows a success message.
- Cancel leaves data unchanged.
- Deleting a farmer who still owns farms must be blocked with a clear message, or require an explicit warning — choose one rule, document it in the Issue, and keep it consistent.

### TAR-08 — Farmer details

- Header with name, region, status, and contact actions.
- Phone and email displayed with clear labels.
- Linked farms list with name, region, area, and status.
- Edit and delete actions.
- Missing ID shows a clear "not found" state with a back action.

### TAR-09 — Farms list

- Show farm name, owner, region, area, status, and a crop summary.
- Search by farm name, owner name, or region.
- Filter by region, status, and owner.
- Empty state with an add action.
- Open details on tap.

### TAR-10 — Farm create / edit / delete

- Owner is selected from the existing farmers list — never typed as free text.
- Fields: name, region, area, status, notes.
- Area must be a number greater than zero.
- Save reflects immediately in the farms list, the farmer details page, and the dashboard.
- Delete requires confirmation and must handle linked crops and water sources.
- Success and failure messages are clear.

### TAR-11 — Farm details

- Show farm name, owner, region, area, status, and notes.
- Show linked crops and linked water sources.
- Edit and delete actions.
- Missing ID shows a clear "not found" state.

---

## 5. Forms and Validation Requirements

| Field | Rule | Arabic message |
|---|---|---|
| Farmer name | Required, 2–60 characters | «الاسم مطلوب (حرفان على الأقل)» |
| Phone | Required, 7–15 digits, `+967` optional | «أدخل رقم هاتف صحيح» |
| Email | Optional; valid email format when filled | «أدخل بريدًا إلكترونيًا صحيحًا» |
| Region | Required, selected from the shared region list | «اختر المنطقة» |
| Farmer status | Required | «اختر الحالة» |
| Farm name | Required, 2–80 characters | «اسم المزرعة مطلوب» |
| Farm owner | Required, must exist in the store | «اختر مالك المزرعة» |
| Farm area | Required, number > 0 | «أدخل مساحة أكبر من صفر» |
| Farm region | Required | «اختر المنطقة» |
| Farm status | Required | «اختر حالة المزرعة» |
| Notes | Optional, max 300 characters | «الملاحظات طويلة جدًا» |

Shared form behaviour:

- Validate on submit; re-validate on change after the first submit attempt.
- Show errors below the field, not only in a SnackBar.
- Disable the submit button while saving.
- Keep the form open when saving fails.
- Trim whitespace before saving.
- Never save a farm whose `ownerId` does not exist.

Use `AppValidators` from `lib/core/utils/` if the Lead provides it. If a validator is missing, request it in a `[Shared]` Issue; do not create a competing validator file.

---

## 6. Search, Filters, and Sorting

- Search is case-insensitive and trims the query.
- Farmer search covers name, phone, and region.
- Farm search covers farm name, owner name, and region.
- Filters combine with AND logic.
- A visible "reset" action clears the search and all filters.
- Show the active filter count.
- Default sort: farmers by name; farms by name.
- Optional sort: newest first by `createdAt` when the model provides it.
- Keep filter state local to the screen; do not add it to `AppStore`.

---

## 7. Empty, Loading, and Error States

Every screen must include:

- **Loading:** skeleton or progress indicator while mock data loads.
- **Empty:** icon, message, and action — for example «أضف أول مزارع».
- **No results:** different message from the empty state, with a reset action.
- **Error:** clear message and a retry action.
- **Success:** SnackBar after create, edit, or delete.
- **Confirmation:** dialog before delete or a destructive change.

Never show a blank white screen. Never show a dead "retry" button.

---

## 8. Responsive Design Requirements

- Test at **360**, **768**, and **1280**.
- Farmers and farms lists: table on desktop, cards on phone.
- Forms use a single column on phone and two columns on tablet/desktop where appropriate.
- Detail pages stack sections on phone and use a side column on desktop.
- No horizontal overflow at any tested width.
- Text must not be clipped; long names wrap.
- Touch targets are at least 48×48.
- Use `SafeArea` and `SingleChildScrollView` for forms.
- RTL layout must be correct.

---

## 9. Expected Reusable Components

### 9.1 Use these Lead-owned shared components

| Component | Use in your screens |
|---|---|
| `AppPageHeader` | Page title, subtitle, and primary action |
| `AppSearchField` | Farmer and farm search |
| `AppFilterBar` | Region/status/owner filters |
| `AppCard` | Farmer and farm cards |
| `AppStatusBadge` | Farmer, farm, and crop status |
| `AppEmptyState` | Empty and no-results states |
| `AppLoading` | Loading states |
| `AppErrorState` | Error states |
| `AppConfirmDialog` | Delete confirmation |
| `AppSnackBar` | Success and failure messages |
| `AppTextField` | Form inputs |
| `AppButton` | Primary/secondary/danger actions |
| `AppAvatar` | Farmer initials |
| `AppResponsiveTable` | Desktop table + mobile cards |
| `AppDateFormatter` | Dates, if you display any |

### 9.2 Feature-specific widgets you own

- `FarmerCard`, `FarmerTable`, `FarmerForm`, `FarmerSummaryHeader`, `FarmerFarmList`.
- `FarmCard`, `FarmTable`, `FarmForm`, `FarmSummaryHeader`, `FarmCropList`, `FarmWaterSourceList`.

Do not duplicate a shared component. If something is missing, open a `[Shared]` Issue and coordinate with the Lead.

---

## 10. Suggested File and Folder Structure

```text
lib/features/farmers/
├── models/
│   └── farmer_form_data.dart
├── data/
│   └── farmer_filters.dart
├── screens/
│   ├── farmers_list_screen.dart
│   ├── farmer_form_screen.dart
│   └── farmer_details_screen.dart
└── widgets/
    ├── farmer_card.dart
    ├── farmer_table.dart
    ├── farmer_form.dart
    ├── farmer_summary_header.dart
    └── farmer_farm_list.dart

lib/features/farms/
├── models/
│   └── farm_form_data.dart
├── data/
│   └── farm_filters.dart
├── screens/
│   ├── farms_list_screen.dart
│   ├── farm_form_screen.dart
│   └── farm_details_screen.dart
└── widgets/
    ├── farm_card.dart
    ├── farm_table.dart
    ├── farm_form.dart
    ├── farm_summary_header.dart
    ├── farm_crop_list.dart
    └── farm_water_source_list.dart
```

Models, repositories, and seed data are Lead-owned in `lib/shared/` and `lib/features/*/models` as defined by TAR-03. Do not redefine `Farmer` or `Farm`.

---

## 11. Dependencies on Shared Components

| Your task | Depends on | Why |
|---|---|---|
| TAR-06 | TAR-01, TAR-02, TAR-03 | Theme, routes, `Farmer` model, repository, `AppStore` |
| TAR-07 | TAR-06 | Form is opened from the list |
| TAR-08 | TAR-06 | Details are opened from the list |
| TAR-09 | TAR-01–TAR-03, TAR-06 | Uses shared components and farmer ownership |
| TAR-10 | TAR-09 | Form is opened from the list |
| TAR-11 | TAR-09 | Details are opened from the list |

**Start gate:** do not start TAR-06 until TAR-01, TAR-02, and TAR-03 are merged into `main`. Confirm in the Issue before writing code.

---

## 12. Git Branch Naming

```text
feature/farmers-list
feature/farmers-crud
feature/farmer-details
feature/farms-list
feature/farms-crud
feature/farm-details
```

One branch per Issue. Create it from the latest `main`, rebase before opening the PR, and delete it after merge.

---

## 13. Testing Requirements

- `flutter analyze` must report no new issues.
- `flutter test` must pass when tests exist.
- Manual checks:
  - Create, edit, and delete a farmer and a farm.
  - Cancel a form and confirm nothing changed.
  - Search with Arabic and English text.
  - Combine filters and reset them.
  - Open details from every list.
  - Try a missing ID.
  - Delete a farmer who owns farms and confirm the documented rule.
  - Delete a farm with linked crops/water sources and confirm the documented rule.
  - Check dashboard counts after changes.
- Test at 360 / 768 / 1280.
- Check RTL, overflow, clipping, and touch targets.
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

### TAR-06

- [ ] Responsive table/cards.
- [ ] Instant search by name, phone, and region.
- [ ] Region and status filters work and can be reset.
- [ ] Tapping a row opens details.
- [ ] Empty and no-results states are clear.
- [ ] No overflow at 360 / 768 / 1280.

### TAR-07

- [ ] Create and edit forms validate all required fields.
- [ ] Errors appear below fields.
- [ ] Save updates `AppStore` and shows a success SnackBar.
- [ ] Delete asks for confirmation and handles linked farms.
- [ ] Cancel does not change data.
- [ ] Dashboard counts update.

### TAR-08

- [ ] Contact and basic information are displayed clearly.
- [ ] Linked farms are listed or an explicit empty message is shown.
- [ ] Edit and delete actions work; delete returns to the list.
- [ ] Missing ID shows a clear message.

### TAR-09

- [ ] Farm name, owner, region, area, status, and crop summary are shown.
- [ ] Search and filters work and can be reset.
- [ ] Empty state with an add action.
- [ ] Details navigation works.

### TAR-10

- [ ] Owner is chosen from existing farmers.
- [ ] Name, region, and area (> 0) are validated.
- [ ] Add/edit reflects immediately in lists and the dashboard.
- [ ] Delete asks for confirmation and handles linked records.
- [ ] Success and failure messages are clear.

### TAR-11

- [ ] Farm, owner, region, area, and status are shown.
- [ ] Linked crops and water sources are shown or an explicit empty message appears.
- [ ] Edit and delete actions work.
- [ ] Missing ID is handled.

---

## 16. Definition of Done

- [ ] Works with mock data from `mock_seed`, with no duplicated data.
- [ ] Every visible button and link does something real.
- [ ] Validation works with clear Arabic messages.
- [ ] Loading / Empty / No-results / Error / Success states exist.
- [ ] Responsive at 360 / 768 / 1280 with no overflow.
- [ ] Design tokens are used; no random colors or spacing.
- [ ] `flutter analyze` reports no new issues.
- [ ] `flutter test` passes.
- [ ] No new dependencies.
- [ ] Screenshots attached to the PR.
- [ ] PR reviewed and approved.
- [ ] Issue closed with `Closes #<number>`.
