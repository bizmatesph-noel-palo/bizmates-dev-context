# REPORT-01: Code grounding of REPORT-00 (ASCI-29 to ASCI-33)

| | |
|---|---|
| **Document type** | Grounding register (read-only code check of another report) |
| **Date** | 2026-12-09 |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Status** | Done for code claims. Data and people claims listed in §4, not verified |
| **Checks** | `REPORT-00-monthly-plan-regression-tickets.md` (the initial report, 12-07, revised 12-09 through §11.7) |
| **Audience** | Lead, dev team (Throy-san, Cristoff-san), Kuroda-san (PM) |

REPORT-00 stays the initial report. This report checks each code claim in it against the code at pinned commits, records corrections, and lists what code cannot prove. No code, ticket, DB or config was changed.

## 0. Pinned refs and method

| Repo | Ref | Note |
|---|---|---|
| accounting_related_system_for_freee | `origin/main` `06d44a094dac552efbcc81888562826a113b5d9a` | All batch line numbers. Final file `app/Libs/MonthlyRateCalculationLogic.php` (1595 lines) |
| | `origin/feature/ASCA/ASCA-master` `454e0d9436d5bad15aa5f462ec5a71328fb36dde` | Branch diff only |
| | `origin/feature/ASCI/ASCI-master` `566cc6eb47a4c83520a7d9eb6c01ccbc31085702` | Branch diff only |
| ls-database-migrations | `HEAD` `696779d` (2026-11-05) | `trn_evaluation`, `log_monthly_rate_calculation` migrations |
| bizmates.jp | `master` `5c711a412c` (2026-09-09), working tree | Evaluation model and controllers |
| MBTI_backend | `main` `7f3f5574b` (2026-11-18), working tree | `TrnEvaluation` model and services |
| zipan | `origin/deployment/production` `cd983adb` (2026-12-02; fresh clone 2026-12-09) | Recloned by the Lead on 2026-12-09. The first check (before the reclone) used `42341b555` (commit of 2025-10-16; that copy was last fetched 2025-10-20) |

Method: `git show origin/main:<file>` then `sed -n` for line text; `git log -S` (pickaxe) and `git show <commit>` for history; `git diff --stat` for branches; `git grep` on the Zipan production ref; `grep` on working trees. Every row below was read from this output on 2026-12-09.

Verdicts: **Verified** = code says what REPORT-00 says. **Corrected** = REPORT-00 was wrong; the right value is given. **Partly** = right in substance, a detail is wrong or missing. **Not code** = needs data or a person (see §4).

## 1. Result

REPORT-00's code findings hold. Every mechanism it describes (evaluation-row counting, the last-charge flag staying on after the end month, carry-over from `remaining_before`, the missing contract-end guard on Branch B, result 0 = draft) matches the code.

Corrections:
1. **History, per-month upper bound (G-26).** Introduced by `d7b44a2b` (ASC-261, 2026-05-29), not ASC-287. `76832faa` (ASC-286/287, 2026-06-09) then changed the target-month bound from `+2 DAY` to `+1 DAY`. That change is why the ASC-157 comment is stale.
2. **History, lookahead expiry (G-27).** First added by `7c206c10` (ASC-246, 2026-05-20), not `ad8e1022`. `ad8e1022` reworked it.
3. **Zipan carry-over (G-45).** Zipan computes carry-over in a Zipan-only CTE, `AllMonthsWithCarryover` (1253-1288), with the same `LAG(remaining_before)` as Bizmates. REPORT-00 does not mention this CTE. It supports §6's note that the ASCI-29 mechanism can occur on Zipan.
4. **Zipan insert check (G-56).** REPORT-00 said Zipan has no check before the insert. It does (since 2018), but a draft (result 0) does not trigger it. Rechecked on a fresh clone (`cd983adb`, 2026-12-02). REPORT-00 §1 item 8 and §11.7 updated.
5. Already corrected inside REPORT-00 on 12-09, confirmed here: case 2906231 volume 8, not 7 (G-20); case 2782285 has an order number (G-21); `correctPrematureExpiry` date filter at line 270, not 266 (G-19); Pre file checked, not assumed (G-03).

## 2. Grounding register

