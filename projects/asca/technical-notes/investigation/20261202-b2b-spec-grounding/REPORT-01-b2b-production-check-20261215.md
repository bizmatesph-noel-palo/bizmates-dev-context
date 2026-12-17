# REPORT-01 — B2B production check (ASCI-38): plan contract types and B2B CAP/CIP charges

## Document Info

| | |
|---|---|
| **Document type** | Investigation report (production read-only check, results and implications) |
| **Date** | 2026-12-16 (written) · queries run 2026-12-15 |
| **Author** | Noel Palo, Lead |
| **Assisted by** | Kiro (reading the CSVs, arithmetic, spec impact) |
| **Run by** | Cristoff-san, Metabase, Bizmates production DB (database name not recorded yet) |
| **Ticket** | ASCI-38 (under ASCI-15) |
| **Feeds** | ASCA Spec 03 and ASCI Spec 02 (G1 round 2); grounding register `REPORT-00-b2b-spec-grounding.md` rows R-2, R-3, R-21 |
| **Status** | Q1–Q6 done (ASCI-38 Done 2026-12-16); Q7 in ASCI-40. **Corrected 2026-12-16:** the first version said the order has no App charge; Q6 shows it has App 10012 |

## 1. Question

Kuroda-san (G1 round 1, 2026-12-03) set the B2B scope rule to the **plan's** `mst_plan.contract_type = 1` + product combination + App-present rule, and asked for a production check. We added two checks: the existing CAP/CIP plans 1016–1032 must not be `contract_type = 1` (or B2C bundles would be detected twice), and the release condition on B2B CAP/CIP charges.

## 2. Source files (same folder)

| Query | File | Run |
|---|---|---|
| Q1 all plans by `contract_type` | `query_result_2026-12-15_All plans by contract_type.csv` | 12-15, file saved 18:19 PH |
| Q2 `plan_id >= 20000000` by `contract_type` | `query_result_2026-12-15_ plan_id = 20000000 by contract_type.csv` | same |
| Q3 outliers + plans 1016–1032 | `query_result_2026-12-15_Outliers + existing CAPCIP plans (1016-1032 must NOT be 1).csv` | same |
| Q4 CAP/CIP products on `contract_type = 1` plans | `query_result_2026-12-15_Release condition (Req 7.2) CAPCIP products on B2B plans today.csv` | same |
| Q5 the B2B 10025 charges | `query_result_2026-12-15T19_27_37.173095002+09_00.csv` | 12-15 19:27 JST |

| Q6 other charges on the same student + order | `query_result_2026-12-16_Other charges on the same student + order.csv` (copied here from the ASCI-38 attachment) | 12-16 |

Cristoff-san posted all six results as a comment on ASCI-38 with the CSVs attached (12-16 morning) and closed the ticket. The comment names "Bizmates production DB" but not the database name.

## 3. Results

**Q1 — plans by `contract_type`**

| `contract_type` | Plans | min `plan_id` | max `plan_id` |
|---|---|---|---|
| 0 | 127 | 1 | 2001 |
| 1 | 14,663 | 10005951 | 2001378011 |
| 2 | 3,213 | 30000001 | 30013195 |

**Q2 — `plan_id >= 20000000`:** `1` = 14,662; `2` = 3,213.

**Q3:** plans 1016, 1017, 1018, 1019, 1022, 1023, 1026, 1027 and 1028–1032 are all `0`. Plans 10005951 and 2001378011 are both `1`. Plans 1020, 1021, 1024, 1025 are not in `mst_plan`.

**Q4 — charges on `contract_type = 1` plans:** 10005 = 12,617; 10015 = 1,266; 10022 = 0; **10025 = 3**.

**Q5 — the three 10025 charges**

