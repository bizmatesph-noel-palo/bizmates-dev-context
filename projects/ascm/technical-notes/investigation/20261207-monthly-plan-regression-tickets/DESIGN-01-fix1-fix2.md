# DESIGN-01: Fix 1 (ASCI-29) and Fix 2 (ASCI-31 / 32 / 33) — monthly batch

| | |
|---|---|
| **Document type** | Design note (ASCM-style: ticket + design note, no full spec) |
| **Date** | 2026-12-11 |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Status** | Draft for review. Fix 2 complete. Fix 1 complete for Bizmates order charges; scope items D-1 (yes) / D-2 (no) decided by Kuroda-san. Grounding check 2026-12-11: all line references, Pre offsets (+19), CTE sources and consumers verified on `origin/main` `06d44a09`; one addition (§3.4 removed rows) |
| **Reviewers** | Throy-san (design and SQL); Kuroda-san (expected results §6 and open items §2) |
| **Tickets** | ASCI-35 (fix 2), ASCI-36 (fix 1), ASCI-37 (DEV04 verify), created 2026-12-11, Tasks under ASCI-15 |
| **Inputs** | Accounting decisions (Kuroda-san, 2026-12-09 6:01 PM; `REF-01-Slack-Glenn-Kuroda-20261207-08.md` §11, §18); analysis in REPORT-00 / REPORT-01 / REPORT-02 (same folder) |
| **Code base** | accounting `origin/main` `06d44a09`. The monthly files are identical on `origin/feature/ASCA/ASCA-master` and `origin/feature/ASCI/ASCI-master` (`eb390a68`), checked 2026-12-11 |

No DB change. No migration. Only the query text in two files changes.

## 1. Requirements (decided, quoted)

| ID | Rule | Source |
|---|---|---|
| R-1 | Fix 1 (ASCI-29): "after the old charge's remaining tickets have expired in its last month, do not output any row for the old charge in the following months (no 'taken 1 / 0 JPY' row)" | Kuroda-san / Accounting, 12-09 6:01 PM |
| R-2 | Fix 2: "count each ticket once and add e.status = 1, keep result 0, and if one ticket's lessons fall in two different months, count it in the month of the first lesson" | Kuroda-san 12-09 2:18 PM; Accounting OK 6:01 PM |
| R-3 | Fix 3 (duplicate result 0 rows) is covered by fix 2 | REPORT-00 §11.8; Kuroda-san 12-09 |
| R-4 | Verification and reruns on DEV04 only | Lead, 12-10 |

## 2. Decisions still open, and the defaults used here

| ID | Question | Default in this design | Owner |
|---|---|---|---|
| D-1 | Fix 1 in the Zipan query too? | **Decided: yes** (Kuroda-san, REF-01 §21). §4.3 is in scope | Kuroda-san (decided) |
| D-2 | Fix 1 for charges **without** an order number (B2C last charge)? | **Decided: no** (Kuroda-san, REF-01 §21: the B2C/B2E 15-lessons/month plan has ticket validity = charge period, and booking checks validity). Original note: fix 1 uses the existing last-charge-in-order flag, which only exists for order charges. All known ASCI-29 cases have order numbers. §4.4 describes what a B2C version would need | Kuroda-san |
| D-3 | How far back "first lesson" looks | The batch's existing evaluation window (target month − 3 months to month end + 2 days) | Throy-san |
| D-4 | Order inside fix 2 | `status = 1` first, then the earliest remaining row per ticket | Throy-san |
| D-5 | Where fix 1 removes rows | In the final `SELECT`, after all window functions | Throy-san |
| D-6 | Branch | **Decided 12-11 (Lead):** base `feature/ASC/ASC-master` (fast-forward to `main` first) → `feature/ASC/ASCI-XXX-fix-2` and `feature/ASC/ASCI-XXX-fix-1` (fix 2 first) → PR into ASC-master → `release/ASC/production` → `main`. Jira tickets in ASCI (ASCM project closed), parent ASCI-15. Independent of the ASCA / ASCI release | Lead (decided) |

## 3. Fix 2 — count each ticket once

### 3.1 Change

Applies to both queries (Bizmates and Zipan) in both files (Final and Pre).

**a) `EvaluationFilter`: valid rows only, and select the row id.**

```sql
EvaluationFilter AS (
    SELECT
        e.id,                -- NEW: tie-break for two rows at the same time
        e.ticket_id,
        e.student_id,
        e.lesson_datetime,
        e.lesson_date
    FROM trn_evaluation e
    WHERE e.ticket_type = 3
        AND e.status = 1                    -- was: e.status IN (0, 1)
        AND e.result IN (0, 1, 2, 3, 4)     -- unchanged (result 0 kept, R-2)
        AND e.lesson_date BETWEEN DATE_SUB(DATE({$startDate}), INTERVAL 3 MONTH)
                              AND DATE_ADD(LAST_DAY(DATE({$startDate})), INTERVAL 2 DAY)
),
```