### 2.1 Scope and branches (REPORT-00 §0, §1 item 6)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-01 | Branch heads as listed in §0 | `git rev-parse` gives the three hashes in §0 above | Verified |
| G-02 | Final file is 1595 lines | `wc -l` on `git show origin/main:...` | Verified |
| G-03 | Pre file has the same queries as Final | `diff` of `generateBizmatesQuery`: one trailing space in a comment (line 477); `generateZipanQuery`: identical. Pre writes `log_monthly_rate_calculation_pre` (Pre line 125) and calls `correctPrematureExpiry` (Pre 239-240) | Verified |
| G-04 | `execute()` inserts without deleting; no unique key on `(target_ym, charge_id)` | `execute()` 145-212 has inserts only; no delete/truncate in `MonthlyRateCalculationCommand` or the logic file (`git grep -i "delete\|truncate"`); ls-db `2026_02_13_143512_create_log_monthly_rate_calculation_table.php` has `id()` (20) and non-unique indexes (46-47) | Verified |
| G-05 | ASCA / ASCI did not change the monthly files | `git diff --stat origin/main origin/feature/ASCA/ASCA-master` and `... ASCI-master` for `MonthlyRateCalculationLogic.php`, `MonthlyRateCalculationPreLogic.php`, `ZipanUtil.php`: empty | Verified |

### 2.2 Bizmates pipeline (REPORT-00 §2)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-06 | CTE line ranges in the §2 table | CTE headers: `StudentProduct` 314, `ChargeData` 332, `EvaluationFilter` 372, `TicketMonths` 407, `MonthlyUsage` 464, `FilteredUsage` 516, `OrderedMonths` 604, `Grouped` 617, `LastChargeWithinOrder` 710, `GroupedWithOrderCheck` 721, `FinalResult` 754 | Partly: ranges right; the table leaves out `OrderedMonths` (604-615), which defines `rn` and `total_rows` |
| G-07 | `StudentProduct`: main products, `sp.status IN (0, 1)` | 327-328 | Verified |
| G-08 | `EvaluationFilter`: `ticket_type = 3`, `status IN (0, 1)`, `result IN (0,1,2,3,4)`, window start − 3 months to `LAST_DAY + 2 DAY` | 379-381, 388-389 | Verified |
| G-09 | Branch A (418-422) overlaps the window; Branch B (440-446) has no contract-end guard | 420-422: `ticket_type = 3`, `end_datetime >= start`, `start_datetime <= end`. 440-446: `start_datetime > end`, `sp.start_date <= LAST_DAY(start)`; `end_date` not filtered | Verified |
| G-10 | Recursion adds months while `month_start + 1 month < DATE(end_datetime)` | 461 | Verified |
| G-11 | `lessons_taken` is a `SUM` over every joined evaluation row; join on `ticket_id` and `student_id` | 486-497; `LEFT JOIN EvaluationFilter ef ON ef.ticket_id = tm.ticket_id AND ef.student_id = tm.student_id` 505-506 | Verified |
| G-12 | Target filter last; `total_rows` over all built rows; `rn = total_rows` | 865; 611-613; 644 | Verified |

### 2.3 ASCI-29 mechanism (REPORT-00 §1 item 1, §4, §10.1)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-13 | Last charge = `MAX(true_charge_id)` per (student, product, order_no), order charges only; flag uses `end month <= month_start` | 710-718 (order filter 717); flag 731-736; join 748-751 | Verified |
| G-14 | Flag 1 → `expired = remaining_before` | 781-782 | Verified |
| G-15 | Rows with a lesson are always kept | "Always show months with lesson activity", `OR mu.lessons_taken > 0`, 538-539 | Verified |
| G-16 | ASC-267 expulsion only when `lessons_taken = 0`; the ASC-211/234 expulsion also | ASC-267: 587-601 (`lessons_taken = 0` at 593). ASC-211/234/232/266 block: comment 559, `lessons_taken = 0` at 568 | Verified |
| G-17 | Carry-over is `LAG(remaining_before)`; `remaining_before` subtracts lessons only | 766-772; `GREATEST(V - running SUM(lessons_taken), 0)` 620-626 | Verified |
| G-18 | Price = `ROUND(paid_price / V × (taken + expired units))`; refund branch uses taken only | 808-831; refund branch 811-812; last-charge units 816-817 | Verified |
| G-19 | `correctPrematureExpiry` (256-292) only touches rows with `c.end_date >= next month's 1st` | Filter at **270** | Corrected in REPORT-00 (was 266) |
| G-20 | Case 2906231 fits V = 7 (12-07 text) | Kuroda-san's prod CSV: `total` 8 (`asci_prod_overrecognized_7charges.csv`); fits the formula with one June lesson | Corrected in REPORT-00 to V = 8 (data, not code) |
| G-21 | Case 2782285 is an order-NULL example (12-07 text) | ASCI-29 ticket gives order 10026728 | Corrected in REPORT-00 (ticket text, not code) |
| G-22 | Order-NULL expiry path uses `is_last_charge_month`, `charge_in_past`, `max_ticket_end_datetime < LAST_DAY + 2 DAY` | 783-789 (786 for the 2-day bound) | Verified |

