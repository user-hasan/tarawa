# TARAWA — Daily Team Tracker

> **Version:** 1.0 — **Created:** 2026-12-06
> **Purpose:** a single, honest record of daily progress, blockers, and PR links.
> **Rule:** update it with facts, not intentions. “Done” requires merged evidence.

---

## 1. How to Use

1. Each member updates their row **before 21:00** every working day.
2. The Lead reviews the table each evening and updates the milestone risk note.
3. Use one row per member per Issue per day. Do not overwrite yesterday's row; append a new dated row.
4. A status changes to **Done** only when the PR is reviewed, merged, `flutter analyze` is clean, and screenshots are attached.
5. Blockers older than four working hours must be escalated (see section 6).

---

## 2. Status Legend

| Status | Meaning |
|---|---|
| **Not started** | No branch or code yet. |
| **In progress** | Branch exists; implementation is underway. |
| **Blocked** | Cannot proceed because of a dependency, missing decision, or environment issue. |
| **In review** | PR is open and waiting for the Lead's review. |
| **Changes requested** | Review found issues; the author is fixing them. |
| **Merged** | PR is merged into `main`. |
| **Verified** | Merged and manually checked at 360 / 768 / 1280 with evidence. |
| **Deferred** | Moved to another milestone with the Lead's approval and a recorded reason. |

---

## 3. Baseline Snapshot — 2026-12-06

> This is a **starting point**, not a progress report. No feature implementation has started. All feature Issues are `Not started`.

| # | Title | Owner | Milestone | Branch | Status | Blocker | PR | Notes |
|---|---|---|---|---|---|---|---|---|
| 1 | Design System & App Theme | Lead | M1 | `feature/core-design-system` | Not started | — | — | — |
| 2 | App Shell, Navigation & Routing | Lead | M1 | `feature/core-shell` | Not started | — | — | — |
| 3 | Domain Models, Mock Data & Repositories | Lead | M1 | `feature/shared-models` | Not started | — | — | — |
| 4 | Authentication UI & Mock Session | Lead | M1 | `feature/auth` | Not started | — | — | — |
| 5 | Dashboard Overview & KPIs | Lead | M1 | `feature/dashboard` | Not started | — | — | — |
| 6 | Farmers — List, Search & Filters | Al-Wajeeh | M1 | `feature/farmers-list` | Not started | — | — | — |
| 7 | Farmers — Create, Edit & Delete | Al-Wajeeh | M1 | `feature/farmers-crud` | Not started | — | — | — |
| 8 | Farmer — Details Page | Al-Wajeeh | M2 | `feature/farmer-details` | Not started | — | — | — |
| 9 | Farms — List, Search & Filters | Al-Wajeeh | M1 | `feature/farms-list` | Not started | — | — | — |
| 10 | Farms — Create, Edit & Delete | Al-Wajeeh | M1 | `feature/farms-crud` | Not started | — | — | Highest-risk M1 Issue. |
| 11 | Farm — Details Page | Al-Wajeeh | M2 | `feature/farm-details` | Not started | — | — | — |
| 12 | Crops — List, Search & Filters | Al-Hubaishi | M1 | `feature/crops-list` | Not started | — | — | — |
| 13 | Crops — Create, Edit & Delete | Al-Hubaishi | M2 | `feature/crops-crud` | Not started | — | — | — |
| 14 | Crop — Details & Status | Al-Hubaishi | M2 | `feature/crop-details` | Not started | — | — | — |
| 15 | Water Sources — List, Search & Filters | Sharaf | M1 | `feature/water-sources-list` | Not started | — | — | — |
| 16 | Water Sources — Create/Edit/Delete & Details | Sharaf | M2 | `feature/water-sources-crud` | Not started | — | — | — |
| 17 | Water Tests — List & New Test Form | Sharaf | M1 | `feature/water-tests` | Not started | — | — | — |
| 18 | Water Test — Details & Result Status | Sharaf | M1 | `feature/water-test-details` | Not started | — | — | — |
| 19 | Lab Results — List & Report Details | Sharaf | M2 | `feature/lab-results` | Not started | — | — | — |
| 20 | Alerts — List, Filters & Severity | Al-Hubaishi | M2 | `feature/alerts-list` | Not started | — | — | — |
| 21 | Alert — Details & Status Workflow | Al-Hubaishi | M2 | `feature/alert-details` | Not started | — | — | — |
| 22 | Reports — Statistics & Charts | Al-Hubaishi | M2 | `feature/reports-statistics` | Not started | — | — | — |
| 23 | Reports — Filters & Detailed Report | Al-Hubaishi | M2 | `feature/reports-filters` | Not started | — | — | — |
| 24 | Users — Management & Roles | Al-Hubaishi | M2 | `feature/users-management` | Not started | — | — | — |
| 25 | Settings — Account & App | Al-Hubaishi + Lead | M2 | `feature/settings` | Not started | — | — | Needs Lead scope approval. |
| 26 | Integration, Responsive QA & Analyze | Lead + all | M2 | `feature/integration-qa` | Not started | — | — | Starts after all features merge. |