**b) New CTE right after it: one row per ticket, the earliest lesson.**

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

**c) `MonthlyUsage`: join the new CTE instead of `EvaluationFilter`.**

```sql
LEFT JOIN EvaluationFirstPerTicket ef          -- was: LEFT JOIN EvaluationFilter ef
    ON ef.ticket_id = tm.ticket_id AND ef.student_id = tm.student_id
```

The alias stays `ef`, so the `SUM(CASE ...)` for `lessons_taken` and its per-month bounds do not change.

**d) Zipan only: the ASC-232 expulsion check.** `FilteredUsage` (Final 1107-1121; the status condition is at 1118, Pre 1137) reads `trn_evaluation` directly (`ef2`) with `ef2.status IN (0, 1)`. Change it to `ef2.status = 1`, so the row-keep check and the lesson count use the same rule. Bizmates has no second `trn_evaluation` read (`grep`: only 372-378 and 505).

### 3.2 Where (line numbers on `origin/main`)

| Copy | `EvaluationFilter` | `MonthlyUsage` join | Zipan `ef2` |
|---|---|---|---|
| Final, Bizmates | 372-390 | 505-506 | — |
| Final, Zipan | 937-950 | 1069-1070 | 1118 |
| Pre, Bizmates | 391- | in `MonthlyUsage` from 483 | — |
| Pre, Zipan | 956- | in `MonthlyUsage` from 1047 | 1137 |

### 3.3 Why it is enough

- Each run rebuilds every month in the 3-month window before filtering to the target month (865 / 1400). A ticket's earliest lesson is chosen across those months, so a second lesson in a later month is not counted again (R-2).
- Case 2 (two taught rows), case 3 (draft + taught), and the status 0 next to status 1 pattern all become one row per ticket.
- A ticket whose **only** rows are status 0 now counts 0 (from `status = 1`).
- `ORDER BY lesson_datetime, id` makes the choice fixed when two rows share a time (cases 13593, 15023).

### 3.4 Side effects (expected, tell Accounting)

- Plans that were **not** fully used but had a double-counted ticket: the monthly split changes (one ticket of revenue moves to a later month); the charge total does not change (REPORT-00 §11.2).
- **Rows can disappear (found in the 12-11 grounding check).** `lessons_taken` feeds the expulsion rules in `FilteredUsage` (ASC-211/266 at 568, ASC-267 at 593; Zipan ASC-232 at 1108). If a month **after** the contract's end month had a lesson only because of an extra evaluation row, fix 2 makes its count 0 and those rules then remove the row. This is another double count removed, and it is expected.
- If D-3's window misses a ticket's first lesson (a second lesson more than about 3 months after the first), that lesson would still count. Tickets are valid for about 60 days after the contract, so this should not occur. Check in the DEV04 diff.

## 4. Fix 1 — no row after the last charge's expiry

### 4.1 Change (Bizmates, Final and Pre)

**a) `GroupedWithOrderCheck`: add a flag next to `is_last_charge_in_order`.** Same condition, but for months **after** the end month (`<` instead of `<=`):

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

**b) `FinalResult`: pass it through** (add `g.is_after_last_charge_expiry,` to its column list, 754-).

**c) Final `SELECT`: drop those rows.**

```sql
FROM FinalResult
WHERE target_ym = DATE_FORMAT(DATE({$startDate}), '%Y%m')
  AND is_after_last_charge_expiry = 0      -- FIX ASCI-29
```

### 4.2 Why here and not earlier (D-5)

- `OrderedMonths` computes `rn` and `total_rows` per charge (604-615), and `Grouped` uses `rn = total_rows` (644). Removing rows in `FilteredUsage` would change `total_rows` and could move the expiry month. Removing them only at the end leaves every earlier month's values as they are today.
- The end month still expires all remaining tickets: `is_last_charge_in_order = 1` there, so `expired = remaining_before` (781-782), and `FilteredUsage` keeps the contract's end month (537).
- `correctPrematureExpiry` (256-292) only changes rows whose `trn_charge.end_date` is on or after the next month's 1st (270). The dropped rows are months after the end month, so it is not affected.
- Refund rows (`generateRefundQuery`) and orphaned-charge rows (`generateOrphanedChargeQuery`) come from separate queries and are not touched.

### 4.3 Zipan (in scope: D-1 = yes, decided by Kuroda-san)