### 2.4 History (REPORT-00 §3)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-23 | `status IN (0,1)` first in `0227a737` (ASC-164, 2026-04-15), replacing `status = 1 AND result IN (1,3)` | `git log -S"e.status IN (0,1)"`: `ad8e1022`, `d03da968`, `0227a737`. `git show 0227a737`: `-status = 1 / -result IN (1,3)` → `+status IN (0,1) / +result IN (0,1,3)`. Message: "[ASC-164] changed query based on ASC-149", no reason given | Verified |
| G-24 | `result` widened to 0-4 by `ad8e1022` (ASC-256, 2026-05-25) | `git log -S"e.result IN (0, 1, 2, 3, 4)"`: `ad8e1022` only | Verified |
| G-25 | Evaluation window `+2 DAY` from `ad8e1022`, labeled "FIX TC013", later "ASC-157" | `git show ad8e1022`: `-... AND DATE({$endDate})` → `+-- FIX TC013 ...` and `+AND DATE_ADD(LAST_DAY(...), INTERVAL 2 DAY)`; current comment says "FIX ASC-157" (382) | Verified |
| G-26 | Per-month upper bound from ASC-287 (`76832faa`) | `git log -S"Per-month upper bound"`: `d7b44a2b` (ASC-261, 2026-05-29), target month `LAST_DAY + 2 DAY`. `git show 76832faa`: target month `INTERVAL 2 DAY` → `INTERVAL 1 DAY` (2 places) | **Corrected:** introduced by ASC-261 `d7b44a2b`; ASC-286/287 `76832faa` (2026-06-09) set today's `+1 DAY` |
| G-27 | Lookahead expiry first in `ad8e1022` | `git show 7c206c10` (ASC-246, 2026-05-20) adds `om.max_ticket_end_datetime < DATE_ADD(LAST_DAY(om.month_start), INTERVAL 2 DAY)`; `ad8e1022` removes and re-adds it in a new structure; `1d9cb1d1` (ASC-301, 2026-06-19) "only fire on the last row" | **Corrected:** first `7c206c10`; reworked `ad8e1022`; restricted `1d9cb1d1` |
| G-28 | `LastChargeWithinOrder` from `1b66f448` (ASC-258, 2026-05-28) | `git log -S"LastChargeWithinOrder"`: `1b66f448` only | Verified |
| G-29 | ASC-267 expulsion `5303ca42` (2026-05-29); ASC-266 `e1ff9aac` (2026-05-30) | `git log -S"FIX ASC-267"`: `5303ca42`; commit titles match | Verified |
| G-30 | Expiry boundary 1 → 2 DAY by `5e159471` (ASC-296) | Title "Fix FinalResult expiry boundary changed from INTERVAL 1 DAY to INTERVAL 2 DAY"; comment 778-779 | Verified |
| G-31 | `charge_in_past` `<` → `<=` by `39423677` (ASC-296) | Title matches; line 352 | Verified |
| G-32 | Last change `bc13dc68` (2026-07-13); last 15 commits all ASC-2xx/3xx | `git log -15`: `bc13dc68` newest; all ASC-261…311 or merges of ASC branches | Verified |
| G-33 | ASC-157 comment (382-387) is stale | Comment: lessons on the 1st "attributed to the target month". Code 491-495: target month ends at `LAST_DAY + 1 DAY` (exclusive). Stale since `76832faa` (G-26) | Verified |

