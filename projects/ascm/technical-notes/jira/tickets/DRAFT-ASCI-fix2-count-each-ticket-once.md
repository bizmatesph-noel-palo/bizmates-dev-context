# [DRAFT] Fix 2 (ASCI-31 / 32 / 33) — Count each ticket once, in the month of its first lesson

> **Draft, not created in JIRA yet (2026-12-11).** Key TBD; update this line once created. Design: `../../investigation/20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md` §3. Explanation: `REPORT-03-fix-coverage-and-explanation.md` §4. Defaults D-3 (look-back) and D-4 (order) to confirm in review.

**Type:** Task (proposed)
**Parent:** ASCI-15 ([Ops] — DEV04, Investigations, Debugging & Deployment), like ASCI-34
**Priority:** High (priority over ASCH; December release target)
**Assignee:** Throy-san (proposed; ASCI-31 / ASCI-33 already assigned to him)
**Repo:** `accounting_related_system_for_freee`
**Git:** base `feature/ASC/ASC-master` (fast-forward it to `main` first; it is 0 commits ahead, 43 behind as of 2026-12-11) → branch `feature/ASC/ASCI-XXX-fix-2` → PR into `feature/ASC/ASC-master` → `release/ASC/production` → `main` (the ASC-311 path). DEV04: merge the branch into `deployment/dev04`. After the release, merge `main` back into ASCA-master and ASCI-master.
**Jira:** ASCI project (the ASCM project is closed); parent ASCI-15
**Related:** ASCI-31, ASCI-32, ASCI-33 (issues), ASCI-34 (DEV04 baseline), fix 1 ticket (same branch), Redmine #11810

---

## Goal

The monthly batch counts each ticket at most once, in the month of its first counted lesson, using only valid evaluation rows (`status = 1`). Drafts (result 0) still count when they are the only row.

## Why

Accounting's rule (Kuroda-san, 2026-12-09): "count each ticket once and add e.status = 1, keep result 0, and if one ticket's lessons fall in two different months, count it in the month of the first lesson". Today every evaluation row on a ticket counts as one lesson, so a reverted row, a second taught lesson, or a draft next to the taught row bills one extra ticket on fully used plans (production: 3205329, 12658, 13788, 13593, 15023, 12997).

## Steps

### Step 1 - Branch

Fast-forward `feature/ASC/ASC-master` to `main` (if not done yet), then create `feature/ASC/ASCI-XXX-fix-2` from it (XXX = this ticket's key). Fix 2 goes first; fix 1 branches after this PR is merged.

### Step 2 - Change `EvaluationFilter` (Bizmates, Final file)

`app/Libs/MonthlyRateCalculationLogic.php`, `generateBizmatesQuery()`, CTE `EvaluationFilter` (lines 372-390):
- Add `e.id,` as the first selected column.
- Change `AND e.status IN (0, 1)` to `AND e.status = 1`.
- Keep `AND e.result IN (0, 1, 2, 3, 4)` and the `lesson_date` window as they are.
- Fix the stale ASC-157 comment (382-387): lessons on the 1st are counted in the next month (see the per-month bound at 491-495).

### Step 3 - Add `EvaluationFirstPerTicket` (Bizmates, Final file)

Right after `EvaluationFilter`:

```sql
-- FIX ASCI-31/32/33: count each ticket once, in the month of its first counted lesson.
EvaluationFirstPerTicket AS (
    SELECT ticket_id, student_id, lesson_datetime
    FROM (
        SELECT
            ef.ticket_id,
            ef.student_id,
            ef.lesson_datetime,
            ROW_NUMBER() OVER (
                PARTITION BY ef.ticket_id, ef.student_id
                ORDER BY ef.lesson_datetime, ef.id
            ) AS rn
        FROM EvaluationFilter ef
    ) x
    WHERE x.rn = 1
),
```

### Step 4 - Join it in `MonthlyUsage` (Bizmates, Final file)

Lines 505-506: change `LEFT JOIN EvaluationFilter ef` to `LEFT JOIN EvaluationFirstPerTicket ef`. Keep the alias `ef` and the `ON` condition; the `SUM(CASE ...)` does not change.

### Step 5 - Zipan (Final file)

`generateZipanQuery()`:
- `EvaluationFilter` (937-950): same as Step 2.
- Add `EvaluationFirstPerTicket` after it: same as Step 3.
- `MonthlyUsage` join (1069-1070): same as Step 4.
- `FilteredUsage`, ASC-232 check: line 1118 `AND ef2.status IN (0, 1)` → `AND ef2.status = 1`.

### Step 6 - Same change in the Pre file

`app/Libs/MonthlyRateCalculationPreLogic.php`: repeat Steps 2-5 (Pre `EvaluationFilter` at 391 / 956; Zipan `ef2.status` at 1137). Then diff the two files' query functions; they must still match.

### Step 7 - Verify on DEV04

Through the DEV04 verification ticket: merge this branch into `deployment/dev04`, rerun 202605–202611 with fix 2 only and compare with the ASCI-34 baseline. Allowed differences: lower taken / paid on charges with a ticket counted more than once; monthly shifts where the charge total stays the same; rows removed in a month after the contract's end month when its only counted lesson was an extra row (DESIGN-01 §3.4). Anything else: stop and check.

### Step 8 - Open the PR

PR `feature/ASC/ASCI-XXX-fix-2` → `feature/ASC/ASC-master`. Reviewer: Lead. Mention the fix 1 ticket key in the PR.

## How to know it's fixed

DEV04 test data (Glenn-san) and, where present on DEV04, the production cases:
- Two taught rows on one ticket → counted once, in the first lesson's month (3205329, 12658, 13788).
- Draft + taught row at the same time → counted once (13593, 15023, 12997).
- Status 0 row next to a status 1 row → counted once (2784950, 2889463, 3073269, 12114).
- Status 0 row only → counted 0.
- One ticket with lessons in two months → counted in the first month only.
- Production values to expect: DESIGN-01 §6.

## Do NOT

- Do not remove result 0 from the filter (Accounting: keep result 0).
- Do not change the per-month bounds in `MonthlyUsage`.
- Do not run the batch against production.

## Background (read last)

DESIGN-01 §3, REPORT-03 §4, REPORT-00 §5 / §11, REPORT-02 §5 / §6.
