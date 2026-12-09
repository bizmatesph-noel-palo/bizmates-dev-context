# REPORT-00: Monthly-plan regression tickets ASCI-29 to ASCI-33

| | |
|---|---|
| **Document type** | Investigation report (read-only code check) |
| **Date** | 2026-12-07 (code check); revised 2026-12-09 |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Status** | Draft. Code findings checked against `origin/main`; data-dependent claims not verified (no DB access) |
| **Audience** | Kuroda-san (PM), Patrick-san (SDM), Glenn-san (QA), dev team |
| **Inputs** | JIRA ASCI-29…33 (Glenn-san, 12-07); Slack feedback from Kuroda-san 12-08 (`REF-01-Slack-Glenn-Kuroda-20261207-08.md`) |

No code, ticket, DB or config was changed.

**Revision 2026-12-09.** (a) Spot-checked the line references, git history and branch diffs against `origin/main`: all match. (b) Checked the Pre file: its Bizmates and Zipan queries are the same as the Final file's (§0). (c) Corrected §4.1: case 2906231 fits volume 8 with one June lesson (Kuroda-san's model), not volume 7. (d) Corrected §4.2: case 2782285 has order 10026728, so it follows the same last-charge path. (e) Added §6 note that the Zipan query also has `is_last_charge_in_order`. (f) Added §3a: ASCI-32's charge 3033180 was already analyzed in June as an ASC-302 draft. (g) Added §10, answering Kuroda-san's 12-08 questions. (h) Added §11: his 12-09 production check (7 charges, 29,128 JPY) and the "count each ticket once" fix and effort; §10.3 superseded. (i) Added §11.6 (result 0 vs ticket-once) and §11.7 (result 0 checked in ls-db, bizmates.jp, MBTI_backend and Zipan); summarized in §1 item 8. **Grounding:** see `REPORT-01-code-grounding.md` (12-09) for a claim-by-claim code check and the corrections still to apply here (§3 history rows, §2 `OrderedMonths`, §6 Zipan carry-over).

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
- Case data (charge IDs, dates, amounts) comes from Glenn-san's JIRA tickets ASCI-29…33. The full description was read for ASCI-29 only; the others use the ticket summaries logged in the task tracker on 12-07.
- `MonthlyRateCalculationPreLogic.php` (`origin/main`, 1606 lines) was compared on 12-09: its `generateBizmatesQuery` is identical to the Final file's except one trailing space in a comment, and its `generateZipanQuery` is identical. It writes to `log_monthly_rate_calculation_pre` (Final: `log_monthly_rate_calculation`) and also runs `correctPrematureExpiry`. Line numbers in this report are for the Final file; the Pre file's are offset.
- Orphaned-charge and refund queries (line 1407 onward) were not read in detail and are not implicated in any ticket below.
- `execute()` (145-212) inserts rows and does not delete earlier rows for the same `target_ym`, and the table has no unique key on `(target_ym, charge_id)` (ls-db migration `2026_02_13_143512`). Whether reruns leave duplicate rows was not checked; the impact SQL in §10.3 takes the latest row per month, the §8 queries do not.

## 1. Summary answer

1. **ASCI-29 (Bizmates, last charge reappears in N+1): reproducible from code. Cause is an interaction of three rules, not one bug.**
   - Rule A: the last charge of a B2B order expires all remaining tickets in the contract-end month (line 781, flag at 731-736).
   - Rule B: a row is kept whenever a lesson was taken in that month (line 539, "Always show months with lesson activity"). The ASC-267 expulsion (592-601) only removes rows with `lessons_taken = 0`.
   - Rule C: the carry-over is `LAG(remaining_before)` (766-772) and the price is `taken + remaining_before` units (808-831). Nothing remembers that the remaining tickets were already expired in month N.
   - Result: a lesson on a ticket of the ended charge, dated after contract end, makes an N+1 row. That row carries the count that month N already expired, expires it again (less the new lesson), and prices it again. For case 2906231 this fits volume 8 with one June lesson: July carried 7, taken 1, expired 6, 7 units = 8,778 JPY on top of June's 10,032 (Kuroda-san's 12-08 model; see §4.1 and §10). The volume and the June row need the data check in 8.1.
   - It is **not** a recent regression. The rule set was built between 2026-05-25 and 2026-07-13 (section 3). **Updated 12-09:** Kuroda-san states that using old tickets within 60 days is the app spec, so the late lesson is expected and the double recognition is a batch rule gap. His cause analysis matches the code, and his fix works (§10).