### 2.5 ASCI-31 / ASCI-32 platform side (REPORT-00 §5, §10.4)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-34 | `EVALUATION_STATUS_INACTIVE = 0`, `ACTIVE = 1`; revert sets status 0 | bizmates.jp `evaluationModel.php` 49-50; `getRevertEvaluationFindByTicketId` 2279-2286, `'status' => self::RESULT_LESSON_PENDING, // revert時に0にしている` at 2285 | Verified |
| G-35 | `invalidateDraftEvaluations` sets result-0 drafts to status 0 | 2990-3004 | Verified (REPORT-00 §0-§5 text cites 2988-3004; function body starts 2990) |
| G-36 | `ticketModel.php` emergency constants at 39-40, 50-51 | 39-40 `FREE_TICKET_STATUS_EMERGENCY_BY_STUDENT/ADMIN`; 50-51 `FREE_TICKET_REASON_STUDENT/ADMIN_EMERGENCY` | Verified |
| G-37 | ASCI-32 ticket 70236141 has two taught rows and one result 20 | Not in code. Source: ASCI-32 ticket and the June draft `DRAFT_TestCase036_Evaluation_Overcount.md` | Not code |

### 2.6 Zipan (REPORT-00 §6)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-38 | `generateZipanQuery` 875-1405; `EvaluationFilter` identical (937-950) | 875 function, 1405 end; 937 CTE header, 950 close | Verified |
| G-39 | Recursion stops at contract end | 1024-1025 (`<= DATE(tm.contract_end_date)`) | Verified |
| G-40 | Branch A 968-981; Branch B 989-1004 with no `end_date` guard | 989-1004 selects `sp.end_date AS contract_end_date` but does not filter on it | Verified |
| G-41 | No ASC-266/267 expulsions; ASC-232 rule 1107-1121 | ASC-266/267 comments only in the Bizmates part (544, 559, 564, 587); ASC-232 comment 1103, body 1107-1121 | Verified |
| G-42 | `MonthlyUsage` groups by `student_product_id`; windows by charge | `GROUP BY` 1071-1077 includes `sp.student_product_id`; `OrderedMonths` 1124-1135 partitions by `student_id, product_id, true_charge_id` | Verified |
| G-43 | `remaining_before` clamped with `GREATEST(..., 0)` | 1140-1146 | Verified |
| G-44 | `is_contract_expiry_month` (1203-1206) used in expiry (1312-1321); Zipan has `LastChargeWithinOrder` / `is_last_charge_in_order` (1213-1235) | Line text matches | Verified |
| G-45 | (not in REPORT-00) | Zipan-only CTE `AllMonthsWithCarryover` 1253-1288: `LAG(g.remaining_before)` 1281-1286 → `number_of_carried_over_lessons`; `FinalResult` starts 1290 | **New:** Zipan carry-over uses the same `LAG(remaining_before)` |

### 2.7 Fix analysis inputs (REPORT-00 §10, §11)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-46 | Kuroda-san's `check_evaluations.sql` uses the batch's filters | His SQL vs batch: product 309-311, `main_product` / `sp.status` 327-328, charge `status = 1` / `paid = 1` 367-368, evaluation 379-381. He leaves out the lesson-date window (stated in his file) | Verified (SQL text read, not rerun) |
| G-47 | Over-amounts total 29,128 JPY; each case 2 / 3 amount = one unit price | CSV: 8,778 + 9,240 + 990 + 2,090 + 2,310 + 2,750 + 2,970 = 29,128; e.g. 18,810 / 9 = 2,090 | Verified (arithmetic on his CSV) |
| G-48 | No automated tests on the query | `git ls-tree -r origin/main tests` with "monthly": enum, model and resource tests only | Verified |
| G-49 | Log table name and columns used in the SQL | Final line 125 `log_monthly_rate_calculation`; ls-db migration 20-40 (`id`, `target_ym` char(6), `charge_id`, counts, `paid_price`) | Verified |
| G-50 | Excess shows only when cumulative taken > V | From G-17 and G-18: booked units per charge = Σ taken + final expired, and expiry is `remaining_before` floored at 0 | Verified (derived from code; example 12658 from his evaluation CSV) |

### 2.8 Result 0 across repos (REPORT-00 §11.6, §11.7)

