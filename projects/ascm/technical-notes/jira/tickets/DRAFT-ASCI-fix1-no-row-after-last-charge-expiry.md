# [DRAFT] Fix 1 (ASCI-29) — No monthly row for the last charge of an order after its end month

> **Draft, not created in JIRA yet (2026-12-11).** Key TBD; update this line once created. Design: `../../investigation/20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md` §4. Explanation: `REPORT-03-fix-coverage-and-explanation.md` §3. **Scope waits for Kuroda-san:** D-1 (Zipan) and D-2 (B2C) — Step 4 is in only if D-1 = yes.

**Type:** Task (proposed)
**Parent:** ASCI-15 ([Ops] — DEV04, Investigations, Debugging & Deployment), like ASCI-34 — to confirm
**Priority:** High (priority over ASCH; December release target)
**Assignee:** TBD
**Repo:** `accounting_related_system_for_freee`, base branch per D-6 (`feature/ASCI/ASCI-master` after the ASCA / ASCI release, or `main`)
**Related:** ASCI-29 (issue), ASCI-34 (DEV04 baseline), fix 2 ticket (same branch), DEVOPS-6115

---

## Goal

When the last charge of an order has expired its remaining tickets in its end month, the monthly batch must not output any row for that charge in later months.

## Why

Accounting's rule (Kuroda-san, 2026-12-09): "after the old charge's remaining tickets have expired in its last month, do not output any row for the old charge in the following months (no 'taken 1 / 0 JPY' row)". Today the next month gets a row that carries the same tickets and expires and bills them again (production: 2906231 July 8,778 JPY; 3055177 August 9,240 JPY).

## Steps

### Step 1 - Branch

Use the same branch as the fix 2 ticket (both fixes ship together). Name after the ticket keys, for example `feature/ASCI/ASCI-XX-monthly-fix1-fix2`.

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

Through the DEV04 verification ticket (after fix 2): rerun 202605–202611 and compare with the fix-2-only run. The only allowed difference is removed rows where the charge is the last in its order and the month is after its end month.

### Step 7 - Open the PR

One PR with fix 2. Reviewer: Lead (or Throy-san if the Lead wrote it).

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
