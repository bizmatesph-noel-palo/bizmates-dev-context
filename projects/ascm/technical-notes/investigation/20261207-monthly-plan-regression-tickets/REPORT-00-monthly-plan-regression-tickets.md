# REPORT-00: Monthly-plan regression tickets ASCI-29 to ASCI-33

**Kiro-assisted code check.** Read-only. No code, ticket, DB or config was changed. Date of check: 2026-12-07.

## 0. Scope and sources

| Item | Value |
|---|---|
| Repo | `/home/bizdev/dev/accounting_related_system_for_freee` |
| `origin/main` (production) | `06d44a094dac552efbcc81888562826a113b5d9a` |
| `origin/feature/ASCA/ASCA-master` | `454e0d9436d5bad15aa5f462ec5a71328fb36dde` |
| `origin/feature/ASCI/ASCI-master` | `566cc6eb47a4c83520a7d9eb6c01ccbc31085702` |
| Main file | `app/Libs/MonthlyRateCalculationLogic.php` on `origin/main` (1595 lines). All line numbers below refer to this file on `origin/main` unless stated. |
| Platform repo | `/home/bizdev/dev/bizmates.jp` (working tree, not pinned to a commit; used only for evaluation constants) |

Limits of this check:
- No database access. Every claim about specific charge IDs (2906231, 3055177, ...) is "consistent with" the code, not proven. Section 8 gives the SQL that proves or disproves each one.
- JIRA tickets were not read. The brief's summaries were used.
- `MonthlyRateCalculationPreLogic.php` was not re-read. The brief states it matches `MonthlyRateCalculationLogic.php`. Orphaned-charge and refund queries (line 1407 onward) were not read in detail and are not implicated in any ticket below.

## 1. Summary answer

1. **ASCI-29 (Bizmates, last charge reappears in N+1): reproducible from code. Cause is an interaction of three rules, not one bug.**
   - Rule A: the last charge of a B2B order expires all remaining tickets in the contract-end month (line 781, flag at 731-736).
   - Rule B: a row is kept whenever a lesson was taken in that month (line 539, "Always show months with lesson activity"). The ASC-267 expulsion (592-601) only removes rows with `lessons_taken = 0`.
   - Rule C: the carry-over is `LAG(remaining_before)` (766-772) and the price is `taken + remaining_before` units (808-831). Nothing remembers that the remaining tickets were already expired in month N.
   - Result: a lesson on a ticket of the ended charge, dated after contract end, makes an N+1 row. That row carries the full remaining count, expires `volume - 1` again, and prices `1 + (volume - 1)` = the whole charge price a second time. This matches the reported rows (carried 7, taken 1, expired 6 implies volume 7; 8,778 JPY would be the full charge price, which needs the data check in 8.1).
   - It is **not** a recent regression. The rule set was built between 2026-05-25 and 2026-07-13 (section 3). Whether a lesson should be allowed to consume an ended charge's ticket is a **product/platform policy question**, not an accounting-batch bug.
2. **ASCI-30 (Zipan, ended 2E charge re-billed in October): not provable from code alone.** The Zipan recursion cannot create an October row for a contract that ended 9/30 (line 1024-1025). The only paths that can are Branch A or Branch B of `TicketMonths` (968-1004). Branch B has no contract-end guard. Data is needed (8.2).
3. **ASCI-31 (reverted evaluations counted): proven from code.** `EvaluationFilter` accepts `e.status IN (0, 1)` (line 380). `lessons_taken` is a `SUM` over one joined row per evaluation (486-506). A ticket with a status 0 revert row plus a status 1 row counts 2. This filter has been in the batch since 2026-04-15 (`0227a737`). The ticket's KT reference SQL (status = 1) differs from the batch.
4. **ASCI-32 (one ticket, two taught lessons, 16 taken on a 15-ticket plan): proven mechanism, platform question.** The batch counts evaluation rows, not distinct tickets (same lines as ASCI-31). Whether the platform should let one ticket serve two taught lessons after an emergency (result 20) evaluation is a **platform/booking** question and could not be proven from `bizmates.jp` in this check.
5. **ASCI-33 (Zipan, taken + expired + remaining > total): not provable from code alone.** The Zipan query has the same row-count flaw as ASCI-31/32 (1050-1070) and `remaining_before` is clamped with `GREATEST(..., 0)` (1140-1146), which hides the overshoot in "remaining" and leaves it in "taken". A second candidate is duplicate `trn_student_product` rows per charge. Data is needed (8.5).
6. **ASCA and ASCI did not change this path.** `git diff --stat origin/main origin/feature/ASCA/ASCA-master` and `... origin/feature/ASCI/ASCI-master` for `MonthlyRateCalculationLogic.php`, `MonthlyRateCalculationPreLogic.php` and `ZipanUtil.php` return no differences.
7. **Ownership.** Accounting batch: ASCI-29, 30, 31, 33. Platform/booking (`bizmates.jp`) policy: the "ticket after contract end" half of ASCI-29 and all of ASCI-32. ASCI-31 has a platform half (why revert rows keep a result in 0-4) that needs data.

