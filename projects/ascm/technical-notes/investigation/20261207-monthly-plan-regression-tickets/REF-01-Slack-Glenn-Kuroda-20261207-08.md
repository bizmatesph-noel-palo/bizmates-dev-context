# REF-01: Slack messages on ASCI-29 to ASCI-33 (2026-12-07 / 12-08)

| | |
|---|---|
| **Document type** | Reference (verbatim capture) |
| **Date** | 2026-12-09 (captured; §4–§5 added the same day) |
| **Captured by** | Noel Palo, Lead Developer (pasted into the session) |
| **Assisted by** | Kiro |
| **Source** | Team Slack. Text below is verbatim as pasted by the Lead; not edited. |
| **Used by** | `REPORT-00-monthly-plan-regression-tickets.md` §10 |

---

## 1. Glenn-san, 2026-12-07 5:58 PM

> Hi team @Hayato Kuroda san @Roi Patrick Florentino san @Noel san cc  @channel for the overall ASC for ASCA/I/Z/ and possible previous ASC regression. I have filed 5 task tickets under ASCI-14. These are reference tickets needing some possible fix if these indeed are regression or resurfacing ASC bugs after ASCA/I. None of these are show stoppers for ASCA/I. Some of these are already existing and these will be formal documentation and disclaimers
>
> https://bizmates.atlassian.net/jira/browse/ASCI-29
> https://bizmates.atlassian.net/jira/browse/ASCI-30
> https://bizmates.atlassian.net/jira/browse/ASCI-31
> https://bizmates.atlassian.net/jira/browse/ASCI-32
> https://bizmates.atlassian.net/jira/browse/ASCI-33

## 2. Kuroda-san to the Lead, 2026-12-08 5:26 PM (ASCI-29)

> Hi @Noel san cc: @Roi Patrick Florentino @Glenn
> About ASCI-29 (the last charge reappears in the next month’s Monthly CSV).
>
> My understanding of the cause:
>
> is_last_charge_in_order is decided per (student, product, order_no). When a student renews under a new order, the old charge is still the last charge of its order, so all remaining tickets expire in its end month.
> The student can still use the old tickets within 60 days (this is the app spec). When they take a lesson the next month, the ASC-267 filter does not remove the row, because it only applies when lessons_taken = 0.
> carried_over uses LAG(remaining_before), not the remaining after expiry. So the same tickets are expired again and billed twice.
>
>
> Example: charge 2906231, contract 6/1-6/30, 8 tickets, 1,254 JPY per ticket (my estimate). 1 lesson in June, then 1 lesson on 7/1 using an old ticket after renewing under a new order.
>
> Current:
> June: carried 0, taken 1, expired 7, paid 10,032
> July: carried 7, taken 1, expired 6, paid 8,778
> Total 18,810 (paid amount is 10,032)
>
> Proposed fix:
> June: carried 0, taken 1, expired 7, paid 10,032
> July: carried 0, taken 1, expired 0, paid 0
> Total 10,032
>
> Once a last charge has expired in its end month, later months recognize 0. Whether the July row shows taken 1 with 0 JPY or is not output at all, we’ll confirm with accounting.
>
> Could you check:
>
> Is this analysis correct?
> Does this fix work, and what’s the effort?
> Can you list all production charges from June onward with this pattern? We want to know the full impact, not only Glen’s cases.
>
>
> Thank you.

## 3. Kuroda-san to Mark-san, 2026-12-08 5:15 PM (ASCI-31)

> Hi @Mark san cc: @Noel @Roi Patrick Florentino
> Quick question about ASCI-31 (reverted evaluations counted as taken lessons) above.
>
> In your ASC-149 Metabase query, the EvaluationFilter changed from:
> e.status = 1 AND e.result IN (1,3)
> to:
> e.status IN (0,1) AND e.result IN (0,1,3)
>
> This was merged into the batch code through ASC-163 / ASC-164.
> I couldn’t find the reason for including status 0 (and result 0) in the ASC-149, 163 or 164 tickets.
>
>
> May I know Why were status 0 and result 0 added? Was there a specific case that needed them?
> Do you know what status 0 means in trn_evaluation (for example, a reverted evaluation)?
>
>
> @Glenn san found cases where a ticket has a status 0 row and a status 1 row, and the batch counts both.
> Fully used plans are then billed one extra ticket (e.g. charge 2784950, ticket 65146380).
> If there's no specific reason, we're thinking of going back to status = 1. Please let me know.
>
> Thank you

## 4. Kuroda-san, 2026-12-09 10:30 AM (ASC-302 / charge 3033180 history)

Added 2026-12-09. He shared a link to the 2026-06-19 thread in `asc_internal`.

> @Noel san @Roi Patrick Florentino san @Glenn san
> https://bizmatesinc.slack.com/archives/C0A1E2D7AF7/p1781846878591949
> Jun 19thPosted in asc_internal@Hayato Kuroda @Sizhe Wu @Noel
> 1.Noel-san does not need to fix 3033180 issue.
> 2.3033180 is the logic of consumption of ticket.
> 　Miyachi will create redmine ticket and ask how to count this for Accounting teams.

## 5. Original thread, Miyachi-san, 2026-06-19 (`asc_internal`)

> Kenta Miyachi  1:27 PM
> @Hayato Kuroda @Sizhe Wu @Noel
> 1.Noel-san does not need to fix 3033180 issue.
> 2.3033180 is the logic of consumption of ticket.
>
> Kenta Miyachi  1:38 PM
> @Sizhe Wu  @Hayato Kuroda
> I have created ticket.
> https://redmine.bizmates.jp/issues/11810
> 　Miyachi will create redmine ticket and ask how to count this for Accounting teams.

## 6. Kuroda-san, 2026-12-09 12:13 PM (production check results + updated requests)

Added 2026-12-09. Attachments downloaded by the Lead into this folder: `asci_prod_overrecognized_7charges.csv`, `eval_result_bizmates_20261209.csv`, `eval_result_zipan_20261209.csv`, `check_evaluations.sql`.

> Hi @Noel san cc: @Glenn @Roi Patrick Florentino @Throy
> I checked the prod monthly CSVs (Jun-Nov 2026) and the lesson data in the prod DB.
> Sharing the results and updating my earlier requests.
>
> Results: 7 charges were over-recognized, 29,128 JPY in total.
>
>
> Expired tickets billed again the next month (ASCI-29 pattern)Bizmates 2906231 (Jul) 8,778 / 3055177 (Aug) 9,240
> One ticket used for two taught lessons (same as Redmine 11810: result 20, then two result 1 on one ticket)Bizmates 3205329 (Sep) 990 / Zipan 12658 (Jun) 2,090 / Zipan 13788 (Oct) 2,310
> Two evaluation rows for one lesson (same ticket, same time, result 1 and result 0), both countedZipan 13593 (Jul) 2,750 / Zipan 15023 (Nov) 2,970
>
>
> Not found in prod: ASCI-30 (Zipan 14333/14334, likely dev04 test data) and the status 0 pattern in ASCI-31.
>
> Attached
> ・asci_prod_overrecognized_7charges.csv : the 7 rows from the monthly CSVs (the case column matches 1-3 above)
> ・eval_result_bizmates_20261209.csv / eval_result_zipan_20261209.csv: evaluation rows per ticket for cases 2 and 3 (counted_on_ticket = 2 is the double-counted ticket)
> ・check_evaluations.sql: the query I used, so you can reproduce it
>
> Requests for Noel san
>
> ASCI-29: please go ahead with the fix direction I shared (0 JPY after the last charge has expired) and share the effort. You don’t need to list the prod charges anymore; I’ve done that.
> Cases 2 and 3: we’d like to fix these in the batch as well. Would counting each ticket only once (across months) work? It should cover both. Please share the effort.
>
>
> Thank you

## 7. Kuroda-san, Throy-san, 2026-12-09 12:10–12:17 PM (result 0 in the evaluation filter)

Added 2026-12-09. The attachment `eval_result_case3_zipan_13593_15023.csv` was pasted inline as flattened text (kept below as pasted); the file itself was not saved in this folder. Its values match the 13593 / 15023 rows in `eval_result_zipan_20261209.csv`. The pasted text shows 3 rows for 15023, while that file has 6.