| Charge id | Student | Plan | Order | Start | End | Paid price | Paid | Status | Paid at / created at |
|---|---|---|---|---|---|---|---|---|---|
| 3332555 | 308126 | 20024605 | 100317741 | 2027-01-04 | 2027-02-03 | 36,575 | true | 1 | 2026-12-03 17:20 |
| 3332556 | 308126 | 20024605 | 100317741 | 2027-02-04 | 2027-03-03 | 36,575 | true | 1 | 2026-12-03 17:20 |
| 3332557 | 308126 | 20024605 | 100317741 | 2027-03-04 | 2027-04-03 | 36,575 | true | 1 | 2026-12-03 17:20 |

Total 109,725. 36,575 is half of 73,150 (the tax-inclusive Coaching Intensive solo price, 66,500 + 10%). The reason for the half price is not known.

**Q6 — all charges of student 308126 on order 100317741 (9 charges, 3 per month)**

| Period | Product 17 (Monthly 12 lessons) | Product 10025 (Coaching Intensive) | Product 10012 (existing standalone App) | Month total |
|---|---|---|---|---|
| 2027-01-04 → 02-03 | 3332552: 21,120 | 3332555: 36,575 | 3332558: 1,375 | 59,070 |
| 2027-02-04 → 03-03 | 3332553: 21,120 | 3332556: 36,575 | 3332559: 1,375 | 59,070 |
| 2027-03-04 → 04-03 | 3332554: 21,120 | 3332557: 36,575 | 3332560: 1,375 | 59,070 |

All paid, status 1, paid at 2026-12-03 17:20. Product names from `domain-knowledge/plans-and-products.md`: 17 = 月12回プラン, 10012 = Bizmates App 標準コース (old standalone App; the CAP / CIP App is 10022). **36,575 + 1,375 = 37,950 per month**, the CIP half price in the Honki thread (75,900 / 2). This is an observation; the reason is not known.

## 4. What the results mean

1. **The scope rule holds.** Plans 1016–1032 are `contract_type = 0`, so the new rule cannot pick up B2C / B2E bundles. No exclusion is needed. Both outlier plans (10005951, 2001378011) are `1`, so the rule covers them with no special handling. B2B2C plans (`2`) start at 30000001, none below 30000000.
2. **Counts grew since the 11-20 check (register R-2):** B2B2C 3,204 → 3,213 (max 30013186 → 30013195); B2B 14,545 → 14,663. The two checks may count differently (11-20: `plan_id` range; now: `contract_type`).
3. **Volume for the App-present rule:** 13,883 coaching-only B2B charges (12,617 + 1,266) must stay out of detection.
4. **App 10022 on B2B plans = 0.** Kuroda-san's release condition (0 charges with 10022 on B2B plans) still holds.
5. **Product 10025 on B2B plans = 3, in one order.** The 11-20 check (R-3) reported 0 for 10022 and 10025, so this order is newer than that check (plan 20024605 is above the 11-20 maximum 20024537; created 12-03). It is very likely the "at most one early case before April" from Kuroda-san (11-17).
   - **Today:** CIP conversion accepts only plans 1028–1032, so the three charges are booked in full as Coaching Intensive.
   - **The order does have an App charge, but it is 10012 (old standalone App, 1,375 a month), not 10022.** *(The first version of this report said "no App charge" because Q4 counted only 10022. Q6 corrected it.)* The order also has a Monthly 12-lesson charge (product 17, 21,120 a month).
   - **After the B2B release:** the planned rule looks for App **10022** with the same student, plan, order and start date. This order's App is 10012, so the rule finds no App and leaves the order unconverted: Coaching Intensive keeps its full 36,575 and the App keeps 1,375. Nothing changes from today unless the order's product combination is changed. Whether a non-zero 10012 App is meant to be part of a B2B CIP bundle is a question for Kuroda-san: the Sales answers he relayed said the B2B App is always ¥0.
   - **Timing:** the charges start 2027-01-04, so January is booked by the 202701 batch (early February). If B2B is released after that batch, ASCA Spec 03 Req 7.3 requires comparing against the 202701 output.
   - **Conflict with the draft:** ASCI Spec 02 Req 6.3 says the 0-charge production check also covers 10025. With 3 charges the condition as written fails. It needs rewording and Accounting's decision.