## 2. Code path common to all tickets

`MonthlyRateCalculationLogic::generateBizmatesQuery` (302-870) builds one CTE chain. Zipan is a near copy in `generateZipanQuery` (875-1405).

| Step | Lines | What it does |
|---|---|---|
| `StudentProduct` | 314-330 | Main products with `sp.status IN (0, 1)` |
| `EvaluationFilter` | 372-390 | `ticket_type = 3`, `status IN (0, 1)`, `result IN (0,1,2,3,4)`, `lesson_date` from start-3 months to `LAST_DAY(start) + 2 days` |
| `TicketMonths` | 407-462 | Month rows per ticket. Branch A: ticket overlaps the window (418-422). Branch B: ticket starts after the window end but `sp.start_date <= LAST_DAY(start)` (440-446). Recursion adds months while `month_start + 1 month < DATE(end_datetime)` (461). |
| `MonthlyUsage` | 464-514 | `lessons_taken` = `SUM(CASE ... THEN 1)` over every joined evaluation row (486-497). Joined by `ticket_id` and `student_id` (505-506). |
| `FilteredUsage` | 516-602 | Row expulsion rules (ASC-264/266/267 etc.) |
| `Grouped` | 617-701 | `remaining_before = GREATEST(volume - running SUM(taken), 0)` (620-626); expiry flags (628-699) |
| `GroupedWithOrderCheck` | 721-752 | `is_last_charge_in_order` (731-736), refund flag |
| `FinalResult` | 754-843 | carried (766-772), expired (780-792), remaining (794-806), price `ROUND(price / volume * (taken + expired))` (808-831) |

Target month filter is applied last: `WHERE target_ym = ...` (865). Rows for months after the target are built and then dropped, but they take part in `COUNT(*) OVER (...)` that defines `total_rows` (611-613), which `rn = total_rows` at line 644 depends on.

## 3. History (git, `origin/main`)

| Behavior | First commit | Date | Evidence |
|---|---|---|---|
| `e.status IN (0,1)` in evaluation filter | `0227a737` (ASC-164, Throy Embudo) | 2026-04-15 | `git log -S"e.status IN (0,1)"` lists `0227a737`, `d03da968` (ASC-243, 2026-05-15), `ad8e1022` (ASC-256, 2026-05-25). At `0227a737` it was `result IN (0,1,3)` and window `start..end`. ASC-256 only reformatted the spacing (`IN (0, 1)`) and widened `result` to 0-4. |
| `+2 DAY` evaluation window | `ad8e1022` (ASC-256, labeled "FIX TC013", later "ASC-157") | 2026-05-25 | Diff of `ad8e1022` shows `INTERVAL 2 DAY` introduced with the TC013 comment. Pickaxe also lists `6c9a054b` (ASC-260, 2026-05-29) and `76832faa` (ASC-286/287, 2026-06-09) as commits that changed the occurrence count. |
| Per-month upper bound on `lessons_taken` (`< LAST_DAY + 1 day`) | ASC-287 (`76832faa`); comment text last touched by `be251f2f` (ASC-285, 2026-06-09) | 2026-06-09 | The ASC-157 comment at 382-387 says a lesson on the 1st must be "attributed to the target month". The code at 491-495 does the opposite for the target month: it excludes lessons on or after the 1st of the next month. The comment is stale. |
| Lookahead expiry (`end_date` within 2 days past month) | `ad8e1022` | 2026-05-25 | Restricted to the last row by `1d9cb1d1` (ASC-301, 2026-06-19). Post-correction `correctPrematureExpiry()` (256-292) added by `bc13dc68` (ASC-311, 2026-07-13). |
| `LastChargeWithinOrder` / `is_last_charge_in_order` | `1b66f448` (ASC-258) | 2026-05-28 | Refined by `5303ca42` (ASC-267, 2026-05-29) and `e1ff9aac` (ASC-266, 2026-05-30). |
| ASC-267 expulsion (zero-activity terminal charges) | `5303ca42` | 2026-05-29 | Lines 587-601, guarded by `mu.lessons_taken = 0`. |
| Expiry boundary `INTERVAL 1 DAY` to `2 DAY` | `5e159471` (ASC-296) | 2026-06-16 | Lines 778-779, 786. |
| `charge_in_past` `<` to `<=` | `39423677` (ASC-296) | 2026-06-15 | Line 352. |