> Hayato Kuroda  [12:10 PM]
> Hi @Throy san @Mark san cc:@Roi Patrick Florentino
> Follow-up on my question about the evaluation filter in ASC-149.
>
> I checked the production data. Result 0 is now the priority: in two Zipan charges (13593, 15023), one lesson has two evaluation rows at the same time on the same ticket (result 1 and result 0).
> Both are counted, so the plan is billed one extra ticket.
>
>
> Plz check Why was result 0 added to the filter in ASC-149? Was there a specific case that needed it?
> Status 0 is lower priority, since we didn’t find that pattern in production. But if you know the reason, please share it too.
>
>
> Thank you
> eval_result_case3_zipan_13593_15023.csv
>
> charge_idstudent_idticket_idevaluation_idlesson_datetimeresultstatuscounted_by_batchcounted_on_ticket135932557114896446102026-7-18, 14:001true12135932557114896446112026-7-18, 14:000true12135932557114894440802026-7-4, 14:301true11135932557114895443402026-7-11, 14:001true11135932557114897446502026-7-20, 14:001true11135932557114898449182026-7-25, 15:001true1115023624126217503802026-11-19, 21:300true1215023624126217503862026-11-19, 21:301true1215023624126213496492026-11-6, 21:301true11
>
> Throy  [12:12 PM]
> Hi @Hayato Kuroda san, still checking on this one. Currently checking if there are any impact if we remove the status 0 in the result.  (edited)
>
> Hayato Kuroda  [12:17 PM]
> Thanks @Throy san cc: @Roi Patrick Florentino
> One update from the prod check: the issue we actually found in production is result 0, not status 0.
> In two Zipan charges (13593, 15023), one lesson has two evaluation rows at the same time on the same ticket (result 1 and result 0).
> Both are counted, so the plan is billed one extra ticket. We didn’t find the status 0 pattern in production.
>
> So could you also check:
>
> Why result 0 was added to the filter in ASC-149, and the impact of removing it
> Status 0 as you’re doing now (lower priority)
>
>
> Also, I asked @Noel san whether counting each ticket only once would fix both this and the double-use case, so please align with him.
> I’ve attached the evaluation rows for the two charges (eval_result_case3_zipan_13593_15023.csv) here.

## 8. Kuroda-san, 2026-12-09 12:30 PM (team Slack: status by ticket and estimate request)

Added 2026-12-09.

> ASCI-29 to 33: production check summary and next steps
>
> Status by ticket
> ASCI-29: Confirmed in prod
> ・Bizmates 2906231 (Jul), 3055177 (Aug): 18,018 JPY
> ・Owner: @Noel san
> ・Next: fix estimate (0 JPY after the last charge has expired)
>
> ASCI-30: Not found in prod
> ・Zipan 14333/14334 were billed only in Sep in prod. Possibly caused by dev04 test data, not confirmed yet.
> ・Owner: @Glenn san (after ASCH testing)
> ・Next: confirm whether these are test data. If they are real data, the logic can still cause this in prod, so we need to find the cause.
>
> ASCI-31: Status 0 pattern not found in prod (Jun-Nov)
> ・Glen’s cases (Jan-Jun) are real data from the Aug prod copy, so the pattern exists. It just didn’t cause over-billing in Jun-Nov.
> ・Owner: @Throy san (checking the evaluation filter)
> ・Next: result 0 first (see ASCI-33), then decide on status 0
>
> ASCI-32: Same pattern found in prod (one ticket used for two taught lessons, Redmine 11810)
> ・Bizmates 3205329 (Sep), Zipan 12658 (Jun), Zipan 13788 (Oct): 5,390 JPY
> ・Owner: @Noel san
> ・Next: fix estimate (count each ticket only once in the batch)
>
> ASCI-33: Found in prod
> ・Zipan 12658, 13788: same as ASCI-32
> ・Zipan 13593 (Jul), 15023 (Nov): 5,720 JPY. Two evaluation rows for one lesson (result 1 and result 0), both counted.
> ・Owner: @Throy san (why result 0 is counted), Noel san (fix)
> ・Other candidates (12114, 11569, 12997) are before June, outside the prod scope.
>
> Request: fix estimates
> We need to report effort estimates for these 3 fixes to the business side:
>
>
> ASCI-29: no re-billing after the last charge has expired
> ASCI-32/33: count each ticket only once
> ASCI-33: exclude duplicate evaluation rows (result 0)If fix 2 also covers fix 3, please let me know. Please share the estimates when ready.
>
>
> Kindly keep me updated anything.
> Thank you.
>
> cc: @Noel  @Roi Patrick Florentino  @Glenn @Throy

## 9. Kuroda-san, 2026-12-09 1:32 PM and 1:36 PM (reply to the Lead's estimate message; second paragraph posted 1:36)

Added 2026-12-09.

> Thank you @Noel san for the quick response.
> Let me check and decide them
>
> @Noel san @Glenn san cc @Roi Patrick Florentino
> If biz side approves to release those fixes within this month after 12/17, would it be possible?
>
> If yes I'd like to know how much it affects other projects, like ASCA for B2B.

## 10. Throy-san, 2026-12-09 1:47 PM (findings on result 0 / status 0)

Added 2026-12-09. Point 4 cites REPORT-01 G-56 as it read **before** the 12-09 Zipan recheck (see REPORT-01 §5).

> Hi @Hayato Kuroda san cc: @Noel san @Roi Patrick Florentino san @Mark san
>
> Here are my findings on result 0 / status 0, to go with Noel san’s REPORT-00/01.
>
> 1. How the filter changed in ASC-149
> • ASC-149 needed charges with no lessons to still show in the CSV. The earlier query built monthly rows from evaluations, so a charge with no lessons had no row.
> • During development, “no lessons” was first tested with placeholder evaluation rows (result 0). The final query solved it a different way: rows now come from tickets (TicketMonths) with a LEFT JOIN to evaluations, so a month with no lessons appears without needing any evaluation row.
> • The wider filter (status IN (0,1), result IN (0,1,3)) stayed in the final version and was carried into the batch through ASC-163/164.
> • Every evaluation row in the ASC-149 dev04 evidence (04-07, 04-10) is result 1, status 1, and the QA cases didn’t include draft or reverted evaluations. So none of the tested cases depend on result 0 or status 0, and removing them doesn’t affect ASC-149 Case 1.
>
> 2. Row counting vs. the filter
> To be precise about the two causes:
> • The batch counts each evaluation row, not each ticket. This is the SUM in MonthlyUsage and existed before ASC-164; the 04-07 ASC-149 query already counted one row per evaluation. So case 2 (two taught rows on one ticket, all status 1) would be double-counted even with the old status = 1 AND result IN (1,3) filter. This is the same issue as Redmine #11810.
> • Since ASC-164 (Apr 15), the filter also accepts draft (result 0) and invalid (status 0) rows, which adds case 3.
>
> 3. What result 0 and status 0 mean
> • result 0 is a trainer’s draft (PEDA not yet submitted). In Bizmates, the ticket is only marked used when the evaluation is submitted, and the draft row is updated to result 1 at that point. A check also blocks a second row for the same lesson while a draft exists.
> • status 0 means the evaluation is no longer valid: either an admin reverted it, or it was a draft replaced by the final evaluation. When the lesson really used the ticket, there is always a status 1 row for it.
>
> 4. Zipan 13593 / 15023
> The same ticket has an active result 1 row and an active result 0 row for the same lesson, so the batch counts it twice. In Noel san’s code check (REPORT-01 G-56), the Zipan code has no check before adding a row and doesn’t invalidate drafts. That would explain both cases, whichever row was created first (13593: taught row first; 15023: draft first). The Zipan code checked is from the 2025-10-16 fetch, so we’ll confirm on the current Zipan code.
>
> 5. Fix
> • Counting each ticket once (Noel san’s fix 2, REPORT-00 §11.4) fixes case 2 and case 3, and also a status 0 row next to a status 1 row.
> • Adding e.status = 1 to the same change also stops counting a ticket whose only row is status 0 (reverted, then cancelled). You confirmed this isn’t in prod, so it’s low priority, but it adds almost no effort to fix 2.
> • Removing result 0 isn’t needed for the prod cases. The side effect: a lesson that only has a draft row (Draft saved, never submitted) would stop counting. If that draft is submitted after the month closes, next month’s carried-over drops by one without the lesson ever showing as taken. The REPORT-00 §11.6 query shows how many tickets this affects.
>
> Proposal: count each ticket once and add e.status = 1 in the same change. Please let us know whether draft-only (result 0) lessons should still count; running the §11.6 query on Bizmates and Zipan would help decide. I’ll align with @Noel san on the change.
>
> Thank you.

