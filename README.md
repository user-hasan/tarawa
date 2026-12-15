<p align="center">
  <img src="assets/images/branding/tarawa_banner.webp"
       alt="TARAWA Project Banner"
       width="100%">
</p>

<!-- Banner asset: assets/images/branding/tarawa_banner.webp -->

<h1 align="center">TARAWA | طراوة</h1>

<p align="center">
  <strong>Smart Agricultural &amp; Environmental Monitoring System</strong>
</p>

<p align="center">
  Academic Flutter prototype · Ibb Governorate, Yemen
</p>

<p align="center">
  <em>Frontend-first prototype — mock data only — no production backend, database, IoT, or AI yet.</em>
</p>

---

## Table of Contents

- [Project Overview](#project-overview)
- [Background and Problem Statement](#background-and-problem-statement)
- [Research Motivation](#research-motivation)
- [Project Objectives](#project-objectives)
- [Main System Modules](#main-system-modules)
- [Water Quality Monitoring Indicators](#water-quality-monitoring-indicators)
- [Technology Stack](#technology-stack)
- [Current Prototype Status](#current-prototype-status)
- [Planned Future Technologies](#planned-future-technologies)
- [Application Architecture](#application-architecture)
- [Project Folder Structure](#project-folder-structure)
- [Development Phases](#development-phases)
- [Team Collaboration Workflow](#team-collaboration-workflow)
- [Team Responsibilities](#team-responsibilities)
- [Installation and Setup](#installation-and-setup)
- [Git and GitHub Contribution Workflow](#git-and-github-contribution-workflow)
- [Project Scope and Limitations](#project-scope-and-limitations)
- [Academic Research Context](#academic-research-context)
- [Documentation](#documentation)
- [Closing Project Identity Statement](#closing-project-identity-statement)

---

## Project Overview

**TARAWA (طراوة)** is an academic Flutter prototype for monitoring the quality of irrigation water in **Ibb Governorate, Yemen**. It is designed as a clear, practical interface that connects farmers, farms, water sources, field tests, laboratory results, crops, and alerts in one workflow.

The project is currently **frontend-first**. Its purpose at this stage is to design and validate the user experience, information architecture, and modular Flutter structure before introducing real persistence, backend services, sensors, or AI.

**What TARAWA is today:**

- A Flutter application with an implemented TARAWA design system, responsive app shell, and navigation.
- A demo login entry screen and placeholder routes for modules whose feature workflows are not yet implemented.
- A modular, feature-based repository structure and a GitHub backlog with scoped tasks and acceptance criteria.
- An organized asset system for branding, icons, and illustrations.

**What TARAWA is not yet:**

- Not a production monitoring platform.
- Not connected to a database, backend, laboratory system, or IoT sensors.
- Not using real AI or machine learning.
- Not a substitute for laboratory analysis or official water-quality guidance.

---

## Background and Problem Statement

Irrigation water quality directly affects soil health, crop safety, agricultural productivity, and the people who depend on farming. In many rural contexts, water-quality information is fragmented across paper records, informal observations, distant laboratories, and disconnected conversations.

In **Ibb Governorate, Yemen**, farmers and agricultural technicians face practical difficulties:

- Water sources are not consistently documented or linked to the farms they serve.
- Field measurements are recorded irregularly and are difficult to compare over time.
- Laboratory reports are often separated from the farm and crop records they relate to.
- Potential pollution indicators may not be noticed early enough for follow-up.
- There is no single view connecting a water source, its tests, its laboratory results, the irrigated crops, and any resulting alerts.

This fragmentation makes it harder to answer basic questions: *Which source irrigates this farm? When was it last tested? What did the laboratory report say? Is there a pattern that deserves attention?*

TARAWA addresses this gap at the **interface and workflow level** by proposing a unified structure for recording, connecting, and reviewing irrigation water information.

---

## Research Motivation

The motivation behind TARAWA is both practical and academic:

- **Practical:** give farmers and technicians a clearer way to track water sources and water-quality observations.
- **Preventive:** support early detection of potential pollution indicators before they become visible agricultural or health problems.
- **Evidence-oriented:** connect field observations with laboratory verification instead of relying on isolated records.
- **Agricultural:** relate water quality to the crops and farms it affects, not to water in isolation.
- **Architectural:** demonstrate a Flutter structure that can later accept a real database, API, IoT data, and analytical models without rewriting the UI.
- **Academic:** study how a well-designed mobile workflow can make environmental monitoring more usable and traceable in a resource-constrained agricultural context.

The current prototype focuses on the **user experience and system structure** required to support these goals.

---

## Project Objectives

1. Design a consistent, professional visual identity for an agricultural and environmental monitoring system.
2. Build a responsive Flutter interface that works on phones, tablets, and desktop-sized screens.
3. Represent the core domain entities: farmers, farms, water sources, water tests, laboratory results, crops, alerts, reports, users, and settings.
4. Link water-quality information to the farms and crops it affects.
5. Provide dashboards, lists, filters, detail pages, and reports that make monitoring understandable.
6. Use realistic mock data and in-memory state during the prototype phase.
7. Keep the architecture ready for future SQLite, backend, IoT, and AI integration.
8. Document ownership, workflows, and acceptance criteria so the team can collaborate without conflicts.
9. Validate the prototype through responsive UI review and static analysis.

---

## Main System Modules

The application shell, responsive navigation, and demo login entry are implemented. The domain workflows listed below remain planned or are still under development; a navigable placeholder does not mean that a module's full feature screens or data operations are complete.

| Module | Purpose | Planned phase |
|---|---|---|
| **Authentication** | Demo login entry is present; real authentication and session security are not implemented. | Phase 1 |
| **Dashboard** | Summary indicators, water-quality overview, recent alerts, and activity. | Phase 1 |
| **Farmers** | Manage farmer profiles, contact details, and linked farms. | Phase 2 |
| **Farms** | Manage farm records, owners, regions, areas, and linked crops. | Phase 2 |
| **Water Sources** | Track wells, springs, canals, tanks, and other irrigation sources. | Phase 3 |
| **Water Tests** | Record field measurements such as pH, salinity, turbidity, and temperature. | Phase 3 |
| **Laboratory Results** | Store and review laboratory reports linked to water sources. | Phase 3 |
| **Crops** | Link crops to farms and irrigation sources and track crop status. | Phase 2 |
| **Alerts** | Surface potential issues by severity and support follow-up status changes. | Phase 4 |
| **Reports** | Provide statistics, charts, regional summaries, and date filters. | Phase 4 |
| **Users** | Manage demo system users, roles, and displayed permissions. | Phase 4 |
| **Settings** | Account and application preferences (demo only). | Phase 4 |

---

## Water Quality Monitoring Indicators

The prototype focuses on four field indicators that are practical to record during an irrigation-water test:

| Indicator | Unit | Why it matters | Illustrative UI range (demo only) |
|---|---|---|---|
| **pH** | pH units | Indicates acidity or alkalinity, which can affect nutrient availability and soil chemistry. | Good: 6.5–8.5 · Monitor: 6.0–6.5 or 8.5–9.0 · Risk: outside these |
| **Salinity (EC)** | dS/m | Dissolved salts can accumulate in soil and affect crop growth. | Good: < 1.0 · Monitor: 1.0–2.5 · Risk: > 2.5 |
| **Turbidity** | NTU | Suspended particles affect water clarity and may indicate contamination or disturbance. | Good: < 5 · Monitor: 5–20 · Risk: > 20 |
| **Temperature** | °C | Influences biological and chemical processes in water and soil. | Good: 10–30 · Monitor: 5–10 or 30–35 · Risk: outside these |

> **Important:** The ranges above are **illustrative UI thresholds for the prototype only**. They are not official irrigation-water standards, health thresholds, or scientific classifications. They must not be used for compliance, safety, or treatment decisions. Real decisions require validated laboratory analysis and context-specific guidance.

**Laboratory verification:** Laboratory reports may include additional parameters supplied by the testing laboratory. TARAWA is designed to store and display those results as provided; it does not invent, certify, or replace them.

---

## Technology Stack

| Layer | Current implementation | Planned direction |
|---|---|---|
| **Language** | Dart 3.13.x | Continue with null-safe Dart |
| **Framework** | Flutter 3.47.x | Stable Flutter channel |
| **UI system** | Material 3, custom theme tokens | Unified TARAWA design system |
| **State management** | App shell state is implemented; shared domain `AppStore` / `AppScope` is planned for TAR-03 | No external state package unless justified |
| **Data** | Mock data and in-memory repositories | SQLite (e.g., `sqflite` or `drift`) |
| **Backend** | None | REST API with authentication |
| **IoT** | None | Sensor ingestion via MQTT or HTTP |
| **AI / ML** | None | Research-stage anomaly detection |
| **Charts** | Custom Flutter widgets/painters (planned) | Add a chart package only if clearly needed |
| **Tooling** | `flutter analyze`, `flutter test`, Git, GitHub CLI | CI checks for analyze/test |
| **Platforms** | Android host project configured | Validate tablet, desktop, and web layouts |

**Current dependencies:** Flutter SDK, `cupertino_icons`, and `flutter_lints` (development). No database, backend, IoT, AI, or chart packages are included.

---

## Current Prototype Status

| Area | Status |
|---|---|
| Repository structure | ✅ Created |
| Frontend documentation | ✅ Created under `docs/frontend/` |
| GitHub issues and labels | ✅ 26 issues and 28 project labels |
| Asset directory structure | ✅ Created and documented |
| Project banner | ✅ Added at `assets/images/branding/tarawa_banner.webp` |
| Design system and theme | ✅ Completed and merged — TAR-01 |
| App shell and responsive navigation | ✅ Completed and merged — TAR-02 |
| Domain models, mock data, and in-memory repositories | ⏭️ Next — TAR-03 |
| Authentication UI | ✅ Completed and merged — TAR-04 (PR #30; validation completion follow-up) |
| Dashboard | ⏳ Planned — TAR-05 |
| Feature screens | ⏳ Planned — Phases 2–4 |
| Backend / database / IoT / AI | ❌ Outside the current scope |
| `lib/main.dart` | TARAWA application entry point; the default Flutter counter template has been replaced |

**Summary:** TAR-01 (design system and theme) and TAR-02 (app shell and responsive navigation) are completed and merged into `main`. TAR-03 (domain models, synthetic mock data, in-memory repositories, and shared in-memory state) is the next planned implementation milestone. The TAR-04 authentication UI (mock session, documented demo credentials) is implemented and merged via PR #30. Full domain workflows, persistent storage, backend services, IoT, and AI are not implemented.

---

## Planned Future Technologies

The following are **planned directions, not implemented features**:

- **SQLite persistence** for offline storage of farmers, farms, sources, tests, lab results, crops, and alerts.
- **Backend API** for multi-device synchronization and server-side validation.
- **Secure authentication** with roles and permissions.
- **IoT integration** for receiving sensor readings from irrigation water sources.
- **AI/ML research** for anomaly detection and pattern exploration, subject to data availability and validation.
- **Notifications** for high-severity alerts and follow-up reminders.
- **Report export** to PDF or CSV.
- **Localization and RTL** support for Arabic and English.
- **Accessibility** improvements and responsive validation across platforms.
- **CI pipeline** for `flutter analyze`, tests, and build checks.

Each direction requires its own design, issue, and approval before implementation.

---

## Application Architecture

TARAWA follows a **feature-first** architecture with clear layers. The goal is to keep screens independent from the data source so that mock repositories can later be replaced by SQLite or an API without rewriting the UI.

```text
┌──────────────────────────────────────────────┐
│ Presentation                                 │
│ screens/ · widgets/ · shared layouts         │
└──────────────────────┬───────────────────────┘
                       │ reads / dispatches
┌──────────────────────▼───────────────────────┐
│ Application state                            │
│ Planned for TAR-03: AppStore · AppScope      │
└──────────────────────┬───────────────────────┘
                       │ calls contracts
┌──────────────────────▼───────────────────────┐
│ Repository contracts                         │
│ FarmerRepository · FarmRepository · ...      │
└──────────────────────┬───────────────────────┘
                       │ implemented by
┌──────────────────────▼───────────────────────┐
│ Data sources                                 │
│ In-memory mock data (now)                    │
│ SQLite / REST API / IoT (future)             │
└──────────────────────────────────────────────┘
```

**Architectural rules:**

- `features/*` may depend on `core/` and `shared/`, never the reverse.
- A feature must not import another feature's screens or private widgets.
- Shared UI belongs in `core/widgets/` or `shared/components/`.
- Data-layer code must not import Flutter widgets.
- Repository contracts define the boundary between UI and storage.
- `main.dart` remains the entry point only.
- No external state-management package is required for the prototype.

**Target feature layout:**

```text
lib/features/<feature>/
├── models/
├── data/
├── screens/
└── widgets/
```

---

## Project Folder Structure

```text
tarawa/
├── .github/
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── tarawa-issues.json
├── android/                      # Android host project
├── assets/
│   ├── README.md
│   ├── animations/               # Lottie/GIF assets (planned)
│   ├── fonts/                    # Real font files only (currently empty)
│   ├── icons/
│   │   ├── modules/
│   │   ├── navigation/
│   │   └── status/
│   └── images/
│       ├── backgrounds/
│       ├── branding/             # tarawa_banner.webp
│       ├── illustrations/
│       └── placeholders/
├── docs/
│   └── frontend/
│       ├── ASSETS_GUIDE.md
│       ├── GITHUB_ISSUES_CREATED.tsv
│       ├── GITHUB_WORKFLOW.md
│       ├── ISSUE_BACKLOG.md
│       ├── README_DOCUMENTATION.md
│       ├── TEAM_OWNERSHIP.md
│       └── UI_DEVELOPMENT_PLAN.md
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   ├── data/
│   │   ├── local/
│   │   ├── models/
│   │   └── repositories/
│   ├── features/
│   │   ├── login/                             # Demo login entry screen
│   │   ├── shell/                             # App shell and responsive navigation
│   │   ├── alerts/
│   │   ├── auth/
│   │   ├── crops/
│   │   ├── dashboard/
│   │   ├── farmers/
│   │   ├── farms/
│   │   ├── lab_results/
│   │   ├── reports/
│   │   ├── users/
│   │   ├── water_sources/
│   │   └── water_tests/
│   ├── routes/
│   ├── shared/
│   └── main.dart
├── scripts/
│   └── bootstrap_github.ps1
├── test/
│   └── widget_test.dart
├── .gitignore
├── .metadata
├── analysis_options.yaml
├── pubspec.lock
├── pubspec.yaml
└── README.md
```

> Generated and IDE-specific directories such as `.dart_tool/`, `build/`, `.idea/`, and Android Gradle caches are omitted.

**Planned additions:** `lib/features/settings/`, `lib/shared/layouts/`, `lib/shared/components/`, `lib/shared/mock_data/`, and the `models/`, `data/`, `screens/`, and `widgets/` subfolders inside each feature.

---

## Development Phases

| Phase | Focus | Status |
|---|---|---|
| **Phase 0** | Planning, documentation, GitHub issues, asset structure, and project branding | ✅ Completed |
| **Phase 1A** | Design system, theme, app shell, and responsive navigation (TAR-01 / TAR-02) | ✅ Completed and merged |
| **Phase 1B** | Domain models, synthetic mock data, in-memory repositories, and shared state (TAR-03) | ⏭️ Next |
| **Phase 2** | Farmers, farms, crops | Planned |
| **Phase 3** | Water sources, water tests, laboratory results | Planned |
| **Phase 4** | Alerts, reports, users, settings | Planned |
| **Phase 5** | Integration, responsive QA, `flutter analyze`, bug fixes | Planned |

The remaining Phase 1 work establishes the domain models and shared in-memory state before full feature workflows are built. The design system, app shell, and navigation foundations are already in place.

---

## Team Collaboration Workflow

The project uses a lightweight but explicit workflow:

- `main` is kept stable and demonstrable.
- Each task has its own GitHub issue with acceptance criteria.
- Each feature or fix is developed on a dedicated branch.
- Pull requests use `.github/PULL_REQUEST_TEMPLATE.md`.
- UI pull requests include screenshots at phone, tablet, and desktop widths.
- At least one review is required; shared/core changes require the project lead's review.
- `flutter analyze` must pass before review.
- Shared files are owned by the project lead and changed only after coordination.
- No direct commits to `main` during feature development.
- Mock data remains the only data source until a later integration phase.

Supporting documents:

- [`docs/frontend/TEAM_OWNERSHIP.md`](docs/frontend/TEAM_OWNERSHIP.md)
- [`docs/frontend/GITHUB_WORKFLOW.md`](docs/frontend/GITHUB_WORKFLOW.md)
- [`docs/frontend/ISSUE_BACKLOG.md`](docs/frontend/ISSUE_BACKLOG.md)

---

## Team Responsibilities

| Team member | Role | Primary scope |
|---|---|---|
| **عبدالرحمن الزبيدي** | Project Lead | Architecture, design system, theme, app shell, navigation, responsive layout, authentication UI, dashboard, shared widgets, integration, code review |
| **محمد الوجيه** | Farmers & Farms | Farmer and farm lists, create/edit/details, search, filters, form validation |
| **عبدالرحمن الحبيشي** | Crops, Alerts & Reports | Crops, alerts, reports and charts, users management, settings UI in coordination with the lead |
| **محمد شرف الدين** | Water Monitoring | Water sources, water tests, laboratory results, water-quality indicators, status visualization |

The source of truth for file ownership and directory boundaries is [`docs/frontend/TEAM_OWNERSHIP.md`](docs/frontend/TEAM_OWNERSHIP.md). No academic supervisor, university, or completion claim is included here because those details have not been provided or verified.

---

## Installation and Setup

### Prerequisites

- Flutter SDK compatible with Dart `^3.13.7` (Flutter 3.47.x is the current development version).
- Android Studio or VS Code with the Flutter extension.
- Android SDK and an emulator or physical device.
- Git.

Verify the environment:

```bash
flutter --version
flutter doctor
```

### Clone and run

```bash
git clone https://github.com/user-hasan/tarawa.git
cd tarawa
flutter pub get
flutter analyze
flutter run
```

If the repository is already cloned locally, start from `flutter pub get`.

### Optional checks

```bash
flutter test
```

### Project banner

The README references:

```text
assets/images/branding/tarawa_banner.webp
```

This file is included in the repository. The banner is a documentation asset and is not required for the application to run.

### Configuration

- No backend URL, API key, or environment file is required.
- No database setup is required.
- No IoT or AI service is required.
- Android is the configured host platform; other platforms have not been validated yet.

---

## Git and GitHub Contribution Workflow

1. **Pick an issue** from the GitHub issue list and read its acceptance criteria.
2. **Create a branch** from the latest `main`:

   ```bash
   git checkout main
   git pull
   git checkout -b feature/<area>-<short-task>
   ```

3. **Implement the scoped change** without touching files owned by another member.
4. **Verify locally**:

   ```bash
   flutter analyze
   flutter test
   ```

5. **Commit with a clear message**:

   ```text
   feat(farmers): add searchable farmer list
   fix(water-tests): validate pH input range
   docs(frontend): update asset naming rules
   ```

6. **Push the branch**:

   ```bash
   git push -u origin feature/<area>-<short-task>
   ```

7. **Open a pull request** using the repository template and link the issue:

   ```text
   Closes #<issue-number>
   ```

8. **Attach screenshots** for phone, tablet, and desktop widths.
9. **Request review**; shared/core changes require the project lead.
10. **Merge only after approval** and a passing `flutter analyze`.

Repository labels include `type:*`, `area:*`, `phase:*`, `priority:*`, `needs:lead-review`, and `blocked`. The issue and label source is [`.github/tarawa-issues.json`](.github/tarawa-issues.json).

---

## Project Scope and Limitations

### In scope (current prototype)

- Flutter interactive UI for the planned modules.
- Responsive layouts for phone, tablet, and desktop widths.
- Mock data and in-memory state.
- CRUD interactions, search, filters, validation, dialogs, and empty/loading states.
- Modular feature-based architecture.
- Documentation and GitHub-based team workflow.
- Asset organization for future branding and icons.

### Out of scope (current prototype)

- Production backend or REST API.
- SQLite or any database integration.
- Real authentication or security hardening.
- Real IoT sensor connectivity.
- Real AI or machine-learning processing.
- External laboratory system integration.
- Push notifications or production deployment.

### Known limitations

- Mock data resets when the application restarts.
- Water-quality ranges are illustrative and not scientifically certified.
- The application does not replace laboratory testing or official guidance.
- Only Android is configured; tablet, desktop, and web layouts are not yet validated.
- Arabic/English localization and full RTL behavior are not finalized.
- No production performance, security, or accessibility audit has been performed.

TARAWA is an **academic prototype**. It is intended for design exploration, workflow validation, and future research—not for operational water-quality decisions.

---

## Academic Research Context

TARAWA is developed as an **academic prototype** in the context of **Ibb Governorate, Yemen**.

The research context focuses on:

- Irrigation water quality monitoring.
- Detection of potential pollution indicators.
- Tracking irrigation water sources.
- Evaluating agricultural crop safety.
- Supporting laboratory verification.
- Preparing a foundation for future IoT and AI integration.

The prototype explores how a mobile, feature-based Flutter application can organize water-quality information into a coherent workflow linking sources, tests, laboratory reports, farms, crops, and alerts.

At this stage, the work is **design- and implementation-oriented**. It does not claim completed field validation, laboratory certification, deployed IoT sensing, or AI results. Evaluation is planned around UI/UX review, workflow completeness, responsiveness, and static analysis.

No academic supervisor, university affiliation, or completion statement is included because those details have not been provided or verified.

---

## Documentation

| Document | Purpose |
|---|---|
| [`docs/frontend/UI_DEVELOPMENT_PLAN.md`](docs/frontend/UI_DEVELOPMENT_PLAN.md) | Visual identity, design tokens, architecture, responsive rules, quality standards |
| [`docs/frontend/TEAM_OWNERSHIP.md`](docs/frontend/TEAM_OWNERSHIP.md) | Team roles, file ownership, branch rules, definition of done |
| [`docs/frontend/ISSUE_BACKLOG.md`](docs/frontend/ISSUE_BACKLOG.md) | 26 tasks with scope, dependencies, and acceptance criteria |
| [`docs/frontend/GITHUB_WORKFLOW.md`](docs/frontend/GITHUB_WORKFLOW.md) | Repository setup, labels, issues, pull requests, troubleshooting |
| [`docs/frontend/ASSETS_GUIDE.md`](docs/frontend/ASSETS_GUIDE.md) | Detailed asset structure, naming, formats, and usage rules |
| [`docs/frontend/README_DOCUMENTATION.md`](docs/frontend/README_DOCUMENTATION.md) | How this README and its documentation are maintained |
| [`assets/README.md`](assets/README.md) | Quick reference for the assets directory |

---

## Closing Project Identity Statement

**TARAWA | طراوة** is built on a simple idea: irrigation water should be monitored with the same care given to the crops it sustains.

This repository is the first transparent step toward that vision — a well-structured Flutter prototype that connects water sources, field observations, laboratory verification, farms, and crops in one coherent experience. It is intentionally honest about what is implemented today and what remains for future research, field validation, and engineering work.

**Clear water. Safer crops. Better decisions.**