`MonthlyRateCalculationLogic.php` last changed on main 2026-07-13 (`bc13dc68`). The last 15 commits touching it are all ASC-2xx/3xx.

## 4. ASCI-29 detail

### 4.1 Trace for a B2B charge (order_no not null), contract 6/1 to 6/30, volume V, lesson 7/1 07:00

June run (target 202606):
- The evaluation is visible (`lesson_date` up to 7/2, line 389) but not counted for June: `lesson_datetime < 7/1 00:00` (491-495). June `lessons_taken = 0`, `remaining_before = V`.
- `is_last_charge_in_order = 1` because `true_charge_id = max_true_charge_id` and `end_date` month (June) <= `month_start` (731-736).
- `number_of_expired_lessons = remaining_before = V` (781-782). `paid_price = ROUND(price / V * (0 + V))` = full price (808-831).

July run (target 202607), only if a July `TicketMonths` row exists. It exists when some ticket of the charge has `DATE(end_datetime) > 7/1` (recursion, line 461). The brief says tickets run past the contract end, but the ticket end values are **not provable from code** (8.1 query).
- `lessons_taken = 1` (lesson 7/1 >= `month_start` 7/1).
- `FilteredUsage` keeps the row: `OR mu.lessons_taken > 0` (539). The ASC-267 expulsion at 592-601 requires `lessons_taken = 0`, so it does not fire. The ASC-211/234 expulsion at 567-586 has the same `lessons_taken = 0` condition.
- `carried = LAG(remaining_before) = V` (766-772). Running sum: `remaining_before = V - 1`.
- `is_last_charge_in_order = 1` again (end month June <= July, 734). `expired = V - 1` (781-782). `paid_price = ROUND(price / V * (1 + V - 1))` = full price again.

Reported case 2906231 shows carried 7, taken 1, expired 6. That is exactly V = 7 with the trace above. Case 2785060 (carried 2, taken 1, expired 1, 2,640 JPY) fits V = 2. Both fit "price recognized twice". The charge `paid_price` equal to 8,778 and 2,640 is **not provable** without `trn_charge`.

### 4.2 Non-B2B variant (order_no NULL, e.g. B2C FLP, case 2782285)
- `lco.max_true_charge_id` is NULL (lco joins on `order_no`, 748-751, and the CTE only holds non-NULL orders, 717). `is_last_charge_in_order = 0`.
- Expiry then depends on `is_last_charge_month = 1 AND charge_in_past = 1 AND max_ticket_end_datetime < LAST_DAY + 2 days` (785-786) or the lookahead flag (688-697).
- Whether the N+1 row for 2782285 comes from this path or from the later B2B2C charge cannot be told from code. The brief says "later B2B2C FLP without order no". Needs 8.1.

### 4.3 Why it was not caught
- ASC-266/267 (2026-05-29/30) and ASC-296/301/311 (June/July) all addressed *zero-activity* leakage or day-1/2 boundary shifts. ASC-267's own comment (587-591) says terminal charges "should not leak into subsequent months via the 60-day ticket window", but the guard only covers rows with no lessons.
- ASC-311 (`correctPrematureExpiry`, 256-292) only touches rows where `c.end_date >= first day of next month` (line 266). The ASCI-29 charges ended before the next month, so it never applies.
- Option A (not deployed) and Option B (FLP only) from ASC-211/266/267/287/311 do not cover a lesson after contract end on a non-FLP ticket.

### 4.4 Question: should a lesson after contract end consume the ended charge's ticket?
Not decidable from the accounting code. The batch only reports what `trn_ticket` and `trn_evaluation` say. A lesson can be linked to an ended charge's ticket only if the platform assigned that ticket. The booking/assignment rule lives in `bizmates.jp` and was not traced in this check. Decision owner: platform/product with Accounting.

### 4.5 Fix options (not implemented)