| ID | REPORT-00 claim | Evidence | Verdict |
|---|---|---|---|
| G-51 | ls-db: `result` comment `0=仮保存`, `status` `0=無効/1=有効` | `2025_07_03_055626_create_trn_evaluation_table.php` 19-20, 47. Comment lists 0,1,2,3,10,11,12,20,22; not 4 or 13 | Verified |
| G-52 | bizmates.jp: `RESULT_LESSON_PENDING = 0` draft | `evaluationModel.php` 24 (constants 21-50; negative-code comment 19-20); `$results` maps it to 'Draft' (107) | Verified |
| G-53 | bizmates.jp: Draft writes 0, Save writes 1; Save on a draft updates the same row; a check blocks a second active draft / taught row before insert | `api/evaluation.php` 130; 877 (draft → taught branch) then `updateEvaluation`; 603-622 check on `getEvaluationListByTeacherTimeTable` with the "A draft or finalized evaluation already exists" message | Verified. The check is app code, not a DB constraint (ls-db has no unique key). A race between two requests is possible in principle; not verified |
| G-54 | bizmates.jp: drafts set to status 0 on emergency / no-show / cancel | Callers: `api/admin.php` 259 (`_emergency`), `api/trainer.php` 1787 (`_noshow`), `api/student.php` 2051 and 2139 (`_cancel`) | Verified |
| G-55 | MBTI_backend: same constants; portal counts `result > 0` only | `TrnEvaluation.php` 193-218; `countFixedEvaluationExceptFreeTicket` 531-545 ("result=0(draft)は未評価扱いにする"); `StudentEvaluationService.php` 31; `invalidateDraftEvaluations` 804-809, called from `GraphQL/Mutations/Student/LessonCancel.php` 234 | Verified |
| G-56 | Zipan: same constant; same draft → taught update; no draft invalidation; insert check | Fresh clone, `cd983adb`: `evaluationModel.php` 14-15; `api/evaluation.php` 89, 709; no `invalidateDraftEvaluations` or `EVALUATION_STATUS_*` in `fuel/app/classes`. Insert check at evaluation.php 499-506: refuses only when the latest active row's result is non-empty and not 11; model 799-849 (`status = 1`, `ORDER BY id DESC LIMIT 1`, no lock). Same check on `42341b555`; added in `0f8967870` (2018-09-04) | **Corrected:** REPORT-00 first said "no check before the insert". There is a check, but a draft (result 0) does not trigger it. Fits 15023 (draft older), not 13593 (taught older). Cause of case 3 is **Not code** |

## 3. Corrections to carry into REPORT-00 (or the next revision)

| REPORT-00 place | Current text | Should say |
|---|---|---|
| §3 table, "Per-month upper bound" row | "ASC-287 (`76832faa`) ... 2026-06-09" | Introduced by `d7b44a2b` (ASC-261, 2026-05-29) with target month `LAST_DAY + 2 DAY`; `76832faa` (ASC-286/287, 2026-06-09) changed it to `+1 DAY` |
| §3 table, "Lookahead expiry" row | "`ad8e1022` ... 2026-05-25" | First `7c206c10` (ASC-246, 2026-05-20); reworked `ad8e1022`; restricted to last row `1d9cb1d1` |
| §2 table | No `OrderedMonths` row | Add `OrderedMonths` 604-615: `rn` and `total_rows` per charge |
| §6 bullet list | No carry-over line | Add: Zipan carry-over is `LAG(remaining_before)` in `AllMonthsWithCarryover` (1281-1286), same as Bizmates |
| §5, `invalidateDraftEvaluations` | "2988-3004" | 2990-3004 |

## 4. Not provable from code

These claims in REPORT-00 rest on data, the PM, or people. They are labeled in REPORT-00; listed here so none is mistaken for a code finding.

