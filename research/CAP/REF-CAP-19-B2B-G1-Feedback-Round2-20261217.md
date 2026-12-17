# REF-CAP-19 — B2B CAP/CIP extension: G1 round 2 message and Kuroda-san's answers (2026-12-16 → 12-17)

## Document Info

| | |
|---|---|
| **Document type** | Research reference (stakeholder feedback capture, verbatim) |
| **Date** | 2026-12-17 (captured) |
| **Source** | ASCx team Slack channel, 2026-12-16 6:23 PM → 2026-12-17 3:20 PM, pasted by the Lead on 2026-12-17 |
| **Reviewed drafts** | Confluence AFH 4891639827 (ASCA Spec 03, v4), 4891377703 (ASCI Spec 02, v2), 4891476025 (grounding register, v5) |
| **Previous round** | `REF-CAP-18-B2B-G1-Feedback-Round1-20261203.md` |
| **Verdict** | Not signed off yet. All six round-2 questions answered; new deadline (release by 1/15) |
| **Captured by** | Noel Palo, Lead · assisted by Kiro |

---

## 1. Verbatim

> **Noel [2026-12-16 6:23 PM]**
> Good Day @Hayato Kuroda san cc: @Roi Patrick Florentino san
>
> Thank you for the round-1 review.
>
> Round 2 of the ASC B2B drafts is ready:
>
> ASCA Spec 03 (B2B CAP)
> ASCI Spec 02 (B2B CIP)
> Grounding report
>
> What changed
>
> Your answers are in (B2B scope = mst_plan.contract_type = 1 + product combination + App-present rule; guards B2B only; 10005951 not closed; student replacement on DEV04 early; lesson-included B2B CIP as expected; the two review fixes; 12 months at 10% example).
> Production check you asked for (Cristoff san, ASCI-38):
> contract_type 0 = 127 plans (1-2001), 1 = 14,663 plans, 2 = 3,213 plans (30000001 and up)
> Plans 1016-1032 are all 0, so B2C/B2E bundles cannot match the B2B rule
> 10005951 and 2001378011 are both 1, so the rule covers them with no special handling
> App 10022 on B2B plans: 0 charges
>
> Different Coaching / App end dates (Req 6.2): the batch skips the bundle and books it as today (Coaching full amount, App 0).
> The batch cannot fix the dates. Accounting cannot fix them either, so it needs a request to someone.
> This is written as a limitation.
>
> Visibility (Req 8):
> B2B skips and B2B refunds are written as outcome rows with a B2B reason code, counted in the run summary, and checked after each Pre run (so there is time before Final).
> A "0 items" message is sent when there is nothing.
>
> Questions
>
> Q1. Owner: who checks the B2B report after each Pre run, tells Accounting, and handles a fix when Accounting asks (e.g. aligning dates)?
> We think this is a management decision. It is needed before B2B goes live
>
> Q2. Is a dev-checked list enough for now (B2B CAP/CIP is about one order until the April plan revision), or should the batch add a B2B list to the Pre/Final email?
> The email is more work and touches the mail path.
>
> Q3. The production check found one B2B order with Coaching Intensive: order 100317741, student 308126, plan 20024605, created 12/3, 2027/1/4 to 4/3.
> Each month: Monthly-12 (product 17) 21,120 + Coaching Intensive 10025 36,575 + App 10012 1,375.
> Is this the one early case before April? Coaching Intensive + App = 37,950, the CIP half price.
> Is that intended?
>
> Q4. This order has a paid App 10012, not the 0-yen App 10022 that Sales described.
> Our rule looks for 10022, so the order would not be converted and stays booked as today.
> Should it be converted like a CIP bundle (then the charges would need App 10022 at 0 yen, and someone has to change them before the 202701 batch), or should it stay as it is?
>
> Q5. If B2B is released after the 202701 batch (Pre 2/1, Final 2/2), how should January be handled for this order?
> Q6. Schedule:
> the requirements are not signed off yet, and the 20 pd will not fit before the week of 1/11 (working days to 1/8 are shared with the ASCI fix, the release and ASCH testing).
> Since the batch runs once a month, we think the release only needs to be in place before the 202701 batch (Pre 2/1, Final 2/2), so missing 1/11 should be fine.
> B2B sells CAP/CIP from the April plan revision.
> Is it OK to move the target to before 2/1, or is there an earlier date Accounting needs?
>
> Thank you :bow:

> **Hayato Kuroda [2026-12-17 10:00 AM]**
> Hi @Noel san cc: @Roi Patrick Florentino
> Thank you for round 2.
>
> Q1 / Q2 Visibility and owner
>
> To confirm: B2B allocated rows go into the existing DailyRate / MonthlyRate CSVs, same as B2C/B2E CAP/CIP. The "B2B report" is only the list of exceptions the batch could not split (Req 8). Is that right?
> If so, my proposal is to add these exceptions to the existing {YYYYMM}_09_ErrorINfo CSV instead of a dev-checked list. It is already in the Pre and Final zip that goes to Accounting, so the mail code does not need to change.
>
> With this, Accounting can check the exceptions directly and request fixes (e.g. aligning Coaching / App dates) through Redmine, without anyone in between. This also works after I leave on 1/15.
> I am asking Accounting now whether they are OK with this, and will let you know.
>
> Points for G2: the meaning of the amount columns for B2B rows, passing the allocation result to where the CSV is built, and filtering by run_id.
>
> Q3-Q5 Order 100317741
> I'm not sure but it may be internal test data, but that is not confirmed. I have asked Throy san to check it in Metabase. Please keep Q3-Q5 open until then.
>
> Q6 Schedule
> Correction: B2B starts selling CAP/CIP from February 2027, not April. Plz update R-18 / R2-6 and the Introduction.
> Release within January (before the 202701 Pre on 2/1) is fine, so missing the week of 1/11 is OK.
>
> Thank you