2. **ASCI-30 (Zipan, ended 2E charge re-billed in October): not provable from code alone.** The Zipan recursion cannot create an October row for a contract that ended 9/30 (line 1024-1025). The only paths that can are Branch A or Branch B of `TicketMonths` (968-1004). Branch B has no contract-end guard. Data is needed (8.2).
3. **ASCI-31 (reverted evaluations counted): proven from code.** `EvaluationFilter` accepts `e.status IN (0, 1)` (line 380). `lessons_taken` is a `SUM` over one joined row per evaluation (486-506). A ticket with a status 0 revert row plus a status 1 row counts 2. This filter has been in the batch since 2026-04-15 (`0227a737`). The ticket's KT reference SQL (status = 1) differs from the batch.
4. **ASCI-32 (one ticket, two taught lessons, 16 taken on a 15-ticket plan): proven mechanism, platform question.** The batch counts evaluation rows, not distinct tickets (same lines as ASCI-31). Whether the platform should let one ticket serve two taught lessons after an emergency (result 20) evaluation is a **platform/booking** question and could not be proven from `bizmates.jp` in this check.
5. **ASCI-33 (Zipan, taken + expired + remaining > total): not provable from code alone.** The Zipan query has the same row-count flaw as ASCI-31/32 (1050-1070) and `remaining_before` is clamped with `GREATEST(..., 0)` (1140-1146), which hides the overshoot in "remaining" and leaves it in "taken". A second candidate is duplicate `trn_student_product` rows per charge. Data is needed (8.5).
6. **ASCA and ASCI did not change this path.** `git diff --stat origin/main origin/feature/ASCA/ASCA-master` and `... origin/feature/ASCI/ASCI-master` for `MonthlyRateCalculationLogic.php`, `MonthlyRateCalculationPreLogic.php` and `ZipanUtil.php` return no differences.
7. **Ownership.** Accounting batch: ASCI-29, 30, 31, 33. Platform/booking (`bizmates.jp`) policy: the "ticket after contract end" half of ASCI-29 and all of ASCI-32. ASCI-31 has a platform half (why revert rows keep a result in 0-4) that needs data.
8. **Production check and result 0 (added 2026-12-09, §11).** Kuroda-san's prod check found 7 over-recognized charges, 29,128 JPY (Jun–Nov): 2 of the ASCI-29 pattern, 3 with two taught lessons on one ticket, 2 with a draft (result 0) and a taught row for the same lesson. ASCI-30 and the ASCI-31 status 0 pattern were not found in prod. Counting each ticket once fixes the last two groups (§11.4).
   - **Result 0 is a draft in every code base** (§11.7): the ls-db column comment `0=仮保存`, and `RESULT_LESSON_PENDING = 0` in bizmates.jp, MBTI_backend and Zipan. The MBTI_backend student portal does not count drafts as evaluated lessons; the batch does.
   - **Bizmates** updates the draft row to taught on Save, blocks a second active row for the same lesson before inserting, and sets drafts to status 0 on cancel, emergency and no-show.
   - **Zipan** has the same update path but no check before the insert and no draft invalidation. That fits the two draft + taught cases (both Zipan). Consistent with the code, not proven; Zipan refs are from the 2025-10-16 fetch.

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

The `0227a737` diff (ASC-164, "changed query based on ASC-149") replaces `e.status = 1 AND e.result IN (1,3)` with `e.status IN (0,1) AND e.result IN (0,1,3)`. This matches Kuroda-san's 12-08 description. The commit message gives no reason for adding status 0 or result 0.

## 3a. Earlier analysis of the same mechanism (June 2026)

`projects/ascm/technical-notes/investigation/20260618-data-adjustments-2/DRAFT_TestCase036_Evaluation_Overcount.md` (draft titled **[ASC-302]**) analyzed **charge 3033180**, the ASCI-32 charge, in June. It found 4 of 15 tickets with several evaluation rows (70236137, 70236141 ×3, 70236148, 70236149), 16 taken on a 15-ticket plan, and 15,048 JPY booked against a 14,107 JPY charge. It named the same cause (`MonthlyUsage` counts each evaluation row). Its status: "On hold — not ASC project scope. Miyachi-san creating Redmine ticket for Accounting team to clarify ticket consumption counting rules."

**Updated 12-09 (REF-01 §4–§5):** on 2026-06-19 Miyachi-san wrote in `asc_internal` that "Noel-san does not need to fix 3033180 issue" and that "3033180 is the logic of consumption of ticket". He created **Redmine #11810** (https://redmine.bizmates.jp/issues/11810) the same day, to ask Accounting how to count it. Kuroda-san re-shared that thread on 2026-12-09. Accounting's answer on #11810 is **not known here**: Redmine was not read, and we have no access from this tool set. ASCI-31 and ASCI-32 depend on that answer.

## 4. ASCI-29 detail

### 4.1 Trace for a B2B charge (order_no not null), contract 6/1 to 6/30, volume V, lesson 7/1 07:00

June run (target 202606):
- The evaluation is visible (`lesson_date` up to 7/2, line 389) but not counted for June: `lesson_datetime < 7/1 00:00` (491-495). June `lessons_taken = 0`, `remaining_before = V`.
- `is_last_charge_in_order = 1` because `true_charge_id = max_true_charge_id` and `end_date` month (June) <= `month_start` (731-736).
- `number_of_expired_lessons = remaining_before = V` (781-782). `paid_price = ROUND(price / V * (0 + V))` = full price (808-831).

July run (target 202607), only if a July `TicketMonths` row exists. It exists when some ticket of the charge has `DATE(end_datetime) > 7/1` (recursion, line 461). Kuroda-san (12-08) says old tickets stay usable for 60 days after the contract (app spec), and the ASC-267 code comment (587-591) mentions "the 60-day ticket window". The ticket end values for these charges are **not provable from code** (8.1 query).
- `lessons_taken = 1` (lesson 7/1 >= `month_start` 7/1).
- `FilteredUsage` keeps the row: `OR mu.lessons_taken > 0` (539). The ASC-267 expulsion at 592-601 requires `lessons_taken = 0`, so it does not fire. The ASC-211/234 expulsion at 567-586 has the same `lessons_taken = 0` condition.
- `carried = LAG(remaining_before) = V` (766-772). Running sum: `remaining_before = V - 1`.
- `is_last_charge_in_order = 1` again (end month June <= July, 734). `expired = V - 1` (781-782). `paid_price = ROUND(price / V * (1 + V - 1))` = full price again.

