# REPORT-02: Follow-up and corrections (ASCI-29 to ASCI-33)

| | |
|---|---|
| **Document type** | Investigation report (follow-up, read-only code check) |
| **Date** | 2026-12-09 |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Status** | Draft. Code findings checked; data claims marked |
| **Follows** | `REPORT-00-monthly-plan-regression-tickets.md` (initial analysis) and `REPORT-01-code-grounding.md` (claim-by-claim code check), as published to Confluence on 2026-12-09 |
| **Sources** | Team Slack 2026-12-09 1:32–3:29 PM (verbatim in `REF-01-Slack-Glenn-Kuroda-20261207-08.md` §9–§14) |
| **Audience** | Kuroda-san (PM), Patrick-san (SDM), Throy-san, Glenn-san, Mark-san |

**Where this report differs from REPORT-00 or REPORT-01, this report is correct.** No code, ticket, DB or config was changed.

## 0. Refs

| Repo | Ref |
|---|---|
| accounting_related_system_for_freee | `origin/main` `06d44a09` (batch: `app/Libs/MonthlyRateCalculationLogic.php`; line numbers below are this file unless stated) |
| zipan | `origin/deployment/production` `cd983adb` (2026-12-02), fresh clone by the Lead on 2026-12-09 |
| bizmates.jp | `master` `5c711a412c` (working tree) |

## 1. Summary

1. **Fix 2 design is decided:** count each ticket once, add `e.status = 1`, keep result 0, and count a two-month ticket in the month of its first lesson. The estimate stays **about 6 days** for fixes 1–3 in one change.
2. **Corrections to REPORT-00/01** are in §2. The main one: Zipan **does** check before inserting an evaluation row, but the check ignores drafts (REPORT-00/01 said "no check").
3. **New May cases (3064794, 3064745, 3065690)** are the early (lookahead) expiry that ASC-301 / ASC-311 targeted. The wrong rows are the **May** rows (14,850 JPY each); June's expiry is correct (§4.4). Both fixes reached `main` only on **7/23**, after the May CSV (6/18) and the June batch (7/3). The batch does not correct past months.
4. **Throy-san's data** confirms all five ASCI-33 charges and the ASCI-31 status 0 rows. Fix 2 covers every case. The Zipan rows with a draft saved after the taught row (12997, 13593) are **not explained by the current code**.
5. **A release this month after 12/17:** the team can start this week if approved (10 working days to 12/23), but the release date, the code-freeze rule after 12/18 and whether the 1/1 batch needs the fix are still to confirm (§7).

## 2. Corrections to REPORT-00 and REPORT-01

| # | Where | Published text (in substance) | Correct |
|---|---|---|---|
| C-1 | REPORT-00 §1 item 8, §11.7; REPORT-01 G-56 | Zipan has no check before adding an evaluation row and no draft invalidation | Zipan checks before inserting (`api/evaluation.php` 499-506) and refuses a draft after a final save on update (660-667). The insert check reads only the latest active row and refuses only when its result is **non-zero** (`!empty($evaluation_info['result'])`), so **an existing draft does not block a second row**. No draft invalidation: still correct. See §5 |
| C-2 | REPORT-00 §11.7; REPORT-01 §0, G-56, §4 | Zipan code "from Oct 2025" / "2025-10-16 fetch" | 2025-10-16 was the newest production commit in the old local copy, which was last fetched 2025-10-20. All Zipan claims here use a fresh clone (`cd983adb`, 2026-12-02) |
| C-3 | REPORT-00 §3a, §10.4, §11.5 | Redmine #11810 asked Accounting how to count ticket use | It was an investigation request from Miyachi-san to **DevOps**, closed without an Accounting decision (Kuroda-san, 2:18 PM). Kuroda-san is asking Accounting now |
| C-4 | REPORT-00 §11.2 | Zipan 12658: double count in May, excess "shows in June" | The extra unit is **booked in the May row** (7 units for 6 lessons). June (9 units for 9 lessons) is correct and only makes the excess visible (Kuroda-san, 2:53 PM; §6) |
| C-5 | REPORT-00 §3 table | Per-month upper bound from ASC-287 (`76832faa`) | Added by `d7b44a2b` (ASC-261, 2026-05-29) with `LAST_DAY + 2 DAY` for the target month; `76832faa` (ASC-286/287, 2026-06-09) changed it to `+1 DAY` (REPORT-01 G-26) |
| C-6 | REPORT-00 §3 table | Lookahead expiry first in `ad8e1022` | First in `7c206c10` (ASC-246, 2026-05-20); reworked in `ad8e1022`; ASC-301 gate `1d9cb1d1`, removed again by ASC-311 `bc13dc68` (REPORT-01 G-27; §4 below) |
| C-7 | REPORT-00 §2, §6 | No `OrderedMonths` row; no Zipan carry-over CTE | `OrderedMonths` (604-615) holds `rn` / `total_rows`. Zipan carry-over is `LAG(remaining_before)` in `AllMonthsWithCarryover` (1281-1286), same as Bizmates (REPORT-01 G-06, G-45) |