> **Hayato Kuroda [2026-12-17 2:49 PM]**
> Hi @Noel san cc: @Soli Sahukar
> follow-up to my reply above.
>
> Q1/Q2 (B2B exceptions): Accounting agreed to the ErrorInfo approach. The flow is:
>
> B2B rows that cannot be allocated are listed in the existing 09_ErrorINfo file of the Pre run (1st business day, early morning)
> Accounting checks them and sends fix requests with the figures to IT via Redmine before the Final run (2nd business day, 18:00)So nobody needs to relay between Accounting and IT. Please write Req 8.4 this way instead of "through Kuroda-san".
>
> Q6 (timing), more precisely: Sales starts in January (orders are signed), and contracts start in February.
> But a customer may pay in January. Since the daily logic picks charges by paid_at month, a January-paid order would be processed in the 2/1 Pre run (202701).
> So the B2B logic needs to be in prod before the 2/1 run.
>
> Q3-Q5 (order 100317741) are now clear:
> Q3: A real customer order, not test data. It is an early order of the Executive Plan (CEP), a separate product from CIP, sold as a half-price trial.
> The match with half the CIP price is not a reason to treat it as CIP.
>
> Q4: Sales registered it manually in Admin, with paid_price set by hand. Lessons as 月12回 with a changed amount and App 10012 are intentional (sessions run on Zoom, not MyBizmates). Coaching 10025 was a registration mistake; Sales is fixing it to 10015 (30-min coaching) via Redmine.
>
> Q5: Please keep this order out of the B2B CAP/CIP rule. The release date does not affect it.
>
> How CEP month-end paid_price corrections reach revenue is a separate topic Im checking with Accounting.

> **Hayato Kuroda [2026-12-17 3:20 PM]**
> @Roi Patrick Florentino san @Noel san @Glenn san
> Regarding ASC for B2B (and ASCH if necessary to fix), Plz confirm the schedule to release by 1/15.
> Since that my last working day, biz team would like us to complet ASCx projects before I leave.
>
> Let me know if that's possible.
> Thank you.

> **Roi Patrick Florentino [2026-12-17 3:20 PM]**
> Good Afternoon @Hayato Kuroda san.
> Noted on this. Will do that and hold on to it.
> Thank you for the updates.

---

## 2. Decisions and what they change

| # | Answer | Effect on the drafts |
|---|---|---|
| D-1 | **Req 8 (Q1 / Q2):** B2B rows that cannot be allocated are listed in the existing `{YYYYMM}_09_ErrorINfo` CSV of the **Pre** run (1st business day, early morning). Accounting checks it and sends fix requests with the figures to IT **via Redmine** before the **Final** run (2nd business day, 18:00). No relay; works after Kuroda-san leaves. Accounting agreed (2:49 PM). | Req 8 rewritten: ErrorInfo instead of a dev-checked list; R2-1 / R2-2 closed. Req 6.2 limitation: fix request via Redmine. Outcome rows stay as the record. |
| D-2 | **G2 points:** meaning of the amount columns for B2B rows in ErrorInfo; passing the allocation result to where the CSV is built; filtering by `run_id`. | Listed as G2 design points in Req 8. |
| D-3 | **Order 100317741 (Q3–Q5):** a real Executive Plan (CEP) order, half-price trial, registered by hand in Admin; Monthly-12 with a changed amount and App 10012 are intentional (Zoom sessions); **10025 was a registration mistake, Sales is fixing it to 10015 via Redmine**; **keep it out of the B2B CAP / CIP rule**. | Out of scope: CEP orders. After the fix the order is 10015 + App 10012 → the App-present rule (App 10022) already leaves it out. ASCI Req 6.3 back to "0 B2B 10025 charges" (re-check after Sales' fix). |
| D-4 | **Q6 schedule:** B2B sells CAP/CIP from **February 2027** (not April). Orders are signed in January, contracts start in February; a January-paid order is processed in the **2/1 Pre run (202701)** because the daily logic picks charges by `paid_at` month → **B2B must be in production before the 2/1 run**. | R-18, Introduction, Target, Req 7 updated. |
| D-5 | **Deadline (3:20 PM):** release ASC for B2B (and ASCH fixes if needed) **by 1/15**, Kuroda-san's last working day; the business team wants the ASCx projects completed before he leaves. Patrick-san: "Noted… will do that". | Target = release by 1/15 (before the 2/1 run). Schedule to confirm (Lead / Patrick-san). |
| — | Separate topic (Kuroda-san checking with Accounting): how CEP month-end `paid_price` corrections reach revenue. | Not part of B2B CAP / CIP; links to the 11-26 CEP question. |