## 11. Kuroda-san, 2026-12-09 2:18 PM (decisions on fix 2; Redmine #11810)

Added 2026-12-09.

> @Noel san
> I confirmed, thanks.
> I’ll ask Accounting about the three decisions (the ASCI-29 row, correcting Jun-Nov, and one ticket = one lesson) and share their answers.
>
> About Redmine #11810: that was an investigation request from Miyachi san to DevOps, not to Accounting.
> It was closed without an Accounting decision, so I’m asking them about the “one ticket = one lesson” rule now.
>
> For fix 2, I’ll reply to Throy san: count each ticket once and add e.status = 1, keep result 0, and if one ticket’s lessons fall in two different months, count it in the month of the first lesson.
> Please align with him on the design.

## 12. Kuroda-san, 2026-12-09 2:53 PM (May check: three more Bizmates charges)

Added 2026-12-09.

> @Noel san
> I extended the prod check to May (the May CSV was created on 6/18 in the new format).
> Three more Bizmates charges show expire-then-re-expire:
> 3064794, 3064745, 3065690 (product 29): May expired 15, then June carried 15 and expired 15 again, 14,850 JPY each.
>
> Could you check:
>
> Is this ASC-301 (end_date on June 1-2, June batch ran on 7/3 before the 7/13 fix), or the ASCI-29 mechanism?
> Were these corrected afterwards, or are they still as booked?
>
>
> Also, Zipan 12658's extra count is in May (lessons 5/22 and 5/25), not June.
> I’m still checking months before May, so the totals may change.

## 13. Throy-san, 2026-12-09 3:23 PM (Metabase checks for ASCI-31 / ASCI-33)

Added 2026-12-09.

> Hi @Hayato Kuroda san cc: @Noel san @Roi Patrick Florentino san @Glenn san
>
> Noted on fix 2: count each ticket once, add e.status = 1, keep result 0, and count a ticket in the month of its first lesson.
>
> To help your check of the months before May, we ran queries on Metabase (Bizmates and Zipan) for the ASCI-31 and ASCI-33 charges that were not verified yet.
> Correction to my earlier message: the status 0 pattern does exist in the data, so adding e.status = 1 is needed.
>
> Why we ran these queries
> • ASCI-33: 3 of the 5 Zipan charges (11569, 12114, 12997) were only counted from the CSV. We needed the lesson data to find the cause.
> • REPORT-00 listed two possible causes for ASCI-33 that need data: extra evaluation rows on one ticket, or duplicate student_product rows for one charge. We checked both.
> • ASCI-31: we checked whether the status 0 rows on Glenn san’s Bizmates tickets actually exist.
>
> Queries we ran
>
> Zipan: every evaluation row on the tickets of 11569, 12114 and 12997, with the number of rows the batch counts per ticket.
> Zipan: the number of main student_product rows per charge (duplicate check).
> Zipan: the rows the batch stored in log_monthly_rate_calculation for these charges.
> Bizmates: every evaluation row on Glenn san’s ASCI-31 tickets (65146380, 67354992, 71089223).
>
>
> Results: ASCI-33 (Zipan), all 5 charges confirmed
> • 11569 (Jan): 10 tickets, 11 counted. Ticket 100510 was used for two taught lessons (eval 36504 on 1/29, eval 36650 on 1/31).
> • 12114 (Jan): 5 tickets, 6 counted. Ticket 104167, same booking at 1/23: eval 36042 is a reverted no-show (status 0), eval 36045 is a new no-show (status 1).
> • 12997 (May): 5 tickets, 7 counted. Ticket 111395, same booking at 5/9: eval 41934 is taught, evals 41935 and 41936 are drafts saved 1 minute later. Over-amount is 5,500 JPY (2 tickets at 2,750), not 7,700. This one is in May, so it should also show in your May check.
> • 13593 and 12658: already in your list.
> • No charge has duplicate student_product rows, so that cause is ruled out.
>
> Results: ASCI-31 (Bizmates), status 0 rows exist
> • 2784950 (Jan), ticket 65146380: reverted no-show (status 0) + taught (status 1).
> • 2889463 (Feb), ticket 67354992: reverted taught (status 0) + emergency + taught (status 1).
> • 3073269 (Jun), ticket 71089223: reverted taught (status 0) + emergency + taught (status 1). This is in June, 16 counted on a 15-ticket plan. Could you check if it came up in your Jun–Nov check?
> • Zipan 12114 above has the same pattern.
>
> Other findings
> • On 12997 and 13593, the draft rows were saved after the taught row. This fits the Zipan code having no check before adding a row.
> • With your fix 2 design (count each ticket once + e.status = 1), every case in ASCI-31 and ASCI-33 is fixed.
>
> Thank you :bow:

## 14. Kuroda-san, 2026-12-09 3:29 PM (12997 confirmed; 3073269 not over-recognized)

Added 2026-12-09.

> Thank you @Throy san
> 12997: Confirmed. Your data (ticket 111395, 1 taught + 2 drafts) matches the May CSV (carried 4, taken 6 on a 5-ticket plan).
> The over-amount is 5,500 JPY. I have updated my total.
>
> 3073269: It did not come up as over-recognized in the production CSVs.
>
> 202605: total 15, taken 8, remaining 7, paid_price 7,920
> 202606: carried 7, taken 7, remaining 0, paid_price 6,930
>
>
> So the CSVs count 15 in total, and the recognized amount is 14,850 JPY (the plan price).
>
> Could you share the lesson dates of the 16 counted rows by month?
> I want to know whether the extra row is outside the months the batch counted, or was added or changed after the June batch ran (7/3).
>
> Either way, fix 2 covers this pattern, so no change to the design.
> Thanks.

## 15. Thread, 2026-12-09 4:48–5:12 PM (release the ASCI fixes next week?)

Added 2026-12-09. Kuroda-san's question and the replies, as pasted by the Lead.

> Hayato Kuroda  [4:48 PM]
> @Noel san @Roi Patrick Florentino san cc: @Glenn
> Let me confirm, if we postpone ASCH release in Jan then prioritize ASCI bugs, could we release them next week?
>
> Since ASCH can be release by the end of 2027 Jan, if biz team approves it, I think we should fix them first.
>
> Noel  [4:52 PM]
> Good day @Hayato Kuroda san
> for ASCH we don’t anything yet,
> if there are bugs found by @Glenn san during his test, then yes we should push it back to worked on these new issues
>
> as for ASCH release, as mentioned before, it was all testing base on code tracking by Kiro. so if there is on code changes, then there nothing to work on that and we just need to make sure that all existing and new testcases passed
> [4:52 PM]Thank you
>
> Roi Patrick Florentino  [4:55 PM]
> Good afternoon @Hayato Kuroda san.
> There a chance that we can release them by next week (ASCI bugs).
> The only risk I can think of is even if Devs are able to fix the bugs is the testing on the QA’s side.
> If minimal testing is needed for all the bugs and no DB changes are needed prior to testing, then we can release, however,
> if there are some preparations needed for the development environment is needed then we might need to re asses the inclusion of these bugs in the 17th release.
>
> @Noel san, @Glenn san, please provide your input on the items below
>
> For the testing once devs fixed the bugs (@Glenn san), will this be a quick test or a lengthy one.
> Do we need to prepare anything (data) on the dev server prior testing.
> The fixes (@Noel san), if allocated for 3 devs in which I believe some items have a common fix, can ba done as early as possible since it is only a few days away from Dec 17th.
>
>
> Thank You.
>
> Glenn  [5:06 PM]
> For this one @Roi Patrick Florentino san cc @Hayato Kurodasan @Noelsan, the test will be moderately quick but not too quick so long as the target student and lesson data will meet the expected results and also check the related data
>
> Hayato Kuroda  [5:09 PM]
> Kindly estimate @Glenn san
> If the implementation & testing can be done by 12/21, I’ll confirm if we can release it at 12/21 at latest to business side.
> Since 12/21 the day of code freeze
>
> cc: @Roi Patrick Florentino @Noel
>
> Roi Patrick Florentino  [5:12 PM]
> Got it @Glenn san.
> I can confirm with Soli-san if they will allow us to release on the day of the code freeze @Hayato Kuroda san.
> Thank you.

