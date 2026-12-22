# REF-ASCH2027-05 — Slack: shareholder refund correction, test data, HCI on dev04 (2026-12-11 → 12-14)

## Document Info

| | |
|---|---|
| **Document type** | Reference (Slack thread record) |
| **Date** | 2026-12-14 (Created) |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Source** | ASCH Slack channel, thread 2026-12-11 15:05 → 2026-12-14 14:20 (pasted by the Lead 12-14) |
| **Status** | Reference |

> §1 is the thread as pasted. Only formatting changed: the two tables in Glenn-san's 11:47 message were flattened in the paste and are rebuilt as Markdown tables with the same text. Kiro's notes are in §2 onward.
>
> REF-ASCH2027-04 stays reserved for the 11-24 requirements page (not yet captured).

## 1. Thread (verbatim)

**Hayato Kuroda [20261211 3:05 PM]**

Hi @Glenn san @Noel san cc: @Roi Patrick Florentino

Regarding ASCH, I found 1 requirement discrepancy as for the refund of shareholder benefit.

https://bizmates.atlassian.net/wiki/x/AwDSIgE

replies:

**Glenn [20261211 3:39 PM]**

This is noted @Hayato Kuroda san. We need to update the documents, codes and implementation and kiro docs and test cases/scenarios needed on our end

**Hayato Kuroda [20261211 3:44 PM]**

@Glenn san

Would id be possible to proceed without affecting high priority fixes like ASCI bugs or ASCA b2b?

**Glenn [20261211 4:12 PM]**

It's not possible w/o affecting ASCi/ASCAB2B data since proceeding with ASCH while doing our high priority fix and testing on ASCI tickets/ASCA b2b, it will affect our current data. There is a chance we can insert data from DB by importing from HCI/CDB though it's quite difficult on our end. We might need some work around without affecting the current ASCI/ASCA B2B data present in dev04. cc @Roi Patrick Florentino san @Noel san @Throy san @Cristoff Danganan san @Harvey san

**Hayato Kuroda [20261211 4:36 PM]**

@Glenn sa

I checked the remote branches. The ASCH branches only have the old spec-01 kiro docs (Jul/Aug), and there is no shareholder logic in them. The ASCA/ASCI code already matches the corrected page.

Could you tell me which code you mean?

If it's unpushed ASCH work that sends CAP shareholder refunds to Coaching only, the fix is just to remove that branch and let the existing ASCA refund split handle it.

Otherwise I think only the test cases and kiro docs need updating.

Thank you.

**Hayato Kuroda [20261211 6:20 PM]**

Hi @Glenn san

Sorry but plz let me know the impact if I'm wrong.

I'd like to know it exactly, thank you..

**Hayato Kuroda [20261211 7:05 PM]**

@Glenn san

Thank you, I got it.

May I know what kind of data u need.

You need the similar CSV of DailyRate/MonthlyRateCalculation.csv,

or not only CSV you need actual eligible students in DB on dev04, or something else.

If only CSV are fine, I'll generate similar one as a sample (or maybe I did & shared before…).

**Glenn [20261211 7:09 PM]**

Ah thank you @Hayato Kuroda san ahh yes it's the same dailyrate/monthly rate.csv along with calculation summary. the data need is from ASCH eligible students affected by honki set with already taken lessons, I believe they are already available in prod if i'm not mistaken since the CDB and HCI are already deployed. So if imported to dev04, i believe the logic will follow

[20261211 7:11 PM] cc @Noel san @Throy san @Cristoff Danganan san @Harvey san

**Hayato Kuroda [20261211 7:16 PM]**

fmm, I see @Glenn san

If only we just deploy the HCI and CDB brach into our side, since it won't change DB, we could deploy them in dev04.

Am I correct?

If correct I think we run ASC batch then generate CSVs with eligible students.

For the way to reproduce eligible students, I wonder if we can ask to HCI team.

**Glenn [20261211 7:41 PM]**

