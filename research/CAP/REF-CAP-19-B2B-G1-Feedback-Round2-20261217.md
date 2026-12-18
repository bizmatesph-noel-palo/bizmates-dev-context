# REF-CAP-19 — B2B CAP/CIP extension: G1 round 2 message and Kuroda-san's answers (2026-12-16 → 12-17)

## Document Info

| | |
|---|---|
| **Document type** | Research reference (stakeholder feedback capture, verbatim) |
| **Date** | 2026-12-17 (captured) |
| **Source** | ASCx team Slack channel, 2026-12-16 6:23 PM → 2026-12-17 3:20 PM, pasted by the Lead on 2026-12-17 |
| **Reviewed drafts** | Confluence AFH 4891639827 (ASCA Spec 03, v4), 4891377703 (ASCI Spec 02, v2), 4891476025 (grounding register, v5) |
| **Previous round** | `REF-CAP-18-B2B-G1-Feedback-Round1-20261203.md` |
| **Verdict** | **G1 signed off 2026-12-18** (§4). All six round-2 questions answered; release by 1/15 |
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

---

## 3. Order 100317741 check (Kuroda-san and Throy-san, 2026-12-17) — verbatim

Same channel, in parallel with the round-2 answers above. Throy-san's tables are rebuilt as Markdown tables with the same text. CSV results: `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/result_query_1.csv` … `result_query_5.csv` (git-ignored; `result_query_2.csv` contains the student's personal name — do not copy it into docs).

> **Hayato Kuroda [2026-12-17 10:00 AM]**
> Good morning @Throy san cc: @Noel
> Could you check one order in production via Metabase?
> It came up in the B2B CAP/CIP production check (ASCI-38).
>
> Order 100317741 / student 308126 / plan 20024605, created 2026-12-03, contract 2027-01-04 to 04-03.
> Each month: Monthly-12 (17) 21,120 + Coaching Intensive (10025) 36,575 + App (10012) 1,375. Coaching + App = 37,950, the Honki campaign CIP half price, on a B2B plan.
> It looks like internal test data, but it is in production as paid, so I want to confirm what it is.
>
> What I need:
>
> Student name, company and department (is it an internal / test account?)
> All charges of this order and student: paid_at and status
> Who created it and why, if you can tell (Admin log, a ticket, a test)
>
> Queries (adjust column names if they differ):
> ```sql
> -- charges
> SELECT c.id, c.order_no, c.student_id, c.plan_id, p.name AS plan_name,
> c.product_id, pr.name AS product_name, c.paid_price, c.paid, c.paid_at,
> c.status, c.charge_type, c.contract_type, c.start_date, c.end_date,
> c.created_at, c.updated_at
> FROM trn_charge c
> LEFT JOIN mst_plan p ON p.plan_id = c.plan_id
> LEFT JOIN mst_product pr ON pr.product_id = c.product_id
> WHERE c.order_no = 100317741 OR c.student_id = 308126
> ORDER BY c.start_date, c.product_id;
>
> -- student, company, department
> SELECT s.student_id, s.last_name_en, s.first_name_en, s.last_name_kanji, s.first_name_kanji,
> SUBSTRING_INDEX(s.email, '@', -1) AS email_domain,
> s.contract_type, s.status, s.company_id, co.name AS company_name,
> s.department_id, d.name AS department_name
> FROM trn_student s
> LEFT JOIN mst_company co ON co.id = s.company_id
> LEFT JOIN mst_department d ON d.id = s.department_id
> WHERE s.student_id = 308126;
>
> -- plan owner
> SELECT p.plan_id, p.name, p.contract_type, p.department_id,
> d.name AS department_name, d.company_id, co.name AS company_name
> FROM mst_plan p
> LEFT JOIN mst_department d ON d.id = p.department_id
> LEFT JOIN mst_company co ON co.id = d.company_id
> WHERE p.plan_id = 20024605;
> ```
>
> Why it matters: if paid_at is in December, the 202612 batch (Pre 1/1) will write January to March of this order into the CSV and send it to Freee.
> If it is test data, it needs to be removed or voided before 1/1.
> Cristoff san's ASCI-40 covers how the order was set up, so please share the result with him too.
>
> Thank you