| Option | Change | Pro | Con / risk |
|---|---|---|---|
| A | Remember the expiry. In N+1, if the previous row of the same charge already expired its remaining, set carried to 0, expired to 0, and price to `taken` units only (or 0). Implement with `LAG` of the previous row's expired. | Fixes double count in the batch, no platform change | Needs a rule for the late lesson revenue (0 or `price/V`). Accounting must decide. Late lesson revenue becomes extra recognition above the charge price unless set to 0. |
| B | Do not expire the last charge's tickets in N when a valid ticket still exists past the month end. | Matches the ticket validity story | Reverses ASC-267/296 intent. Moves expiry timing for every B2B terminal charge, so history for past Final months would differ on rerun. High risk. |
| C | Extend the ASC-267 expulsion to rows where all taken lessons are dated on or after `end_date + 1` and expiry was already booked. | Smallest SQL change | Drops the late lesson silently. Accounting loses the evidence of the lesson. |
| D | Platform stops assigning ended-charge tickets to lessons after contract end. | Removes the cause | Behavior change for students. Not an accounting fix. |

Risk to existing months: any change in Options A to C changes output only when a rerun regenerates the month. Past Final months already in `log_monthly_rate_calculation` / `log_sum_calculation` stay unchanged unless rerun. The count of affected months must be measured with 8.1 first.

## 5. ASCI-31 and ASCI-32 detail (same mechanism)

Code: `EvaluationFilter` line 380 `e.status IN (0, 1)` and 381 `e.result IN (0,1,2,3,4)`. Join: `LEFT JOIN EvaluationFilter ef ON ef.ticket_id = tm.ticket_id AND ef.student_id = tm.student_id` (505-506). `lessons_taken` = `COALESCE(SUM(CASE ... THEN 1 ELSE 0 END), 0)` (486-497). Every matching evaluation row adds 1, with no `DISTINCT ticket_id`.

Platform side (`/home/bizdev/dev/bizmates.jp/fuel/app/classes/model/evaluationModel.php`):
- `EVALUATION_STATUS_INACTIVE = 0`, `EVALUATION_STATUS_ACTIVE = 1` (lines 49-50).
- `getRevertEvaluationFindByTicketId` reads revert records with `'status' => self::RESULT_LESSON_PENDING, // revert時に0にしている` and `revert_status != 0` (lines 2278-2286). So a revert keeps the old evaluation as `status = 0` with `revert_status` set, next to the new status 1 row on the same ticket.
- `invalidateDraftEvaluations` also sets `status = 0` for draft rows with `result = 0` (2988-3004).

Consequence for ASCI-31: if the status 0 revert row still has `result` in 0-4 (the ASCI-31 cases say revert_status 2 = no-show), it passes line 381. It then counts next to the status 1 row. Effect on a month row: taken +1, `remaining_before` -1, expired -1 (case 3021375: taken 11 / expired 4 should be 10 / 5), or taken above total (cases 2784950, 2889463, 3073269: total 8 taken 9, total 15 taken 16). That fits every reported case. The `result` value of the status 0 rows is **not provable from code** (8.3).

Why it was not caught: `status IN (0,1)` was part of the first version (`0227a737`, 2026-04-15) and every later ASC fix (ASC-243, 256, 157, 287, 296, 301, 311) targeted row existence, expiry timing or windows, not the evaluation row multiplicity. Note that "why status 0 is included" is **not documented** in the code or in the commit titles I read. A plausible reason (draft `result = 0` rows are valid taught lessons) is speculation. Needs the original ASC-164 requirement.

ASCI-32: charge 3033180, ticket 70236141, two taught evaluations 29102021 (08:00) and 29102500 (09:00) on 4/19 plus result-20 evaluation 29102093. Result 20 is excluded by line 381, so the batch counts two rows for the one ticket, giving 16 taken on a 15-ticket plan. Batch behavior is proven. Whether the platform may reuse a ticket after an emergency evaluation is **not provable** here: `ticketModel.php` has emergency constants (lines 39-40, 50-51) but I did not trace the reassignment code. Platform owner must answer.

Fix options (not implemented):

