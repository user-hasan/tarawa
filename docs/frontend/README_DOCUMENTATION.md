# TARAWA — README Documentation Guide

> Version: 1.1 — Last updated: 2026-12-06
> Scope: how the root `README.md`, the documentation set, and the assets system are maintained.

---

## 1. Purpose

This document explains:

- How the root `README.md` is structured.
- Which document owns which information.
- How the `assets/` directory is organized.
- File naming conventions for visual resources.
- How to add future images, including the project banner.
- How to update project documentation without duplicating or contradicting it.

The root `README.md` is the public entry point. Detailed decisions live in the focused documents under `docs/frontend/`.

---

## 2. README Structure

| README section | What it covers | Primary source |
|---|---|---|
| Banner, name, subtitle | Project identity and visual first impression | This guide |
| Project Overview | What TARAWA is and is not | `UI_DEVELOPMENT_PLAN.md` |
| Background and Problem Statement | Context in Ibb Governorate, Yemen | This guide + project brief |
| Research Motivation | Why the prototype exists | This guide + project brief |
| Project Objectives | Intended outcomes | This guide + project brief |
| Main System Modules | The 12 planned modules and phases | `ISSUE_BACKLOG.md` |
| Water Quality Monitoring Indicators | pH, salinity, turbidity, temperature, and the demo-only disclaimer | This guide |
| Technology Stack | Current and planned technologies | `pubspec.yaml` + project plan |
| Current Prototype Status | What exists today vs. what is planned | Repository state |
| Planned Future Technologies | SQLite, backend, IoT, AI, notifications | Project plan |
| Application Architecture | Layers, dependency rules, repository contracts | `UI_DEVELOPMENT_PLAN.md` |
| Project Folder Structure | Current repository tree and planned additions | Repository state |
| Development Phases | Phase 0–5 and status | `ISSUE_BACKLOG.md` |
| Team Collaboration Workflow | Branches, issues, PRs, reviews | `TEAM_OWNERSHIP.md`, `GITHUB_WORKFLOW.md` |
| Team Responsibilities | Members, roles, and scopes | `TEAM_OWNERSHIP.md` |
| Installation and Setup | Prerequisites and commands | `pubspec.yaml` |
| Git and GitHub Contribution Workflow | End-to-end contribution steps | `GITHUB_WORKFLOW.md` |
| Project Scope and Limitations | In scope, out of scope, known limits | This guide + project brief |
| Academic Research Context | Ibb, Yemen and research focus | This guide + project brief |
| Documentation | Links to all documents | This guide |
| Closing Project Identity Statement | Final project statement | This guide |

**Rule:** the README summarizes; the focused documents contain the details. When a detail changes, update its source document first, then adjust the README summary if needed.

---

## 3. Assets Directory Structure

```text
assets/
├── README.md
├── images/
│   ├── branding/          # Logo, banner, brand marks
│   ├── backgrounds/       # Screen and section backgrounds
│   ├── illustrations/     # Empty-state and onboarding illustrations
│   └── placeholders/      # Temporary image/avatar placeholders
├── icons/
│   ├── navigation/        # Sidebar, bottom navigation, top bar icons
│   ├── modules/           # Feature and action icons
│   └── status/            # Water-quality and alert status icons
├── fonts/                 # Real font files only (currently empty)
└── animations/            # Lottie JSON, GIF, or WebP animations
```

The detailed asset rules are in [`ASSETS_GUIDE.md`](ASSETS_GUIDE.md). The folder-level quick reference is [`../../assets/README.md`](../../assets/README.md).

---

## 4. File Naming Conventions

### General rules

- Use lowercase English letters, numbers, and underscores only.
- Use `snake_case`, never spaces, Arabic characters, or special symbols.
- Start with the folder prefix:
  - `tarawa_` for brand assets
  - `bg_` for backgrounds
  - `ill_` for illustrations
  - `placeholder_` for placeholders
  - `nav_` for navigation icons
  - `module_` for module icons
  - `status_` for status icons
  - `anim_` for animations
- Avoid vague names such as `image1.png`, `icon.png`, `new.png`, or `final.png`.
- Use clear state suffixes when needed: `_light`, `_dark`, `_active`, `_inactive`, `_filled`, `_outlined`.

### Examples

```text
assets/images/branding/tarawa_banner.webp
assets/images/branding/tarawa_logo_primary.png
assets/images/backgrounds/bg_login.webp
assets/images/illustrations/ill_empty_farmers.png
assets/icons/navigation/nav_dashboard.png
assets/icons/modules/module_water_test.png
assets/icons/status/status_good.png
assets/animations/anim_loading.json
assets/fonts/Inter-Regular.ttf
```

### Formats