Ahh no @Hayato Kuroda san, we are already ahead deployed. the HCI and CDB was already confrimed and deployed on dev04. Yes we will run ASC for January 2027, we are doing discussing this with Throy san of generating CSVs in January 2027 onwards to see if the Honki set will be present

**Glenn [20261214 11:10 AM]**

Good morning @Hayato Kuroda san @Noel san @Throy san @Cristoff Danganansan @Harveysan. cc @Roi Patrick Florentino san @Katie Medina san . Needed test data for dev04 is this: correct me if this needs change also @Noel san @Cristoff Danganan san But it's ok of not all of them are possible on current prod or hci/cdb team. Any source from HCI/CDB Team or from @Hayato Kuroda san and Devops teams is also ok.

Students and charges to create All must be B2C or B2E students living in Japan (§2). Half-price amounts are tax-inclusive: CAP Coaching 21,175, CIP 37,950 (§4.4b, §5). Lesson half price is the tier 2 price: daily 1 is 7,425, daily 2 is 10,725, and 15 per month is 7,425 (§4.1). The dates come from the PO workbook, which is still provisional.

P1, first month on the 1st: one CAP and one CIP student with a half-price first charge starting on the 1st (for example 1/1–1/31).

P2, first month starting mid-month: start 1/15, with the first-month and 6th-month half-price charges each spanning two months. Include the Lesson at the same dates.

P3, 6th month 50%: a 6th charge issued at half price by the charge batch, with the Lesson at half price on the first Lesson payment on or after the 6th Coaching charge (§9, 2026-11-06).

P4, cancel within 6 months: a student who cancels after the third charge. There should be no later charge and no negative row (§4.5).

P5, Lesson plan change (CAP): plan 1022 → 1023 on the renewal date, with the Coaching and App charges re-issued on the new plan.

P6, move between CIP and CAP (both directions): the move takes effect on the renewal date, and the 6th month stays at half price on the new plan.

P7, Lesson first, Coaching added later: a Lesson plan already running, with Coaching joining later and the first-month 50% on Coaching only. Use one CAP and one CIP student.

P8, refunds in a half-price month:

CAP and CIP: cooling-off, consumption-tax exemption, and full refund.

Shareholder benefit, CAP (changed last week): −19,800 on a 30-minute plan should give Coaching −17,991 / App −1,809.

Shareholder benefit, CIP: −19,800 should go all to Coaching.

Also one lesson-bundled CIP (plans 1029–1032) with a refund, to check the Lesson part goes on the Lesson charge (§4.4).

P9, monthly-count Lesson: CAP 1023 → 1027 (15 lessons per month) with taken-ticket data. The 6th month ticket price is 495 (990 halved), and leftover tickets expire in the month of the end date.

P10, immediate REST plus full refund: four cases. 10a and 10b happen before the January batch, so the contract is prorated in January. 10c and 10d happen after it, so the monthly rows stay on the original contract. CAP-382 must be deployed, so the App ends the same day as the Coaching.

P11, switch to B2B during the half-price first month: Lesson refund FLOOR(paid / contract days) × overlap days (§4.7). Coaching and App end dates are aligned by hand, with no refund, and there is no 6th-month 50% afterwards.

P12, refund executed in the next month: a half-price charge refunded after month end (tax exemption), booked in the execution month.

Controls (optional, one each): a full-price CAP student, a full-price CIP student, and a Coaching 15 min (10005) student, which is outside the Honki product list.

Outputs needed: Only Daily Calculation and Monthly Calculation csv is ok for now since there are some dependencies causing data corruption/erasure.

**Hayato Kuroda [20261224 11:21 AM]** *(date as pasted; sits between 12-14 11:10 and 11:47, so read as 12-14)*

Thanks @Glenn san

I checked the list against the calculation patterns sheet and It all matches, including the corrected CAP shareholder split in P8 & Daily and Monthly CSVs are enough (Monthly is needed for P9).