## 3. Decisions (2026-12-09)

| Item | Decision | Source |
|---|---|---|
| Fix 2 | Count each ticket once; add `e.status = 1`; keep result 0; a ticket with counted lessons in two months counts in the month of the **first** lesson | Kuroda-san 2:18 PM; Throy-san 3:23 PM |
| Order inside fix 2 (proposal) | Apply `e.status = 1` in `EvaluationFilter` first (filter at 380), then keep the earliest remaining row per ticket. A reverted (status 0) row then never decides the month | Lead proposal, to agree with Throy-san |
| Estimate | About **6 days** for fixes 1–3 in one change (5.5 + 0.5 buffer). Fix 3 is covered by fix 2. `e.status = 1` is one condition in the same filter. Excluded: correcting months already sent; removing result 0 | Lead, Patrick-san |
| Accounting questions | Kuroda-san asks: (1) ASCI-29 later row: taken 1 at 0 JPY, or not output; (2) correct months already sent; (3) "one ticket = one lesson" | Kuroda-san 2:18 PM |

### 3a. Accounting decisions (Kuroda-san, 6:01 PM; REF-01 §18)

| Item | Decision | What it means for the change |
|---|---|---|
| Fix 2 | Count a ticket once, in the month of its first lesson: OK | As designed (§3) |
| Fix 1 (ASCI-29) | After the old charge's remaining tickets expired in its last month, **output no row** for it in later months (no "taken 1 / 0 JPY" row) | Drop those rows in the final `SELECT` (after the window functions), not in `FilteredUsage`, so `rn` / `total_rows` (611-613, 644) stay as they are |
| Past months (May–Nov) | Accounting corrects the books on their side. After the fix, rerun the fixed batch for May–Nov so Kuroda-san can send the final differences per charge and month | Rerun on DEV04 or a production copy, not production (§6a: the Final batch only inserts). Compare with the booked rows, treating the 11 DEVOPS-6115 rows as manually corrected |
| Release | Within December if possible | §7a plan |
| Priority | This fix comes before ASCH | ASCH release moves to January |
| 7/3 edits | Made by Wu-san under DEVOPS-6115; freee should hold the edited values; no need to check `log_sum_calculation` | §6b Q1 closed |

## 4. May cases: Bizmates 3064794, 3064745, 3065690

Kuroda-san's data (2:53 PM): product 29; May expired 15; June carried 15 and expired 15 again; 14,850 JPY each.

### 4.1 Mechanism: lookahead expiry plus the carry-over gap, not the ASCI-29 trigger

| Step | Code | Effect |
|---|---|---|
| ASCI-29 trigger cannot fire in May | `is_last_charge_in_order` needs `DATE_FORMAT(end_date) <= month_start` (731-736) | For a June-ending charge it is 0 in May |
| Lookahead fires in May | `is_ticket_expiry_month`, lookahead branch (683-697): `end_date > LAST_DAY(month)` and `end_date <= LAST_DAY(month) + 2 DAY`, and no later charge for the same student, product and order (`<=>` on `order_no`) | Contract ending June 1 or 2 → May `expired = remaining_before` = 15 (781-792) |
| June carries again | `LAG(remaining_before)` (766-772); `remaining_before` does not subtract expiry (620-626) | June carried 15, then end-month expiry fires again |

Needs data: `trn_charge.end_date` (expected 6/1 or 6/2), `order_no`, and no later charge, for the three charges.

### 4.2 Which code ran

