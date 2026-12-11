# ASCI-36 — [CR] Monthly batch: no row for the last charge of an order after its end month (fix 1 for ASCI-29)

> **Created in JIRA 2026-12-11 as [ASCI-36](https://bizmates.atlassian.net/browse/ASCI-36)** (Task under ASCI-15). This file is the source of record. In Jira the dev handover prompt is in the description (section "Dev handover prompt"), because Jira comments break underscores in code blocks.

> **Draft, not created in JIRA yet (2026-12-11).** Replace `ASCI-36` with the real key (and `ASCI-35` with the fix 2 key) once created. This file is the source of record; the JIRA ticket carries the same content (this Jira renders Markdown).
>
> **Handover to the dev:** the paste-ready dev-Kiro prompt is `DRAFT-ASCI-fix1-dev-handover-prompt.md` (same folder).
>
> **Decided (Kuroda-san):** D-1 = yes, apply fix 1 to the Zipan query too. D-2 = no, order charges only; B2C/B2E not covered (their only monthly-count plan, 15 lessons/month, has ticket validity = charge period, and booking checks the ticket validity; no case in prod May–Nov). Source: REF-01 §21. **Changes 1–6 all apply.**

**Type:** Task
**Parent:** ASCI-15 ([Ops] — DEV04, Investigations, Debugging & Deployment)
**Priority:** High
**Assignee:** TBD
**Target:** December release (working target 12/21, if a release on the code-freeze day is allowed)
**Git:** base `feature/ASC/ASC-master` **after the fix 2 PR (`feature/ASC/ASCI-35-fix-2`) is merged** → `feature/ASC/ASCI-36-fix-1` → PR into `feature/ASC/ASC-master`
**Source (decision):** `projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/REF-01-Slack-Glenn-Kuroda-20261207-08.md` §18 (Accounting, Kuroda-san 12-09 6:01 PM)
**Design:** `.../20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md` §4
**Related:** ASCI-29 (reported issue), ASCI-34 (DEV04 baseline), fix 2 ticket, DEV04 verify ticket

---

## Summary

When a charge is the **last charge of its order**, the batch expires all its remaining tickets in its end month (correct). If the student then uses an old ticket in the next month, that month gets a row for the old charge, which carries the same tickets and expires and bills them **again**.

Accounting's rule (Kuroda-san, 2026-12-09): "after the old charge's remaining tickets have expired in its last month, do not output any row for the old charge in the following months (no 'taken 1 / 0 JPY' row)."

Change the monthly query so rows for months **after** the end month of the last charge in an order are not output.

## Context

- Production cases: Bizmates 2906231 (July, 8,778 JPY), 3055177 (August, 9,240 JPY); earlier 2782285, 2785060 (April).
- Cause in code: `is_last_charge_in_order` (in `GroupedWithOrderCheck`) is 1 from the end month **onward** (`end month <= month_start`), and carry-over is `LAG(remaining_before)`, which does not subtract the expiry.
- Only charges **with** an order number have this flag. Charges without an order number (B2C/B2E) are out of scope by decision (D-2 = no, Kuroda-san).
- No DB change, no migration. Only query text in two files.

## Scope — accounting repo (`accounting_related_system_for_freee`)

| File | Function | Line range |
|---|---|---|
| `app/Libs/MonthlyRateCalculationLogic.php` (Final) | `generateBizmatesQuery()` | 302-870 |
| `app/Libs/MonthlyRateCalculationLogic.php` (Final) | `generateZipanQuery()` (if D-1 = yes) | 875-1405 |
| `app/Libs/MonthlyRateCalculationPreLogic.php` (Pre) | `generateBizmatesQuery()` | 321-889 |
| `app/Libs/MonthlyRateCalculationPreLogic.php` (Pre) | `generateZipanQuery()` (if D-1 = yes) | 894-1424 |

Bizmates (always):
- [ ] Change 1 — `GroupedWithOrderCheck`: add the `is_after_last_charge_expiry` flag (Final and Pre)
- [ ] Change 2 — `FinalResult`: pass the flag through (Final and Pre)
- [ ] Change 3 — final `SELECT`: drop rows where the flag is 1 (Final and Pre)

Zipan (only if D-1 = yes):
- [ ] Change 4 — `GroupedWithOrderCheck`: same flag (Final and Pre)
- [ ] Change 5 — `AllMonthsWithCarryover` and `FinalResult`: pass the flag through (Final and Pre)
- [ ] Change 6 — final `SELECT`: drop rows where the flag is 1 (Final and Pre)

## Changes to apply

These snippets appear in **both** query functions in **both** files. Changes 1–3 go in `generateBizmatesQuery()`; Changes 4–6 go in `generateZipanQuery()`. Line numbers are for the **Final** file; in the **Pre** file the same code is **19 lines later**. This branch is created after fix 2 is merged, which adds about 20 lines near the top of each query, so the lines below will have moved down: find the code by its text.

### Change 1 — Bizmates `GroupedWithOrderCheck` (Final 731-736, Pre 750-755)

In `generateBizmatesQuery()`, find the end of the last-charge flag:

```sql
                    CASE
                        WHEN lco.max_true_charge_id IS NOT NULL
                            AND g.true_charge_id = lco.max_true_charge_id
                            AND DATE_FORMAT(g.end_date, '%Y-%m-01') <= g.month_start
                        THEN 1 ELSE 0
                    END AS is_last_charge_in_order,
```

Right after it (keep it unchanged), insert:

```sql

                    -- FIX ASCI-29: months AFTER the last charge's end month. Its remaining
                    -- tickets were expired in the end month (is_last_charge_in_order), so
                    -- no row is output for these months (Accounting, 2026-12-09).
                    CASE
                        WHEN lco.max_true_charge_id IS NOT NULL
                            AND g.true_charge_id = lco.max_true_charge_id
                            AND DATE_FORMAT(g.end_date, '%Y-%m-01') < g.month_start
                        THEN 1 ELSE 0
                    END AS is_after_last_charge_expiry,
```

The only difference from the flag above is `<` instead of `<=`.

### Change 2 — Bizmates `FinalResult` (Final 754-756, Pre 773-775)

In `generateBizmatesQuery()`, find:

```sql
            FinalResult AS (
                SELECT
                    g.target_ym,
```

Replace with:

```sql
            FinalResult AS (
                SELECT
                    g.target_ym,
                    g.is_after_last_charge_expiry,
```

(Bizmates `FinalResult` reads `FROM GroupedWithOrderCheck g`, so the flag is available.)

### Change 3 — Bizmates final `SELECT` (Final 864-865, Pre 883-884)

In `generateBizmatesQuery()`, find:

```sql
            FROM FinalResult
            WHERE target_ym = DATE_FORMAT(DATE({$startDate}), '%Y%m')
```

Replace with:

```sql
            FROM FinalResult
            WHERE target_ym = DATE_FORMAT(DATE({$startDate}), '%Y%m')
              -- FIX ASCI-29: no row for the last charge after its end month.
              AND is_after_last_charge_expiry = 0
```

The flag is **not** added to the selected column list, so the output columns do not change.

### Change 4 — Zipan `GroupedWithOrderCheck` (Final 1230-1235, Pre 1249-1254) — only if D-1 = yes

In `generateZipanQuery()`, find the same `is_last_charge_in_order` CASE as in Change 1 and insert the same `is_after_last_charge_expiry` CASE right after it.

### Change 5 — Zipan `AllMonthsWithCarryover` and `FinalResult` — only if D-1 = yes

Zipan's `FinalResult` reads `FROM AllMonthsWithCarryover g` (Final 1377), which lists its columns one by one, so the flag must be added in both CTEs.

a) In `generateZipanQuery()`, `AllMonthsWithCarryover` (Final 1269, Pre 1288), find:

```sql
                    g.is_last_charge_in_order,
                    g.has_new_contract_after_refund,
```

Replace with:

```sql
                    g.is_last_charge_in_order,
                    g.is_after_last_charge_expiry,
                    g.has_new_contract_after_refund,
```

b) In `generateZipanQuery()`, `FinalResult` (Final 1290-1292, Pre 1309-1311): same as Change 2 (add `g.is_after_last_charge_expiry,` after `g.target_ym,`).

### Change 6 — Zipan final `SELECT` (Final 1399-1400, Pre 1418-1419) — only if D-1 = yes

In `generateZipanQuery()`: same as Change 3.

### After the edits

- Diff `generateBizmatesQuery()` and `generateZipanQuery()` between the Final and Pre files: they must still match (apart from the one existing trailing-space difference in a Bizmates comment).
- `grep -c "is_after_last_charge_expiry" app/Libs/MonthlyRateCalculationLogic.php` → **3** if Bizmates only; **7** if D-1 = yes (Bizmates 3 + Zipan 4). Same count in the Pre file.

## Out of scope / do NOT touch

- Do not change `is_last_charge_in_order` itself (it drives the end-month expiry).
- Do not remove the rows earlier, for example in `FilteredUsage`: `OrderedMonths` counts rows per charge (`total_rows`) and `Grouped` uses `rn = total_rows`, so removing rows early would change the end month's expiry.
- Do not touch fix 2's changes (`EvaluationFilter`, `EvaluationFirstPerTicket`, `MonthlyUsage`).
- Do not touch `correctPrematureExpiry`, the refund query, the orphaned-charge query, CSV generation, `SendJournalsDataLogic`, ls-db.
- Do not try to cover charges without an order number (D-2).
- **Do not run the batch locally or against production.** Verification is on DEV04 only (local DB is `mysql:5.7`; the query needs MySQL 8).