Same three steps. Zipan computes carry-over in `AllMonthsWithCarryover` (1253-1288), which lists its columns one by one, so the flag must be added there too:
- `GroupedWithOrderCheck` (1224-1252): add `is_after_last_charge_expiry` as in §4.1 a.
- `AllMonthsWithCarryover`: add `g.is_after_last_charge_expiry,`.
- `FinalResult` (1290-): add `g.is_after_last_charge_expiry,`.
- Final `SELECT` (1399-1400): add `AND is_after_last_charge_expiry = 0`.

### 4.4 Not in this design: B2C last charges (out of scope: D-2 = no, decided by Kuroda-san)

A B2C charge has no order number, so `is_last_charge_in_order` is always 0 for it. Its end-month expiry comes from `is_last_charge_month` + `charge_in_past` + ticket end (783-789) or the lookahead branch. A B2C version of R-1 would need a new "expired in an earlier month" test, for example from the previous row of the same charge. That interacts with ASC-311: inside the query, an early-expiry month still shows expiry before `correctPrematureExpiry` reverses it after insert, so a previous-row test would drop rows it should keep. This needs its own design and test cases. Kuroda-san decided D-2 = no, so no follow-up is needed (kept here as background).

## 5. Files and copies

| File | Queries | Notes |
|---|---|---|
| `app/Libs/MonthlyRateCalculationLogic.php` (Final) | `generateBizmatesQuery` (302-870), `generateZipanQuery` (875-1405) | Insert-only. A rerun adds rows; DEV04 reruns need the old month rows removed first, or comparison by id (ASCI-34) |
| `app/Libs/MonthlyRateCalculationPreLogic.php` (Pre) | Same two queries; identical text (one trailing-space difference) | Deletes its own `target_ym` rows before insert (ASC-307, Pre 166-177), so Pre reruns are safe |

Unchanged: commands, `MonthlyRateCalculationResource`, CSV generation (`CommonUtil` / `ZipanUtil`), `SendJournalsDataLogic`, refund and orphaned-charge queries, ls-db.

Also fix the stale ASC-157 comment in `EvaluationFilter` (382-387): it says a lesson on the 1st is "attributed to the target month", but the per-month bound (491-495) puts it in the next month.

## 6. Expected results (acceptance checklist)

Production values from Kuroda-san's checks and Throy-san's data. **DEV04 data differs** (August production copy plus QA test data), so on DEV04 these are checked where the charge exists, and by Glenn-san's test data otherwise.

| Charge | Service | Month | Before (booked / batch) | After | Fix |
|---|---|---|---|---|---|
| 2906231 | Bizmates | 202607 | carried 7, taken 1, expired 6, 8,778 | **no row** | 1 |
| 3055177 | Bizmates | 202608 | carried 7, taken 1, expired 6, 9,240 | **no row** | 1 |
| 2782285, 2785060 | Bizmates | 202604 | same pattern (outside May–Nov) | no row | 1 |
| 3205329 | Bizmates | 202609 | carried 11, taken 12, 11,880 | taken 11, 10,890 | 2 |
| 12658 | Zipan | 202605 | taken 7 on 6 tickets | taken 6, −2,090 | 2 |
| 12658 | Zipan | 202606 | carried 8, taken 9, 18,810 | carried 9, taken 9, 18,810 | 2 |
| 13788 | Zipan | 202610 | taken 11 on a 10-ticket plan, 25,410 | taken 10, 23,100 | 2 |
| 13593 | Zipan | 202607 | taken 6 on 5, 16,500 | taken 5, 13,750 | 2 |
| 15023 | Zipan | 202611 | taken 6 on 5, 17,820 | taken 5, 14,850 | 2 |
| 12997 | Zipan | 202605 | carried 4, taken 6 on 5, 16,500 | taken 4, 11,000 | 2 |
| 3073269 | Bizmates | 202606 | batch today: taken 8, 7,920 (booked 7 after DEVOPS-6115) | taken 7, 6,930 | 2 |
| 3064794, 3064745, 3065690 | Bizmates | 202605 | early expiry; corrected by ASC-311 in current code | **no change** between baseline and fixed run (control) | — |

Every other row: no change, **except** monthly shifts on charges with a double-counted ticket whose plan was not fully used (§3.4), where the charge total stays the same.

## 7. Verification on DEV04

1. **Baseline:** ASCI-34 backup of `log_monthly_rate_calculation` and `_pre`, 202605–202611, Bizmates and Zipan, with per-month counts and the highest id.
2. **Deploy fix 2 only**, rerun Final for 202605–202611 (both services). Compare with the baseline per `(target_ym, charge_id, product_id)`, latest row per key.
   - Allowed: lower `taken` / `paid_price` on charges with a ticket counted more than once; monthly shifts with an unchanged total; rows removed in a month after the contract's end month when that month's only counted lesson was an extra row (§3.4).
   - Anything else: stop and investigate.