The trace above assumes no June lesson. With June lessons `t`, June `remaining_before = V - t` and July `carried = V - t`, `expired = V - t - 1`.

Reported case 2906231 shows July carried 7, taken 1, expired 6, 8,778 JPY. This fits V = 8 with one June lesson, as in Kuroda-san's 12-08 model (8,778 / 7 units = 1,254 JPY per ticket; June 1 + 7 = 8 units = 10,032 JPY). V = 7 with no June lesson also fits the counts, but then 8,778 JPY would be the full charge price. **Corrected 12-09:** the 12-07 text said "exactly V = 7". Case 2785060 (carried 2, taken 1, expired 1, 2,640 JPY) fits the same shape. Either way the July row recognizes the expired tickets a second time. V, the June row and `trn_charge.paid_price` are **not provable** without the 8.1 data.

### 4.2 Charges without an order number (order_no NULL)

**Corrected 12-09:** the 12-07 text gave case 2782285 as an example here. The ASCI-29 ticket gives 2782285 order 10026728; only the student's later B2B2C FLP charge has no order number. So all four ASCI-29 cases (orders 10022381, 10028411, 10026728, 10027048) follow the §4.1 last-charge path. The rest of this section applies only to charges with `order_no` NULL, which none of the reported cases are.
- `lco.max_true_charge_id` is NULL (lco joins on `order_no`, 748-751, and the CTE only holds non-NULL orders, 717). `is_last_charge_in_order = 0`.
- Expiry then depends on `is_last_charge_month = 1 AND charge_in_past = 1 AND max_ticket_end_datetime < LAST_DAY + 2 days` (785-786) or the lookahead flag (688-697).
- Whether production has charges with no order number and the same double recognition is not known. The §10.3 query covers only charges with an order number. A no-order variant needs its own query.

### 4.3 Why it was not caught
- ASC-266/267 (2026-05-29/30) and ASC-296/301/311 (June/July) all addressed *zero-activity* leakage or day-1/2 boundary shifts. ASC-267's own comment (587-591) says terminal charges "should not leak into subsequent months via the 60-day ticket window", but the guard only covers rows with no lessons.
- ASC-311 (`correctPrematureExpiry`, 256-292) only touches rows where `c.end_date >= first day of next month` (line 270; corrected 12-09 from 266). The ASCI-29 charges ended before the next month, so it never applies.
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
- **Added 12-09:** the Zipan query also has `LastChargeWithinOrder` and `is_last_charge_in_order` (1213-1235), used in the expired, remaining and price columns (1310, 1326, 1349). The ASCI-29 mechanism (expiry in the end month, then a later row that carries and expires again) can therefore occur on Zipan if a later-month row exists. Glenn-san's ASCI-30 title calls it "same pattern as the Bizmates last-charge case". Whether the ASCI-30 rows come from this path still needs 8.2.
- `EvaluationFilter` is identical (937-950), so ASCI-31/32 apply to Zipan.

ASCI-30 candidates (cannot be proven from code):
1. Branch B (989-1004) has no `end_date` guard. A ticket with `start_datetime > 10/31` on a student_product with `start_date <= 10/31` produces an October row even for an ended contract. The Bizmates copy has the same shape (432-446).
2. Branch A (968-981): a ticket whose `start_datetime` falls in October for the ended charge.
3. An October lesson on the ended charge's ticket (as in ASCI-29). The ASC-232 rule would keep the row because a target-month evaluation exists.

ASCI-33 candidates:
1. Evaluation-row multiplicity (as ASCI-31/32). Taken alone can exceed total. `GREATEST(..., 0)` at 1140-1146 hides it from `remaining`, so the displayed sum exceeds total.
2. Two `trn_student_product` rows with `main_product = 1` for one charge. `MonthlyUsage` groups by `student_product_id` (1071-1077) but windows partition by charge (1127-1133, 1141-1145), so the charge would appear twice per month.
3. Carry-over plus fresh expiry across months (as ASCI-29).
Which one applies per charge needs 8.2 and 8.5. Glenn-san's ASCI-33 lists the cases as candidates, not yet verified (the Zipan DB is not in Metabase), so they cannot be confirmed with code.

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
(Join to `trn_charge.paid_price` and compare `booked` to it for the real size. Table name confirmed 12-09: `log_monthly_rate_calculation` (Final, line 125); the Pre batch writes `log_monthly_rate_calculation_pre`. For the ASCI-29 impact list use §10.3 instead.)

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
2. Treat ASCI-29 as a batch rule gap. **Updated 12-09:** Kuroda-san states that using old tickets within 60 days after the contract is the app spec, so the platform question in 4.4 is answered by the PM (not checked in platform code), and Option D is out. His proposed fix (later months recognize 0) is a form of Option A with the late-lesson revenue set to 0. See §10.2.
3. ASCI-30 and ASCI-33 need the data in 8.2 and 8.5 before any code decision. Do not change the Zipan query on the present evidence.
4. Fix the stale comment at 382-387 together with any change, so readers know lessons on the 1st belong to the next month.
5. These tickets are not caused by ASCA/ASCI, so they should not block those releases. This agrees with Glenn-san's note that none are show stoppers.
6. Any change goes through both `MonthlyRateCalculationLogic.php` and `MonthlyRateCalculationPreLogic.php`, and in each file both the Bizmates and the Zipan query. The query text is duplicated (Pre and Final checked identical on 12-09, §0), so a fix in one place leaves the others unfixed.