> **Throy [2026-12-17 10:46 AM]**
> Good morning @Hayato Kuroda san ,
> cc: @Noel san,
>
> Here are the results for order 100317741 from production (Metabase, read-only).
>
> 1. Student / company / department
> • Student 308126 is a B2B student (contract_type 1, status 1) of コベルコ建機株式会社, 総務人事部 人事グループ (company 13231, department 13131), with a kobelco.com email address.
> • Plan 20024605 (Executive_plan, B2B) belongs to the same department.
> • It does not look like an internal or test account.
>
> 2. Charges (order and student)
> The student has only the 9 charges of this order (3 months × 3 products):
> • 2027-01-04 to 02-03, 02-04 to 03-03, 03-04 to 04-03
> • each month: 17 (月12回) 21,120 / 10025 (超本気プラン) 36,575 / 10012 (App) 1,375
> • All 9: paid = true, status = 1, charge_type = 1 (bank transfer), department_id = 13131
> • paid_at = agree_at = created_at = 2026-12-03 17:20, so all three months were registered and marked paid at the same time.
>
> Since paid_at is in December, the 202612 batch on 1/1 will include this order.
>
> 3. Who created it
> • operator = 0 on all 9 charges. This is normal for B2B: all B2B charges created since 2026-11-01 (17,453 charges / 322 orders) have operator = 0, so trn_charge does not record who registered the order.
> • rep_id = 29 (sales rep) is set on all 9 charges. This is probably the best person to confirm why the order exists.
> • So far nothing points to test data: it is a real company department, a real company email domain, and a sales rep is assigned.
>
> Price check (sales_price vs paid_price)
> • 10025 Coaching 超本気: 33,250 → 36,575 (= × 1.1; 33,250 is half of the 66,500 reference price)
> • 10012 App: 2,500 → 1,375 (half price)
> • 17 月12回: 14,400 → 21,120. This does not match (14,400 × 1.1 = 15,840).
> Could you or the sales team confirm whether 21,120 is the agreed price for this company? The Freee CSV uses paid_price.
>
> Queries and results (attached)
> Results of your 3 queries are attached as result-query-1 to 3. I also ran these two:
> ```sql
> -- 4. Who created it / price (result: query_result_4)
> SELECT c.id, c.start_date, c.product_id, c.sales_price, c.paid_price,
>        c.operator, c.rep_id, c.employee_code, c.department_id, c.agree_at, c.transaction_id
> FROM trn_charge c
> WHERE c.order_no = 100317741
> ORDER BY c.start_date, c.product_id;
>
> -- 5. Is operator = 0 normal for B2B? (result: query_result_5 → operator 0, 17,453 charges, 322 orders)
> SELECT operator, COUNT(*) AS charges, COUNT(DISTINCT order_no) AS orders
> FROM trn_charge
> WHERE contract_type = 1 AND created_at >= '2026-11-01'
> GROUP BY operator
> ORDER BY charges DESC;
> ```
>
> @Cristoff Danganan san, sharing this for ASCI-40.
>
> Please let me know if you need anything else. Thank you!

> **Hayato Kuroda [2026-12-17 2:13 PM]**
> Hi @Throysan, thank you again for checking order 100317741.
> Could you run 2 more queries in Metabase for the same order?
>
> Lesson tickets (do the charges have trn_ticket rows, and what are the validity dates?)
> ```sql
> SELECT c.id AS charge_id, c.product_id, c.paid_price,
> sp.id AS student_product_id, sp.main_product, sp.status AS sp_status,
> sp.start_date, sp.end_date,
> t.id AS ticket_id, t.ticket_type, t.start_datetime, t.end_datetime
> FROM trn_charge c
> JOIN trn_student_product sp ON sp.charge_id = c.id
> LEFT JOIN trn_ticket t ON t.student_product_id = sp.id
> WHERE c.order_no = '100317741'
> ORDER BY c.id, t.id;
> ```
> 2. freee invoice log (accounting DB)
> ```sql
> SELECT id, invoice_number, partner_id, partner_name, issue_date, due_date, payment_date, total_amount
> FROM log_freee_invoices
> WHERE invoice_number LIKE '100317741%'
> ORDER BY issue_date;
> ```
>
> Note: log_freee_invoices is cleared and reloaded from freee on every batch run, so an empty result may only mean the invoice was not in freee at the last run.
> If Metabase cannot reach the accounting DB, please let me know.
>
> Thank you