---

## 4. Daily Tracker Template

Copy this table into the current day’s section. Add one row per member per Issue.

| Date | Member | Issue | Branch | Status | Blocker | PR | Notes |
|---|---|---|---|---|---|---|---|
| 2026-12-06 | Abdulrahman Al-Zubaidi | — | — | In progress | — | — | Kickoff and access check |
| 2026-12-06 | Mohammed Al-Wajeeh | — | — | Blocked | GitHub username not verified | — | Waiting for access |
| 2026-12-06 | Abdulrahman Al-Hubaishi | — | — | In progress | — | — | Environment check |
| 2026-12-06 | Mohammed Sharaf | — | — | In progress | — | — | Environment check |

> The rows above are an **example of format**, not a claim of completed work. Replace them with real updates.

---

## 5. Daily Reporting Template

Each member posts this in the team channel or as an Issue comment:

```text
Date:
Member:
Completed today:
Current Issue / branch:
Planned next:
Blockers:
PR link:
Evidence (analyze / screenshots / test):
Milestone risk (yes/no + why):
```

### Rules

- Keep it short: five to eight lines.
- Mention the Issue number and branch.
- Say “no blocker” explicitly when there is none.
- If a blocker is older than four working hours, escalate it.
- Do not report “done” without a merged PR.

---

## 6. Escalation Rules

| Situation | Action | Owner | Timing |
|---|---|---|---|
| Blocker older than 4 working hours | Comment on the Issue, tag the Lead, describe what was tried | Member | Same day |
| Dependency not merged | Do not start; comment on the Issue and tag the Lead | Member | Immediately |
| Shared file needs a change | Open a `[Shared]` Issue; do not edit the file | Member | Before writing code |
| PR has no review for 24 hours | Ping the Lead in the daily update | Member | Next day |
| Two members need the same file | Stop; ask the Lead to split or sequence the work | Both | Immediately |
| Milestone deadline at risk | Raise in the daily update; Lead decides fallback or move | Member + Lead | Same day |
| P0 defect (crash, data loss, demo blocker) | Notify the Lead immediately; fix before new work | Lead | Within 2 hours |
| Merge conflict in a shared file | Stop; contact the file owner; never discard their work | Member | Immediately |

---

## 7. Evidence Rules

An Issue is **not** done because:

- Files were created.
- A screen looks good in one screenshot.
- The code compiles locally but the PR is not reviewed.
- Only the happy path works.

An Issue is **done** when:

- [ ] The branch is based on the latest `main`.
- [ ] The PR is linked with `Closes #<number>`.
- [ ] `flutter analyze` is clean.
- [ ] `flutter test` passes when tests exist.
- [ ] The screen works at 360 / 768 / 1280.
- [ ] RTL and Arabic text are correct.
- [ ] Loading / empty / error / success states exist.
- [ ] Screenshots are attached.
- [ ] The Lead reviewed and merged the PR.
- [ ] The Issue is closed.

---

## 8. Weekly Review

At the end of each week, the Lead records:

- Issues merged this week.
- Issues still open and why.
- Milestone confidence: **on track / at risk / off track**.
- Decisions needed.
- Scope changes (if any).

### Week 1 review — Dec 12

- M1 Issues merged: __ / 14
- M1 confidence: __
- Blockers: __
- Decision: proceed / reduce demo scope / move Issue to M2

### Week 2 review — Dec 19

- M2 Issues merged: __ / 12
- M2 confidence: __
- Blockers: __
- Decision: __

### Week 3 review — Dec 26

- M2 Issues merged: __ / 12
- Remaining defects: __
- Final QA readiness: __

---

## 9. Tracker Hygiene

- One source of truth: this file.
- Do not delete history; append new rows.
- Do not mark an Issue `Verified` without a screenshot or manual check note.
- Do not mark an Issue `Deferred` without the Lead's approval.
- Keep PR links as full GitHub URLs.
- Keep blockers specific: “waiting for TAR-09 merge” is better than “blocked”.