3. **Add fix 1**, rerun, compare with step 2. Allowed: rows removed only where the charge is the last in its order and the month is after its end month.
4. **Pre:** run the Pre batch for one month and compare with Final for the same code (they should match).
5. **Timing:** compare the run time with the baseline run. Run `EXPLAIN` on the fixed query if it is clearly slower.
6. **QA (Glenn-san):** DEV04 test data for: two taught rows on one ticket; a draft + taught row at the same time; a status 0 row next to a status 1 row; a status 0 row only; a ticket with lessons in two months; a last order charge with a lesson after its end month; a last order charge with no later lesson (must still expire once in its end month).

## 8. Risks

| Risk | Mitigation |
|---|---|
| No automated tests on the query | Before/after diff on DEV04 after each fix (§7) |
| The query cannot run on the local Docker DB (`mysql:5.7` in `docker-compose.yml`; the query needs MySQL 8 for `WITH RECURSIVE` and window functions) | Run and check on DEV04 only |
| Four copies drift apart | Apply each change to all four in the same commit; diff Final vs Pre text after the change |
| Earliest-lesson choice outside the window (D-3) | Check in the step 2 diff; widen the lower bound only if a case appears |
| DEV04 data is not production | Production amounts come from Kuroda-san's list; DEV04 proves the rule |
| Same week as the ASCA / ASCI release | Separate branch; deploy to DEV04 after the release deploy |

## 9. Work split (suggested)

| Task | Who | Est. |
|---|---|---|
| Fix 2 in 4 copies + ASC-157 comment (ASCI-35) | Dev A (Throy-san) | 0.5 d |
| Fix 1 in Bizmates and Zipan in both files (ASCI-36) | Dev B (TBD) | 0.5 d |
| DEV04 runs and diffs (§7 steps 2–5; ASCI-37) | Throy-san runs, Glenn-san checks | 1–1.5 d |
| DEV04 test data + QA | Glenn-san | 1.5–2.5 d |
| Review + fix round + release | Lead | rest of buffer |

Total stays within the 6-day estimate.

## 10. Coverage: which fix handles which ticket

| Ticket | Pattern | Cases | Fixed by |
|---|---|---|---|
| ASCI-29 | Last order charge billed again in the next month | Bizmates 2906231, 3055177 (prod); 2782285, 2785060 (April) | **Fix 1** |
| ASCI-29 (Zipan) | Same last-charge logic in the Zipan query | none found in prod | **Fix 1** (D-1 decided yes) |
| ASCI-29 (B2C/B2E) | Last charge without an order number with a late lesson | none (Kuroda-san: ticket validity = charge period, booking checks validity; no prod case May–Nov) | Not needed (D-2 = no) |
| ASCI-30 | Zipan ended charge re-billed | 14333, 14334 | — (closed 12-09: DEV04 data artifact) |
| ASCI-31 | Reverted (status 0) row counted next to the valid row | Bizmates 2784950, 2889463, 3073269; Zipan 12114 | **Fix 2** |
| ASCI-31 | Ticket with only status 0 rows | none found in prod | **Fix 2** (`status = 1`) |
| ASCI-32 | One ticket, two taught lessons | Bizmates 3205329, 3033180; Zipan 12658, 13788, 11569 | **Fix 2** |
| ASCI-33 | Zipan over the plan total: two taught lessons | 12658, 13788, 11569 | **Fix 2** |
| ASCI-33 | Draft (result 0) + taught row for one lesson | 13593, 15023, 12997 | **Fix 2** (covers "fix 3") |
| ASCI-33 | Reverted no-show + new no-show | 12114 | **Fix 2** |
| ASCI-33 | Duplicate main student-product rows | — | Ruled out (Throy-san's data, 12-09) |

Not fixed by fix 1 or fix 2:

| Item | Reason | Handling |
|---|---|---|
| Months already booked (May–Nov and earlier) | The batch does not rewrite sent months | Accounting corrects its books from Kuroda-san's production list |
| May early-expiry cases 3064794, 3064745, 3065690 | Fixed by ASC-311 for runs since 7/23; May rows stay as booked | Part of Accounting's correction; control rows in §6 |
| One-day end-date overhang (Zipan PayPal) | Different cause (ASC-311 vs lookahead read different end dates) | Separate ticket (REPORT-02 §6c) |
| Platform-side causes: two taught lessons on one ticket after an emergency; Zipan insert check ignores drafts | Batch fixes stop the double count, not the extra rows | Platform items (Bizmates / Zipan), outside ASC |