As discussed, let's start this after the current ASCx release on 12/21.

For the data, could the team create the students and charges on dev04 through HCI/CDB?

I can help with the expected values per pattern, and DevOps if you need

**Glenn [20261214 11:47 AM]**

Thank you @Hayato Kuroda san. Yes it's possible but not all of it. Thank you for checking the list. We'll start after the ASCx release on 12/21. cc @Noel san @Throy san @Cristoff Danganan san @Harvey san

Creating the data on dev04 through HCI/CDB: we can do part of it now. For all of it, the HCI code has to be deployed to dev04 first.

dev04 has CDB but not HCI. Its Honki product list only covers Coaching 10015 and App 10012. CIP Coaching 10025 and App 10022 aren't in it.

Can be created now (CAP and common cases): P1, P2, P4, P5, P8 (CAP), P9, P10, P11, P12, and the controls.

Needs HCI on dev04: every CIP 6th-month case in P3, P6 and P8 (the Lesson-bundled CIP plans), and P7 (first-month Coaching discount added after the Lesson).

Dates: charges created now get today's dates, so we'll shift them to the workbook dates with SQL. We'll run the charge batch with a target date for the renewals. Some eligibility rows may also need SQL, because the CDB store batch only picks up purchases inside the campaign periods.

Request to DevOps: please deploy feature/HCI/HCI-master to dev04 for bizmates.jp, MBTI_backend and MBTI_frontend after 12/21. HCI-master also brings newer CAP/CIP changes along, so please check this with the HCI team first. If that isn't possible, we can test the CIP and HCI cases on dev05, where HCI is already deployed.

Expected values: yes, please send them per pattern. We'll compare them with the Daily CSV, and with the Monthly CSV for P9.

Additonal info with help of Devin: Please double check @Noel san @Throy san @Cristoff Danganan san if needs correction

It can be done by some of it, not all. The data can be built on dev04, but the HCI code isn't there, so dev04 runs the older October Honki logic. Any scenario that expects the Honki 50% on CIP, or the new first-month Coaching discount, won't produce the expected charges on dev04.

What's missing: the dev04 Honki product list in both bizmates.jp and MBTI_backend is still the old one.

| Product list | dev04 | HCI-master |
|---|---|---|
| Coaching | 10015 only | 10015 + 10025 (CIP) |
| App | 10012 only | 10012 + 10022 (CAP/CIP App) |
| Lesson | 1, 2, 3, 4, 29 | same |

The other Honki parts are on dev04: the CDB store and maintain batches, and the charge-batch 6th-month half price.

| Scenario | On dev04? | Why |
|---|---|---|
| P1 first month on the 1st | Yes | The half-price first purchase already works for CAP and CIP: we saw 21,175 and 37,950 charges on dev04. Shift the dates with SQL, as we did before. |
| P2 start 1/15, spans two months | Yes (data) | Same as P1. The 6th-month part has the same limits as P3. |
| P3 6th month 50% | CAP only | Works for CAP 30-minute Coaching (10015) plus the Lesson. CIP 10025 isn't in the dev04 list, so CIP needs HCI-52. |
| P4 cancel within 6 months | Yes | |
| P5 CAP 1022 → 1023 | Yes | |
| P6 CIP ↔︎ CAP | No | The CIP side and the plan-change rules (HCI-11) are only in HCI. |
| P7 Lesson first, Coaching later | No | The first-month Coaching discount is HCI-62 (backend) and HCI-100 (frontend). You could fake the price with SQL, but that wouldn't test the logic. |
| P8 refunds in a half-price month | Yes (data) | Admin REFUND with amounts typed by hand. The Coaching/App split is calculated in the ASCH output, not in the data. The CIP-with-Lesson refund depends on the CIP 50% case, so it needs HCI. |
| P9 15/month Lesson, 495 ticket | CAP yes | Product 29 and 10015 are in the list. Ticket data comes from booking lessons or SQL on trn_ticket. |
| P10 immediate REST + full refund | Yes | CAP-382 and CIP-218 are both on dev04. |
| P11 switch to B2B | Yes | The corporate prorated refund exists. Align the Coaching/App end dates by hand with SQL. |
| P12 refund the next month | Yes | Use REFUND DATE. |
| Controls | Yes | |