| Resource | Preferred format | Notes |
|---|---|---|
| Logos and illustrations | PNG or WebP | PNG when transparency is required |
| Backgrounds and photos | WebP | Smaller size at comparable quality |
| Icons | PNG | SVG requires `flutter_svg`, which is not installed |
| Animations | Lottie JSON or GIF | Lottie requires the `lottie` package, which is not installed |

Do not add a package for a format unless the lead approves it and an issue is created.

---

## 5. Adding Future Project Images

### 5.1 Project banner (required path)

The README already references:

```text
assets/images/branding/tarawa_banner.webp
```

The file is present in the repository at this path. If it is ever replaced, keep the same filename and path so the README continues to resolve. Do not generate a replacement image.

**Steps:**

1. Save the approved banner as a WebP file.
2. Name it exactly `tarawa_banner.webp`.
3. Place it in `assets/images/branding/`.
4. Confirm the path:

   ```text
   assets/images/branding/tarawa_banner.webp
   ```

5. Preview the README on GitHub or in a Markdown preview.
6. Confirm the image is wide and readable at different widths.

**Recommended banner characteristics:**

- Wide aspect ratio, 16:9 or wider (the current banner is 1672×941).
- WebP format with a reasonable file size.
- Text remains readable on both light and dark GitHub themes.
- Alt text remains: `TARAWA Project Banner`.

**Flutter note:** the asset directories are already declared in `pubspec.yaml`. The banner file itself is not individually listed; it is picked up through the declared `assets/images/branding/` directory.

### 5.2 Other images

1. Choose the correct folder (branding, backgrounds, illustrations, placeholders, icons, animations).
2. Apply the naming convention.
3. Optimize the file size.
4. Add it to Git.
5. Reference it with a relative path.
6. For Flutter, use the existing directory declaration; do not duplicate the path.
7. Update `ASSETS_GUIDE.md` if a new category or rule is introduced.

### 5.3 Relative path rules

- README paths are relative to the repository root.
- Documentation paths are relative to the document that contains them.
- Never use absolute local paths such as `C:\...` or `file:///...`.
- Never use temporary image hosts for project assets.
- Prefer repository-relative paths so GitHub renders them correctly.

---

## 6. How to Update Project Documentation

### When to update what

| Change | Update |
|---|---|
| New module or major scope change | `README.md`, `UI_DEVELOPMENT_PLAN.md`, `ISSUE_BACKLOG.md` |
| New team member or ownership change | `TEAM_OWNERSHIP.md`, README team table |
| New task or acceptance criteria | `ISSUE_BACKLOG.md`, `.github/tarawa-issues.json`, GitHub issue |
| New asset category or naming rule | `ASSETS_GUIDE.md`, `assets/README.md`, this guide |
| New setup step or dependency | `README.md` installation section, `pubspec.yaml` |
| Workflow or review change | `GITHUB_WORKFLOW.md`, `TEAM_OWNERSHIP.md` |
| Banner or visual identity change | `README.md`, `ASSETS_GUIDE.md`, this guide |

### Update rules

- Keep a single source of truth for each detail.
- Do not duplicate long tables across documents; link instead.
- Update the "Last updated" line in the affected document.
- Use English for repository documentation; Arabic may be used for names and product identity.
- Do not describe planned work as completed.
- Do not invent supervisors, universities, results, or completion claims.
- Run a Markdown preview and check relative links after editing.
- Open a documentation pull request for review by the project lead.

---

## 7. Validation Checklist

Before committing documentation or assets:

- [ ] README renders correctly on GitHub.
- [ ] All relative links resolve.
- [ ] The banner path is exactly `assets/images/branding/tarawa_banner.webp`.
- [ ] No fake image, icon, font, or animation was added.
- [ ] No planned feature is described as implemented.
- [ ] No university, supervisor, or completion claim was invented.
- [ ] Asset names follow `snake_case` and the folder prefix.
- [ ] `pubspec.yaml` was not changed unnecessarily.
- [ ] `flutter analyze` passes.
- [ ] The change is limited to documentation and assets.

---

## 8. Current Documentation Status

| Item | Status |
|---|---|
| Root `README.md` | ✅ Rewritten |
| `docs/frontend/README_DOCUMENTATION.md` | ✅ Created |
| `assets/README.md` | ✅ Created |
| `docs/frontend/ASSETS_GUIDE.md` | ✅ Existing |
| `assets/` folder structure | ✅ Existing |
| `assets/images/branding/tarawa_banner.webp` | ✅ Added |
| Flutter asset directories in `pubspec.yaml` | ✅ Already declared |
| Banner registered as an individual Flutter asset | ℹ️ Not listed individually (covered by directory declaration) |