| Option | Change | Trade-off |
|---|---|---|
| A | `e.status = 1` only (matches KT SQL) | Fixes ASCI-31 if status 0 rows are always reverts. Would drop any valid status 0 lesson (draft, `result = 0`). Check with 8.3 first. |
| B | Count distinct tickets: aggregate `EvaluationFilter` to one row per `(ticket_id, student_id)` with `MAX(lesson_datetime)` | Fixes ASCI-31 and ASCI-32 without deciding which status is right. Matches "one ticket = one lesson of the plan". Chooses a date for a ticket with two lessons in different months. Risk: months where two valid lessons on one ticket was intended. |
| C | A + B | Strictest. Largest change to history on rerun. |

Risk: both change `taken` for every historical month with such tickets. Quantify with 8.3 and 8.4 before choosing.

## 6. ASCI-30 and ASCI-33 detail (Zipan)

Zipan differences from Bizmates (`generateZipanQuery`):
- Recursion stops at the contract end: `DATE_ADD(month_start, 1 MONTH) <= DATE(contract_end_date)` (1024-1025). A contract ending 9/30 cannot get an October row from recursion.
- No ASC-266/267 expulsions. Only the ASC-232 rule (1107-1121): expel rows with `lessons_taken = 0`, `end_date < startDate` and no evaluation in the target month.
- Extra flag `is_contract_expiry_month` (1203-1206) expires remaining in the contract end month with no successor test (1312-1321).
- `EvaluationFilter` is identical (937-950), so ASCI-31/32 apply to Zipan.

ASCI-30 candidates (cannot be proven from code):
1. Branch B (989-1004) has no `end_date` guard. A ticket with `start_datetime > 10/31` on a student_product with `start_date <= 10/31` produces an October row even for an ended contract. The Bizmates copy has the same shape (432-446).
2. Branch A (968-981): a ticket whose `start_datetime` falls in October for the ended charge.
3. An October lesson on the ended charge's ticket (as in ASCI-29). The ASC-232 rule would keep the row because a target-month evaluation exists.

ASCI-33 candidates:
1. Evaluation-row multiplicity (as ASCI-31/32). Taken alone can exceed total. `GREATEST(..., 0)` at 1140-1146 hides it from `remaining`, so the displayed sum exceeds total.
2. Two `trn_student_product` rows with `main_product = 1` for one charge. `MonthlyUsage` groups by `student_product_id` (1071-1077) but windows partition by charge (1127-1133, 1141-1145), so the charge would appear twice per month.
3. Carry-over plus fresh expiry across months (as ASCI-29).
Which one applies per charge needs 8.2 and 8.5. The brief marks ASCI-33 CSV-only and unverified, so it cannot be confirmed with code.

## 7. Shared root causes

| Shared cause | Tickets |
|---|---|
| `lessons_taken` counts evaluation rows, not tickets (486-506), and status 0 rows are included (380) | ASCI-31, 32, likely 33 |
| Expiry is booked without memory in the next row (`LAG` of `remaining_before`, 766-772; expiry on `is_last_charge_in_order`, 781) and expulsion rules require `lessons_taken = 0` (568, 593) | ASCI-29, likely 30 (Zipan has even fewer guards) |
| Branch B `TicketMonths` has no contract-end guard (440-446, 998-1004) | possible for ASCI-30 |
| Window comment drift: the ASC-157 comment (382-387) describes attributing the 1st/2nd to the prior month, but the code attributes them to the next month (491-495) | background to ASCI-29 (explains why day-1 lessons look wrong to readers) |

None of these was created by ASCA or ASCI (section 1, item 6).

## 8. Data checks needed (read-only SQL, run against a production replica)

Replace `:ids` with the charge IDs of each ticket.

### 8.1 ASCI-29: charge, contract, tickets, evaluations
```sql
SELECT c.id, c.paid_price, c.end_date, sp.id sp_id, sp.order_no, sp.start_date, sp.end_date sp_end,
       sp.product_id, p.lesson_volume
FROM trn_charge c
JOIN trn_student_product sp ON sp.charge_id = c.id AND sp.main_product = 1
JOIN mst_product p ON p.product_id = sp.product_id
WHERE c.id IN (2906231, 3055177, 2782285, 2785060);

SELECT t.id, t.student_product_id, t.start_datetime, t.end_datetime
FROM trn_ticket t JOIN trn_student_product sp ON sp.id = t.student_product_id
WHERE sp.charge_id IN (2906231, 3055177, 2782285, 2785060) AND t.ticket_type = 3;

SELECT e.id, e.ticket_id, e.status, e.revert_status, e.result, e.lesson_datetime
FROM trn_evaluation e JOIN trn_ticket t ON t.id = e.ticket_id
JOIN trn_student_product sp ON sp.id = t.student_product_id
WHERE sp.charge_id IN (2906231, 3055177, 2782285, 2785060) AND e.ticket_type = 3
ORDER BY e.lesson_datetime;

SELECT target_ym, charge_id, total, number_of_carried_over_lessons, number_of_lessons_taken,
       number_of_expired_lessons, number_of_remaining_lessons, paid_price
FROM log_monthly_rate_calculation WHERE charge_id IN (2906231, 3055177, 2782285, 2785060)
ORDER BY charge_id, target_ym;
```
Expected if the trace in 4.1 is right: two consecutive months with expired > 0 for one charge, and the sum of `paid_price` over the rows is about 2x `trn_charge.paid_price`.