| Claim | Source | How to confirm |
|---|---|---|
| Old tickets are usable for 60 days after the contract | Kuroda-san (12-08), "app spec"; ASC-267 comment mentions "the 60-day ticket window" | Platform ticket validity code or spec (not traced) |
| Charge prices, volumes, ticket end dates for the ASCI-29 cases | Glenn-san's tickets; Kuroda-san's prod CSV | REPORT-00 §8.1 queries |
| 7 over-recognized charges, 29,128 JPY (Jun–Nov) | Kuroda-san's prod check (12-09) | His `check_evaluations.sql`; arithmetic checked (G-47) |
| ASCI-30 not in prod (likely DEV04 test data); ASCI-31 status 0 pattern not in prod | Kuroda-san (12-09) | Prod query on Zipan / Bizmates |
| Why status 0 and result 0 were added in ASC-149 | Not in commits (G-23) | Mark-san / Throy-san |
| Accounting's rule for counting ticket use | Redmine #11810 (Miyachi-san, 2026-06-19) | Read #11810 (no access here) |
| Case 3 rows come from the Zipan insert check not counting drafts | Fits 15023 (G-56); does not explain 13593 | `created_at` of the two rows and Zipan request logs for both charges |
| How many tickets have only a draft row | REPORT-00 §11.6 query | Run it on Bizmates and Zipan |
| Effort estimates (§10.2, §11.4) | Judgment, not grounding | Review with Throy-san / Cristoff-san |

## 5. Throy-san's findings (Slack 2026-12-09 1:47 PM; REF-01 §10) checked against the code

| Point | Claim | Evidence | Verdict |
|---|---|---|---|
| 1 | Before ASC-164 the query built rows from evaluations; the final query builds rows from tickets (`TicketMonths`) with a LEFT JOIN to evaluations | `0227a737^` has no `TicketMonths` (0 matches) and reads `FROM trn_evaluation e`; `0227a737` adds `FROM TicketMonths tm` (157, 190) and `LEFT JOIN EvaluationFilter ef` (194) | Verified |
| 1 | Result 0 was first used for placeholder rows in development; ASC-149 dev04 evidence and QA cases have only result 1 / status 1 | ASC-149 ticket and dev04 evidence, not code | Not code (from Throy-san) |
| 2 | Per-row counting existed before ASC-164, so case 2 is double-counted even with `status = 1 AND result IN (1,3)` | `0227a737^`: `e.status = 1`, `e.result IN (1,3)` (127-128) and `COUNT(*) AS lessons_taken` (157), one count per evaluation row | Verified |
| 2 | Since ASC-164 the filter also accepts result 0 and status 0, which adds case 3 | G-23 | Verified |
| 3 | Bizmates: the ticket is marked used only when the evaluation is submitted | bizmates.jp `api/evaluation.php`: `TICKET_STATUS_USED` set at 1080 ("チケットを消費する", consume the ticket, 1078) inside `if ($mode == self::MODE_SAVE)` (1042-1081); Draft does not reach it | Verified (Bizmates) |
| 3 | Bizmates: the draft row is updated to result 1 on submit; a check blocks a second row while a draft exists | G-53 | Verified |
| 3 | status 0 = reverted by admin, or a draft replaced by the final evaluation | Revert sets status 0 (G-34). Drafts are set to status 0 by `invalidateDraftEvaluations` on emergency / no-show / cancel (G-54). On a normal submit the draft row is **updated in place** to result 1, not replaced | Partly: "replaced by the final evaluation" fits no-show / emergency / cancel, not a normal taught submit |
| 3 | When a lesson really used the ticket, there is always a status 1 row | Data claim | Not code |
| 4 | Zipan has no check before adding a row, so both 13593 and 15023 are explained whichever row came first | Based on G-56 **before** the 12-09 recheck. Current code (`cd983adb`): there is a check (evaluation.php 499-506), but it blocks only a non-zero result, so a draft does not block a new row | **Corrected:** explains 15023 (draft first); for 13593 (taught first) the check should have blocked the draft, so it is not explained. "Doesn't invalidate drafts" is still correct |
| 5 | Ticket-once fixes cases 2 and 3 and a status 0 row next to a status 1 row | REPORT-00 §11.4 / §11.6 | Verified |
| 5 | Adding `e.status = 1` also stops counting a ticket whose only row is status 0 | Filter at 380; with ticket-once, a ticket with only status 0 rows would still count unless status is filtered | Verified (logic); effort "almost none" is judgment |
| 5 | Removing result 0: a draft-only lesson stops counting; if submitted after the month closes, next month's carried-over drops by one without the lesson showing as taken | The run rebuilds earlier months inside the 3-month window (389) before filtering to the target month (865); carried = `LAG(remaining_before)` (766-772). A late submit lowers the rebuilt month N `remaining_before`, so month N+1 carried drops by one while the month N row already sent shows it as not taken | Verified (derived from code) |

