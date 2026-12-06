# TARAWA — Team Readiness Checklist

> **Version:** 1.1 — **Date:** 2026-12-06
> **Purpose:** a single honest view of what is ready before developers are invited.
> **Fixed deadlines:** First demonstration **2026-12-14** · Final delivery **2026-12-30**.
> **Status legend:** ✅ ready · ⏳ planned · ⚠️ needs decision · ❌ blocked

---

## 1. Repository Readiness

| Item | Status | Evidence / note |
|---|---|---|
| Git repository initialized | ✅ | Local repository on branch `main` |
| Remote configured | ✅ | `origin` → `https://github.com/user-hasan/tarawa.git` |
| Repository private | ✅ | GitHub API reports `"isPrivate": true` |
| Default branch | ✅ | `main` |
| Local `main` = `origin/main` | ✅ | Both at commit `950601e` |
| Working tree clean | ✅ | `git status` reports no changes before this package |
| Flutter project builds | ✅ | `flutter pub get`, `flutter analyze`, `flutter build bundle` passed |
| Android host configured | ✅ | `android/` present |
| iOS / web / desktop hosts | ⏳ | Not part of the current validated scope |
| Branch protection | ⚠️ | GitHub returns 403: private repo on a free plan needs Pro |
| CI workflow | ⏳ | `.github/workflows/` does not exist yet |
| `.gitignore` protects build output | ✅ | Standard Flutter ignores present |

> Because branch protection is unavailable, the team must follow the “no direct commits to `main`” rule manually until the repository is upgraded or made public.

---

## 2. Documentation Readiness

| Document | Status | Purpose |
|---|---|---|
| `README.md` | ✅ | Project overview, modules, setup, scope |
| `docs/frontend/UI_DEVELOPMENT_PLAN.md` | ✅ | Design tokens, architecture, responsive rules |
| `docs/frontend/TEAM_OWNERSHIP.md` | ✅ | Roles, file ownership, conflict rules |
| `docs/frontend/ISSUE_BACKLOG.md` | ✅ | 26 tasks with scope and acceptance criteria |
| `docs/frontend/GITHUB_WORKFLOW.md` | ✅ | Repository, labels, Issues, PR workflow |
| `docs/frontend/ASSETS_GUIDE.md` | ✅ | Asset folders and naming conventions |
| `docs/frontend/README_DOCUMENTATION.md` | ✅ | README and asset maintenance guide |
| `docs/frontend/TEAM_ONBOARDING.md` | ✅ | End-to-end onboarding guide |
| `docs/frontend/TASK_DEPENDENCIES.md` | ✅ | Dependency graph, critical path, phase gates |
| `docs/frontend/EXECUTION_ROADMAP.md` | ✅ | Dec 6–30 schedule and fixed deadlines |
| `docs/frontend/MILESTONE_SCOPE.md` | ✅ | Exact M1/M2 scope and Issue mapping |
| `docs/frontend/DAILY_TEAM_TRACKER.md` | ✅ | Daily progress table and reporting template |
| `docs/frontend/INTEGRATION_AND_QA_PLAN.md` | ✅ | Integration sequence, review checklist, QA |
| `docs/frontend/TEAM_READINESS_CHECKLIST.md` | ✅ | This document |
| `docs/frontend/team/LEADER_TASKS.md` | ✅ | Lead assignment |
| `docs/frontend/team/MOHAMMED_ALWAJEEH_TASKS.md` | ✅ | Farmers & Farms assignment |
| `docs/frontend/team/ABDULRAHMAN_ALHUBAISHI_TASKS.md` | ✅ | Crops/Alerts/Reports/Users/Settings assignment |
| `docs/frontend/team/MOHAMMED_SHARAF_TASKS.md` | ✅ | Water monitoring assignment |
| `.github/PULL_REQUEST_TEMPLATE.md` | ✅ | UI PR checklist |
| `.github/tarawa-issues.json` | ✅ | Machine-readable labels/Issues manifest |
| `docs/frontend/GITHUB_ISSUES_CREATED.tsv` | ✅ | TAR → Issue URL mapping |
| `assets/README.md` | ✅ | Asset folder purposes |

---

## 3. GitHub Issues Readiness