Constraints that apply to every scenario

January dates: purchases made now get today's dates, so shift them with SQL afterwards. Renewals can be simulated with php oil r charge <target_date>; the charge batch accepts a target date.

6th-month eligibility rows: these come from MBTI cdb:store-honkiset-eligible-students --campaign-ids=1,2. It only finds purchases inside the campaign periods (schedule rows 324 and 334). For January test students you'll probably need to insert trn_campaign_discount_eligibility rows by SQL, with the payout date equal to the 6th Coaching charge date.

App 10022 isn't in the dev04 list. The bundle App is ¥0, so its price is unaffected. I haven't checked whether the eligibility check needs a matching App row, so the CAP 6th month may still be skipped.

Shareholder split logic: I couldn't find where the "changed last week" rule (Coaching −17,991 / App −1,809) lives. The dev04 monthly rate task was last changed 2026-01-14. Please send the ticket or branch name and I'll check it.

**Hayato Kuroda [20261214 11:56 AM]**

@Glennsan

thanks for the detailed check.

Two corrections:

Product 10022 is the App for both CAP and CIP (CAP = Coaching 10005/10015 + App 10022, see BundleDetectionService in the accounting repo).

10012 is the old standalone App. So without HCI, the CAP 6th-month cases (P2, P3, P5, P9) may also be skipped on dev04, as Devin noted.

Could you check this with the HCI team when you ask about the deploy?

Shareholder split: the logic is in accounting_related_system_for_freee, not in bizmates.jp.

See RefundLinkageResolver / RefundAppRowWriter (test: RefundShareholderCashbackTest).

It is already on deployment/dev04. The code has not changed. Only the requirements page was corrected last week.

Expected values:

the patterns workbook has P2, P4-P7 and P9-P12.

For P1, P3 and P8, plz use the requirements page (§4.4, §4.4b, §5).

For the controls, the normal ASCA / ASCI booking applies (no Honki discount). If you need row-level values for any of these, let me know.

Given the January deadline, yes if the HCI deploy to dev04 takes time, I think we should go with dev05 for the CIP / HCI cases.

**Glenn [20261214 12:44 PM]**

@Hayato Kuroda san thanks for the corrections. Both match the code on deployment/dev04 of the accounting repo.

Plan (after the ASCx release on 12/21)

dev04 (non-HCI cases): P1, P4, P8 (CAP shareholder, cooling-off, tax exemption, full refund), P10, P11, P12 and the controls.

dev05 (CIP / HCI cases): P3 and P6, the CIP parts of P8, and P7.

P2, P3 (CAP), P5, P9: these depend on the CAP 6th month, which needs HCI because App 10022 isn't in the dev04 Honki list. We'll confirm with the HCI team when we ask about the deploy. If it isn't on dev04 by our start, we'll run them on dev05 too.

Questions for the HCI team / DevOps — I will ask devops/HCI team for this

Can feature/HCI/HCI-master be deployed in said dates? and how long would it take?

Does dev05 have the current HCI-master, the CDB batches, and the ASCx accounting batch, so we can get the Daily and Monthly CSVs there?

Do HCI's DB dumps on dev05 already include students that match any pattern?

**Hayato Kuroda [20261214 12:53 PM]**

@Glenn san

Thank you.

A few points wanna add:

dev05: As far as I know, the ASC accounting batch is not available on dev05, I think. The accounting repo only has deployment branches for dev04, dev10 and prod.

So we probably can't get the Daily / Monthly CSVs on dev05.→ Please treat Q1 (deploying HCI-master to dev04) as the priority.