## 5. Spec and register changes this causes (not yet applied)

| Where | Change |
|---|---|
| ASCA Spec 03, Out of scope / Glossary | Plan 10005951 is covered by the rule (`contract_type = 1`), no special handling; still not closed in Admin |
| ASCA Spec 03 Req 7.2 | Re-run done 2026-12-15 with the `contract_type` rule: 10022 = 0 |
| ASCI Spec 02 Req 6.3 | Reword the 10025 condition for order 100317741 |
| Register R-2 | New counts (section 4.2) |
| Register R-3 | 10022 = 0 still; 10025 = 3 (one order, created 12-03) |
| Register | New row R-28 for order 100317741 |

## 6. Questions for Kuroda-san (G1 round 2)

1. Is order 100317741 the early B2B case? Is the 50% price intended?
2. The order carries App **10012** at 1,375 a month, not the ¥0 App 10022. Is that expected for a B2B CIP order? Should it be converted like a CIP bundle (then the charges need App 10022 at ¥0, and who changes them, and by when, before the 202701 batch), or does it stay as booked?
3. If B2B is released after the 202701 batch, how should January be handled for this order (manual adjustment)?
4. Reword the "0 charges with 10025" condition for this known order?

## 6b. Answered 2026-12-17 (Kuroda-san; Throy-san's Metabase checks) — full record in `research/CAP/REF-CAP-19-B2B-G1-Feedback-Round2-20261217.md` §1 and §3

- **What the order is:** a real **Executive Plan (CEP)** order (half-price trial) of a real B2B customer (company 13231, department 13131; plan 20024605 "Executive_plan", `contract_type = 1`; sales rep `rep_id = 29`), registered by hand in Admin by Sales. Not test data.
- **Products:** Monthly-12 (product 17) with a changed amount (`sales_price` 14,400 → `paid_price` 21,120) and App 10012 (2,500 → 1,375) are intentional (sessions on Zoom). **10025 was a registration mistake; Sales is fixing it to 10015 via Redmine.**
- **B2B rule:** keep this order out. After the fix it is 10015 + App 10012, which the rule (App 10022 present) does not pick up.
- **Timing:** all 9 charges are paid on 2026-12-03, so the order is in the **202612 batch (Pre 1/1)**. No 202612 Monthly row (first ticket 2027-01-04); the lessons are recognized at ticket expiry (month 1 in 202703, months 2–3 in 202704). Other `paid_at`-based CSVs not checked (Throy-san). Freee invoice not loaded yet; Kuroda-san re-checks after the 1/1 run.
- **Metabase DB name:** "Bizmates (bizmates.jp)"; `log_freee_invoices` is in the same DB as `trn_charge` (Throy-san).
- CSVs: `result_query_1.csv` … `result_query_5.csv` in this folder (git-ignored; `result_query_2.csv` has the student's name).

## 7. Still needed (ticket ASCI-40, Cristoff-san) — *closed in substance 2026-12-17*

Kuroda-san (2:51 PM): "No further queries needed for now." Throy-san's queries covered Q7a, Q7b, Q7c and Q7d's intent. ASCI-40 can be closed (Lead's call).

Q6 is done. **Q7** (created 2026-12-16 as **ASCI-40**, under ASCI-15):

- Q7a: all charges of student 308126, with `sales_price` next to `paid_price` (is the 37,950 a plan price or a typed price?).
- Q7b: the student row (`contract_type`, `source_contract_type`, `department_id`, created date).
- Q7c: plan 20024605: name, department / company (real or test), and the products the plan carries (does the plan itself carry App 10012?).
- Q7d: who else has charges on plan 20024605.
- Q7e: which App product B2B plans normally carry (10012 vs 10022).