## QA scope note (Glenn-san)

QA on DEV04 after the DEV04 verify ticket. Test data to prepare:
- the last charge of an order with a lesson **after** its end month (expected: end month expires once; **no row** in the next month);
- the last charge of an order with **no** later lesson (expected: unchanged, expires once in its end month);
- a mid-order charge (a later charge in the same order exists) with a lesson after its end month (expected: unchanged, not affected by fix 1);
- if D-1 = yes: the same three on Zipan.

Expected values for the production cases: DESIGN-01 §6.

## Acceptance Criteria (Definition of Done)

- [ ] Changes 1–3 applied in Final and Pre (and Changes 4–6 if D-1 = yes).
- [ ] Final and Pre query functions still match each other.
- [ ] Output columns unchanged (the flag is not selected in the final `SELECT`).
- [ ] On DEV04 (via the verify ticket): the only difference against the fix-2-only run is rows removed where the charge is the last in its order and the month is after its end month.
- [ ] PR merged into `feature/ASC/ASC-master`.

## Verification

DEV04 only, through the DEV04 verify ticket: merge `feature/ASC/ASCI-36-fix-1` into `deployment/dev04` **after** the fix-2-only run is done, rerun 202605–202611, compare with the fix-2-only run.

## Dependencies / timing

- Kuroda-san's D-1 answer (Zipan) before Changes 4–6. Bizmates (Changes 1–3) can start without it.
- Fix 2 PR merged into `feature/ASC/ASC-master` before this branch is created (or rebase onto it).

## References

- Design: DESIGN-01 §4 (change and why rows are dropped at the end), §6 (expected results)
- Explanation: REPORT-03 §3
- Analysis: REPORT-00 §4 / §10, REPORT-01 (code grounding)

---

## Handover — how the dev executes this

**Paste-ready dev-Kiro prompt:** `DRAFT-ASCI-fix1-dev-handover-prompt.md` (same folder).

**The one trap (do NOT miss):** the rows must be dropped **only in the final `SELECT`**. Filtering them earlier changes the per-charge row count that the end-month expiry depends on.

**Second trap:** Zipan's `FinalResult` reads from `AllMonthsWithCarryover`, not `GroupedWithOrderCheck`. If D-1 = yes, the flag must be added to `AllMonthsWithCarryover` too, or the query fails with an unknown column.