For Q2, please confirm with Patrick san whether ASC can run on dev05 at all.

P8 CIP: Since the CIP first-month half price already works on dev04, the CIP refunds in P8 (cooling-off, tax exemption, full refund, shareholder) should be possible on dev04 too.

Only the Lesson-bundled CIP (1029-1032) would need HCI.

Expected values: the patterns workbook has P2, P4-P7 and P9-P12.

For P1, P3 and P8, please use the requirements page (§4.4, §4.4b, §5). For the controls, the normal ASCA / ASCI booking applies (no Honki discount).

If you need row-level values for any of these, let me know.

Thank you.

**Glenn [20261214 12:56 PM]**

cc @Roi Patrick Florentino san @Noel san

**Glenn [20261214 1:52 PM]**

Noted on the additon @Hayato Kuroda san. Here is the feedback from HCI team:

We asked the HCI team and DevOps two questions:

Can feature/HCI/HCI-master be deployed to dev04 before January, and how long would it take?

Can the dev04 ASC code be merged into dev05 so we can generate the ASC output for Honki Set there? As far as we can see, dev05 doesn't have the ASCH code.

Answer from DevOps (Paolo):

Yes, deploying HCI to dev04 is possible. They suggests waiting until after the Dec 15 deployment, so it only needs a sync with main.

This is also possible after the Dec 15 deployment, again as a sync with main. We'll need to coordinate with Efren, because he is handling HCI Phase 2 on dev05.

And I believe in dev05 we have not yet the asc codes there, and after the deployment on Dec 15, we can pull them and put to dev04 and proceed.

**Hayato Kuroda [20261214 2:00 PM]**

Thank you @Glenn san

So we don't need ASC on dev05 or coordination with Efren san.

Two requests:

Timing: please sync HCI to dev04 after the ASCx release on 12/21, not right after 12/15, so the final ASCx testing and the ASCI / ASCA B2B data aren't affected (HCI DB migrations included).

Scope: plz sync all three repos (bizmates.jp, MBTI_backend, MBTI_frontend), so the dev04 Honki product list includes 10022 and 10025.

Thank you.

**Glenn [20261214 2:20 PM]**

@Noel san @Throy san @Cristoff Danganan san cc @Harvey san @Roi Patrick Florentino san. Kindly line up the two request on code based merging and deployment to dev04. Thank you

## 2. Where the thread landed (as of 12-14 14:20)

| Topic | Current position | Source |
|---|---|---|
| Requirement change | Shareholder-benefit refund: CAP splits Coaching/App; CIP goes all to Coaching. Requirements page corrected; code not changed. | Kuroda 12-11 15:05, 16:36; 12-14 11:56 |
| What needs updating | ASCH test cases and Kiro docs only. ASCA/ASCI code already matches. | Kuroda 12-11 16:36 |
| Start | After the ASCx release on 12/21. | Kuroda 11:21; Glenn 11:47 |
| Outputs | Daily and Monthly CSV (Monthly for P9). | Glenn 11:10; Kuroda 11:21 |
| Environment | dev04 only. ASC is not on dev05, so no Efren-san coordination. | Kuroda 12:53, 14:00 |
| HCI sync | HCI to dev04 **after 12/21**, all three repos, HCI DB migrations included, so the Honki list has 10022 and 10025. DevOps (Paolo) says it is a sync with main after the Dec 15 deploy. | Glenn 13:52; Kuroda 14:00 |
| Ask to devs | Noel / Throy / Cristoff to line up the merge and deploy requests (timing + scope). | Glenn 14:20 |
| Expected values | Workbook: P2, P4–P7, P9–P12. Requirements page §4.4 / §4.4b / §5: P1, P3, P8. Controls: normal ASCA/ASCI booking. | Kuroda 11:56, 12:53 |

### Case placement