## 16. Kuroda-san 5:05 PM and Throy-san 5:26 PM (3073269 June row updated on 7/3)

Added 2026-12-09.

> Hayato Kuroda  [5:05 PM]
> @Throy san
> Thanks you.
> No impact on the reported numbers: with fix 2, June counts 7 tickets, which matches the booked June row (7 taken, 6,930 JPY). So 3073269 stays at 0 impact.
>
> One hint for your check: the booked June row (log_monthly_rate_calculation) was created at 2026-07-03 00:02:00 and updated at 00:10:29. It may be worth checking what updated it.
>
> Please share what you find.
> Since today’s data gives 8 but the booked row shows 7, so I will confirm the final amounts by re-running the fixed batch for May-Nov.
>
> Throy  [5:26 PM]
> Hi @Hayato Kuroda san cc: @Noel san
>
> Thank you very much for the hint. We checked what updated the June row of 3073269.
>
> What we found
> • The batch computed 8. The June Pre row (created 7/1 06:04) shows taken 8 and 7,920 JPY. The evaluation data has not changed since 6/9, so the Final batch on 7/3 would have computed the same.
> • The Final June row (id 4221) was created at 7/3 00:02 and updated at 00:10:29 to taken 7 and 6,930 JPY. The batch code at that time only inserts rows and has no update step, so this change was made outside the batch.
> • It was not the only one. On 7/3, 9 Bizmates rows were updated one by one between 00:10 and 00:16, and 2 Zipan rows at 00:22. All are June rows created by the 00:02 run, and the timing looks like manual edits.
>
> Points to note
> • So the booked 7 for 3073269 is a manual correction of the batch’s 8, which fix 2 would now produce directly.
> • Since you plan to re-run the fixed batch for May–Nov, these 11 manually corrected rows should be checked so the re-run gives the same or the intended result. We will compare them with the Pre values and share what was changed.
> • @Noel san, do you know if a manual correction was done on 7/3 around 00:10–00:23 (for example, for the premature expiry issue before ASC-311 was deployed on 7/13)?
>
> Thank you very much :bow:

## 17. Kuroda-san, 2026-12-09 (about 5:30 PM and 5:50 PM): 7/3 edits traced to DEVOPS-6115

Added 2026-12-09. The first message was pasted as "23 minutes ago"; time approximate.

> Hayato Kuroda  23 minutes ago
> Thanks @Throysan, this is a very important finding.
> My June CSV matches: exactly 11 rows (9 Bizmates, 2 Zipan) have updated_at between 00:10 and 00:23 on 7/3.
>
> Two more things to check, please:
>
> Timing against the journals:
> the freee journals and CalculationSummary are created by SendJournalsData from log_sum_calculation, not from the monthly rows directly.
> Could you check when the 202606 rows in log_sum_calculation were created (before or after 00:10 on 7/3), and when the June journals were sent to freee?
> If they were created before the edits, freee holds the pre-edit amounts (for example 7,920 JPY for 3073269), not the CSV amounts.
>
> July (5 rows) and September (4 rows) also have updated_at 1 second after created_at. Is this the ASC-311 post-insert correction, or something else?
>
>
> For who made the June edits: it was most likely @Sizhe Wu-san from the JP data/ops side. So Noel san may not know, and we will look for records (Redmine / Slack) on the JP side.
> Your checks are still the key part: the before/after values of the 11 rows, and whether log_sum_calculation for 202606 was created before or after the edits (00:10-00:23 on 7/3).
>
> Hayato Kuroda  [5:50 PM]
> @Throy san @Noel san
> I found the log, that’s her.
> https://bizmatesinc.slack.com/archives/C0A1E2D7AF7/p1782974915063089
>
> this was from 20260702
>
> Sizhe Wu  [2:48 PM]
> Good afternoon @Throy san cc: @Hayato Kuroda san @Roi Patrick Florentino san
> I have made a SQL plan to fix the suspicious records. Kindly review it at your convenience. If it looks good on your end, I'd like to proceed with the execution today at midnight between MonthlyRateCalculationCommand and SendJournalsDataCommand.
> https://bizmates.atlassian.net/browse/DEVOPS-6115

### DEVOPS-6115 (read from Jira on 2026-12-09, read-only)

- Summary: "Fix problematic log_monthly_rate_calculation records before SendJournalsDataCommand". Task, Low, **Done**. Reporter / assignee: Sizhe Wu. Created 2026-07-02.
- Known bugs listed: "tickets counted as expired even the contract hasn't ended", "1 ticket used to take 2 lessons", "result = 0 `trn_evaluation` records counted as 'taken'".
- Plan: prepare the SQL from `log_monthly_rate_calculation_pre`; disable the July `send.sh` cron (`0 0 3 7 *`); 7/3 00:00–00:15 run `MonthlyRateCalculationCommand`; 00:15–00:30 run the SQL plan; 00:30–02:15 run `SendJournalsDataCommand`.
- Comment (Sizhe Wu, 2026-07-02 15:23 JST), detail table: `bizmates monthly fact`: 1 to fix, "ticket_id = 71089223 was counted twice within June while trn_evaluation.id = 29585402's status = 0. okay to update `number_of_lessons_taken` from 8 to 7 for target_ym = 202606"; `bizmates log_monthly_rate_calculation_pre`: 20 / 20; `zipan monthly fact`: 2 / **0**: "charge_id = 11573, the discrepancy is 1 yen so no need to fix it"; "charge_id = 12658, ticket_id = 109378 was counted twice within May. target_ym = 202605 has been recorded to freee so we cannot update it on our end."; `zipan log_monthly_rate_calculation_pre`: 2 / 2. Attachments `DEVOPS6115_log_monthly_rate_calculation_zipan.sql` / `_bizmates.sql` (not read).

## 18. Kuroda-san, 2026-12-09 6:01 PM and 6:04 PM (Accounting decisions; priority)

Added 2026-12-09.

> Hi @Noel @Throy san
> cc: @Roi Patrick Florentino @Glenn
>
> Updates from the JP side.
>
>
> Accounting decisions
>
> Fix 2: counting a ticket once, in the month of its first lesson, is OK.
> Fix 1 (ASCI-29): after the old charge’s remaining tickets have expired in its last month, do not output any row for the old charge in the following months (no “taken 1 / 0 JPY” row).
> Past months (May-Nov): accounting will correct the books on their side. After the fix, please re-run the fixed batch for May-Nov so I can send them the final differences per charge and month.
> Accounting asks for a release within December if possible.
>
>
> 2. The June manual edits (7/3 00:10-00:22)
> These were made by Wu-san under DEVOPS-6115. The plan was MonthlyRateCalculationCommand, then the fix SQL, then SendJournalsDataCommand, so freee should have the edited values.
> @Throy san, no need to check log_sum_calculation anymore. When we compare the re-run with the booked rows, please treat these 11 rows as manually corrected (see the SQL attached to DEVOPS-6115).
>
> 3. Priority
> As already shared, this fix takes priority over ASCH. Please go ahead and aim for a December release.
>
> Plz ask me if you have any questions.
> Thank you.
>
> [6:04 PM]Thank you so much for handling them so quickly today.
> I know things are busy, so appreciate your continued help tomorrow.
> Thanks again

## 19. Glenn-san 6:11 PM and Kuroda-san 6:30 PM (ASCI-30 on DEV04; one-day overhang)

Added 2026-12-09.