> **Throy [2026-12-17 2:37 PM]**
> Hi @Hayato Kurodasan, here are the results for the 2 queries (production, Metabase, read-only).
> Both were run on the Bizmates DB ("Bizmates (bizmates.jp)"). log_freee_invoices is in the same DB as trn_charge.
>
> 1. Lesson tickets
>
> | charge_id | product | paid_price | student_product_id | main_product | sp_status | sp_start | sp_end | tickets | ticket_type | ticket_status | ticket_start | ticket_end |
> |---|---|---|---|---|---|---|---|---|---|---|---|---|
> | 3332552 | 17 月12回 | 21,120 | 3289311 | 1 | 1 | 2027-01-04 | 2027-02-03 | 12 | 3 | 1 | 2027-01-04 01:00 | 2027-03-04 00:59 |
> | 3332553 | 17 月12回 | 21,120 | 3289312 | 1 | 1 | 2027-02-04 | 2027-03-03 | 12 | 3 | 1 | 2027-02-04 01:00 | 2027-04-04 00:59 |
> | 3332554 | 17 月12回 | 21,120 | 3289313 | 1 | 1 | 2027-03-04 | 2027-04-03 | 12 | 3 | 1 | 2027-03-04 01:00 | 2027-05-04 00:59 |
> | 3332555 | 10025 超本気プラン | 36,575 | 3289314 | 0 | 1 | 2027-01-04 | 2027-02-03 | 0 | - | - | - | - |
> | 3332556 | 10025 超本気プラン | 36,575 | 3289315 | 0 | 1 | 2027-02-04 | 2027-03-03 | 0 | - | - | - | - |
> | 3332557 | 10025 超本気プラン | 36,575 | 3289316 | 0 | 1 | 2027-03-04 | 2027-04-03 | 0 | - | - | - | - |
> | 3332558 | 10012 App | 1,375 | 3289317 | 0 | 1 | 2027-01-04 | 2027-02-03 | 0 | - | - | - | - |
> | 3332559 | 10012 App | 1,375 | 3289318 | 0 | 1 | 2027-02-04 | 2027-03-03 | 0 | - | - | - | - |
> | 3332560 | 10012 App | 1,375 | 3289319 | 0 | 1 | 2027-03-04 | 2027-04-03 | 0 | - | - | - | - |
>
> • Product 17 (月12回) charges have 12 lesson tickets each (36 in total, ticket IDs 76299208–76299243). All 12 tickets of a charge have the same dates, valid for 2 months from the contract start.
> • Coaching (10025) and App (10012) charges have a student_product but no tickets.
>
> 2. freee invoice log
>
> | id | invoice_number | partner_id | partner_name | issue_date | due_date | payment_date | total_amount |
> |---|---|---|---|---|---|---|---|
> | (no rows for invoice_number LIKE '100317741%') | | | | | | | |
>
> Table status at the time of the check:
>
> | rows | min issue_date | max issue_date | last loaded (created_at) |
> |---|---|---|---|
> | 6,829 | 2024-11-15 | 2027-02-28 | 2026-12-02 18:00 |
>
> The order was created on 2026-12-03 17:20, after the last load, so the empty result only means it was not loaded into log_freee_invoices yet.
>
> Impact on the Monthly CSV
> Since the first ticket starts on 2027-01-04, the monthly calculation should not create a 202612 row for this order. The first row should be in 202701. I haven't checked the other CSVs that use paid_at yet.
>
> @Cristoff Danganan san, sharing for ASCI-40.
>
> Please let me know if you need anything else. Thank you!

> **Hayato Kuroda [2026-12-17 2:51 PM]**
> Thank you @Throy san
>
> With 12 unused tickets per charge, the lessons will be recognized when the tickets expire: the 1st month in 202703, and the 2nd and 3rd months in 202704 (the last charge expires at contract end). No 202612 lesson row, as you said.
> For the invoice, I will check again after the 1/1 run loads it.
>
> @Cristoff Danganansan
> for ASCI-40 Q7c: this is a real customer order of the Executive Plan (a separate product from CIP, half-price trial), registered manually by Sales.
> I have shared the details with Noel in the round-2 thread.
>
> No further queries needed for now.
> Thanks both

### What this adds (Kiro)