## 10. Kuroda-san's feedback (Slack, 2026-12-08) — answers

Source text: `REF-01-Slack-Glenn-Kuroda-20261207-08.md`. Code references are `origin/main` `06d44a09`, Final file, unless stated.

### 10.1 ASCI-29 Q1: "Is this analysis correct?" — Yes, each point matches the code

| Kuroda-san's point | Code | Result |
|---|---|---|
| `is_last_charge_in_order` is decided per (student, product, order_no) | `LastChargeWithinOrder` takes `MAX(true_charge_id)` grouped by `student_id, product_id, order_no`, only where `order_no IS NOT NULL` (710-718); joined on the same three keys (748-751) | Matches |
| After renewal under a new order, the old charge is still the last of its order, so all remaining tickets expire in its end month | The flag is 1 when the charge is the max of its order and `end_date` month <= `month_start` (731-736); then `expired = remaining_before` (781-782). The code comment says this applies "regardless of whether the 60-day ticket validity window has ended or a new order follows" (704-708) | Matches. Note: because the condition is `<=`, the flag is also 1 in every **later** month, which is what lets the July row expire again |
| Old tickets stay usable for 60 days (app spec) | Not checked in `bizmates.jp`. The ASC-267 comment (587-591) mentions "the 60-day ticket window" | Taken from the PM, not verified in platform code |
| The ASC-267 filter does not remove the row because it only applies when `lessons_taken = 0` | `AND NOT (mu.lessons_taken = 0 AND ...)` (592-601); a row with a lesson is also kept by "Always show months with lesson activity" (539) | Matches |
| `carried_over` uses `LAG(remaining_before)`, not the remaining after expiry | `LAG(g.remaining_before)` (766-772); `remaining_before` is volume minus running lessons taken and does not subtract expiry (620-626) | Matches |
| Example numbers (V = 8, 1,254 JPY per ticket) | June: 1 + 7 = 8 units = 10,032. July: carried 7, taken 1, `remaining_before` 6, expired 6, price `ROUND(10,032 / 8 × (1 + 6))` = 8,778 (808-831) | Arithmetic matches the code and Glenn-san's July row. V = 8 and the June row are his estimate; confirm with 8.1 |

One case the example does not show: for a charge with `is_available_refund = 1` and `has_new_contract_after_refund = 0`, the price uses lessons taken only (811-812), so the July row is billed for the lesson but not for the re-expired tickets.

### 10.2 ASCI-29 Q2: "Does this fix work, and what's the effort?"

**Yes, the fix works in principle.** The end-month row already books all remaining tickets for the last charge (781-782, price 816-817), so recognizing 0 in later months gives total = charge price, as in his example.

Change outline (not implemented):
1. In `GroupedWithOrderCheck`, add a flag with the same condition as `is_last_charge_in_order` but with `<` instead of `<=` on the month (that is, a month **after** the end month).
2. In `FinalResult`, when that flag is 1: carried 0, expired 0, remaining 0, `paid_price` 0. Keep `lessons_taken` as is, or drop the row in the final `SELECT`. Which of the two is the Accounting decision Kuroda-san mentioned. Dropping the row in the final `SELECT` is safer than dropping it in `FilteredUsage`, because the row count feeds `total_rows` / `rn` (611-613, 644).
3. Apply in four places: Final Bizmates, Final Zipan, Pre Bizmates, Pre Zipan. The Zipan query has the same flag (1213-1235). Whether to apply it to Zipan is a decision for Kuroda-san. ASCI-30 suggests the same pattern there, which 8.2 must confirm.

Points to check during the change:
- The fix assumes the end-month row exists and expired everything. `FilteredUsage` keeps the contract's end month (537), and `correctPrematureExpiry` only changes rows with `c.end_date` on or after the next month's 1st (270), so it does not undo this expiry. Confirm on data (8.1 and the 10.3 output).
- It changes output only for months run after the deploy. Months already sent (Final rows, `log_sum_calculation`, journals) stay as they are unless rerun. How to correct past months is an Accounting decision. The 10.3 list gives the amounts.
- Charges without an order number are not covered (4.2).

**Effort (estimate, not yet reviewed with Throy-san / Cristoff-san):**

| Part | Estimate |
|---|---|
| SQL change in 4 places + fix the stale ASC-157 comment | 0.5 day |
| Verification: there are no automated tests on the query (tests cover only models, `MonthlyRateCalculationResource` and the plan enums), so verify by a DEV04 rerun of 202606–202611 for Bizmates and Zipan with a per-charge before/after diff | 1 day |
| QA (Glenn-san) | 1–2 days |
| **Total** | **about 2.5–3.5 days**, plus Accounting's decision on the July row display |

Timing: not in the ASCA / ASCI release (12/14–12/17); the code freeze starts 12/18. A slot after the freeze is not set.