> Glenn  [6:11 PM]
> Good evening @Hayato Kuroda san cc @Roi Patrick Florentino san @Noel san @Throy san @Cristoff Danganan san for ASCI-30, here are the investigation results for checking these two zipan charges (14333 and 14334) in the dev04 DB
>
> ASCI-30: update after checking dev04
> I checked the two charges (14333 and 14334) in the dev04 DB. My conclusion is that the October rows come from missing data in dev04, not from a confirmed prod problem. One logic risk remains, and I’d like prod to confirm it.
> What I found (dev04)
>
> Both are PayPal recurring charges (charge_type 3) that start on 9/1 and end on 9/30. In the student product, end_date is 10/1 and expire_date is 9/30.
> Neither student has an October or November charge in dev04. The charges before them look normal: student 3815 has a monthly charge from January to September.
> The same DB has almost no PayPal recurring charges after September. By start month: August 20, September 14, October 1, November 0. Bank-transfer charges continue (225, 244, 140, 104). The PayPal renewals after about early October seem to be missing in dev04.
> With no October renewal, the batch sees each September charge as the last one for its student. It expires the tickets in September and again in October, and bills the same amount twice. That matches your finding that prod billed these only in September.
> Conclusion for these two charges Most likely a dev04 data gap (missing PayPal renewals), not evidence of a prod bug. I haven’t confirmed that prod has the October renewals for these two students.
> Why I’d still keep a note on it
>
> For a PayPal charge that starts on the 1st, has the one-day end-date overhang, and has no later charge, the batch expires the tickets twice. A real cancelled subscriber in prod would hit the same case.
> The overhang appears in dev04 only from August (about charge 14196). June and July PayPal charges don’t have it. I don’t know why it started in August.
> Before September no PayPal charge matched this combination, so the logic hasn’t been tested on it.
> Proposed next steps (1 and 2 if prod access is applicable)
>
> Run the monthly charge count by type in prod (trn_charge, start months 2026-08 to 2026-11). If prod shows about 15 to 20 PayPal charges in October and November, the dev04 gap is confirmed.
> Check in prod whether students 3815 and 4556 have October and November charges.
> Ask dev whether the August overhang is intended, and whether the batch should expire a charge only once when end_date is the 1st of the next month.
> Keep this ticket open at low priority until steps 1 and 2 are done. It can close as “dev04 data artifact” if prod confirms.
>
> Hayato Kuroda  [6:30 PM]
> Thanks @Glenn san, great analysis.
>
> Steps 1 and 2 are answered by the prod monthly CSVs: both students have October and November charges in prod.
>
> Student 3815: 14333 (Sep) -> 14677 (Oct) -> 15020 (Nov)
> Student 4556: 14334 (Sep) -> 14678 (Oct) -> 15021 (Nov)
> So the October rows in dev04 come from the missing PayPal renewals, and the prod CSVs for May-Nov have no Zipan case of “expired, then carried and expired again”.
> Please close ASCI-30 as a dev04 data artifact.
>
>
> @Noel san
> on Glenn san’s step 3: is the one-day overhang (student product end_date = the 1st of the next month, from around August for PayPal charges) intended?
> If there is no later charge, does the batch expire the tickets twice? Please let me know if this needs to be in the current fix or can be a separate ticket.
>
> Also, I confirmed in Zipan, like Bizmates, a student can book up to 7 days ahead while the contract is active, even for a date after the contract end.
> For example, a contract ends 11/30 and on 11/28 the student books a lesson on 12/3. The November run expires that ticket. If end_date is 11/30, there should be no December row.
> But with the overhang (end_date 12/1), a December row would be created and the 12/3 lesson may be counted again.
>
> Please check this case too, and let me know if it needs to be in the current fix or can be a separate ticket.
>
> Thank you. (edited)

## 20. Kuroda-san, 2026-12-10 9:26 AM (answers to REPORT-02 questions)

Added 2026-12-10.

> Good morning @Noel  san, results for your questions in REPORT-02.
>
>
> 3064794 / 3064745 / 3065690 end dates (student product and charge are the same)
>
>
> 3064794: 5/2-6/1
> 3064745: 5/2-6/1
> 3065690: 5/3-6/2
> So they match the day 1-2 early expiry case.
> The excess is in the May rows (14,850 JPY each), and the June rows are correct. The May rows were created on 6/18 and never updated.
>
> 2. Zipan 12997 / 13593 evaluation timestamps
>
>
> 12997 (ticket 111395): taught row 41934 created 5/9 23:00, updated 5/10 00:00.
> Draft rows 41935 and 41936 both created 5/9 23:01.
>
> 13593 (ticket 114896): taught row 44610 created 7/18 14:33, updated 14:44.
> Draft row 44611 created 14:33.
>
> In both cases, the drafts were created at the same minute or 1 minute after the taught row was created, before its last update.
> So they may have been created before the final save, which would not conflict with the check you described.
> Fix 2 covers both either way.
>
> Thank you
> cc: @Roi Patrick Florentino @Glenn @Throy

## 21. Kuroda-san, 12:54 PM and 1:00 PM (answers to D-1 / D-2)

Added after the ASCI-35 / 36 / 37 tickets were created (2026-12-11). Date of the messages not given in the paste.

> Hayato Kuroda  [12:54 PM]
> Hi @Noel san
>
> Yes plz apply
>
> Hayato Kuroda  [1:00 PM]
> 2. B2C/B2E: Order charges only is fine. No need to cover B2C/B2E.
> The only monthly-count plan for B2C/B2E is the 15 lessons/month plan, and its ticket validity is the same as the charge period.
>
> The booking screen checks that the lesson date is within the ticket validity, so a lesson after the charge end cannot use the old charge’s ticket. I also checked the prod monthly CSVs for May to Nov and found no such case.
> cc: @Glenn @Roi Patrick Florentino