| Item | Status | Note |
|---|---|---|
| Issues enabled | ✅ | `hasIssuesEnabled: true` |
| Existing Issues | ✅ | 26 Issues (#1–#26) |
| Issue ↔ backlog mapping | ✅ | TAR-01→#1 … TAR-26→#26 |
| Each Issue has a goal and scope | ✅ | Verified in the existing bodies |
| Each Issue has acceptance criteria | ✅ | Verified |
| Each Issue has dependencies | ✅ | Verified |
| Each Issue has owner, checklist, files, testing, branch, priority | ✅ | Added in this package |
| Duplicate Issues | ✅ | None created; existing Issues updated instead |
| GitHub Milestones | ✅ | Two milestones created: First Demonstration (2026-12-14) and Final Delivery (2026-12-30) |
| Issue ↔ milestone mapping | ✅ | 13 Issues in M1, 13 in M2, 0 unassigned |
| Issue assignment to GitHub users | ⚠️ | Two usernames verified; Mohammed Al-Wajeeh's username pending; no assignment made |
| Labels | ✅ | 38 labels: type, area, phase, priority, review |
| `phase-1` style labels | ⚠️ | Existing taxonomy uses `phase:1` … `phase:5`; no duplicates created |
| `ui` / `navigation` / `testing` labels | ⚠️ | Covered by `type:feature`, `type:design`, `area:core`, `type:qa`; no parallel labels created |

---

## 3.1 Deadline and Milestone Readiness

### Fixed deadlines

| Milestone | Due date | Freeze date | Target |
|---|---|---|---|
| **M1 — First doctor demonstration** | **2026-12-14** | **2026-12-13** | ~50% coherent working prototype |
| **M2 — Final delivery** | **2026-12-30** | **2026-12-29** | Complete features, integration, QA, polish |

The deadlines are fixed and must not be changed. The full schedule is in [`EXECUTION_ROADMAP.md`](EXECUTION_ROADMAP.md); the exact scope is in [`MILESTONE_SCOPE.md`](MILESTONE_SCOPE.md).

### Verified readiness (checked against GitHub)

| Item | Status | Evidence |
|---|---|---|
| Milestone “TARAWA — First Demonstration (Dec 14, 2026)” exists | ✅ | GitHub API, due `2026-12-14` |
| Milestone “TARAWA — Final Delivery (Dec 30, 2026)” exists | ✅ | GitHub API, due `2026-12-30` |
| Exactly two milestones (no duplicates) | ✅ | Milestone list returns 2 |
| All 26 Issues have a milestone | ✅ | 0 Issues without a milestone |
| M1 Issue count | ✅ | 13 Issues (1–7, 9, 10, 12, 15, 17, 18) |
| M2 Issue count | ✅ | 13 Issues (8, 11, 13, 14, 16, 19–26) |
| No Issue in both milestones | ✅ | Each Issue has exactly one milestone |
| No Issue assigned to a GitHub user | ✅ | 0 assignees across all 26 Issues |
| No duplicate Issues created | ✅ | Still 26 Issues (#1–#26) |

### Pending actions (not yet done)

| Action | Status | Blocker / owner |
|---|---|---|
| Invite collaborators | ❌ | Needs the third GitHub username and owner approval |
| Assign Issues to members | ⚠️ | Two usernames verified; Mohammed Al-Wajeeh pending |
| Branch protection | ❌ | Free private plan (HTTP 403); manual rule only |
| CI workflow for `flutter analyze` / `flutter test` | ⏳ | `.github/workflows/` still absent |
| Daily tracker in active use | ⏳ | Baseline snapshot only; starts Dec 6 evening |
| M1 demo rehearsal | ⏳ | Scheduled for Dec 13 |
| Milestone sign-off | ⏳ | Requires merged PR evidence |

> **Rule:** a milestone is not “complete” because its Issues exist or its date is set. It is complete only when the Issues are merged, analyzed, visually checked, and evidenced.

---

## 4. Asset Readiness

| Item | Status | Note |
|---|---|---|
| Asset folder structure | ✅ | Eight declared directories in `pubspec.yaml` |
| Branding banner | ✅ | `assets/images/branding/tarawa_banner.webp` (1672×941) |
| Banner references | ✅ | All documentation points to `.webp` |
| Icons | ⏳ | Folders exist; final icons not produced |
| Illustrations | ⏳ | Folders exist; final illustrations not produced |
| Fonts | ⚠️ | `assets/fonts/` intentionally undeclared until real font files exist |
| Naming conventions | ✅ | Documented in `assets/README.md` and `ASSETS_GUIDE.md` |

---

## 5. Tooling and Environment Readiness

| Item | Status | Note |
|---|---|---|
| Flutter SDK | ✅ | Project developed with Flutter 3.47.x |
| Dart SDK constraint | ✅ | `^3.13.7` |
| `flutter analyze` baseline | ✅ | No issues before feature work |
| `flutter test` baseline | ⚠️ | No meaningful tests yet; will grow with TAR-03/04/05 |
| GitHub CLI authentication | ⚠️ | Read/write works; `gh auth status` reports a stale keyring entry, but API calls succeed as `user-hasan` |
| Git transport | ✅ | `git push` works |
| No backend / DB / IoT / AI | ✅ | Confirmed by scope and dependencies |
| No extra packages | ✅ | `pubspec.yaml` unchanged by this package |

> If `gh auth status` still warns, run `gh auth login -h github.com` before relying on long interactive sessions. Do not paste tokens into chats or files.

---

## 6. Access Readiness

| Item | Status | Note |
|---|---|---|
| Repository owner account | ✅ | `user-hasan` |
| Collaborators | ⚠️ | Only `user-hasan`; team members not invited yet |
| Team GitHub usernames | ⚠️ | Verified: `Dev-KAIDO` (Abdulrahman Al-Hubaishi), `mohmmed-Alkadi` (Mohammed Sharaf). Pending: Mohammed Al-Wajeeh. |
| Member repository access | ❌ | Pending invitations after the third username is verified and the owner approves |
| Permission level to grant | ⚠️ | Recommended: **Write** for members, **Admin** for the Lead |
| Two-factor authentication | ⚠️ | Confirm each member enables 2FA before access |

---

## 7. Team and Ownership Readiness

| Item | Status | Note |
|---|---|---|
| Roles defined | ✅ | `TEAM_OWNERSHIP.md` |
| File ownership defined | ✅ | Lead / three feature owners |
| Per-member task files | ✅ | Four files under `docs/frontend/team/` |
| Shared vs. module-specific components | ✅ | Documented in each task file |
| Duplicate task assignment | ✅ | None; each Issue has one owner |
| Member 4 name | ⚠️ | `TEAM_OWNERSHIP.md` uses **محمد شرف الدين**; the brief adds “Al-Qadhi”. Canonical Arabic name retained; confirm the English display form |
| Member 4 module coverage | ✅ | Water sources, tests, lab results |

---

## 8. Scope Readiness

| In scope | Status |
|---|---|
| Responsive Flutter UI | ✅ Documented |
| Mock data and in-memory repositories | ✅ Documented |
| CRUD, search, filters, validation | ✅ Documented |
| Loading / empty / error / success states | ✅ Documented |
| RTL Arabic UI | ✅ Documented |
| Documentation and GitHub workflow | ✅ Ready |

| Out of scope | Status |
|---|---|
| SQLite / database | ❌ Explicitly excluded |
| Backend / REST API / real auth | ❌ Explicitly excluded |
| Real IoT sensors | ❌ Explicitly excluded |
| Real AI / ML | ❌ Explicitly excluded |
| Push notifications / payments | ❌ Explicitly excluded |
| New third-party packages | ❌ Requires Lead approval |

---

## 9. Per-Member Start Checklist

Each member must confirm all items before writing feature code.

### All members

- [ ] Received and accepted the repository invitation.
- [ ] Enabled two-factor authentication.
- [ ] Cloned the repository and ran `flutter pub get`.
- [ ] Ran `flutter analyze` and saw no issues.
- [ ] Read `TEAM_ONBOARDING.md`.
- [ ] Read `TEAM_OWNERSHIP.md`.
- [ ] Read `UI_DEVELOPMENT_PLAN.md`.
- [ ] Read `TASK_DEPENDENCIES.md`.
- [ ] Read `EXECUTION_ROADMAP.md` and `MILESTONE_SCOPE.md`.
- [ ] Read their own task file.
- [ ] Found their Issues and read the full descriptions.
- [ ] Knows which of their Issues are in M1 (due 2026-12-14) and M2 (due 2026-12-30).
- [ ] Confirmed their dependencies are merged.
- [ ] Knows not to edit `main.dart`, `routes/`, `core/`, or `shared/`.
- [ ] Knows the daily reporting and escalation rules in `TEAM_ONBOARDING.md` section 20.

### Project Lead

- [ ] TAR-01, TAR-02, and TAR-03 are ready to merge first.
- [ ] Route table and placeholder pages are planned.
- [ ] Shared component list is agreed.
- [ ] PR review rotation is agreed.
- [ ] Branch protection limitation is explained to the team.
- [ ] Both milestones and due dates are visible to every member.
- [ ] The Dec 13 freeze and Dec 29 freeze are on the team calendar.
- [ ] The M1 demo script has been rehearsed with the team.

### Mohammed Al-Wajeeh

- [ ] TAR-06 start gate confirmed.
- [ ] Farmer and farm validation rules agreed.
- [ ] Farmer-delete rule (owns farms) decided and documented.

### Abdulrahman Al-Hubaishi

- [ ] TAR-12 start gate confirmed.
- [ ] TAR-20 start gate (TAR-15) confirmed.
- [ ] TAR-25 scope approved by the Lead.
- [ ] Reports chart approach agreed (no external package).

### Mohammed Sharaf

- [ ] TAR-15 start gate confirmed.
- [ ] Demo water ranges agreed and labeled as illustrative.
- [ ] Source-delete rule (linked tests/lab results) decided and documented.

---

## 10. Open Decisions

| # | Decision | Owner | Impact | Status |
|---|---|---|---|---|
| 1 | Verify each member's GitHub username | Lead | Issue assignment and repository access | ❌ Pending |
| 2 | Invite members with Write permission | Lead | Collaboration | ❌ Pending user approval |
| 3 | Enable branch protection or adopt manual rule | Lead | `main` safety | ⚠️ Manual rule for now |
| 4 | Add CI workflow for `flutter analyze` / `flutter test` | Lead | Merge quality | ⏳ Future |
| 5 | Confirm member 4 English display name | Lead + member | Public docs | ⚠️ Pending |
| 6 | Decide farmer-delete rule when farms exist | Lead + Mohammed Al-Wajeeh | Data integrity | ⚠️ Pending |
| 7 | Decide source-delete rule when tests exist | Lead + Mohammed Sharaf | Data integrity | ⚠️ Pending |
| 8 | Approve TAR-25 settings scope | Lead + Abdulrahman Al-Hubaishi | Phase 4 | ⚠️ Pending |

---

## 11. Go / No-Go

### Ready now

- Documentation package, including the execution roadmap and milestone scope.
- 26 detailed Issues.
- Two GitHub milestones with correct due dates and complete Issue mapping.
- Labels and PR template.
- Asset structure and banner.
- Dependency order and phase gates.

### Not ready until resolved

- **Inviting developers** — needs the third verified username and explicit approval.
- **Assigning Issues** — needs all GitHub usernames verified.
- **Enforcing branch protection** — needs GitHub Pro or a public repository; use the manual rule meanwhile.
- **Feature implementation** — waits for TAR-01, TAR-02, and TAR-03.

### Deadline confidence

| Milestone | Confidence | Reason |
|---|---|---|
| M1 — Dec 14 | ⚠️ **At risk until Dec 9** | Depends on the Lead merging Issues 1–3 by Dec 9; Al-Wajeeh carries four M1 Issues. |
| M2 — Dec 30 | ✅ **Achievable if M1 lands on time** | 13 Issues over 15 days, with buffers on Dec 25–26. |

### Recommendation

✅ **Documentation, planning, and milestone mapping are ready.**
⚠️ **Do not invite or assign until all usernames are verified and the owner approves.**
⚠️ **Protect Dec 8–9 for the foundation; every feature depends on it.**
✅ **After Phase 1 is merged, feature members can start their assigned Issues.**

---

## 12. Verification Commands

Run from the repository root:

```bash
flutter pub get
flutter analyze
flutter test
git status --short --branch
git log --oneline -5
```

GitHub checks:

```bash
gh repo view user-hasan/tarawa --json name,visibility,defaultBranchRef,hasIssuesEnabled
gh issue list --repo user-hasan/tarawa --state all --limit 100 --json number,milestone
gh api "repos/user-hasan/tarawa/milestones?state=all&per_page=100"
gh label list --repo user-hasan/tarawa --limit 100
```

Expected:

- `flutter analyze` → no issues.
- `git status` → clean, `main` synchronized with `origin/main`.
- 26 Issues, all open.
- 2 milestones, due `2026-12-14` and `2026-12-30`.
- 13 Issues in M1, 13 in M2, 0 without a milestone.
- 38 labels.

---

## 13. Final Note

Readiness is not a one-time document. Update this checklist when:

- A member joins or leaves.
- An Issue is assigned, moved between milestones, or closed.
- A phase gate or milestone freeze is reached.
- A shared component is added.
- Branch protection or CI becomes available.
- A milestone due date or scope changes (requires Lead approval and a recorded reason).

A task is not “done” because code exists. It is done when it is merged, reviewed, responsive, validated, and documented.