## 6. Afternoon thread (REF-01 §11–§14) checked against the code

| ID | Claim | Evidence | Verdict |
|---|---|---|---|
| H-01 | The three May charges (3064794, 3064745, 3065690) are the lookahead case, not the ASCI-29 trigger | `is_last_charge_in_order` needs `end month <= month_start` (731-736), so a June-ending charge cannot fire it in May. Lookahead branch of `is_ticket_expiry_month`: `end_date > LAST_DAY(month)` and `<= LAST_DAY + 2 DAY`, no later charge (current 688-697) | Verified (code). The charges' `end_date` / `order_no` are **Not code** |
| H-02 | June re-expires the same tickets | Carry = `LAG(remaining_before)` (766-772); `remaining_before` ignores expiry (620-626) | Verified |
| H-03 | Production code at the May CSV (6/18) and June batch (7/3) had neither ASC-301 nor ASC-311 | `git log origin/main --merges --first-parent`: `e47476ef` 2026-06-18 17:29 +0900, then `3a191e66` 2026-07-23 12:12 +0900. `1d9cb1d1` first reached `main` through `3a191e66` (ASC-master merges `12bc19c6` 06-22, `6a858e60` 06-26); `bc13dc68` through `780736ea` 07-14 → `5c0dd983` 07-21 → `3a191e66` | Verified for `main` merges. Deploy dates and "`main` = production" are **Not code** |
| H-04 | ASC-311 removed the ASC-301 gate | `git log -S"FIX ASC-301: Only fire on the last row"`: added `1d9cb1d1`, removed `bc13dc68`; current lookahead branch has no `om.rn = om.total_rows` | Verified |
| H-05 | `correctPrematureExpiry` does not fix earlier months | Filter `m.target_ym = $targetYm` (269); docblock "Scoped to current target_ym only — will not affect historical data" (250-251) | Verified |
| H-06 | Zipan 12658's extra unit is in May | Kuroda-san's / Throy-san's evaluation CSV: May 7 counted rows on 6 tickets; price = units × unit price (808-831) | Verified (data + formula) |
| H-07 | Fix 2 order: `status = 1`, then earliest per ticket | Design decision; filter at 380 | Not code (design to agree) |
| H-08 | Zipan blocks a draft saved after a final save | Current `cd983adb`: `api/evaluation.php` insert check 499-506 (blocks non-zero latest active result); update check 660-667 (`MODE_PRE && !empty($evaluation['result']) && empty($result)`, "確定後のDraft"); `git log -S'確定後のDraft'`: `0f8967870` (2018-09-04) | Verified |
| H-09 | No other Zipan path inserts a draft | `EvaluationModel::insertEvaluation(` callers: `api/admin.php` 258 (`'result' => $result`), `api/evaluation.php` 576, `api/student.php` 1310 (`RESULT_CANCELED_BY_TEACHER`) and 1385, `api/trainer.php` 1820 (`RESULT_NO_SHOW`). `api/student.php` 1385 and the admin `$result` source were not read in full | Partly: no draft insert found; two callers not fully read |
| H-10 | `evaluation.php` / `evaluationModel.php` unchanged since before the May–Jul lessons | Last commits on `origin/deployment/production`: `71a7a4338` 2026-01-28, `d521cb4b1` 2026-01-16, `01c9639a1` 2026-01-08 | Verified |
| H-11 | Throy-san: drafts after the taught row (12997, 13593) fit "no check" | Contradicted by H-08 | **Corrected:** the code we read blocks it; cause **Not code** (needs row timestamps / request logs) |
| H-12 | Throy-san: status 0 exists, so `e.status = 1` is needed | All listed status 0 tickets also have a status 1 row; ticket-once counts them once. `status = 1` matters only for status-0-only tickets | Partly: agreed in the design, but ticket-once already covers the listed cases |
| H-13 | 3073269: CSV counts 15, query counts 16 | Batch reads `trn_evaluation` at run time; window 388-389; per-month bound 491-495 | Not code (needs lesson dates and row timestamps) |
| H-14 | 12997 was known in June | `20260618-data-adjustments-2/REPORT_01_Detailed_Analysis.md` line 25 (Category B "Over-count (TBA)", 3033180 and 12997) and 204 onward | Verified (repo doc) |