From `git log origin/main --merges --first-parent` (assumes `main` is what production runs; deploy dates not checked):

| Merge to `main` | Date (JST) | Contains |
|---|---|---|
| `e47476ef` | 2026-06-18 17:29 | Code before ASC-301 |
| `3a191e66` | 2026-07-23 12:12 | ASC-301 (`1d9cb1d1`, commit 06-19) and ASC-311 (`bc13dc68`, commit 07-13) |

- ASC-301 added an `om.rn = om.total_rows` gate to the lookahead branch. ASC-311 removed it and added `correctPrematureExpiry()` (256-292) instead (`git log -S"FIX ASC-301: Only fire on the last row"`: added `1d9cb1d1`, removed `bc13dc68`). The current lookahead branch has no `rn` gate.
- The May CSV (6/18) and the June batch (7/3) ran before 7/23, so with neither fix. The date that matters is the 7/23 merge, not the 7/13 commit.

### 4.3 Were they corrected afterwards?

Not by the batch:
- `correctPrematureExpiry` changes only rows of the run's own month (`->where('m.target_ym', '=', $targetYm)`, 269; docblock "Scoped to current target_ym only — will not affect historical data", 250-251).
- `execute()` only inserts (145-212).
- So the May rows stay as booked unless the May batch was rerun on code from 7/23 or later, or the data was fixed by hand. Data check: `log_monthly_rate_calculation` rows for `target_ym = '202605'` and these charge IDs (count, `created_at`), and the batch log line `[POST-FIX ASC-311]` for 202605.
- The three charges do not appear in the June data-adjustment reports in this repo (`20260608-data-adjustments`, `20260618-data-adjustments-2`).

For runs from 7/23 on, the early-expiry month is corrected after insert, so the pattern should not repeat. Fix 1 (keyed on `is_last_charge_in_order`) does not cover this case and does not need to. Correcting May belongs to Accounting's "correct past months" decision.


### 4.4 Data answers (Kuroda-san, 2026-12-10 9:26 AM; REF-01 §20)

- End dates (student product and charge are the same): 3064794 5/2–6/1, 3064745 5/2–6/1, 3065690 5/3–6/2. This confirms the day 1–2 lookahead case in §4.1.
- **The excess is in the May rows** (14,850 JPY each); the June rows are correct. Read against the code: May expired all 15 tickets early (lookahead), so May booked the full price; June then carried and expired them as the end month, which is the correct month. The wrong row is May's. This narrows §1 item 3 and the "June carries again" wording in §4.1: June's expiry is the correct one.
- The May rows were created on 6/18 and **never updated**, so no rerun or hand fix happened (§4.3 answered).
- Because the charge and student product end dates are the same (6/1, 6/2), the current ASC-311 filter (`c.end_date >= next month's 1st`, line 270) would catch these rows in a run on current code. Unlike the §6c overhang, there is no end-date mismatch here.

## 5. Zipan insert check (replaces REPORT-00 §11.7 Zipan paragraph and REPORT-01 G-56)

Fresh clone, `origin/deployment/production` `cd983adb`:

| What | Where | Behavior |
|---|---|---|
| Draft / Save write | `api/evaluation.php` 89 | Save writes result 1, Draft writes result 0 |
| Insert check | `api/evaluation.php` 499-506; `evaluationModel.php` `getEvaluationByStudentBook` 799-849 | Reads the latest row with `status = 1` for the booking (`ORDER BY id DESC LIMIT 1`; called without `$update`, so no lock). Refuses only `if(!empty($evaluation_info['result']) && result != RESULT_CANCELED_BY_TEACHER)`. In PHP `empty(0)` is true, so **a draft does not block a new row** |
| Update check | `api/evaluation.php` 660-667 | Refuses a draft after a final save: `MODE_PRE && !empty($evaluation['result']) && empty($result)`, comment "確定後のDraft" ("draft after final save") |
| Draft → taught | `api/evaluation.php` 709 | Saving an existing draft updates it to result 1 |
| Draft invalidation | none | No `invalidateDraftEvaluations`, no `EVALUATION_STATUS_*` in `fuel/app/classes` |
| Other insert paths | `EvaluationModel::insertEvaluation(` | `api/admin.php` 258 (`'result' => $result`), `api/student.php` 1310 (`RESULT_CANCELED_BY_TEACHER`) and 1385, `api/trainer.php` 1820 (`RESULT_NO_SHOW`). No draft insert found; `api/student.php` 1385 and the admin `$result` source not read in full |
| History | `git log -S` | Both checks date from `0f8967870` (2018-09-04). `evaluation.php` / `evaluationModel.php` last changed 2026-01-28 (`71a7a4338`), before the May–Jul lessons |

