# Requirements Document

**ASCA Spec 03 — B2B CAP Extension**

## Document Info

| | |
|---|---|
| **Spec** | ASCA Spec 03 — B2B CAP Extension (delta spec) |
| **Document type** | Requirements (G1) |
| **Phase** | **G1 signed off by Kuroda-san, 2026-12-18** (REF-CAP-19 §4). Next: G2 design + tasks (Harvey-san, Lead reviews before 12/23) |
| **Date** | 2026-12-02 (initial draft) · 2026-12-07 (round-1 feedback folded in) · 2026-12-16 (round 2: production check, limitations) · 2026-12-17 (round-2 answers: ErrorInfo + Redmine flow, CEP order out of scope, February sales start, release by 1/15) |
| **Author** | Noel Palo, Lead (Kiro-assisted) |
| **PM (sign-off)** | Hayato Kuroda (PdM) — **G1 signed off 2026-12-18**. Business-side contact if the release moves past 1/15: **Soli-san** |
| **SDM** | Patrick-san |
| **Audience** | PM (Kuroda-san), SDM (Patrick-san), Dev (Harvey, Cristoff, Throy), QA (Glenn) |
| **Companion spec** | `asci-spec-02-b2b-cip-extension` (CIP side; depends on this spec) |
| **Evidence** | Grounding register `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` — every criterion below cites a row there (G-, C-, S-, R- numbers) |
| **Sources** | Kuroda-san, Slack #prj_asch 2026-11-17 13:28, 2026-11-19 12:03 and 18:03, 2026-11-24 11:33 and 17:21; **G1 round-1 feedback 2026-12-03 17:43 (`research/CAP/REF-CAP-18-B2B-G1-Feedback-Round1-20261203.md`)**; Cristoff-san, Confluence AFH 4872699994 "B2B CAP/CIP Allocation Support — Investigation & Estimate" v7 (2026-11-23); code on `feature/ASCA/ASCA-master` @ `454e0d94` |
| **Effort** | 20.0 pd for both specs (Scope A, buffer included) — Cristoff-san's estimate [CF §0.6], not re-estimated here |
| **Target** | Separate release **by 2027-01-15** (Kuroda-san's last working day; business team request, 2026-12-17) and in any case **before the 202701 Pre run on 2/1** [R-32] — not in the 12/21 ASCA / ASCI release |

## G1 round 1 — answers received (Kuroda-san, 2026-12-03, REF-CAP-18)

| Round-1 question | Answer | Where it lands |
|---|---|---|
| Q1 B2B2C range | A `plan_id` range cannot separate B2B from B2B2C. **B2B scope = `mst_plan.contract_type = 1` + product combination + App-present rule.** | Req 1.1, 1.2, 1.5 [R-21] |
| Q2 Guards scope | **B2B plans only.** For B2C / B2E, CAP and CIP use different plans, so they can never share a group. | Req 3.4 [R-26] |
| Q3 Plan 10005951 | **Out of scope; do not close it in Admin** (avoid touching existing operations). | Out of scope [R-27] |
| Q4 Student replacement | **OK on DEV04, early** — right after the B2B Coaching + App test data exists, before G2. Check first with Cristoff-san whether the staging run was done. Glenn-san to do the LMS step; confirm LMS works against DEV04. **Add the original student's charges to the pass criteria.** | Req 6.4 [R-25] |
| ASCI Q1 Lesson-included B2B CIP | Yes, as expected. | ASCI-02 Req 1.4 |

## G1 round 2 — what changed and what we ask (2026-12-16)

**Production check done** (ASCI-38, Cristoff-san, Bizmates production, read-only, 2026-12-15/16; full results `REPORT-01-b2b-production-check-20261215.md` in the grounding folder) [R-28]:

| Check | Result | Effect on this spec |
|---|---|---|
| Plans by `mst_plan.contract_type` | 0 = 127 plans (1–2001); 1 = 14,663 (10005951–2001378011); 2 = 3,213 (30000001–30013195) | The rule in Req 1 holds |
| Existing CAP / CIP plans 1016–1032 | All `0` | No B2C / B2E bundle can match the B2B rule; no exclusion needed |
| Outliers 10005951, 2001378011 | Both `1` | Covered by the rule with no special handling (Out of scope updated) |
| App 10022 on B2B plans | 0 charges | Req 7.2 holds today |
| Coaching-only B2B charges | 10005 = 12,617, 10015 = 1,266 | Volume the App-present rule keeps out (Req 6.3) |
| Coaching Intensive 10025 on B2B plans | 3 charges, **one order** (100317741) with App **10012**, not 10022 | ASCI Spec 02; questions R2-3 to R2-5 below |

**Round-1 review points now answered:**
- **Different end dates (Req 6.2):** the batch skips the bundle and books the full amount on Coaching. It cannot correct the dates itself; this is stated as a **limitation** in Req 6.2.
- **Visibility (Req 8):** outcome rows with a B2B reason code + B2B counts in the run-end summary + a check after each Pre run. The **owner is not decided** (see R2-1).

**Questions for round 2:**

| # | Question | For |
|---|---|---|
| R2-1 | **Owner (management decision):** who checks the B2B report after each Pre run, who tells Accounting, and who aligns Coaching / App dates or fixes a skipped B2B bundle when Accounting asks (Req 6.2, Req 8.4). Needed before B2B goes live, not for G1. If no owner can be assigned, the alternative is to automate the report (see R2-2). | Kuroda-san / SDM (Jasser-san while Patrick-san is out) |
| R2-2 | **Report delivery:** is a dev-checked list enough for now (B2B CAP/CIP volume is about one order until the April 2027 plan revision), or should the batch add a B2B list to the existing Pre / Final email (more work, touches the mail path)? | Kuroda-san |
| R2-3 | **Order 100317741** (student 308126, plan 20024605, created 2026-12-03, 2027-01-04 → 04-03): each month has Monthly-12 (product 17) 21,120, Coaching Intensive 36,575 and **App 10012** 1,375. Is this the "one early case before April"? Coaching Intensive + App = 37,950, the CIP half price — is that intended? | Kuroda-san |
| R2-4 | Sales said the B2B App is always ¥0 with product 10022. This order has a **paid 10012** App. Should the B2B rule handle it (convert as a CIP bundle, so the charges would need App 10022 at ¥0 — who changes them, before the 202701 batch), or does it stay as booked (Coaching Intensive full amount, App 1,375)? | Kuroda-san / Accounting |
| R2-5 | If B2B is released after the 202701 batch (early February), how should January be handled for this order? | Kuroda-san / Accounting |
| R2-6 | **Schedule:** 20 pd is not done by the week of 1/11 (G1 not signed off; PH working days to 1/8: 12/16–12/18, 12/21–12/23, 12/28–12/29, 1/4–1/8, shared with the ASCI fix, the release and ASCH testing). B2B sells CAP/CIP from the April 2027 plan revision. Can the target move (e.g. late January or February), and what is the latest date that works for Accounting? | Kuroda-san / SDM |

**Round-2 answers (Kuroda-san, 2026-12-17 10:00 AM and 2:49 PM, REF-CAP-19):**

| # | Answer | Where it lands |
|---|---|---|
| R2-1 / R2-2 | B2B allocated rows go into the existing DailyRate / MonthlyRate CSVs like B2C / B2E. The exceptions the batch could not split are listed in the existing **`{YYYYMM}_09_ErrorINfo` CSV of the Pre run** (1st business day, early morning). **Accounting checks it and sends fix requests with the figures to IT via Redmine before the Final run** (2nd business day, 18:00). Nobody relays. Accounting agreed. | Req 8 rewritten; Req 6.2 limitation [R-30] |
| R2-3 to R2-5 | Order 100317741 is a **real Executive Plan (CEP) order** (half-price trial), registered by hand in Admin. Monthly-12 with a changed amount and App 10012 are intentional. 10025 was a registration mistake; **Sales is fixing it to 10015 via Redmine**. **Keep it out of the B2B CAP / CIP rule.** | Out of scope (CEP orders) [R-31] |
| R2-6 | B2B sells CAP / CIP from **February 2027** (not April): orders are signed in January, contracts start in February. A January-paid order is processed in the **2/1 Pre run (202701)** (daily logic picks charges by `paid_at` month) → B2B must be in production before the 2/1 run. **Release by 1/15** requested (Kuroda-san's last working day). | Introduction, Target, Req 7.4 [R-18, R-32] |

**G2 design points from Kuroda-san:** the meaning of the amount columns for B2B rows in ErrorInfo; passing the allocation result to where the CSV is built; filtering by `run_id`.

**Still open, not blocking G1:** the student-replacement check (Cristoff-san's staging result; whether LMS works against DEV04, Glenn-san) (Req 6.4). ASCI-40 is no longer needed for the spec (order explained by Kuroda-san).

## Introduction

CAP allocation detects Coaching + App bundles by `plan_id` 1016–1027 only [G-1, G-2]. B2B contracts use the company's department-course plan (14,663 plans with `mst_plan.contract_type = 1` in production on 2026-12-15, mostly `plan_id` 20000001 and up) [R-2, R-28], so a B2B student with Coaching + App is not detected: Coaching keeps the full amount and the App stays ¥0 [K-1117]. Accounting decided B2B CAP/CIP will not be sold until B2B allocation is released [K-1119a].

This spec extends CAP detection to B2B plans and adds the shared B2B plan-scope rule that ASCI Spec 02 reuses (code placement: shared logic in ASCA, pulled into ASCI; ASCA is the dependency [R-19]). B2B plans are identified by the **plan's** contract type (`mst_plan.contract_type = 1`), not by a `plan_id` range, because Admin can type any plan ID [R-21]. B2C / B2E behavior does not change.

B2B starts selling CAP/CIP from **February 2027**: orders are signed in January and contracts start in February; a January-paid order is processed in the 202701 batch (2/1 Pre) [R-18, R-32]. Production on 2026-12-15: no App 10022 charge on a B2B plan; the only B2B 10025 charges belong to an Executive Plan (CEP) order registered by mistake with 10025, which Sales is correcting to 10015 (order 100317741; out of scope) [R-3, R-28, R-29, R-31].

### Out of scope

- B2B refund **split** (Scope A: warning only, Req 4) [R-10].
- CIP (10025) conversion and refund for B2B — ASCI Spec 02.
- Fixes in LMS / bizmates.jp (e.g. if the student-replacement check fails) [CF §0.6 "Not included"].
- CSV changes — none needed: the batch CSVs do not filter on `plan_id`; the allocated amount is written into `paid_price` [R-20].
- B2B2C plans (`mst_plan.contract_type = 2`) — excluded by the scope rule (Req 1.5) [R-21].
- Plan 10005951 — **covered by the rule** (`contract_type = 1`, production 2026-12-15) with no special handling; it has no Coaching / App charges, so the App-present rule leaves it out. It is **not** closed in Admin [R-27, R-28].
- Any schema change — none needed [R-14].
- **Executive Plan (CEP) orders** — a separate product, registered by hand in Admin (e.g. order 100317741: Monthly-12, coaching and App **10012**). They stay out of the B2B CAP / CIP rule (Kuroda-san, 2026-12-17). The App-present rule (App **10022**) already excludes them; no special case is coded. How CEP month-end `paid_price` corrections reach revenue is a separate topic [R-31].

## Glossary

- **B2B plan:** a plan with `mst_plan.contract_type = 1` (the plan's contract type, set by the Admin screen button used to create it) [R-21].
- **CAP product combination:** Coaching 10005 or 10015 + App 10022 [S-4].
- **App-present rule:** a B2B coaching charge is a candidate only when an App 10022 charge exists for the same `student_id`, `plan_id`, `order_no` and `start_date` [R-4].
- **Existing CAP plans:** 1016–1027 (`CoachingAndAppPlanEnum`) [S-1].

---

## Requirements

### Requirement 1: Shared B2B plan-scope rule

**User Story:** As the accounting batch, I want one rule that recognizes B2B Coaching + App charges, so that CAP (this spec) and CIP (ASCI Spec 02) detect B2B bundles the same way.

#### Acceptance Criteria

1. THE system SHALL provide one reusable B2B plan-scope rule: a charge is in B2B scope WHEN its plan has **`mst_plan.contract_type = 1`** AND its product is a CAP or CIP coaching product or App 10022. [R-21, R-19]
2. THE rule SHALL use the **plan's** `mst_plan.contract_type` only. It SHALL NOT filter by `trn_charge.contract_type` or by the student's contract type (so it does not conflict with R-1, "no `contract_type` filter" on the charge). It SHALL NOT use a `plan_id` range. [R-21, R-1]
3. THE system SHALL enforce the App-present rule **inside the detection SQL**, so B2B coaching charges without an App are never loaded. [R-4; G-1]
4. THE existing CAP detection for plans 1016–1027 SHALL stay unchanged; the B2B rule SHALL be additive. [K-1119a; S-1, S-4]
5. B2B2C plans (`mst_plan.contract_type = 2`, created as 30000000 + `department_id`) SHALL be out of B2B scope. [R-21]
6. THE rule SHALL be exposed so ASCI Spec 02 can reuse it without copying it. [R-19]
7. THE plan enums (`CoachingAndAppPlanEnum`, `CoachingIntensivePlanEnum`) and `BundleType` SHALL stay unchanged; B2B plans are recognized by the rule in 1.1, not by new enum cases (Admin can create any plan ID). [R-21; register §2 enum check]

### Requirement 2: B2B CAP bundle detection and allocation

**User Story:** As Accounting, I want B2B Coaching + App bundles split like B2C ones, so that the App revenue is booked for B2B CAP contracts.

#### Acceptance Criteria

1. WHEN detecting bundles, THE system SHALL also select B2B-scope CAP coaching charges (10005, 10015) (Req 1), and SHALL load a B2B App charge (10022) **only when a CAP coaching charge shares its key** (`student_id`, `order_no`, `plan_id`, `start_date`, `end_date`). A B2B App that belongs to a CIP pair (10025 + 10022 on the same department-course plan) SHALL NOT be loaded by CAP detection. [R-22; G-1; S-4]
2. THE system SHALL group B2B charges with the existing key (`student_id`, `order_no`, `plan_id`, `start_date`, `end_date`), per Spec 01 Req 6.3–6.5. [R-12; C-1]
3. THE system SHALL treat a B2B group as a valid CAP bundle only WHEN it holds exactly one coaching charge (10005 or 10015) and exactly one App charge (10022), as for B2C. [C-1]
4. THE system SHALL allocate a valid B2B bundle with the existing 2-way formula and the existing reference prices (by `product_id`). [C-3, C-4]
5. THE system SHALL keep the existing balance rule: Coaching + App after allocation = the bundle total N. [Spec 01 Req 9.1 (V-1)]

### Requirement 3: Guards for B2B bundles

**User Story:** As the Lead, I want safety-net guards for cases Sales says should not happen, so that bad data is skipped visibly instead of booked wrongly.

#### Acceptance Criteria

1. IF a B2B CAP coaching charge (10005 / 10015) and a Coaching Intensive charge (10025) exist for the same student, plan, `order_no` and `start_date`, THEN THE system SHALL skip the group as V-3 and SHALL NOT allocate it. The **same case SHALL also be skipped on the CIP side** (ASCI Spec 02 Req 3.4), so **neither** side processes it and the Coaching / App stay at their site amounts; it is recorded per Req 8. [R-6, R-7, R-23; register §5 item 2]
2. THE system SHALL read 10025 **only for the check in 3.1**. A 10025 charge SHALL never enter a CAP bundle — otherwise the V-6 product-type check fails the run and the whole month stays unallocated, B2C included. [R-23]
3. IF a B2B bundle's App charge has a non-zero `paid_price`, THEN THE system SHALL skip it with the existing V-7 rule (V-3 skip + outcome row). [R-6, R-7; C-5]
4. IF a B2B group is incomplete or ambiguous, THEN THE system SHALL skip it as V-3, record it per Req 8, and SHALL NOT fail the run. [C-1, C-2, R-24]
5. THE guards in 3.1–3.2 SHALL apply to B2B plans only (confirmed: for B2C / B2E, CAP and CIP use different plans and can never share a group). [R-26]

### Requirement 4: B2B CAP refunds — Scope A (no split)

**User Story:** As Accounting, I want any B2B CAP refund made visible, so that it can be handled by hand while B2B refund support is out of scope.

#### Acceptance Criteria

1. WHEN a negative coaching charge (10005 / 10015) is found whose original charge is in B2B scope, THE system SHALL NOT split it into Coaching and App; the refund SHALL stay on the Coaching charge. [R-10]
2. THE system SHALL record each such refund per Req 8, with the student, plan, `order_no`, refund charge id and **refund amount**. *(New: today these refunds are ignored without a warning.)* [R-10, R-11; C-6; register §5 item 3]
3. THE record SHALL NOT fail the run or any other bundle. [R-10, R-16]

### Requirement 5: No change for existing data

**User Story:** As Accounting, I want proof that B2C / B2E results do not change, since B2C / B2E CAP will already be live when B2B is released.

#### Acceptance Criteria

1. WHEN the DEV04 UAT data is run with the 12/21 ASCA / ASCI release code and with the B2B code, THE results SHALL show **zero difference on every B2C / B2E row**. [R-16]
2. WHEN the November production data is run, THE results SHALL show no change on non-CAP/CIP rows, in particular B2B coaching-only charges. [R-16; R-4]
3. THE system SHALL NOT fail the whole month on a B2B check; a failing B2B check SHALL skip only that B2B bundle. [R-16, R-23]

### Requirement 6: Test data and DEV04 verification

**User Story:** As QA, I want B2B test data on DEV04 that covers the real ways B2B charges are created, so that B2B allocation can be verified before release.

#### Acceptance Criteria

1. THE team SHALL create DEV04 B2B test data: B2B plans with 10005 + 10022 and 10015 + 10022, multi-month contracts with the long-term discounts (6 months 5%, 12 months 10%), and B2B coaching-only charges. [R-9, R-4; CF D-8]
2. THE DEV04 cases SHALL include charges created through `post_regStudent()` and through the B2C→B2B switch (`prorated/refund.php addContract()`), and SHALL check that Coaching and App get the same dates through both. **IF the end dates differ, THEN** the bundle is skipped as V-3 (the CAP key includes `end_date`; the batch does not guess a pair) and recorded per Req 8. [R-13; C-1]
   - **Limitation (for Accounting):** the batch cannot correct the dates. The skipped bundle is booked as today: full amount on Coaching, App ¥0, and it is listed in the Pre run's ErrorInfo CSV (Req 8). To book it split, **Accounting sends a fix request with the figures to IT via Redmine before the Final run** (2nd business day, 18:00), and IT aligns the dates (Kuroda-san, 2026-12-17) [R-30]. What can be done after the Final run (a rerun of that month) is to be confirmed in G2.
   - Code check (bizmates.jp, Kiro, 2026-12-15): `addContract()` / `Order::computeExpireDate()` give Coaching and App the same end date when the admin enters the same start date and month count for both; different dates come from different inputs on the Admin form. If the DEV04 case shows that the switch path produces different dates anyway, a bizmates.jp fix is needed and is estimated separately.
3. THE DEV04 run SHALL include a detection volume check with B2B coaching-only charges present. [R-4]
4. THE team SHALL run the student-replacement check (LMS 受講生の入れ替え on a B2B student with Coaching + App) **on DEV04, right after the test data in 6.1 exists and before G2**, unless Cristoff-san confirms the staging run already gave a result. Glenn-san does the LMS step, after confirming LMS works against DEV04. Compare `trn_charge` before / after for **both students**. It SHALL pass WHEN: (a) the new student's Coaching and App charges keep the same dates, `order_no` and `plan_id`; and (b) the **original student's** Coaching and App charges are checked for whether they remain, whether their dates are shortened, and their `paid_price`, so that no revenue is booked twice. IF it fails, THEN the LMS / bizmates.jp fix is out of scope and estimated separately; the batch skips that bundle as V-3. [R-15, R-25; CF §0.5]

### Requirement 7: Release constraints

**User Story:** As SDM, I want the B2B change kept apart from the December release, so that the first live CAP/CIP batches are not put at risk.

#### Acceptance Criteria

1. THE B2B work SHALL be built on its own branch cut from `feature/ASCA/ASCA-master` and SHALL NOT be merged into the shared branch before the 12/21 ASCA / ASCI release. [R-16, R-19]
2. BEFORE release, THE team SHALL confirm there are **0 production charges with product 10022 on B2B plans** (`mst_plan.contract_type = 1`). *(Re-run with the plan contract-type rule on 2026-12-15 (ASCI-38): **0**. Run again just before release.)* [R-3, R-16, R-21, R-28]
3. IF the B2B release comes after the 202701 batch, THEN THE team SHALL also compare against the 202701 production output. [R-16]
4. THE release SHALL be separate and SHALL be in production **by 2027-01-15**, and in any case **before the 202701 Pre run on 2/1**, because January-paid B2B orders are processed in that run. *(Was: week of 2027-01-11, tentative.)* [R-17, R-32]
5. WHEN the ASCA-8 Metabase query is built (post-deployment), it SHALL NOT filter on `plan_id` 1016–1027, so B2B allocated rows are included. [R-20]

### Requirement 8: Visibility of B2B skips and Scope A refunds (ErrorInfo CSV + Redmine; agreed by Accounting 2026-12-17)

**User Story:** As Accounting, I want every B2B case the batch does not book automatically to reach me after each monthly run, so that I can handle it by hand.

#### Acceptance Criteria

1. THE system SHALL record each B2B guard skip (Req 3.1, 3.3), each B2B incomplete / ambiguous skip (Req 3.4) and each B2B Scope A refund (Req 4) as a **`log_alloc_bundle_outcomes` row** with a B2B reason code, so that they are counted with the run. *(Today detection-level V-3 skips are log-only and not counted in `skipped_count`.)* [R-24; C-2]
2. THE run-end summary SHALL include the number of B2B skips and B2B Scope A refunds. [R-24]
3. THE system SHALL keep the run status unchanged by these records (a run with only B2B skips still ends COMPLETED); visibility comes from the records and counts, not from failing the run. [R-16, R-24]
4. THE system SHALL list each B2B case recorded in 8.1 (student, plan, `order_no`, charge id, amount, reason) in the existing **`{YYYYMM}_09_ErrorINfo` CSV** of the **Pre** run (1st business day, early morning) and of the Final run. The file is already in the Pre / Final zip sent to Accounting, so the mail code does not change. **Accounting checks it and sends fix requests with the figures to IT via Redmine before the Final run** (2nd business day, 18:00). Nobody relays between Accounting and IT. [R-24, R-30]
5. **Limitation (for Accounting):** a listed B2B case is not booked split automatically. It stays booked as today (Coaching full amount, App ¥0, or the refund on Coaching only) until IT corrects it on Accounting's Redmine request (Req 6.2) or Accounting handles it by hand. [R-10, R-24, R-30]
6. **G2 design points (Kuroda-san):** (a) the meaning of the ErrorInfo amount columns for B2B rows (the existing header is invoice-oriented: 請求番号, 取引先ID, 取引先名, …); (b) passing the allocation result to where the CSV is built (`errorList` in `DailyRateCalculationPreLogic` / `SendJournalsDataLogic`, while allocation runs inside the daily-rate step in `CommonUtil`); (c) filtering by `run_id`, so only the current run's B2B cases are listed; **(d) the Final run can skip the daily-rate step, so allocation does not run in Final — the ErrorInfo B2B cases SHALL therefore be read from the DB (`log_alloc_bundle_outcomes`) by `run_id`, not passed in memory from the allocation step** (Kuroda-san, G1 sign-off 2026-12-18); **(e) what happens to a B2B case that cannot be fixed before the Final run** (to decide in G2 with Accounting). [R-30, R-33]

---

## Amends (notes added to the signed-off specs only after this G1 passes)

| Spec | Requirement | Change |
|---|---|---|
| `asca-spec-01-foundation` | Req 2.1, 2.6, 6.1, 6.2 | CAP detection also accepts B2B plans (`mst_plan.contract_type = 1`, Req 1–2 here); the enum membership check stays for 1016–1027 [S-1, S-2, S-4, S-5] |
| `asca-spec-01-foundation` | Req 10.1 | Test data also covers B2B plans (Req 6 here) [S-6] |
| `asca-spec-02a-cap-core-injection` | Scope | "CAP-only. Detection is CAP plans 1016–1027" → plus B2B CAP plans [S-7] |
| `asca-spec-02a-cap-core-injection` | Outcome recording | B2B detection skips and Scope A refunds also write outcome rows (Req 8 here) [R-24] |
| `asca-spec-02b-refund-allocation` | Scope | B2B CAP refunds are not split; recorded only (Req 4 here) [S-8] |
| `asca-spec-02c-allocation-detail-csv` | Req 2.2, 5.1 | Historical (CSV removed by ASCA-78); note only [S-9] |

Not changed: Spec 01 Req 6.3 (`order_no` grouping) — reused as written [R-12].

## Dependencies

1. The ASCA / ASCI release on **12/21** ships first (Kuroda-san, 2026-12-17); B2B branch merged after it (Req 7.1).
2. ASCI Spec 02 depends on Req 1 and Req 8 of this spec.
3. DEV04 B2B test data (Req 6.1) before the student-replacement check (Req 6.4) and before QA.
