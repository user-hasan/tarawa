# TARAWA — Project Lead Task Assignment

> **Member:** عبدالرحمن الزبيدي
> **Role:** Project Lead
> **Version:** 1.0 — 2026-12-06
> **Source of truth:** [`../TEAM_OWNERSHIP.md`](../TEAM_OWNERSHIP.md), [`../ISSUE_BACKLOG.md`](../ISSUE_BACKLOG.md)

---

## 1. Role and Responsibilities

The Project Lead is responsible for the technical foundation that every other member depends on:

- Project architecture and folder structure.
- Design system, theme, colors, typography, spacing.
- Application shell, navigation, and routing.
- Responsive layout strategy.
- Authentication UI and mock session.
- Dashboard.
- Shared reusable widgets.
- Domain models, mock data, and in-memory repositories.
- Integration, responsive QA, `flutter analyze`, and code review.
- Protecting shared files from conflicting edits.
- Reviewing every Pull Request that touches shared/core/navigation code.

The Lead is also the only person allowed to modify:

- `lib/main.dart`
- `lib/routes/**`
- `lib/core/theme/**`
- `lib/core/constants/**`
- `lib/core/utils/**`
- `lib/core/widgets/**`
- `lib/shared/**`
- `pubspec.yaml` / `pubspec.lock`
- `.github/**` and `docs/**` (with review)

---

## 2. Assigned Modules and Issues

| Issue | Module | Phase | Priority | Branch |
|---|---|---|---|---|
| TAR-01 | Design System & App Theme | 1 | P0 | `feature/core-design-system` |
| TAR-02 | App Shell, Navigation & Routing | 1 | P0 | `feature/core-shell` |
| TAR-03 | Domain Models, Mock Data & In-Memory Repositories | 1 | P0 | `feature/shared-models` |
| TAR-04 | Authentication UI & Mock Session | 1 | P0 | `feature/auth` |
| TAR-05 | Dashboard Overview & KPIs | 1 | P0 | `feature/dashboard` |
| TAR-26 | Integration, Responsive QA & Analyze | 5 | P0 | `feature/integration-qa` |

> TAR-26 is a coordination task. The Lead owns the integration branch and the final QA report, but every member fixes defects inside their own module.

---

## 3. Exact Screens to Implement

| Screen / Layout | Route | Issue | Purpose |
|---|---|---|---|
| Login | `/login` | TAR-04 | Demo authentication and entry to the shell |
| App Shell | wraps all authenticated routes | TAR-02 | Sidebar / Rail / Bottom Nav + Top Bar |
| Dashboard | `/dashboard` | TAR-05 | KPIs, water-quality summary, recent alerts, activity |
| Placeholder pages | one per feature | TAR-02 | Temporary pages so navigation is testable before feature work |
| Not-found / error page | `/not-found` (suggested) | TAR-02 | Clear handling of unknown routes |
| Session guard | route guard | TAR-02, TAR-04 | Redirect unauthenticated users to `/login` |

The Lead does **not** implement the feature screens owned by other members. The Lead creates the shell, routes, placeholders, shared components, and the foundation.

---

## 4. Features and Interactions Required

### TAR-01 — Design System & App Theme

- Color tokens for primary, secondary, background, surface, text, border, success, warning, danger, info, disabled.
- Spacing, radius, and elevation tokens.
- Text styles for display, headline, title, body, label.
- One `ThemeData` using Material 3 and a light theme.
- Automatic styling for buttons, inputs, cards, dialogs, AppBar, and navigation.
- RTL-safe typography and layout.
- Status color helpers (success/warning/danger/neutral).

### TAR-02 — App Shell, Navigation & Routing

- Responsive shell:
  - Sidebar at `≥ 1024`.
  - Navigation Rail at `600–1023`.
  - Bottom Navigation at `< 600` plus a Drawer for the remaining modules.
- Top Bar with page title, actions, and user menu.
- Central route table in `lib/routes/`.
- Placeholder pages for every feature.
- Active navigation item highlighting.
- Back navigation and deep-link-friendly routes.
- Route guard: unauthenticated users go to `/login`.

### TAR-03 — Domain Models, Mock Data & In-Memory Repositories