### 10.3 ASCI-29 Q3: "Can you list all production charges from June onward with this pattern?"

**We cannot run it ourselves:** this check had no production DB access. Below is the read-only query for someone with replica access. Run it on the Bizmates DB and on the Zipan DB (the table name is the same). Glenn-san notes the Zipan DB is not in Metabase.

Pattern used: a charge with an order number that expired tickets in its end month **and** booked an amount in a later month. Under the proposed fix, the later-month amount (`booked_after_end_month`) would be 0, so that column is the over-recognition per charge. This needs only the batch output, so it does not re-create the batch's `true_charge_id` logic.

```sql
-- Read-only. Final table. MySQL 8 (the batch itself uses CTEs).
-- Takes the latest row per (target_ym, charge_id, product_id) in case reruns left duplicates (not verified).
WITH latest AS (
  SELECT MAX(id) AS id
  FROM log_monthly_rate_calculation
  WHERE target_ym >= '202605'
  GROUP BY target_ym, charge_id, product_id
),
r AS (
  SELECT m.* FROM log_monthly_rate_calculation m JOIN latest l ON l.id = m.id
),
per_charge AS (
  SELECT r.charge_id, r.student_id, r.product_id, r.order_no,
         DATE_FORMAT(tc.end_date, '%Y%m') AS end_ym,
         tc.paid_price AS charge_paid_price,
         SUM(CASE WHEN r.target_ym = DATE_FORMAT(tc.end_date, '%Y%m')
                   AND r.number_of_expired_lessons > 0 THEN 1 ELSE 0 END) AS expired_in_end_month,
         SUM(CASE WHEN r.target_ym > DATE_FORMAT(tc.end_date, '%Y%m')
                   AND r.target_ym >= '202606' THEN r.paid_price ELSE 0 END) AS booked_after_end_month,
         SUM(r.paid_price) AS booked_total,
         GROUP_CONCAT(CONCAT(r.target_ym, ' c', r.number_of_carried_over_lessons, ' t', r.number_of_lessons_taken,
                             ' e', r.number_of_expired_lessons, ' p', r.paid_price) ORDER BY r.target_ym SEPARATOR ' | ') AS months
  FROM r
  JOIN trn_charge tc ON tc.id = r.charge_id
  WHERE r.order_no IS NOT NULL
    AND tc.paid_price > 0
  GROUP BY r.charge_id, r.student_id, r.product_id, r.order_no, tc.end_date, tc.paid_price
)
SELECT *
FROM per_charge
WHERE expired_in_end_month > 0
  AND booked_after_end_month > 0
ORDER BY booked_after_end_month DESC;
```

Check of the query: Glenn-san's four ASCI-29 charges (2906231, 3055177, 2782285, 2785060) should all appear. If one is missing, the pattern definition is wrong, not the charge.

### 10.4 ASCI-31: Kuroda-san's question to Mark-san — what the code shows

His question (why status 0 and result 0 were added) is for Mark-san. What the code shows:

- **History matches.** `0227a737` (ASC-164, 2026-04-15, "changed query based on ASC-149") changed `e.status = 1 AND e.result IN (1,3)` to `e.status IN (0,1) AND e.result IN (0,1,3)` (§3). The commit gives no reason. Today the batch has `result IN (0, 1, 2, 3, 4)`, widened by `ad8e1022` (ASC-256, 2026-05-25).
- **What status 0 means** (`bizmates.jp` `fuel/app/classes/model/evaluationModel.php`, working tree): `EVALUATION_STATUS_INACTIVE = 0`, `EVALUATION_STATUS_ACTIVE = 1` (49-50). Two code paths set it:
  - Revert: `getRevertEvaluationFindByTicketId` reads revert rows with `status` 0 and `revert_status != 0`, with the comment "revert時に0にしている" ("set to 0 on revert") (2278-2286).
  - Draft replacement: `invalidateDraftEvaluations` sets `status = 0` on `result = 0` rows that were `status = 1` for a `student_book_id` (2988-3004). Where it is called was not traced.
- **What result 0 means:** `RESULT_LESSON_PENDING = 0`, "仮保存状態、ドラフトボタンを押した時" ("temporary save, when the Draft button is pressed") (line 24).
- **Effect of going back to `status = 1`:** reverted rows and replaced drafts stop counting, which fixes the ASCI-31 cases if their extra row is status 0 (data, 8.3). `status = 1` drafts with `result = 0` would still count; whether they should is a separate question (the result filter). This does **not** fix ASCI-32 if both taught evaluations on ticket 70236141 are status 1. Their status is not known here (8.4).
- The June ASC-302 draft (§3a) asked Accounting about the same counting rule. Its outcome should be checked before deciding.

## 11. Kuroda-san's production check and updated requests (Slack, 2026-12-09 12:13 PM)

Source text: REF-01 §6. Attachments in this folder: `asci_prod_overrecognized_7charges.csv`, `eval_result_bizmates_20261209.csv`, `eval_result_zipan_20261209.csv`, `check_evaluations.sql`. **This supersedes §10.3:** Kuroda-san ran the production check himself and no longer needs the list from us.

### 11.1 His results, checked against the attachments