| Fact | Source |
|---|---|
| Real B2B customer: student 308126 (contract_type 1) of company 13231, department 13131; plan 20024605 "Executive_plan" (`contract_type = 1`) owned by the same department; sales rep `rep_id = 29`. Not test data | Throy-san 10:46; `result_query_2/3/4.csv` |
| All 9 charges paid by bank transfer (`charge_type = 1`), `paid_at = agree_at = created_at` = 2026-12-03 17:20 | Throy-san 10:46; `result_query_1.csv` |
| Prices: 10025 `sales_price` 33,250 → `paid_price` 36,575 (×1.1); 10012 2,500 → 1,375; **17 (月12回) 14,400 → 21,120 (not 14,400 × 1.1 = 15,840)** — Throy-san asked whether 21,120 is the agreed price; Kuroda-san's 2:49 PM answer (§1: "月12回 with a changed amount … intentional") covers it | `result_query_4.csv`; §1 |
| `operator = 0` on all B2B charges created since 2026-11-01 (17,453 charges / 322 orders): `trn_charge` does not record who registered a B2B order | `result_query_5.csv` |
| Lessons (product 17): 12 tickets per charge, valid 2 months from the charge start. Kuroda-san: recognized when they expire — month 1 in **202703**, months 2 and 3 in **202704** (the last charge expires at contract end); no 202612 lesson row | Throy-san 2:37 PM; Kuroda-san 2:51 PM |
| `log_freee_invoices` is in the Bizmates DB (Metabase "Bizmates (bizmates.jp)"); no row for this order yet (last load 2026-12-02 18:00, before the order); Kuroda-san re-checks after the 1/1 run | Throy-san 2:37 PM |
| **202612 batch (Pre 1/1):** `paid_at` is in December, so the order is in the 202612 batch (Kuroda-san 10:00 AM, Throy-san 10:46 AM). Monthly CSV: no 202612 row (first ticket 2027-01-04). Other `paid_at`-based CSVs: not checked (Throy-san) | Throy-san 2:37 PM |
| **ASCI-40 (Q7):** answered by Throy-san's queries and Kuroda-san's 2:51 PM note ("No further queries needed for now") | — |

---

## 4. G1 sign-off (Kuroda-san, 2026-12-18 10:00 AM) — verbatim

Team Slack channel. Reply to the Lead's combined message of 2026-12-17 (DB timing, B2B round 2 + plan, ASCH).

> **Hayato Kuroda [2026-12-18 10:00 AM]**
> Hi @Noel san
> cc: @Roi Patrick Florentino @Glenn @Throy
> Thank you for putting both specs together so quickly and for the plan to release by 1/15.
>
> ASCI-29 to 33
> - I'm checking the deadline with Accounting.
> - Question: would it be easier to dump production data to a dev environment and run the existing batch for May-Nov, instead of a separate read-only process?
> - Please note dev04 DB is frozen until 12/21 and the ASCH test data / HCI sync should not be overwritten.
>
> B2B G1 is signed off. Please go ahead with the design.
> - Notes for G2:
> -- The Final run can skip the daily-rate step. Then allocation does not run, so B2B cases for ErrorInfo should be read from the DB by run_id.
> -- What to do with a B2B case that cannot be fixed before the Final run.
> -- Small wording: "the 12/21 release shipped first" → "ships first".
>
> The draft plan works for us. If the release moves past 1/15, Soli san will be the contact on our side.
> Thank you

### What it decides

| # | Item | Effect |
|---|---|---|
| S-1 | **B2B G1 signed off** (ASCA Spec 03, ASCI Spec 02). "Please go ahead with the design." | Phase → G1 signed off 2026-12-18; G2 (design + tasks) starts — Harvey-san, Lead reviews before 12/23 |
| S-2 | **G2 note:** the Final run can skip the daily-rate step, so allocation does not run in Final; the ErrorInfo B2B cases must be **read from the DB by `run_id`** (not passed in memory from the allocation step) | ASCA Spec 03 Req 8.6 (new item d) |
| S-3 | **G2 note:** what to do with a B2B case that cannot be fixed before the Final run | ASCA Spec 03 Req 8.6 (new item e) — open design / Accounting decision |
| S-4 | Wording: Dependencies 1 "shipped first" → "ships first" | ASCA Spec 03 Dependencies 1 (also ASCI Spec 02 Dependencies 2) |
| S-5 | **Plan accepted** (G1 12/18 → G2 12/18–12/22 → dev 1/4–1/8 → QA 1/11–1/13 → release 1/14–1/15). If the release moves past 1/15, **Soli-san** is the contact on the business side | Target unchanged; contact recorded |
| S-6 | ASCI-29…33: Accounting deadline being checked; **proposal: dump production data to a dev environment and run the existing batch for May–Nov** (instead of a separate read-only process); **dev04 DB frozen until 12/21**; the ASCH test data / HCI sync on dev04 must not be overwritten | Not B2B — tracked under ASCI-29…33 (REF-01 / tracker) |