- Models: `Farmer`, `Farm`, `Crop`, `WaterSource`, `WaterTest`, `LabResult`, `Alert`, `User`.
- Enums: farm status, crop status, water source status, water test status, lab status, alert severity/status, user role.
- Abstract repositories and in-memory implementations.
- `AppStore extends ChangeNotifier` and `AppScope extends InheritedNotifier<AppStore>`.
- One seed file: `lib/shared/mock_data/mock_seed.dart`.
- Valid relationships between all entities.
- CRUD notifications to listeners.
- Data layer must not import widgets.

### TAR-04 — Authentication UI & Mock Session

- TARAWA logo/name and a professional login layout.
- Email/username and password fields.
- Show/hide password.
- Remember me (session-only).
- Validation with Arabic messages.
- Loading state and error message.
- Demo credentials documented on screen: `admin@tarawa.app` / `123456`.
- Successful login navigates to `/dashboard`.
- Logout returns to `/login`.
- No overflow when the keyboard is open on a phone.

### TAR-05 — Dashboard Overview & KPIs

- KPI cards: farmers, farms, water sources, water tests, alerts.
- Water-quality summary (good/warning/danger).
- Tests chart without external libraries (`CustomPainter` or widgets).
- Recent alerts and recent activity.
- Cards navigate to their related screens.
- Empty state when there is no data.
- Responsive 1 / 2 / 4-column layout.

### TAR-26 — Integration & QA

- Verify all navigation paths.
- Verify every visible button works.
- Verify no overflow at 360 / 768 / 1280.
- Verify visual consistency with the design system.
- Run `flutter analyze` and `flutter test`.
- Collect final screenshots for every module.
- Document defects and confirm fixes with each owner.
- Do not rewrite a member's feature; ask the owner to fix it.

---

## 5. Forms and Validation Requirements

### Login form

| Field | Rule | Message |
|---|---|---|
| Email / username | Required; valid email if email format is used | «أدخل البريد الإلكتروني أو اسم المستخدم» |
| Password | Required; minimum 6 characters | «كلمة المرور مطلوبة (6 أحرف على الأقل)» |
| Remember me | Optional toggle | — |

- Show/hide password must work.
- Submit button shows loading while the mock session is created.
- Invalid credentials show a clear error.
- Pressing Enter submits the form.

### Shared form behavior

- Validate on submit and on field change after the first submit attempt.
- Show errors below fields, not only in a SnackBar.
- Disable the submit button while saving.
- Keep the form open on failure.
- Show a success SnackBar after saving.

---

## 6. Search, Filters, and Sorting

The Lead's screens have limited search/filter needs:

- Dashboard: no search; cards and recent lists only.
- Dashboard recent alerts: show the latest items; the full filtering belongs to TAR-20.
- App shell: no search; navigation only.

If a dashboard section needs a filter, keep it local and simple. Do not duplicate the Alerts or Reports filter logic.

---

## 7. Empty, Loading, and Error States

Every Lead-owned screen must include:

- **Loading:** skeleton or progress indicator while mock data loads.
- **Empty:** icon, message, and action (for example, «أضف أول مزرعة»).
- **Error:** clear message and retry action.
- **Success:** SnackBar/banner after login, logout, or any data change.
- **Confirmation:** dialog before destructive actions.

Dashboard must show a useful empty state when all mock lists are empty, not a blank page.

---

## 8. Responsive Design Requirements

- Test at **360**, **768**, and **1280**.
- Sidebar / Rail / Bottom Nav switch at the documented breakpoints.
- Dashboard grid: 1 column on phone, 2 on tablet, 4 on desktop where appropriate.
- No horizontal overflow.
- Text must not be clipped.
- Touch targets at least 48×48.
- Login must remain usable with the keyboard open.
- RTL layout must be correct.

---

## 9. Expected Reusable Components

### 9.1 Shared components owned by the Lead

These are built once and used by every member:

| Component | Purpose |
|---|---|
| `AppButton` | Primary, secondary, outline, danger, and text buttons |
| `AppTextField` | Labeled input with validation and helper text |
| `AppCard` | Standard card surface and padding |
| `AppDialog` | Standard dialog shell |
| `AppConfirmDialog` | Confirmation before delete/status change |
| `AppSnackBar` | Success/error/info messages |
| `AppEmptyState` | Icon + message + action |
| `AppLoading` | Consistent loading indicator/skeleton |
| `AppErrorState` | Error message + retry |
| `AppStatusBadge` | Success/warning/danger/neutral badge |
| `AppSearchField` | Search input with clear action |
| `AppFilterBar` | Responsive filter container |
| `AppPageHeader` | Page title, subtitle, and actions |
| `AppSectionHeader` | Section title and optional action |
| `AppStatCard` | KPI card |
| `AppResponsiveTable` | Table on wide screens, cards on phones |
| `AppAvatar` | Farmer/user avatar or initials |
| `AppDateFormatter` | Shared date display helper |
| `AppValidators` | Shared validation functions |
| `AppResponsive` | Breakpoint helpers |

> Members must use these components instead of creating duplicates. If a component is missing, open a `[Shared]` Issue and coordinate with the Lead.

### 9.2 Lead-specific components

- `Sidebar`, `NavigationRailShell`, `BottomNavShell`, `TopBar`.
- `LoginForm`, `LoginBrandPanel`.
- `DashboardKpiGrid`, `WaterQualitySummary`, `TestsChart`, `RecentAlerts`, `RecentActivity`.

---

## 10. Suggested File and Folder Structure

```text
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_spacing.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   ├── utils/
│   │   ├── app_validators.dart
│   │   ├── app_formatters.dart
│   │   └── app_responsive.dart
│   └── widgets/
│       ├── app_button.dart
│       ├── app_text_field.dart
│       ├── app_card.dart
│       ├── app_dialog.dart
│       ├── app_confirm_dialog.dart
│       ├── app_snack_bar.dart
│       ├── app_empty_state.dart
│       ├── app_loading.dart
│       ├── app_error_state.dart
│       ├── app_status_badge.dart
│       ├── app_search_field.dart
│       ├── app_filter_bar.dart
│       ├── app_page_header.dart
│       ├── app_section_header.dart
│       ├── app_stat_card.dart
│       ├── app_responsive_table.dart
│       └── app_avatar.dart
├── shared/
│   ├── layouts/
│   │   ├── app_shell.dart
│   │   ├── sidebar.dart
│   │   ├── top_bar.dart
│   │   └── bottom_nav.dart
│   ├── components/
│   │   └── (only when shared by more than one feature)
│   ├── mock_data/
│   │   └── mock_seed.dart
│   └── state/
│       ├── app_store.dart
│       └── app_scope.dart
├── features/
│   ├── auth/
│   │   ├── models/
│   │   ├── data/
│   │   ├── screens/
│   │   └── widgets/
│   └── dashboard/
│       ├── models/
│       ├── data/
│       ├── screens/
│       └── widgets/
├── routes/
│   ├── app_routes.dart
│   └── app_router.dart
└── main.dart
```

---

## 11. Dependencies on Shared Components

| Task | Depends on | Why |
|---|---|---|
| TAR-02 | TAR-01 | Shell uses theme tokens |
| TAR-03 | TAR-01 | Models and store should not hardcode UI values |
| TAR-04 | TAR-01, TAR-02, TAR-03 | Login uses theme, routing, and session state |
| TAR-05 | TAR-01–TAR-04 | Dashboard reads the store and uses the shell |
| TAR-26 | All tasks | Integration happens after features are merged |

The Lead must merge TAR-01, TAR-02, and TAR-03 before feature members begin implementation.

---

## 12. Git Branch Naming

```text
feature/core-design-system
feature/core-shell
feature/shared-models
feature/auth
feature/dashboard
feature/integration-qa
```

Use one branch per Issue. Rebase on `origin/main` before opening a PR.

---

## 13. Testing Requirements

- `flutter analyze` must be clean.
- `flutter test` must pass.
- Add tests for:
  - Repository CRUD and relationships (TAR-03).
  - Route guard and session behavior (TAR-02/04).
  - Dashboard calculations (TAR-05).