Scale check (all months):
```sql
SELECT charge_id, SUM(paid_price) booked, MAX(total) total, COUNT(*) months
FROM log_monthly_rate_calculation
GROUP BY charge_id
HAVING SUM(number_of_expired_lessons) > MAX(total);
```
(Join to `trn_charge.paid_price` and compare `booked` to it for the real size. Table name `log_monthly_rate_calculation` is taken from the batch's `$TABLE_NAME`; confirm the exact name in the file header before running.)

### 8.2 ASCI-30 and ASCI-33 (Zipan)
Run the 8.1 queries on the Zipan database with charges 14333, 14334 (ASCI-30) and 12114, 11569, 13593, 12997, 12658 (ASCI-33). For ASCI-33 also:
```sql
SELECT charge_id, COUNT(*) FROM trn_student_product
WHERE main_product = 1 AND status IN (0,1) AND charge_id IN (12114,11569,13593,12997,12658)
GROUP BY charge_id HAVING COUNT(*) > 1;
```
Plus, for ASCI-30, tickets whose `start_datetime` > 2026-10-31 on student_products with `end_date` 2026-09-30 (Branch B check).

### 8.3 ASCI-31: status 0 rows
```sql
SELECT e.ticket_id, e.id, e.status, e.revert_status, e.result, e.lesson_datetime
FROM trn_evaluation e
WHERE e.ticket_type = 3 AND e.ticket_id IN (
  SELECT ticket_id FROM trn_evaluation WHERE ticket_type = 3 AND status = 0 AND result IN (0,1,2,3,4))
ORDER BY e.ticket_id, e.id;
```
Distribution of status 0 rows by `result` and `revert_status` tells whether `status = 1` alone is safe.

### 8.4 ASCI-32 and general multiplicity
```sql
SELECT ticket_id, student_id, COUNT(*) n
FROM trn_evaluation
WHERE ticket_type = 3 AND status IN (0,1) AND result IN (0,1,2,3,4)
GROUP BY ticket_id, student_id HAVING COUNT(*) > 1;
```
For ticket 70236141 list all evaluations with status, result, lesson_datetime. For the platform question, find who set the ticket back to usable after evaluation 29102093 (result 20) in `bizmates.jp` (ticket/evaluation update code was not traced here).

### 8.5 Quantify the history
Count months and charges affected by each pattern in 8.1 and 8.4 across the Final months since 2026-06. That gives the blast radius of each fix option.

## 9. Conclusions and recommendations

1. Treat ASCI-31 and ASCI-32 as one accounting defect (row multiplicity). Recommend Option B in section 5 (one row per ticket) after 8.3/8.4, because it also covers ASCI-33 candidate 1. Decide Option A only if 8.3 shows status 0 rows are always reverts.
2. Treat ASCI-29 as a rule gap plus a policy question. Ask platform/product whether a lesson after contract end may use the ended charge's ticket. If yes, Accounting must say what revenue the late lesson carries, then implement section 4.5 Option A. If no, fix on the platform side (Option D) and keep the batch as is.
3. ASCI-30 and ASCI-33 need the data in 8.2 and 8.5 before any code decision. Do not change the Zipan query on the present evidence.
4. Fix the stale comment at 382-387 together with any change, so readers know lessons on the 1st belong to the next month.
5. These tickets are not caused by ASCA/ASCI, so they should not block those releases. This agrees with Glenn-san's note that none are show stoppers.
6. Any change goes through both `MonthlyRateCalculationLogic.php` and `MonthlyRateCalculationPreLogic.php`, and in each file both the Bizmates and the Zipan query. The query text is duplicated (per the brief, the Pre file matches), so a fix in one place leaves the others unfixed.
