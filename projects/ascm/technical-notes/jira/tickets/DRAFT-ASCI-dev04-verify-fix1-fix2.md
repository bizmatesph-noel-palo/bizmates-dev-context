# [DRAFT] DEV04 — Verify fix 1 and fix 2: rerun 202605–202611 and compare with the ASCI-34 baseline

> **Created in JIRA 2026-12-11 as [ASCI-37](https://bizmates.atlassian.net/browse/ASCI-37)** (Task under ASCI-15). This file is the source of record. In Jira the dev handover prompt is in the description (section "Dev handover prompt"), because Jira comments break underscores in code blocks.

> **Draft, not created in JIRA yet (2026-12-11).** Key TBD; update this line once created. Design: `../../investigation/20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md` §6 (expected results) and §7 (steps).

**Type:** Task (proposed) — non-dev DEV04 task (run commands, export results), like ASCI-22 / ASCI-23 / ASCI-34
**Parent:** ASCI-15 ([Ops] — DEV04, Investigations, Debugging & Deployment)
**Branches:** `feature/ASC/ASCI-35-fix-2` first, then `feature/ASC/ASCI-36-fix-1`, each merged into `deployment/dev04` in that order
**Priority:** High
**Assignee:** Throy-san (runs the commands and exports the results). **Checked by:** Glenn-san (reviews the results)
**Depends on:** ASCI-34 (baseline backup posted), fix 1 and fix 2 tickets (merged to the fix branch, deployed to DEV04)
**Related:** ASCI-29, ASCI-31, ASCI-32, ASCI-33

---

## Goal

Run the monthly batch on DEV04 before and after the fixes and export the results, so Glenn-san can check that fix 2 and fix 1 change only the rows they should.

## Why

There are no automated tests on the monthly query. The before/after comparison on DEV04 is the proof that nothing else changed. Verification runs on DEV04 only (Lead, 2026-12-10). DEV04 data is an August production copy plus QA test data, so DEV04 amounts are **not** production amounts; production amounts come from Kuroda-san's list.

## Steps

### Step 1 - Check the baseline

ASCI-34 has posted, per database (Bizmates, Zipan) and table (Final, Pre), the row count, charge count, highest id and total paid_price per `target_ym` for 202605–202611.

### Step 2 - Deploy fix 2 only, rerun Final

- Merge `feature/ASC/ASCI-35-fix-2` into `deployment/dev04` and deploy (fix 2 only).
- Run `MonthlyRateCalculationCommand` for each month 202605–202611.
- The Final batch only inserts. New rows have an id above the highest id from ASCI-34. Compare by `(target_ym, charge_id, product_id)`: baseline = latest row at or below the ASCI-34 highest id; new = latest row above it.

### Step 3 - Compare (fix 2)

- Allowed: lower `number_of_lessons_taken` / `paid_price` on charges with a ticket counted more than once; a month-to-month shift on the same charge with the same total; a row removed in a month after the contract's end month when that month's only counted lesson was an extra evaluation row (DESIGN-01 §3.4).
- Check the cases in DESIGN-01 §6 that exist on DEV04.
- Anything else: stop, record the charge, and check before going on.

### Step 4 - Add fix 1, rerun Final, compare with Step 2

- Merge `feature/ASC/ASCI-36-fix-1` into `deployment/dev04` and deploy.

- Allowed: rows removed where the charge is the last in its order and the month is after its end month.
- Control: 3064794, 3064745, 3065690 (if present) must not change.

### Step 5 - Pre

Run `MonthlyRateCalculationPreCommand` for one month (Pre deletes its own `target_ym` rows first) and check it matches Final for that month on the same code.

### Step 6 - Timing

Record the run time per month and compare with a baseline run. If clearly slower, run `EXPLAIN` on the fixed query and post it.

### Step 7 - Export and post the results (Throy-san)

Export the comparison per database (Bizmates, Zipan) as CSV: one line per `(target_ym, charge_id, product_id)` that differs, with the before and after values (carried, taken, expired, remaining, paid_price) and a column for which run (fix 2 only, or fix 1 + 2). Attach the files and comment on this ticket: per month, the number of changed and removed rows, anything unexpected, and the timings. Then assign the check to Glenn-san.

### Step 8 - Check the results (Glenn-san)

- Every changed row is one of the allowed kinds in Steps 3 and 4.
- The DESIGN-01 §6 cases present on DEV04 show the expected after values.
- The control charges did not change.
- Comment the result on this ticket (pass, or the charges to look at).

## How to know it's done

- Throy-san: both runs done, comparison CSVs and timings attached.
- Glenn-san: every difference checked and explained by fix 1 or fix 2; result commented.
- QA on the DEV04 test data can start.

## Do NOT

- Do not run against production.
- Do not delete the ASCI-34 backup.