| Group | Cases | Basis |
|---|---|---|
| dev04 now | P1, P4, P8 CAP (shareholder, cooling-off, tax exemption, full refund), P8 CIP (same four), P10, P11, P12, controls | Glenn 12:44 + Kuroda 12:53 (P8 CIP) |
| dev04 after HCI sync | P2, P3, P5, P9 (CAP 6th month, needs App 10022 in the list); P3 CIP, P6, P7; lesson-bundled CIP refund (1029–1032) | Kuroda 11:56; Glenn 12:44; Kuroda 12:53 |
| dev05 | Dropped (ASC batch not there) | Kuroda 12:53, 14:00 |

## 3. Kiro checks (2026-12-14, accounting repo `origin/deployment/dev04` @ `17f2c3b9`)

Present on dev04 (confirms Kuroda-san 11:56):

- `app/Libs/RevenueAllocation/Refund/RefundLinkageResolver.php`
- `app/Libs/RevenueAllocation/Refund/RefundAppRowWriter.php`
- `tests/Feature/RevenueAllocation/RefundShareholderCashbackTest.php`
- `app/Libs/RevenueAllocation/BundleDetectionService.php`: CAP = Coaching {10005, 10015} + App 10022 (lines 27, 42–43, 242–243)

The test's worked example is **CAP 15-min, N = −19,800 → App −3,314 / Coaching −16,486** (test lines ~36–40, 477–500). Glenn-san's P8 is the **30-min** plan.

Arithmetic with the reference prices (Coaching 15 = 18,000, Coaching 30 = 36,000, App = 3,618; done by Kiro by hand, not run in code):

| Plan | Coaching share | Coaching (rounded toward 0) | App (remainder) |
|---|---|---|---|
| 15-min | 19,800 × 18,000 / 21,618 = 16,486.26 | −16,486 | −3,314 (matches the test) |
| 30-min | 19,800 × 36,000 / 39,618 = 17,991.82 | −17,991 | −1,809 (matches Glenn-san's P8) |

One rule gives both results, so Glenn-san's P8 values are consistent with the code. **Not yet confirmed:** the exact rounding lines in `RefundAppRowWriter` (the shell was not returning output), and the corrected requirements page (MCP refused it: outside `CONFLUENCE_SPACES_FILTER`).

## 4. Points for the Lead

1. **HCI on dev04: the thread contradicts itself.** Glenn-san 12-11 19:41 says HCI and CDB are already deployed on dev04. Glenn-san 12-14 11:47 (with Devin) says dev04 has CDB but not HCI. The later message, with Kuroda-san's 11:56 reply, is the current position.
2. **Release date.** Kuroda-san and Glenn-san call 12/21 "the current ASCx release". The tracker still shows the ASCA/ASCI release window as 12/14–12/17. Confirm which is current.
3. **ASCI-36/37 on dev04 before the HCI sync.** The fix-1 verification (ASCI-37) runs on dev04 and targets 12/21. If the HCI sync and its DB migrations land right after 12/21, ASCI-37 should be finished first, or its baseline data protected.
4. **"Sync with main".** DevOps' answer assumes HCI reaches main with the Dec 15 deploy. If that is true, syncing dev04 means merging main into each repo's dev04 deployment branch. That also brings any other main changes, as Glenn-san warned at 11:47 ("HCI-master also brings newer CAP/CIP changes along").
5. **ASCA B2B data on dev04.** Kuroda-san and Glenn-san both treat ASCA B2B as active work with dev04 data to protect. The tracker has B2B paused. Confirm.

## 5. Open items

- Line up the two requests (timing after 12/21; all three repos plus HCI DB migrations) and decide who raises the DevOps request.
- Update ASCH test cases and Kiro docs to the corrected page.
- Confirm the rounding rule in code and the page's §4.4 / §4.4b / §5 values.
- Ask the HCI team whether the CAP 6th-month eligibility needs App 10022 in the Honki list (Kuroda-san 11:56).
- Confirm with Patrick-san that ASC will not run on dev05 (Kuroda-san 12:53, Q2).
