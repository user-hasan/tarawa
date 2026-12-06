# TARAWA — Assets Directory

This directory contains all visual resources used by the TARAWA Flutter prototype and its documentation.

> **Status:** the folder structure is ready. Real images, icons, fonts, and animations will be added incrementally. The project banner is included at `images/branding/tarawa_banner.webp`.

---

## 1. Folder Purposes

```text
assets/
├── images/
│   ├── branding/          # TARAWA logo, banner, brand marks
│   ├── backgrounds/       # Screen and section backgrounds
│   ├── illustrations/     # Empty states, onboarding, explanatory artwork
│   └── placeholders/      # Temporary avatars and image placeholders
├── icons/
│   ├── navigation/        # Sidebar, bottom navigation, top bar icons
│   ├── modules/           # Feature and action icons
│   └── status/            # Water-quality and alert status icons
├── fonts/                 # Real font files only (currently empty)
└── animations/            # Lottie JSON, GIF, or WebP animations
```

| Folder | Use it for | Do not use it for |
|---|---|---|
| `images/branding/` | Logo, banner, monochrome marks | Screenshots or random photos |
| `images/backgrounds/` | Login, dashboard header, section backgrounds | Icons or logos |
| `images/illustrations/` | Empty-state and explanatory illustrations | Status icons |
| `images/placeholders/` | Avatar/image fallbacks | Final production artwork |
| `icons/navigation/` | Navigation destinations | Module or status icons |
| `icons/modules/` | Feature and action icons | Navigation destinations |
| `icons/status/` | Good, warning, danger, unknown states | Decorative icons |
| `fonts/` | Licensed font files and their weights | Images or icons |
| `animations/` | Loading, success, and transition animations | Static images |

---

## 2. Naming Rules

- Lowercase English letters, numbers, and underscores only.
- `snake_case`; no spaces, Arabic characters, or special symbols.
- Use the folder prefix:
  - `tarawa_` — branding
  - `bg_` — backgrounds
  - `ill_` — illustrations
  - `placeholder_` — placeholders
  - `nav_` — navigation icons
  - `module_` — module icons
  - `status_` — status icons
  - `anim_` — animations
- Use state suffixes when needed: `_light`, `_dark`, `_active`, `_inactive`, `_filled`, `_outlined`.
- Avoid `image1.png`, `icon.png`, `new.png`, and `final.png`.

### Examples

```text
assets/images/branding/tarawa_banner.webp
assets/images/branding/tarawa_logo_primary.png
assets/images/backgrounds/bg_login.webp
assets/images/illustrations/ill_empty_farmers.png
assets/images/placeholders/placeholder_avatar.png
assets/icons/navigation/nav_dashboard.png
assets/icons/modules/module_water_test.png
assets/icons/status/status_warning.png
assets/animations/anim_loading.json
assets/fonts/Inter-Regular.ttf
```

---

## 3. Formats and Sizes

| Resource | Preferred format | Guidance |
|---|---|---|
| Logos and illustrations | PNG or WebP | PNG for transparency |
| Backgrounds and photos | WebP | Optimize for size |
| Icons | PNG | SVG requires `flutter_svg`, not installed |
| Animations | Lottie JSON or GIF | Lottie requires the `lottie` package, not installed |
| Fonts | TTF or OTF | Only after licensing and lead approval |

- Keep icons at a base size of `24×24` (navigation/modules) or `16×16`–`20×20` (status).
- Provide `2.0x/` and `3.0x/` variants only when higher-density images are needed.
- Do not add a package for a format unless the project lead approves it.

---

## 4. Rules for Adding Resources

1. **No fake assets.** Do not generate placeholder images, empty PNGs, or invented icons to fill folders.
2. **No unlicensed material.** Document the source and license of any external asset.
3. **No duplicates.** One asset per purpose; reuse existing resources when possible.
4. **No unused files.** Do not commit assets that are not referenced by the UI or documentation.
5. **No spaces or Arabic filenames.** Use the naming rules above.
6. **No direct screen edits here.** This directory contains resources only; UI code lives in `lib/`.
7. **Keep `.gitkeep`** until real files are added to a folder; then it may be removed from that folder.
8. **Optimize before committing.** Large assets slow the application and the repository.
9. **Update documentation** if a new category or naming rule is introduced.

---

## 5. Project Banner

The README expects:

```text
assets/images/branding/tarawa_banner.webp
```

The file is present in the repository. Keep the same filename and path if it is replaced. Do not create a replacement, an empty image, or a different file under this name.

Current banner: 1672×941 (16:9), readable on both light and dark GitHub themes, with alt text `TARAWA Project Banner`.

The asset directories are already declared in `pubspec.yaml`. The banner file is not listed individually; it is picked up through the declared `assets/images/branding/` directory.

---

## 6. Flutter Registration

Current `pubspec.yaml` declares these directories:

```yaml
assets:
  - assets/images/branding/
  - assets/images/backgrounds/
  - assets/images/illustrations/
  - assets/images/placeholders/
  - assets/icons/navigation/
  - assets/icons/modules/
  - assets/icons/status/
  - assets/animations/
```

- `assets/fonts/` is **not** listed under `assets:`; fonts are declared under `fonts:` only when real font files exist.
- Do not list individual files that do not exist.
- Do not duplicate a directory entry.

---

## 7. Related Documentation

- [`docs/frontend/ASSETS_GUIDE.md`](../docs/frontend/ASSETS_GUIDE.md) — detailed asset rules and conventions.
- [`docs/frontend/README_DOCUMENTATION.md`](../docs/frontend/README_DOCUMENTATION.md) — README and documentation maintenance.
- [`docs/frontend/UI_DEVELOPMENT_PLAN.md`](../docs/frontend/UI_DEVELOPMENT_PLAN.md) — visual identity and design system.
