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