| Case | Pattern | Charges (month the excess shows) | Over-amount | Check (Kiro, from the CSVs) |
|---|---|---|---|---|
| 1 | ASCI-29: expired tickets billed again the next month | Bizmates 2906231 (Jul), 3055177 (Aug) | 8,778 + 9,240 | Both rows: total 8, carried 7, taken 1, expired 6; previous month remaining 0, expired 7. Confirms V = 8 for 2906231 (§4.1) |
| 2 | One ticket, result 20 then two result 1 (same as Redmine #11810) | Bizmates 3205329 (Sep), Zipan 12658 (Jun), Zipan 13788 (Oct) | 990 + 2,090 + 2,310 | Tickets 73740485, 109378, 116788 each have one result 20 row (not counted) and two result 1 rows, all status 1 |
| 3 | One lesson, two rows: same ticket, same time, result 1 and result 0 | Zipan 13593 (Jul), 15023 (Nov) | 2,750 + 2,970 | Tickets 114896 (7/18 14:00) and 126217 (11/19 21:30): one result 1 and one result 0 row, both status 1 |

- **Total:** 8,778 + 9,240 + 990 + 2,090 + 2,310 + 2,750 + 2,970 = **29,128 JPY**. Matches his figure. Each case 2 / 3 over-amount equals one ticket's unit price (for example 18,810 / 9 = 2,090).
- **His SQL** (`check_evaluations.sql`) uses the same filters as the batch: product `lesson_type = 2` and not 61–64 (batch 309-311), `main_product = 1` and `sp.status IN (0, 1)` (327-328), charge `status = 1` and `paid = 1` (367-368), evaluation `ticket_type = 3`, `status IN (0, 1)`, `result IN (0, 1, 2, 3, 4)` (379-381). It does not apply the batch's lesson-date window, as his file comment says. This was a read of the SQL text, not a rerun.
- **Not found in prod (his statement, not verified here):** ASCI-30 (Zipan 14333 / 14334, likely DEV04 test data) and the ASCI-31 status 0 pattern.
- **Range:** his check covers Jun–Nov 2026. Two of Glenn-san's ASCI-29 cases (2782285, 2785060) are April rows, so they are outside it. Rows before June are not in the 29,128 JPY.

### 11.2 Why the excess shows only on fully used plans

The batch books `taken + expired` units per month (808-831), and `remaining_before = GREATEST(V - cumulative taken, 0)` (620-626). Across a charge's months the booked units add up to V, unless cumulative "taken" goes above V. So a double-counted row:
- on a plan that is **not** fully used, moves one ticket of revenue to an earlier month. The charge total stays correct, so it does not show as over-recognition.
- on a **fully used** plan, adds one ticket above the charge price. This is what his list shows.

Example, Zipan 12658: the double count is in **May** (ticket 109378, 5/22 and 5/25), but the excess shows in **June** (carried 8, taken 9). From his evaluation file: May has 7 counted rows on 6 tickets, June 9 rows on 9 tickets, so 16 counted on 15 tickets.

So the fix also changes the monthly split (not the totals) for charges with a double-counted ticket that were not fully used. How many there are is not known. His SQL can find them if the `charge_id IN (...)` filter is removed and `counted_on_ticket >= 2` is kept.

### 11.3 Request 1 — ASCI-29 fix: go ahead, effort

Direction confirmed by Kuroda-san: 0 JPY after the last charge has expired. Design and effort as in §10.2: about **2.5–3.5 days** on its own (estimate). Open, for Accounting through Kuroda-san: whether the later row shows taken 1 with 0 JPY, or is not output.

### 11.4 Request 2 — "count each ticket only once (across months)": does it work?

**Yes, it covers both case 2 and case 3.** In both, the extra count is a second counted evaluation row on a ticket that already has one. The 7 charges' files show no other cause.

Change outline (not implemented):
1. After `EvaluationFilter` (372-390), keep one row per `(ticket_id, student_id)`: the earliest lesson (`ROW_NUMBER() OVER (PARTITION BY ticket_id, student_id ORDER BY lesson_datetime, id) = 1`). `MonthlyUsage` joins this instead (505-506). The lesson is counted in the month of that earliest row.
2. "Across months" works within the current window. `EvaluationFilter` reads from the target month minus 3 months (389). Each run rebuilds the earlier months' rows and running totals in the same query before filtering to the target month (865), so an earlier month's evaluation on the same ticket is seen. A second evaluation more than 3 months after the first would not be seen. Tickets are valid for about 60 days after the contract (§4.1), so this should not happen, but it was not checked on data.
3. Same four places as ASCI-29 (Final / Pre × Bizmates / Zipan; `EvaluationFilter` is identical in Zipan, 937-950).

Side effects to tell Accounting:
- The monthly split changes on reruns for charges with double-counted tickets that were not fully used (§11.2). Totals per charge do not change for those.
- It also covers the ASCI-31 pattern (a status 0 row next to a status 1 row on the same ticket), not found in prod. A ticket with **only** a status 0 row would still count. Mark-san's answer on why status 0 is included is still open.
- Platform side, not fixed by the batch: one ticket accepting two taught lessons after an emergency (case 2), and a draft row (result 0) left at status 1 next to the taught row (case 3). In `bizmates.jp`, `invalidateDraftEvaluations` is meant to set such drafts to status 0 (§10.4). The two case 3 charges are Zipan, and the Zipan platform code was not checked.

Performance: one extra window function over the already filtered evaluation rows; no new table access. `bizmates.jp` notes `trn_evaluation.ticket_id` has no index (evaluationModel.php comment at 2283), but the batch already joins the filtered evaluation rows on it. Check with EXPLAIN and a timed run on DEV04.

**Effort (estimate, not reviewed with Throy-san / Cristoff-san):**

| Part | Ticket-once alone | ASCI-29 + ticket-once together |
|---|---|---|
| SQL change in 4 places (+ ASC-157 comment fix) | 0.5 day | 1 day |
| Performance check (EXPLAIN, timed DEV04 run) | 0.5 day | 0.5 day |
| DEV04 rerun 202606–202611, per-charge before/after diff | 1 day | 1–1.5 days |
| QA (Glenn-san), incl. DEV04 test data for cases 2 / 3 | 1–2 days | 1.5–2.5 days |
| **Total** | **about 3–4 days** | **about 4–5.5 days** |

Doing both in one change shares the rerun and QA. Neither fits the ASCA / ASCI release (12/14–12/17; code freeze from 12/18).

### 11.5 Still open

1. Accounting: later-month row for ASCI-29 (taken 1 at 0 JPY, or not output).
2. Accounting: whether to correct the months already sent (29,128 JPY from Jun–Nov, plus earlier months not checked).
3. Mark-san: why status 0 / result 0 were added (§10.4).
4. Redmine #11810: Accounting's answer. Kuroda-san's request treats "one ticket = one lesson" as the rule. Confirm that it matches #11810.
5. Lead: ASCI-30 / ASCI-33. ASCI-30 is not in prod (Kuroda-san). ASCI-33's five candidates include 13593 and 12658, both case 2 / 3 charges in his list. Whether the other three (12114, 11569, 12997) are real was not covered.
6. When the fix ships, after the code freeze.

### 11.6 Result 0 vs ticket-once (Kuroda-san to Throy-san / Mark-san, 2026-12-09 12:10–12:17 PM; REF-01 §7)

Kuroda-san now asks Throy-san and Mark-san why **result 0** was added in ASC-149 and what removing it would change. Throy-san is checking the impact of removing status 0. Kuroda-san asked them to align with the Lead on ticket-once.

What the code and data show:
- **Result 0 is a draft.** `RESULT_LESSON_PENDING = 0`, "仮保存状態、ドラフトボタンを押した時" ("temporary save, when the Draft button is pressed") (`bizmates.jp` evaluationModel.php line 24). It was added with status 0 in `0227a737` (§3), and the commit gives no reason.
- **Case 3 rows:** a draft and a taught row on the same ticket at the same time, both status 1. On 13593 the draft (44611) has a higher id than the taught row (44610); on 15023 it has a lower one (50380 vs 50386). So the draft stayed active whether it was created before or after the taught row. Why this happens on Zipan was not checked (Zipan platform code not read).

| Option | Case 2 (two taught lessons on one ticket) | Case 3 (draft + taught row) | Risk |
|---|---|---|---|
| Remove result 0 from the filter | Not fixed | Fixed | A lesson whose **only** row is a draft (Draft pressed, never saved) stops counting. Its ticket moves from "taken" to "remaining", then "expired", so revenue moves later. How many such tickets exist is not known |
| Count each ticket once (§11.4) | Fixed | Fixed | Draft-only lessons still count. Monthly split changes on plans not fully used (§11.2) |
| Both | Fixed | Fixed | Same risk as removing result 0 |

Ticket-once alone covers every case found in prod. Removing result 0 is a separate question: should a draft-only lesson count as taken? That is for Accounting / PM, and Mark-san's reason may answer it.

Read-only query to size the risk of removing result 0 (run on Bizmates and Zipan; restrict to monthly plans with the joins in `check_evaluations.sql` for an exact count):

```sql
-- Tickets whose only batch-counted evaluation rows are drafts (result 0), lessons from June 2026.
SELECT e.ticket_id, e.student_id, MIN(e.lesson_datetime) AS lesson_datetime, COUNT(*) AS counted_rows
FROM trn_evaluation e
WHERE e.ticket_type = 3
  AND e.status IN (0, 1)
  AND e.result IN (0, 1, 2, 3, 4)
  AND e.lesson_date >= '2026-06-01'
GROUP BY e.ticket_id, e.student_id
HAVING SUM(e.result = 0) = COUNT(*);
```

If this returns no rows, removing result 0 changes nothing beyond case 3, and either option works for result 0. If it returns rows, those lessons would stop counting.

### 11.7 Result 0 across the code bases (checked 2026-12-09)

| Repo (ref) | Where | What it says about result 0 |
|---|---|---|
| ls-db (`696779d`, 2026-11-05) | `2025_07_03_055626_create_trn_evaluation_table.php` lines 19-20, 47 | Column comment: `0=仮保存` (temporary save) / `1=レッスン終了` (lesson finished) / 2 no show / 3 absent / 10–12 cancel / 20, 22 emergency. `status`: `0=無効/1=有効` (0 invalid / 1 valid), default 1. The comment does not list 4 (absent sub) or 13 (system cancel), which the platform constants define |
| bizmates.jp (`master` `5c711a412c`, 2026-09-09) | `fuel/app/classes/model/evaluationModel.php` lines 21-50 | `RESULT_LESSON_PENDING = 0` "仮保存状態、ドラフトボタンを押した時" (draft, Draft button pressed); `RESULT_LESSON_TAUGHT = 1` "評価保存" (evaluation saved). Negative codes are never written to the table (comment at 19-20) |
| MBTI_backend (`main` `7f3f5574b`, 2026-11-18) | `src/app/Models/TrnEvaluation.php` lines 193-218 | Same constants as bizmates.jp |
| Zipan (`origin/deployment/production` `42341b555`, 2025-10-16, last fetch) | `fuel/app/classes/model/evaluationModel.php` line 14 | Same `RESULT_LESSON_PENDING = 0` definition |

**How a draft becomes taught (Bizmates).** `controller/api/evaluation.php` writes result 0 on Draft and result 1 on Save (line 130). Saving an existing draft **updates the same row** from 0 to 1 (877-894 → `updateEvaluation`). Before inserting a **new** row, `_evaluate()` refuses when the same student already has an active (status 1) draft or taught row on the same teacher time slot: "Cannot save a new evaluation! A draft or finalized evaluation already exists for this lesson" (603-622). So in Bizmates code, one lesson should have one row that moves from 0 to 1. This is a check before the insert, not a DB constraint (no unique key in the ls-db migration), so two requests at the same moment could in principle both pass it. Not verified.

**When a draft is set to status 0 (Bizmates).** `invalidateDraftEvaluations` (evaluationModel.php 2990-3004) is called on emergency (`api/admin.php` 259, `_emergency`), no-show (`api/trainer.php` 1787, `_noshow`) and student cancel (`api/student.php` 2051 and 2139, `_cancel`). MBTI_backend has the same method (`TrnEvaluation.php` 804-809), called from `GraphQL/Mutations/Student/LessonCancel.php` 234.

**How the platform treats drafts when counting lessons (MBTI_backend).** `countFixedEvaluationExceptFreeTicket` uses `result > 0 AND result < 10` with the comment "result=0(draft)は未評価扱いにする" ("treat result 0 (draft) as not yet evaluated") (`TrnEvaluation.php` 531-545). `StudentEvaluationService::countExceptFreeTicketByLessonDate` also uses `result > RESULT_LESSON_PENDING` (line 31). So the student portal does not count drafts as evaluated lessons. The batch does (`result IN (0, 1, 2, 3, 4)`).

**Zipan differs (likely cause of case 3).** On Zipan `origin/deployment/production`, the Draft → Save update path is the same (`api/evaluation.php` 87, 686-694). But `git grep` finds **no** "previous evaluation already exists" check, **no** `getEvaluationListByTeacherTimeTable`, **no** `invalidateDraftEvaluations`, and no `EVALUATION_STATUS_*` constants in `fuel/app/classes`. Without the check before the insert, a second row for the same lesson can be inserted next to an active draft. That fits case 3 (Zipan 13593, 15023: result 0 and result 1, same ticket and time, both status 1). It is **consistent with, not proven by**, the code: which request created each row is not known. Limit: the Zipan remote refs are from the last fetch (2025-10-16) and were not refreshed.

**What this means for the fix:**
- Counting each ticket once (§11.4) removes the double count for case 3 without deciding the draft question.
- Removing result 0 would match how the student portal counts lessons, but a lesson whose only row is a draft would stop counting (§11.6 query). In Bizmates that is a lesson the trainer saved as Draft and never finalized.
- The Zipan platform could add the same check as Bizmates. That is a platform change, outside the ASC batch.

### 11.8 Kuroda-san's estimate request (team Slack, 2026-12-09 12:30 PM; REF-01 §8)

His per-ticket totals match the attachment amounts: ASCI-29 8,778 + 9,240 = 18,018; ASCI-32 990 + 2,090 + 2,310 = 5,390; ASCI-33 (result 0 pair) 2,750 + 2,970 = 5,720. Sum 29,128.

**"Does fix 2 also cover fix 3?" Yes, for the cases found in prod.** In 13593 and 15023 the result 0 row and the result 1 row are on the **same ticket** (tickets 114896 and 126217 in his `eval_result_zipan_20261209.csv`). Counting each ticket once counts that lesson once, so no extra change is needed for fix 3.

Removing result 0 from the filter altogether is a different change: it would also stop counting lessons that have **only** a draft row (§11.6). It is not needed to fix the prod cases. Throy-san's check (why result 0 is counted) decides whether it is wanted.

Estimates for the business side (judgment, not yet reviewed with Throy-san / Cristoff-san; breakdown in §10.2 and §11.4):

| Fix | Tickets | Estimate |
|---|---|---|
| 1. No re-billing after the last charge has expired | ASCI-29 | about 2.5–3.5 days |
| 2. Count each ticket only once | ASCI-32, ASCI-33 | about 3–4 days |
| 3. Exclude duplicate result 0 rows | ASCI-33 | covered by fix 2 (no extra) |
| 1 + 2 in one change (shared DEV04 rerun and QA) | | about 4–5.5 days |

Each estimate includes the SQL change in 4 places (Final / Pre × Bizmates / Zipan), a DEV04 rerun with a before/after diff, and QA. Not included: Accounting's decisions (ASCI-29 later-row display; correcting months already sent) and any platform-side change (Zipan insert check).