Against the cases:

| Charge | Row order (data) | Explained by the code? |
|---|---|---|
| 15023 | Draft (50380) before taught (50386) | **Yes:** the draft did not block the taught row |
| 13593 | Taught (44610) created before draft (44611), but its final save came later (14:44) | **Likely yes** (updated 12-10): the earlier row was probably still a draft |
| 12997 | Taught (41934) created 23:00, two drafts 23:01, final save 00:00 | **Likely yes** (updated 12-10): same reading |

**Updated 2026-12-10 (Kuroda-san's timestamps, REF-01 §20):**

| Charge | "Taught" row | Draft rows | Reading |
|---|---|---|---|
| 12997 (ticket 111395) | 41934 created 5/9 23:00, updated 5/10 00:00 | 41935, 41936 created 5/9 23:01 | Drafts inserted before 41934's last update |
| 13593 (ticket 114896) | 44610 created 7/18 14:33, updated 14:44 | 44611 created 14:33 | Draft inserted before 44610's last update |

The taught rows were created and then updated once more, which fits Draft first, then the final save updating the same row to result 1 (`api/evaluation.php` 709). If 41934 / 44610 were still drafts (result 0) when the second rows were inserted, the insert check (499-506) treats `empty(0)` as "no result" and lets the insert through. So the same gap explains **all three** case 3 charges (15023, 12997, 13593). Not proven: the rows' result values at insert time are not stored. Fix 2 removes the double count either way. The platform-side change (the Zipan insert check should also refuse when an active draft exists, as Bizmates does) is a separate Zipan item.

For comparison, Bizmates refuses a new row when an active draft **or** taught row exists for the same student and teacher time slot (`api/evaluation.php` 603-622) and sets drafts to status 0 on emergency, no-show and cancel.

## 6. Throy-san's Metabase results (3:23 PM) and Kuroda-san's checks (2:53, 3:29 PM)

| Charge | Pattern (data from Throy-san / Kuroda-san) | Over-amount | Fixed by fix 2 |
|---|---|---|---|
| Zipan 11569 (Jan) | Ticket 100510: two taught lessons (1/29, 1/31) | — | Yes |
| Zipan 12114 (Jan) | Ticket 104167: reverted no-show (status 0) + new no-show (status 1), same booking | — | Yes |
| Zipan 12997 (May) | Ticket 111395: taught + two drafts 1 minute later; May CSV carried 4, taken 6 on a 5-ticket plan | 5,500 JPY (2 × 2,750) | Yes |
| Zipan 12658 (May) | Ticket 109378: two taught lessons (5/22, 5/25); extra unit in the May row | 2,090 JPY | Yes |
| Bizmates 2784950 (Jan) | Ticket 65146380: reverted no-show (status 0) + taught | — | Yes |
| Bizmates 2889463 (Feb) | Ticket 67354992: reverted taught (status 0) + emergency + taught | — | Yes |
| Bizmates 3073269 (Jun) | Ticket 71089223: reverted taught (status 0) + emergency + taught; 16 rows counted now, CSV counted 15 | none (14,850 = plan price) | Yes |
| All 5 ASCI-33 charges | No duplicate main `trn_student_product` rows | — | Cause ruled out |

Code notes:
- **Status 0 and `e.status = 1`.** Every status 0 ticket above also has a status 1 row, so counting each ticket once already counts it once. `e.status = 1` matters for a ticket whose only counted rows are status 0. It is in the agreed design.
- **3073269, 15 vs 16.** The batch reads `trn_evaluation` as it is at run time, with the window at 388-389 and the per-month bound at 491-495. The 16th row is either outside the bounds of the runs that made May and June, or was added or changed (revert, emergency) after the June batch (7/3). Code cannot tell which. Needs lesson dates and `created_at` / `updated_at` (Kuroda-san asked Throy-san).
- **12997 was known in June:** `20260618-data-adjustments-2/REPORT_01_Detailed_Analysis.md` lists it with 3033180 as Category B "Over-count (TBA)", pending.
- Kuroda-san's totals are being updated (12997 now 5,500 JPY; months before May still being checked). This report does not restate a total.

### 6a. 3073269 June row edited on 7/3 (Kuroda-san 5:05 PM, Throy-san 5:26 PM; REF-01 §16)

Data (Kuroda-san / Throy-san): the June Pre row (7/1 06:04) has taken 8, 7,920 JPY. The Final June row (id 4221) was created 7/3 00:02:00 and updated 00:10:29 to taken 7, 6,930 JPY. On 7/3, 9 Bizmates June rows were updated between 00:10 and 00:16 and 2 Zipan June rows at 00:22. Evaluation data unchanged since 6/9.

Code check (`main` at the 7/3 run = `e47476ef`, merged 2026-06-18):
- **No update step in the batch then (Verified).** `correctPrematureExpiry` is not in `e47476ef` (0 matches); it reached `main` only on 7/23 (`3a191e66`). No other app code on `e47476ef` writes to `log_monthly_rate_calculation`: the model and `LogDailyRateCalculation` only read it (`LogDailyRateCalculation.php` 90-95, 185-190); `DataCorrectionLogic` updates balance and daily-rate tables, not the monthly table; `ClearCalculationLogsCommand` deletes. So the 7/3 updates were made **outside the application code**. Who made them, and why, is **not code** and is not recorded in dev-context (no note found for 7/3).
- **ASC-311 date.** Throy-san wrote "ASC-311 deployed on 7/13". 7/13 is the commit date (`bc13dc68`); it reached `main` on **7/23**. Deploy date not checked.
- **Context.** The premature-expiry analysis that led to ASC-311 is in `20260623-check-lookahead-condition/` (REPORT_00–05, 6/23–7/13). A manual fix of June rows before ASC-311 reached `main` would fit that timing. Not confirmed.

**Rerun of May–Nov (Kuroda-san's plan):**
- The Final batch only inserts and never deletes earlier rows for the same month (`execute()` 145-212; no unique key on `(target_ym, charge_id)`, REPORT-01 G-04). **Rerunning on production would add a second set of rows** for each month unless the old rows are removed first.
- `ClearCalculationLogsCommand` deletes by `created_at >= $date` across all log tables (`20260701-pre-delete-scope/REPORT_00_Pre_Delete_Scope_Investigation.md` line 73), so it is not a per-month tool for this.
- So the comparison rerun should run on **DEV04 or a production copy**, not on production. Its result should be compared with the 11 rows edited on 7/3, as Throy-san says.

### 6b. Who edited the June rows, and what freee holds (REF-01 §17)

**Who:** Sizhe-san (JP data / ops), under **DEVOPS-6115** "Fix problematic log_monthly_rate_calculation records before SendJournalsDataCommand" (Done; read from Jira 12-09). Her plan for 7/3: disable the July `send.sh` cron; run `MonthlyRateCalculationCommand` 00:00–00:15; run the SQL plan 00:15–00:30; then run `SendJournalsDataCommand` 00:30–02:15. The SQL was prepared from `log_monthly_rate_calculation_pre`. Her comment names 3073269's ticket: "ticket_id = 71089223 was counted twice within June while trn_evaluation.id = 29585402's status = 0. okay to update `number_of_lessons_taken` from 8 to 7". So the booked 7 is that correction.

Also from DEVOPS-6115:
- The three batch bugs were already known in July: early expiry, "1 ticket used to take 2 lessons", and result 0 counted as taken.
- Zipan 12658 (May double count) was **not** fixed: "target_ym = 202605 has been recorded to freee so we cannot update it". This matches Kuroda-san's May finding.
- Planned counts (20 Bizmates pre rows, 2 Zipan) differ from the 11 rows updated (9 + 2). The SQL files were not read.

**Q1. Does freee hold the pre-edit or post-edit amounts?** From the code, freee is built from `log_sum_calculation`, and `log_sum_calculation` is built **inside `SendJournalsDataCommand`** from the monthly rows:
- `SendJournalsDataLogic::execute()` calls `CommonUtil::createDailyRateCalculation()` (on `e47476ef`, SendJournalsDataLogic around 108; Zipan `ZipanUtil::createDailyRateCalculation()`).
- `createDailyRateCalculation()` reads daily rows plus `log_monthly_rate_calculation` for the month (`LogDailyRateCalculation.php` 90-95) and writes `LogSumCalculation::create(...)` (`CommonUtil.php` 526, 561).
- `sendFreeeJournals2()` then reads `LogSumCalculation::getLogSumCalculationForTargetYm()` (SendJournalsDataLogic 220) and sends (526-557).
- So if `SendJournalsDataCommand` ran **after** the SQL plan, as DEVOPS-6115 planned, `log_sum_calculation` and freee hold the **post-edit** amounts (6,930 JPY for 3073269), the same as the CSV.
- Data to confirm: `created_at` of the 202606 `log_sum_calculation` rows (expected after 00:23 on 7/3) and `log_send_journals_history` for June.

**Q2. July (5 rows) and September (4 rows): updated_at 1 second after created_at.** This fits the ASC-311 correction:
- From 7/23, `execute()` calls `correctPrematureExpiry()` for Bizmates and Zipan right after the insert, in the same transaction (main 213-219).
- It updates the affected rows of that `target_ym`. `updated_at` is `useCurrentOnUpdate()` (ls-db migration line 40), so the database sets it at that moment.
- Both runs (July data in early August, September data in early October) were after the 7/23 merge.
- Data to confirm: the batch log line `[POST-FIX ASC-311] ... Corrected N row(s) for target_ym=202607 / 202609`, and that the rows match its filter (`c.end_date` on or after the next month's 1st; now `expired = 0`).

**Impact on the rerun and on fix 2:** the rows DEVOPS-6115 corrected by hand are the rows the fixed batch should now produce directly (3073269: 7). Before using a rerun to restate amounts, compare it with the booked rows, which already include these edits. The rerun must not run on production (§6a).

### 6c. ASCI-30 and the one-day end-date overhang (Glenn-san 6:11 PM, Kuroda-san 6:30 PM; REF-01 §19)

**ASCI-30 closed (Kuroda-san):** in production both students renewed (3815: 14333 → 14677 → 15020; 4556: 14334 → 14678 → 15021). The DEV04 October rows come from missing PayPal renewals in DEV04. Production CSVs for May–Nov have no Zipan "expired, then carried and expired again" case.

**Q1. With the overhang and no later charge, does the batch expire twice? Yes (Zipan query, `origin/main` `06d44a09`).** Glenn-san's shape: charge 9/1–9/30 (`trn_charge.end_date` 9/30); student product `end_date` 10/1 (`expire_date` 9/30); no October charge.

| Step | Code | Effect |
|---|---|---|
| The query uses the **student product** end date | `StudentProduct` selects `sp.end_date` (887-904); `om.end_date` and `contract_end_date` come from it | `end_date` = 10/1 |
| October row is created | Recursion: `month_start + 1 month <= DATE(contract_end_date)` (1024-1025). ASC-264 changed `<` to `<=` on purpose: "charges ending on the 1st of a month produce a row for that month" so the remaining tickets are expired there (comment above 1022) | 9/1 → 10/1 <= 10/1, so an October row exists (if a ticket is still valid after 10/1) |
| September expires early | Lookahead branch of `is_ticket_expiry_month` (Zipan, 1187-1197): `om.end_date > LAST_DAY(Sep)` and `<= LAST_DAY(Sep) + 2 DAY`, no later charge | 10/1 is inside the 2-day horizon → September `expired = remaining_before` |
| ASC-311 does **not** undo it | `correctPrematureExpiry` filters on `trn_charge.end_date`: `->where('c.end_date', '>=', $firstDayNextMonth)` (270) | `trn_charge.end_date` 9/30 < 10/1 → not corrected |
| October expires again | Carry `LAG(remaining_before)` (1281-1286); `is_contract_expiry_month` = end month (October) (1203-1206), used in expiry (1312-1321) | Same tickets expired and priced a second time |

So the two parts of the batch read **different end dates**: the lookahead and the October row use the student product's 10/1, while ASC-311 uses the charge's 9/30. Without the overhang (`sp.end_date` 9/30) there is no October row (10/1 <= 9/30 is false) and no lookahead in September, so the tickets expire once. The Bizmates query has the same split (lookahead on `om.end_date` from `sp.end_date`, ASC-311 on `c.end_date`); whether Bizmates student products have the overhang was not checked.

**Q2. Is the overhang intended?** Not answerable from the batch code. The batch already expects end dates on the 1st (ASC-264 comment). Where Zipan sets `trn_student_product.end_date` for PayPal recurring charges was not found: the one Zipan commit in the window that mentions PayPal (`230843af3`, 2026-07-22, "fix paypal issues on plan change", `controller/api/students/plan.php`) does not change student-product end dates. Glenn-san's data is from DEV04; whether production has the overhang was not checked. Owner: Zipan platform side.

**Q3. Kuroda-san's 7-day booking case** (contract ends 11/30; on 11/28 the student books 12/3 on the November ticket):
- **Without the overhang** (`sp.end_date` 11/30): Branch A dates a ticket's row from the ticket's own start month (`DATE_FORMAT(t.start_datetime)` at 972; Branch A 967-981), and recursion stops at 11/30 (12/1 <= 11/30 is false). So there is **no December row** and the 12/3 lesson is not counted again. Matches Kuroda-san.
- **With the overhang** (`sp.end_date` 12/1), no later charge: the same chain as Q1. November expires early (lookahead, not undone by ASC-311); a December row exists (12/1 <= 12/1); the 12/3 lesson counts as taken in December; December carries and expires again. **Double billing, as Kuroda-san suspects.**
- **With the overhang and a later charge** (renewal): no lookahead in November (a later charge exists); the December row expires the old charge's remaining once. Timing moves to December, but nothing is billed twice. This is the production case for 14333 / 14334.

**Current fix or separate ticket?** Recommendation: **separate ticket.**
- It needs the overhang **and** no later charge (a cancellation). Production May–Nov shows no case (Kuroda-san).
- The clean fix is in the ASC-311 area: make the early-expiry correction use the same end date as the lookahead (`trn_student_product.end_date`), or stop the lookahead when the next-month row exists. Either one changes ASC-311 behavior for every charge and needs its own test cases. Adding it now puts the December release at risk.
- Fix 1 does not cover it: fix 1 is keyed on `is_last_charge_in_order`, which needs an order number. Zipan PayPal recurring charges likely have none (not checked).
- Before deciding, check in production: Zipan (and Bizmates) student products whose `end_date` is one day after `trn_charge.end_date`, by month, and how many of them have no later charge.

## 7. Release this month after 12/17 (Kuroda-san, 1:36 PM)

Revised 2026-12-09 with the Lead's corrections.

- **Working days:** the team can work 12/10–12/11, 12/14–12/18 and 12/21–12/23 (10 days). After 12/23, people may already be on holiday, so work after that date is hard to staff.
- **Start:** if the business side approves, the team can start this week. The 12/17 release cannot be met, so the release date has to be decided.
- **Code freeze from 12/18:** whether a release after 12/18 is allowed is **not known**. To ask and confirm first.
- **1/1 batch:** to decide whether the 1/1 Pre batch needs the fix (and so whether the release must be before 1/1).
- **JP side:** JP holidays and Accounting availability at year-end are not recorded.
- **ASCA B2B:** the B2B requirements and grounding register name allocation code only (`BundleDetectionService`, `CipBundlePairing`, refund resolvers), not the monthly batch, so file overlap looks small. The B2B design (G2) is not written yet. The impact is people and time: B2B G1 / G2 does not move while the team works on this fix, and the B2B target (week of 1/11) needs a recheck. QA (Glenn-san) would run alongside ASCH.

### 7a. Target: release by 12/21 (thread 4:48–5:12 PM, REF-01 §15)

Kuroda-san: postpone the ASCH release to January (by end of January 2027, if the business side approves) and fix the ASCI bugs first. If implementation and testing finish by **12/21**, he will ask the business side to release on 12/21 at the latest, which he calls "the day of code freeze". Patrick-san will ask Soli-san whether a release on the freeze day is allowed.

- **Freeze date to confirm:** the master timeline says "code freeze from 12/18" (11-25 snapshot); Kuroda-san says 12/21. Not resolved here.
- **No DB change:** both fixes change only the query text in `MonthlyRateCalculationLogic.php` and `MonthlyRateCalculationPreLogic.php` (Bizmates and Zipan queries in each). No migration and no ls-db change.
- **Data on DEV04:** needed for QA. Each case needs a specific evaluation shape: two taught rows on one ticket; a draft and a taught row on one ticket; a status 0 row next to a status 1 row; a last charge with a lesson after the contract end. Glenn-san's ASCI-31 cases come from the August production copy, so some may already be on DEV04; which ones is not checked. DEV04 has not been re-synced since 11-13.
- **Same files for both fixes:** fix 1 changes `GroupedWithOrderCheck` / `FinalResult`; fix 2 changes `EvaluationFilter` / `MonthlyUsage`. Split the work by part of the query, on one branch, not by file.

Possible plan with three devs (PH working days; judgment, not agreed):

| Day | Work |
|---|---|
| 12/10 Thu | Dev 1: fix 1 in the Final file (Bizmates + Zipan). Dev 2: fix 2 in the Final file (Bizmates + Zipan). Dev 3: DEV04 test data and the before/after diff query. Needs Accounting's answer on the ASCI-29 later row (taken 1 at 0 JPY, or not output) |
| 12/11 Fri | Copy both changes into the Pre file; cross-review; one branch; deploy to DEV04 |
| 12/14 Mon | DEV04 rerun 202605–202611 (Bizmates and Zipan); per-charge before/after diff; timing check |
| 12/15–12/17 | QA (Glenn-san; his estimate pending) |
| 12/18 Fri | Fix round if needed; QA sign-off; release plan |
| 12/21 Mon | Release, if allowed on the freeze day |

Risks: the ASCA / ASCI release (12/14–12/17) uses the same people and DEV04 in the same week; QA time is Glenn-san's to estimate; Accounting's ASCI-29 answer is needed by 12/10 because it changes the fix 1 output.

## 8. Open

| # | Item | Owner |
|---|---|---|
| 1 | ~~Accounting decisions~~ Answered 6:01 PM (§3a) | Done |
| 2 | ~~End dates of 3064794 / 3064745 / 3065690; May rerun or hand fix~~ Answered 12-10 (§4.4): 6/1, 6/1, 6/2; May rows never updated | Done |
| 3 | ~~Evaluation row timestamps for 12997, 13593~~ Answered 12-10 (§5): drafts inserted before the final save | Done |
| 4 | ~~3073269: why the CSV counted 15~~ Answered: the June row was corrected by hand from 8 to 7 under DEVOPS-6115 (§6b) | Done |
| 5 | Order inside fix 2 (`status = 1` first, then earliest per ticket) | Lead + Throy-san |
| 6 | December release: biz approval; whether a release after 12/18 is allowed; release date; whether the 1/1 batch needs the fix | Kuroda-san / Lead |
| 7 | Months before May (totals may change) | Kuroda-san |
| 8 | Code freeze date (12/18 in the timeline vs 12/21 per Kuroda-san); release on the freeze day | Patrick-san (asking Soli-san) |
| 9 | QA estimate and DEV04 data for the fix | Glenn-san |
| 10 | ~~Who edited the 11 June rows on 7/3~~ Sizhe-san, DEVOPS-6115 (§6b). `log_sum_calculation` check no longer needed (Kuroda-san 6:01 PM). Still open: before/after values of the 11 rows (SQL attached to DEVOPS-6115) | Throy-san |
| 12 | July (5) / September (4) rows: confirm ASC-311 from the batch log | Throy-san |
| 13 | ASCI-30: close as a DEV04 data artifact | Glenn-san (Kuroda-san asked) |
| 14 | One-day overhang: intended? production count (end_date = charge end + 1 day, with / without a later charge); separate ticket for the ASC-311 end-date mismatch | Zipan platform side / Kuroda-san / Lead |
| 11 | ~~Where the May–Nov rerun runs~~ **Decided 12-10 (Lead): DEV04 only.** DEV04 data is an August production copy plus QA test data (last synced 11-13), so it verifies the fix but does not give production amounts. Proposed: Kuroda-san sends Accounting the differences from his production-CSV list; we share the DEV04 before/after diff. To confirm with Kuroda-san | Lead / Kuroda-san |
