# [DRAFT] Fix 1 (ASCI-29) — No monthly row for the last charge of an order after its end month

> **Draft, not created in JIRA yet (2026-12-11).** Key TBD; update this line once created. Design: `../../investigation/20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md` §4. Explanation: `REPORT-03-fix-coverage-and-explanation.md` §3. **Scope waits for Kuroda-san:** D-1 (Zipan) and D-2 (B2C) — Step 4 is in only if D-1 = yes.

**Type:** Task (proposed)
**Parent:** ASCI-15 ([Ops] — DEV04, Investigations, Debugging & Deployment), like ASCI-34
**Priority:** High (priority over ASCH; December release target)
**Assignee:** TBD
**Repo:** `accounting_related_system_for_freee`
**Git:** base `feature/ASC/ASC-master` (fast-forward it to `main` first; it is 0 commits ahead, 43 behind as of 2026-12-11) → branch `feature/ASC/ASCI-XXX-fix-1` → PR into `feature/ASC/ASC-master` → `release/ASC/production` → `main` (the ASC-311 path). DEV04: merge the branch into `deployment/dev04`. After the release, merge `main` back into ASCA-master and ASCI-master.
**Jira:** ASCI project (the ASCM project is closed); parent ASCI-15
**Related:** ASCI-29 (issue), ASCI-34 (DEV04 baseline), fix 2 ticket (same branch), DEVOPS-6115

---

## Goal

When the last charge of an order has expired its remaining tickets in its end month, the monthly batch must not output any row for that charge in later months.

## Why

Accounting's rule (Kuroda-san, 2026-12-09): "after the old charge's remaining tickets have expired in its last month, do not output any row for the old charge in the following months (no 'taken 1 / 0 JPY' row)". Today the next month gets a row that carries the same tickets and expires and bills them again (production: 2906231 July 8,778 JPY; 3055177 August 9,240 JPY).

## Steps

### Step 1 - Branch

After the fix 2 PR is merged into `feature/ASC/ASC-master`, create `feature/ASC/ASCI-XXX-fix-1` from the updated `feature/ASC/ASC-master` (XXX = this ticket's key). Both fixes edit the same two files in different parts of the query; branching after fix 2 avoids conflicts. If fix 2 is not merged yet when you start, branch from `feature/ASC/ASC-master` and rebase onto it once fix 2 is merged.

### Step 2 - Add the flag (Bizmates, Final file)

`app/Libs/MonthlyRateCalculationLogic.php`, `generateBizmatesQuery()`, CTE `GroupedWithOrderCheck` (about line 721). After the `is_last_charge_in_order` CASE, add:

```sql
-- FIX ASCI-29: months after the last charge's end month. Its remaining tickets
-- were expired in the end month (is_last_charge_in_order), so no row is output.
CASE
    WHEN lco.max_true_charge_id IS NOT NULL
        AND g.true_charge_id = lco.max_true_charge_id
        AND DATE_FORMAT(g.end_date, '%Y-%m-01') < g.month_start
    THEN 1 ELSE 0
END AS is_after_last_charge_expiry,
```

Note the `<` (the existing flag uses `<=`).

### Step 3 - Pass it through and drop the rows (Bizmates, Final file)

- CTE `FinalResult` (about line 754): add `g.is_after_last_charge_expiry,` to the column list.
- Final `SELECT` (about lines 845-866): change the WHERE to

```sql
WHERE target_ym = DATE_FORMAT(DATE({$startDate}), '%Y%m')
  AND is_after_last_charge_expiry = 0      -- FIX ASCI-29
```

Do **not** remove the rows earlier (for example in `FilteredUsage`): `OrderedMonths` counts the rows per charge (`total_rows`), and `Grouped` uses `rn = total_rows`. Removing rows early would change the end month's expiry.

### Step 4 - Zipan (only if D-1 = yes)

Same file, `generateZipanQuery()`:
- `GroupedWithOrderCheck` (about line 1224): add the same CASE.
- `AllMonthsWithCarryover` (about line 1253): add `g.is_after_last_charge_expiry,` (this CTE lists its columns).
- `FinalResult` (about line 1290): add `g.is_after_last_charge_expiry,`.
- Final `SELECT` (about line 1399): add `AND is_after_last_charge_expiry = 0`.

### Step 5 - Same change in the Pre file

`app/Libs/MonthlyRateCalculationPreLogic.php`: repeat Steps 2-4 (the query text is the same; line numbers are about 19 lines later). After the change, diff the two files' `generateBizmatesQuery` / `generateZipanQuery`; they must still match.

### Step 6 - Verify on DEV04

Through the DEV04 verification ticket: merge this branch into `deployment/dev04` **after** fix 2 has been run there, rerun 202605–202611 and compare with the fix-2-only run. The only allowed difference is removed rows where the charge is the last in its order and the month is after its end month.

### Step 7 - Open the PR

PR `feature/ASC/ASCI-XXX-fix-1` → `feature/ASC/ASC-master`. Reviewer: Lead (or Throy-san if the Lead wrote it). Mention the fix 2 ticket key in the PR.

## How to know it's fixed

- For a last order charge with a lesson after its end month (DEV04 test data): the end month still shows expired = remaining, and the next month has **no row** for that charge.
- For a last order charge with no later lesson: unchanged (expires once in its end month).
- 2906231 / 3055177 (if present on DEV04): no July / August row.
- No other row changes between the fix-2-only run and the fix-1+2 run.

## Do NOT

- Do not change `is_last_charge_in_order` itself (it drives the end-month expiry).
- Do not touch `correctPrematureExpiry`, the refund query or the orphaned-charge query.
- Do not run the batch against production.

## Background (read last)

DESIGN-01 §4 (design and why the rows are dropped at the end), REPORT-03 §3 (explanation), REPORT-00 §4 / §10 (analysis).