- Manual checks at 360 / 768 / 1280.
- Verify RTL and Arabic text.
- Verify no overflow and no dead buttons.
- Verify loading, empty, error, and success states.
- Attach screenshots to the PR.

---

## 14. Pull Request Submission Requirements

- Use `.github/PULL_REQUEST_TEMPLATE.md`.
- Link the Issue with `Closes #<number>`.
- Describe the change and the reason.
- Attach screenshots at 360 / 768 / 1280.
- List shared files touched.
- Confirm `flutter analyze` and `flutter test`.
- Request review from another member when possible.
- Shared/core changes require the Lead's own review before merge.

---

## 15. Acceptance Criteria

### TAR-01

- [ ] All approved colors are tokens.
- [ ] No hardcoded colors outside the theme except documented cases.
- [ ] Material components inherit the theme automatically.
- [ ] RTL and Arabic text work.
- [ ] `flutter analyze` is clean.

### TAR-02

- [ ] Sidebar at `≥1024`, Rail at `600–1023`, Bottom Nav at `<600`.
- [ ] Every navigation item opens the correct route and shows the active state.
- [ ] Core and detail routes are defined.
- [ ] Unauthenticated users are redirected to `/login`.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] Back navigation works.

### TAR-03

- [ ] All eight models and enums exist with null safety.
- [ ] Every repository has an abstract contract and an in-memory implementation.
- [ ] `AppStore` supports CRUD and notifies listeners.
- [ ] Seed relationships are valid.
- [ ] Minimum seed counts are met.
- [ ] The data layer does not import widgets.
- [ ] No duplicate data inside screens.

### TAR-04

- [ ] Validation messages are clear.
- [ ] Show/hide password works.
- [ ] Remember me works for the current session.
- [ ] Demo credentials are documented.
- [ ] Login goes to Dashboard; logout returns to Login.
- [ ] No overflow with the keyboard open.

### TAR-05

- [ ] All numbers come from `AppStore` and update after changes.
- [ ] Cards navigate to the related screen.
- [ ] The chart is implemented without external libraries.
- [ ] Empty state exists.
- [ ] Layout is 1/2/4 columns based on width.

### TAR-26

- [ ] All screens are reachable through navigation.
- [ ] No dead buttons.
- [ ] No overflow at 360 / 768 / 1280.
- [ ] `flutter analyze` is clean.
- [ ] Visual consistency is verified.
- [ ] Defects are documented and fixed.
- [ ] Final screenshots are attached.

---

## 16. Definition of Done

- [ ] The feature works with mock data from `mock_seed`, not duplicated data.
- [ ] Every visible button/link does something real.
- [ ] Validation works and shows clear messages.
- [ ] Loading / Empty / Error / Success states exist.
- [ ] Responsive at 360 / 768 / 1280 with no overflow.
- [ ] The design system is followed; no random colors or spacing.
- [ ] `flutter analyze` reports no new issues.
- [ ] `flutter test` passes.
- [ ] No new dependencies.
- [ ] Screenshots are attached to the PR.
- [ ] The PR is reviewed and approved.
- [ ] The Issue is closed with `Closes #<number>`.

---

## 17. Integration Rules for the Lead

- Do not merge a feature PR that touches shared files without reviewing the shared change.
- Do not let a member modify `main.dart`, `routes/`, `core/theme/`, or `shared/` directly.
- If a member needs a new route, add it yourself or approve a small PR.
- If a member needs a shared component, create or extend it in `core/widgets` or `shared/components`.
- Keep the design system stable; document any change in `UI_DEVELOPMENT_PLAN.md`.
- Run a full integration pass after Phase 2, Phase 3, and Phase 4.
- Keep `main` demonstrable at all times.

---

## 18. First Two Weeks — Suggested Order

1. TAR-01: theme and tokens.
2. TAR-02: shell, routes, placeholders.
3. TAR-03: models, repositories, mock seed, store.
4. TAR-04: login and session.
5. TAR-05: dashboard.
6. Announce that Phase 1 is complete and feature members may start.
7. Begin TAR-26 preparation: define the QA checklist and screenshot folder.

> Do not start TAR-26 before the feature modules are merged. It is an integration task, not a parallel feature.