## 22. Throy-san, 2026-12-15 11:13 AM (DEV04 run 1, fix 2 only)
Direct message to the Lead (Tagalog opening translated in brackets). Pasted by the Lead on 2026-12-15.
> Throy  [11:13 AM]
> Good morning sir @Noel,
> as per kiro checking all goods na daw po tayo sa fix 2. pwede ko na sir merge si fix 1 sa master branch?
> [Translation: per Kiro's check we are all good on fix 2. Can I merge fix 1 into the master branch now?]
>
> DEV04 run 1 results (fix 2 only, exeDate 0201–1201)
>
> Fix 2 (ASCI-35): count each ticket once
>
> | Charge | Bug | Before (ticket) | Now (DEV04 run 1) | Result |
> |---|---|---|---|---|
> | Bizmates 2784950 | ASCI-31 | Jan taken 9 of 8 | Jan taken 8, 10,560 JPY | OK |
> | Bizmates 2889463 | ASCI-31 | Feb taken 9 of 8 | Feb taken 8, 10,560 JPY | OK |
> | Bizmates 3073269 | ASCI-31 | 16 counted (May 8, Jun 8) | May 8 + Jun 7 = 15, total 14,850 JPY (plan) | OK |
> | Bizmates 3021375 | ASCI-31 | Apr taken 11, expired 4 | Apr taken 10, expired 5 | OK |
> | Bizmates 3033180 | ASCI-32 | Apr 14 + May 2 = 16 of 15 | Apr 13 + May 2 = 15, total 14,107 JPY (charge) | OK |
> | Zipan 12114 | ASCI-33 | Jan taken 6 of 5 | Jan taken 5, 13,750 JPY | OK |
> | Zipan 11569 | ASCI-33 | Jan 10 + Feb 1 = 11 of 10 | Jan 9 + Feb 1 = 10 | OK |
> | Zipan 12997 | ASCI-33 | Apr 1 + May 6 = 7 of 5 | Apr 1 + May 4 = 5, total 13,750 JPY (5 x 2,750) | OK |
> | Zipan 13593 | ASCI-33 | Jul taken 6 of 5 | Jul taken 5, 13,750 JPY | OK |
> | Zipan 12658 | ASCI-33 | May 7 + Jun 9 = 16 of 15 | May 6 + Jun 9 = 15 (15 x 2,090 JPY) | OK |
>
> Fix 1 (ASCI-29): still double-billed, as expected
>
> | Charge | End month | Next month (should disappear after fix 1) |
> |---|---|---|
> | 2906231 | Jun: taken 1, expired 7, 10,032 JPY | Jul: carried 7, taken 1, expired 6, 8,778 JPY |
> | 3055177 | Jul: expired 7, 10,560 JPY | Aug: carried 7, taken 1, expired 6, 9,240 JPY |
> | 2782285 | Mar: taken 7, expired 1, 10,560 JPY | Apr: carried 1, taken 1, 1,320 JPY |
> | 2785060 | Mar: taken 6, expired 2, 10,560 JPY | Apr: carried 2, taken 1, expired 1, 2,640 JPY |
>
> These amounts match the ASCI-29 ticket. In run 2, after fix 1 is deployed, these next-month rows should be gone.
>
> Control charges for run 2 (these must not change)
> 3064794, 3064745 and 3065690 show May with 15 remaining at 0 JPY, then June with 15 expired at 14,850 JPY. Each one now expires only once because ASC-311 is in the code. The production CSVs were made before ASC-311 was merged, so they expired these charges in both months.

Note (Lead / Kiro): "as per kiro" refers to Kiro's 12-11 design check (DESIGN-01), not a code review. Fix 1 was merged into ASC-master at 11:22 the same day (PR #340).

## 23. Glenn-san, 2026-12-15 (initial QA results on the Dec 15 CSVs)
Team channel. Pasted by the Lead on 2026-12-15. Time of the first message not given.
> Hi @Hayato Kuroda san @Soli Sahukar san @Noel san cc @Roi Patrick Florentino san @Throy san @Cristoff Danganan san @Harvey san. Here are my initial QA results for ASCI issues:
> ASC bug retest, Dec 15 CSVs (ASCI-29 to 33)
>
> ASCI-29 (last charge reappears next month): still failing. The four charges still show the same repeated rows as before. No fix is visible in this run.
> ASCI-30 (Zipan 14333/14334): closed. Prod confirmed both students renewed, so the October rows came from dev04 data.
> ASCI-31 (reverted evaluations counted as taken): passed for the 4 charges in the ticket.
> ASCI-32 (two lessons on one ticket, charge 3033180): passed. The CSV now shows 15 taken on a 15-ticket plan. The platform cause (two lessons on one ticket) is not covered by the CSV and stays open.
> ASCI-33 (Zipan over the plan total, 5 charges): passed in the CSV. The counts are not yet checked against the actual Zipan lessons.
> Disclaimer: testing is ongoing to find further possible bugs after the fixes. I checked only the charges named in each ticket. A wider regression pass is still pending, and the build behind the Dec 15 run isn't recorded yet. Please don't treat these as fully closed.
>
> [3:46 PM] I believe ASCI-29 is not yet deployed?

Note (Lead / Kiro): the Dec 15 CSVs came from run 1 (fix 2 only, §22). Fix 1 reached `deployment/dev04` at 14:01 (PR #342), after run 1. ASCI-29 failing was expected.

## 24. Throy-san, 2026-12-16 10:58 AM (DEV04 run 2, fix 1 + fix 2)
Direct message to the Lead (Tagalog opening translated in brackets). Pasted by the Lead on 2026-12-16.
> Throy  [10:58 AM]
> Good morning sir @Noel, as per kiro sir all goods na tayo sa fix ni ASCI-36 for 29.
> [Translation: per Kiro, we are all good on the ASCI-36 fix for ASCI-29.]
>
> DEV04 run 2 results (fix 2 + fix 1, exeDate 0201–1201)
>
> Fix 1 (ASCI-36) removes exactly the four bad rows of ASCI-29 and changes nothing else. Fix 2 (ASCI-35) results are the same as run 1.
>
> ASCI-29 (fix 1): fixed
> The row in the month after the order's end month is gone for all four charges.
>
> | Charge | End month | Next-month row in run 1 | Run 2 |
> |---|---|---|---|
> | 2906231 | Jun | Jul: carried 7, taken 1, expired 6, 8,778 JPY | gone |
> | 3055177 | Jul | Aug: carried 7, taken 1, expired 6, 9,240 JPY | gone |
> | 2782285 | Mar | Apr: carried 1, taken 1, 1,320 JPY | gone |
> | 2785060 | Mar | Apr: carried 2, taken 1, expired 1, 2,640 JPY | gone |
>
> ASCI-31, 32, 33 (fix 2): still fixed
> Every case in run 2 is identical to run 1.
>
> | Ticket | Charge | Run 2 result | Result |
> |---|---|---|---|
> | ASCI-31 | Bizmates 2784950 | Jan taken 8, 10,560 JPY | OK |
> | ASCI-31 | Bizmates 2889463 | Feb taken 8, 10,560 JPY | OK |
> | ASCI-31 | Bizmates 3073269 | May 8 + Jun 7 = 15, total 14,850 JPY | OK |
> | ASCI-31 | Bizmates 3021375 | Apr taken 10, expired 5 | OK |
> | ASCI-32 | Bizmates 3033180 | Apr 13 + May 2 = 15, total 14,107 JPY | OK |
> | ASCI-33 | Zipan 12114 | Jan taken 5, 13,750 JPY | OK |
> | ASCI-33 | Zipan 11569 | Jan 9 + Feb 1 = 10 | OK |
> | ASCI-33 | Zipan 12997 | Apr 1 + May 4 = 5, total 13,750 JPY | OK |
> | ASCI-33 | Zipan 13593 | Jul taken 5, 13,750 JPY | OK |
> | ASCI-33 | Zipan 12658 | May 6 + Jun 9 = 15 | OK |
>
> Control charges: unchanged
>
> | Charge | May | June | Result |
> |---|---|---|---|
> | 3064794, 3064745, 3065690 | 15 remaining / 0 JPY | 15 expired / 14,850 JPY | Unchanged |
>
> Whole-file comparison with run 1
>
> | Check | Run 1 | Run 2 | Difference |
> |---|---|---|---|
> | Monthly rows | 12,602 | 12,598 | -4 (the four ASCI-29 rows) |
> | Rows added in run 2 | - | 0 | none |
> | Rows with changed values | - | 0 | none |
> | Paid total (JPY) | 99,328,154 | 99,306,176 | -21,978 |
>
> The paid total drops by 21,978 JPY, which equals 1,320 + 9,240 + 2,640 + 8,778, the four removed rows.
>
> File completeness
> All 22 zips are complete (SEND 26 files and PRE 7 files per zip, no empty files), and the files match run 1. The PRE monthly files have the same row count (12,598) as the SEND files, but PRE and SEND values were not compared row by row.
>
> Not testable on DEV04: Zipan 13788 (only an October expiry row, same as run 1) and Zipan 15023 (no rows in either run).

Note (Kiro, arithmetic only, CSVs not opened): 12,602 − 12,598 = 4 rows; 1,320 + 9,240 + 2,640 + 8,778 = 21,978 = 99,328,154 − 99,306,176, the same total as the ASCI-29 ticket.

## 25. Glenn-san and Kuroda-san, 2026-12-16 3:16 PM – 4:17 PM (ASCI-29 retest and regression)
ASCx team channel. Pasted by the Lead on 2026-12-16.
> Glenn  [20261216 3:16 PM]
> Hi @Hayato Kuroda san @Soli Sahukar san @Noel san cc @Roi Patrick Florentino san @Throy san @Cristoff Danganan san @Harvey san. For ASCI-29, the result is passed and I am ongoing regression for possible checks
>
> 2906231 (Jun → Jul): June is unchanged (taken 1, expired 7, paid 10,032 JPY). The July row is gone. It was carried 7, taken 1, expired 6, 8,778 JPY.
> 3055177 (Jul → Aug): July is unchanged (taken 1, expired 7, paid 10,560 JPY). The August row is gone. It was 9,240 JPY.
> 2782285 (Mar → Apr): March is unchanged (taken 7, expired 1, paid 10,560 JPY). The April row is gone. It was 1,320 JPY.
> 2785060 (Mar → Apr): March is unchanged (taken 6, expired 2, paid 10,560 JPY). The April row is gone. It was 2,640 JPY.
>
> Hayato Kuroda  [20261216 3:21 PM]
> Thakn you @Glenn san
> Will you do the regression test? to check like following:
> ・Same-order renewal still shows carried_over in the next month
> ・Remaining tickets on a true last charge still expire as before
> ・Zipan output is unchanged
>
> Glenn  [20261216 3:52 PM]
> Hi @Hayato Kuroda san question for clarification. Do you mean the 3 items should be not replicated anymore?
>
> Hayato Kuroda  [20261216 3:57 PM]
> Ah no @Glenn san they should still work after the fix.
>
> Glenn  [20261216 4:17 PM]
> Hi @Hayato Kuroda san @Noel san. the 3 items still hold as pass but with some caveats: But I will investigate and test the caveats further
>
> Same-order renewal still shows carried_over: pass.
> No row with a legitimate carry disappeared. The carry chain (remaining in one month equals carried_over in the next) has 2 breaks left, down from 6. The 2 are Zipan 14333 and 14334, the dev04 artifact from ASCI-30.
> The ASCI-29 fix removed only the 4 ghost rows. Everything else in the Dec 15 and Dec 16 files is identical, apart from those rows' Summary lines.
>
> Remaining tickets on a true last charge still expire as before: pass for the ASCI-29 fix.
> The original-month expiry on the four fixed charges is unchanged (7, 7, 1 and 2 tickets).
> Against Nov 27, 18 rows now expire one more ticket than before. That is the ASCI-31/32/33 count-once fix, not ASCI-29: a ticket counted as taken twice now expires, and each such row's total of taken, expired and remaining is unchanged. So "as before" is exact for the ASCI-29 fix, not against Nov 27.
>
> Zipan output is unchanged: pass for the ASCI-29 fix.
> Dec 15 and Dec 16 have no Zipan difference at all.
> Against Nov 27, 15 Zipan Monthly rows changed because of ASCI-33. Daily and Invoice are identical.
> The Zipan October rows for 14333 and 14334 are still there, unchanged.
>
> Open items (Still part of regression)
>
> 12 charges changed by the count-once fix but are not named in any ticket. They look right by pattern but are not checked against lessons.
> Whether a returned result-22 ticket should stay uncounted needs dev to confirm.

### Dev-side check (Kiro, 2026-12-16, accounting `origin/feature/ASC/ASC-master`, read-only)

- **Zipan has fix 1.** `MonthlyRateCalculationLogic.php` builds Bizmates and Zipan with separate queries: `generateBizmatesQuery()` (line 302) and `generateZipanQuery()` (line 906). The ASCI-36 commit `66ec13fd` changes both (hunks around old lines 753–881 in the Bizmates query and 1272–1436 in the Zipan query). "Zipan output unchanged" is expected: DEV04 has no Zipan case like ASCI-29. `MonthlyRateCalculationPreLogic.php` got the same +27 lines; its hunks were not opened.
- **Result 22.** The batch counts an evaluation only when `e.status = 1 AND e.result IN (0, 1, 2, 3, 4)` (lines 382–383, 978–979, 1170). The `result IN (0–4)` rule predates the fix (ASC-164), so a result-22 evaluation was never counted by itself. Fix 2 added `status = 1`, so a reverted evaluation (status 0) on the same ticket no longer counts. A ticket whose only countable lesson was reverted is now uncounted. Whether a returned (result 22) lesson should count is a business rule for Kuroda-san. The meaning of result 22 was not checked.
- **The 12 unnamed charges** are expected: fix 2 applies to every charge with a reverted or double-counted lesson, not only the ticket examples. Remaining check: list the `trn_evaluation` rows per ticket for those 12 charges on DEV04.
- Reply drafted by Kiro for the Lead; sent 2026-12-16 6:47 PM (§26).

## 26. Noel (Lead), 2026-12-16 6:47 PM (reply: Zipan, result 22, the 12 charges)
ASCx team channel. Reply to §25, drafted with Kiro. Pasted by the Lead on 2026-12-17 (posted date shown as "20161216", read as 2026-12-16).
> Thank you @Glenn san, and thank you @Hayato Kuroda san for the regression points.
>
> Zipan: fix 1 (ASCI-36) is in the Zipan query too.
> MonthlyRateCalculationLogic builds Bizmates and Zipan with separate queries, and the ASCI-36 commit changes both.
> "Zipan output unchanged" is expected because DEV04 has no Zipan case like ASCI-29.
>
> Result-22 ticket:
> the batch only counts an evaluation when status = 1 and result is 0-4.
> The result 0-4 rule existed before the fix (since ASC-164), so a result-22 evaluation was never counted by itself.
> What changed with fix 2 is status = 1: a reverted evaluation (status 0) no longer counts.
> So that ticket is now uncounted because its lesson was reverted, not because of result 22.
> @Hayato Kuroda san, should a returned (result 22) lesson count as taken?
> If yes, it needs a separate change.
> If no, the current result is correct.
> @Glenn san, could you share the charge id so we can double-check it?
>
> The 12 charges not named in the tickets:
> these are expected, because fix 2 applies to every charge with a reverted or double-counted lesson.
> @Throy san, could you list the trn_evaluation rows per ticket for those 12 charges on DEV04 and confirm each ticket is counted once, in the month of its first active lesson? Glenn san, please share the 12 charge ids with Throy san.
>
> Thank you :bow:

## 27. Glenn-san, 2026-12-16 6:57 PM (charge ids with result 22)
> Hi @Noel san, for the charge id for 22 lesson count: Here are the charge ids:
> Charge ids with result 22 (Monthly CSV)
> Bizmates, the 22 ticket was not reused (CSV does not count it):
>
> 2967393 (Mar)
> 2993755 (Mar)
> 3020693 (Apr)
> 3045732 (May)
> 3046640 (Jun)
> Bizmates, the 22 ticket was reused by a taught lesson (counted once):
>
> 2889463 (Feb)
> 3073269 (Jun)
> Bizmates, not classified (one result-22 row each):
>
> 3148682 (Jul)
> 3162114 (Aug)
> Zipan (one result-22 row each, not classified):
>
> 11753 (Jun)
> 12094 (Feb)
> Other Monthly charges with a result-22 ticket
>
> 2782213, 2782234, 2942878, 2958453, 2969521, 2977592, 3029481, 3039173, 3063041, 3086758, 3112305

Note (Kiro): 2889463 and 3073269 are ASCI-31 ticket charges (§22, §24), counted once after fix 2. This message lists the result-22 charges; **the 12 charges "changed by the count-once fix but not named in any ticket" (§25) are a different list and were not shared yet.**

## 28. Kuroda-san, 2026-12-17 10:00 AM (result 22: current result is correct)
> @Noel san @Glenn san
> For result 22: No, it shouldn't count as taken and current result is correct.
>
> Admin emergency means the lesson wasn't completed.
> The ticket is either returned and counted when reused, or it expires and is counted as expired. So no revenue is lost.
> Counting result 22 would count the same ticket twice when it is reused.
> Thank you.

Note (Kiro): **result-22 question closed — no code change.** Result 22 = admin emergency (lesson not completed), per Kuroda-san. The batch rule `e.status = 1 AND e.result IN (0, 1, 2, 3, 4)` stays as is.

## 29. Kuroda-san, 2026-12-16 1:16 PM (Freee May–Nov fixed by Accounting; CSVs after deployment; prod DB)
Pasted by the Lead on 2026-12-17.
> Hi @Noel san cc: @Throy @Roi Patrick Florentino
> Regarding ASCI29-33, the wrong data in Freee during May~Nov will be fixed by Accounting team by manual.
> So plz provide the CSVs for the period after the deployment.
>
> Also, if we need to update the DB in prod, kindly plan to do.
> Thank you.

## 30. Kuroda-san, 2026-12-17 3:25 PM (does the DB need fixing by December?)
> Hi @Noel san
> Kindly take a look at this also.
> Since Accounting team will fix discrepancies in last May ~ Nov by manual, and the data in Dec will be sent correctly once we release on 12/21, I think any discrepancies won't happen on Freee side.
>
> I just wonder if we need to fix those data in DB by Dec, or can handle them later.

Note (Kiro): this states the **release date as 12/21**, with the ASCI-29…33 fix included ("the data in Dec will be sent correctly once we release on 12/21").

### Dev-side check (Kiro, 2026-12-17, accounting `origin/feature/ASC/ASC-master`, read-only)

- `MonthlyRateCalculationLogic.php` only **inserts** into `log_monthly_rate_calculation` (line 125). Each month is computed from the source tables, not from stored rows of earlier months.
- Every reader of the table filters on the target month: the Monthly CSV (`LogMonthlyRateCalculation::getLogMonthlyRateCalculation($targetYm)`, Zipan same), the Calculation Summary (`LogDailyRateCalculation::getPaidPriceSumList()`, `target_ym = $targetYm`), the sum link (`getSumDataList()`, `target_ym` in the conditions). Other uses: `ClearCalculationLogsCommand`. No cross-month read was found.
- So the wrong May–Nov rows do **not** affect the December or later runs. They matter only when past months are read from the DB again (past-month CSV, Metabase, audit).
- A Final rerun for a past month on production inserts again (no delete), so it would duplicate rows. Corrected May–Nov CSVs cannot come from a production Final rerun.

## 31. Glenn-san, 2026-12-17 4:58 PM (the 12 charges changed by fix 2, not in any ticket)
Pasted by the Lead on 2026-12-17.
> Hi @Noel san @Throy san, there are the 12 charge ids to check for investigation/confirmation:
> Here are the 12 charge ids. Dec 16 vs Nov 27 CSV, Monthly files.
> Bizmates (7)
>
> 2932807 (student 285669): Feb taken 2 → 1, expired 11 → 12
> 2989437 (student 98866): Apr taken 5 → 4, expired 9 → 10
> 3067373 (student 281510): May taken 4 → 3, Jun expired 11 → 12
> 3145772 (student 269790): Jul taken 12 → 11, expired 3 → 4
> 3148682 (student 298980): Jul taken 15 → 14, remaining 0 → 1, Aug zero row → carried 1, expired 1
> 3162114 (student 297625): Aug taken 6 → 5, expired 0 → 1
> 3174416 (student 294785): Sep taken 6 → 4, expired 4 → 6
> Zipan (5)
>
> 11828 (student 3977): Jan taken 9 → 8, Feb expired 5 → 6
> 12094 (student 3673): Feb taken 3 → 2, expired 2 → 3
> 11778 (student 3963): Mar taken 12 → 11, Apr expired 0 → 1
> 12847 (student 2034): Apr taken 2 → 1, expired 3 → 4
> 11753 (student 3248): Jun taken 5 → 4, Jul zero row → carried 1, expired 1
> All 12 were checked by queries someone ran on the Bizmates and Zipan DBs (I don't know which environment they ran on). They matched the Dec 16 CSV, with one exception:
>
> 3174416: the total of 9 matches, but the month split differs by one lesson when grouped by lesson_date instead of lesson_datetime.

### Dev-side check (Kiro, 2026-12-17, accounting `origin/feature/ASC/ASC-master`, read-only)

- All 12: taken goes down and expired / remaining goes up by the same amount, so each charge's total is unchanged — the count-once effect of fix 2. 4 of them (3148682, 3162114, 12094, 11753) are also in the result-22 list (§27), consistent with §28.
- **Month rule:** `MonthlyRateCalculationLogic.php` assigns a lesson to a month by **`lesson_datetime`** (`ef.lesson_datetime >= tm.month_start AND < next month start`, lines 505–512). `lesson_date` is used only for the outer evaluation window (lines 388–389). Fix 2's first lesson per ticket is also ordered by `lesson_datetime` (line 403). The rule is from ASC-157; fix 2 did not change it. So 3174416's one-lesson difference comes from the check query grouping by `lesson_date`, not from the batch. Not confirmed on the actual lesson row (Kiro cannot query the DB) — asked Throy-san to check `lesson_date` vs `lesson_datetime` on DEV04.
- Environment of the check queries: DEV04, per the Lead (2026-12-17); not asked in the reply.

## 32. Throy-san, 2026-12-17 6:19 PM (charge 3174416 on DEV04)
> Hi @Noel san @Glenn san, I checked charge 3174416 on DEV04. Lessons counted by the batch (one per ticket):
>
> | ticket | eval_id | lesson_date | lesson_datetime | month (batch) |
> |---|---|---|---|---|
> | 73316000 | 30330804 | 2026-08-23 | 2026-08-23 21:00 | Aug |
> | 73316001 | 30398937 | 2026-08-30 | 2026-08-30 19:00 | Aug |
> | 73316002 | 30399313 | 2026-08-30 | 2026-08-30 20:00 | Aug |
> | 73316003 | 30401727 | 2026-08-30 | 2026-08-31 00:00 | Aug |
> | 73316004 | 30408495 | 2026-08-31 | 2026-08-31 19:30 | Aug |
> | 73316005 | 30411988 | 2026-08-31 | 2026-09-01 00:00 | Sep <- different month |
> | 73316006 | 30419365 | 2026-09-01 | 2026-09-01 20:00 | Sep |
> | 73316007 | 30422964 | 2026-09-01 | 2026-09-02 00:00 | Sep |
> | 73316008 | 30433437 | 2026-09-02 | 2026-09-03 00:00 | Sep |
>
> • By lesson_datetime (batch): Aug 5 / Sep 4, total 9 (matches the Dec 16 CSV).
> • By lesson_date: Aug 6 / Sep 3, total 9.
> • The difference is one lesson, eval 30411988: lesson_date 08-31, lesson_datetime 09-01 00:00 (midnight slot). So it is the lesson_datetime rule (ASC-157), not fix 2.
>
> Thank you!

Note (Kiro): confirms §31. Every 00:00 lesson in the table has `lesson_date` = the previous day, so the two columns disagree only for a 00:00 lesson on the 1st of a month; totals never change. This is the existing ASC-157 month rule, not part of ASCI-29…33. **The 12-charge check is closed.** If Accounting ever wants midnight lessons on the 1st booked to the previous month, that is a separate change (not raised).

## 33. Kuroda-san, 2026-12-18 10:00 AM (May–Nov CSVs: production dump to a dev environment?)
Part of his reply to the Lead's combined message of 2026-12-17; the B2B part (G1 sign-off) is in `research/CAP/REF-CAP-19-B2B-G1-Feedback-Round2-20261217.md` §4.
> ASCI-29 to 33
> - I'm checking the deadline with Accounting.
> - Question: would it be easier to dump production data to a dev environment and run the existing batch for May-Nov, instead of a separate read-only process?
> - Please note dev04 DB is frozen until 12/21 and the ASCH test data / HCI sync should not be overwritten.

Note (Kiro): open decision for the Lead — how to produce the corrected May–Nov CSVs (production dump to a non-dev04 environment and run the fixed batch, vs a read-only script). dev04 cannot be used (frozen until 12/21; ASCH data must be kept). Deadline from Accounting pending.

## 34. Kuroda-san, 2026-12-21 11:16 AM and 11:30 AM; Lead 11:43 AM; Kuroda-san 12:31 PM (no prod DB fix; May–Nov CSVs from a prod dump on dev04)
cc: Patrick-san (Roi Patrick Florentino), Glenn-san, Harvey-san.
> **Kuroda-san 11:16 AM:** Sorry we may not need to correct data in prod. Let me sort out
>
> **Kuroda-san 11:30 AM:** Since the cause of discrepancies was the wrong logic on Accounting System, we don't need to fix prod DB. Sorry for confusing.
>
> [Plan]
> 1. Prod DB dump
> 2. Load to dev04
> 3. Run the fixed batch for 202605 to 202611 in order
>
> [Note]
> - dev04 runs the same code as today's production release (with fix 1 and fix 2).
> - Nothing is sent to freee from dev04. We only need the CSVs.
> - If log rows for those months already exist in the dump, they are replaced, not duplicated.
> - After the run, please provide them to me.
> - I'll check a diff against the original prod CSVs (by charge_id and target_ym). The dump is current data, so some differences may come from data changed after each month's run. I will check that only the known charges changed.
>
> For each step plz let me know the schedule once you find out. Thank you.
>
> **Lead 11:43 AM:** Thank you for the clarification Kuroda-san. Regarding the plan, first we need to have the ASC deployed to production before we can ask devops to get a db dump.
>
> **Kuroda-san 12:31 PM:** Yes sure Noel san, plz

Note (Kiro, 12-21): supersedes the 12-18 open question (§33) and the earlier "DB correction in January" plan (§29–§30): **no production DB correction**; the corrected May–Nov CSVs come from a production dump loaded to dev04 with the fixed batch run month by month (202605 → 202611). Precondition met: ASC released to production 12-21 (LDRM-3031). Next: ask DevOps for the dump and share the schedule per step. Points to settle before the dump (not raised with Kuroda-san yet):
- **dev04 data is overwritten** — Glenn-san's ASCH test data, the planned HCI sync, and the dev04 data for B2B QA (1/11–1/13). Agree the order (May–Nov run first, then rebuild ASCH / B2B data, or the reverse).
- **"Replaced, not duplicated" to verify in code** — the Pre command's delete is scoped by `target_ym` (ASC-307); whether the Final path deletes before inserting was not checked (earlier finding: Final only inserts).
- **dev04 code** — `deployment/dev04` has the fixes plus dev04-only changes; to match production exactly, deploy `main` (`87838d7`) to dev04 for the run.
- **Production data on dev04** — confirm with DevOps whether masking is required.
