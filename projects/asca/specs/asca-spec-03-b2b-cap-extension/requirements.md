# Requirements Document

**ASCA Spec 03 — B2B CAP Extension**

## Document Info

| | |
|---|---|
| **Spec** | ASCA Spec 03 — B2B CAP Extension (delta spec) |
| **Document type** | Requirements (G1) |
| **Phase** | G1 — **initial draft for Kuroda-san's review** |
| **Date** | 2026-12-02 (initial draft) |
| **Author** | Noel Palo, Lead (Kiro-assisted) |
| **PM (sign-off)** | Hayato Kuroda (PdM) — G1 pending |
| **SDM** | Patrick-san |
| **Audience** | PM (Kuroda-san), SDM (Patrick-san), Dev (Cristoff, Throy), QA (Glenn) |
| **Companion spec** | `asci-spec-02-b2b-cip-extension` (CIP side; depends on this spec) |
| **Evidence** | Grounding register `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` — every criterion below cites a row there (G-, C-, S-, R- numbers) |
| **Sources** | Kuroda-san, Slack #prj_asch 2026-11-17 13:28, 2026-11-19 12:03 and 18:03, 2026-11-24 11:33 and 17:21; Cristoff-san, Confluence AFH 4872699994 "B2B CAP/CIP Allocation Support — Investigation & Estimate" v7 (2026-11-23); code on `feature/ASCA/ASCA-master` @ `454e0d94` |
| **Effort** | 20.0 pd for both specs (Scope A, buffer included) — Cristoff-san's estimate [CF §0.6], not re-estimated here |
| **Target** | Separate release, week of 2027-01-11 (tentative, business-approved) — not in the 12/14–12/17 ASCA / ASCI release |

## G1 questions for Kuroda-san

1. **B2B2C range.** `plan_id ≥ 20000000` also covers the B2B2C department plans 30000001–30013186 (3,204 plans) [R-2]. This draft relies on the product combination + App-present rule to keep them out (Req 1.5). Is that enough, or should the rule be an explicit range 20000000–29999999 (plus the outlier 2001378011)?
2. **Guards scope.** Should the new guards (Req 3.1, CAP coaching + 10025 in one group) apply to B2B plans only, or to all plans? Applying them to 1016–1027 would change signed-off ASCA behavior; this draft limits them to B2B.
3. **Outlier plan 10005951** (B2B, below 20000000, `available_to` 2030-12-31) [R-2]. It has no coaching / App charges. Out of scope here; should Admin close it?
4. **Student replacement (LMS 受講生の入れ替え).** This check only needs LMS + the Bizmates DB (`trn_charge` before / after), not the accounting batch. The staging run planned for 11/20–11/27 has no result recorded yet [R-15]. If it hasn't been done, we propose running it on DEV04 after the B2B Coaching + App test data is created (Req 6.1), as part of the B2B DEV04 verification. Is that OK, and who should do the LMS step? Until then this draft does not assume it passes (Req 6.4).

## Introduction

CAP allocation detects Coaching + App bundles by `plan_id` 1016–1027 only [G-1, G-2]. B2B contracts use the company's department-course plan (`plan_id` 20000001–20024537 in production) [R-2], so a B2B student with Coaching + App is not detected: Coaching keeps the full amount and the App stays ¥0 [K-1117]. Accounting decided B2B CAP/CIP will not be sold until B2B allocation is released [K-1119a].

This spec extends CAP detection to B2B plans and adds the shared B2B plan-scope rule that ASCI Spec 02 reuses (code placement: shared logic in ASCA, pulled into ASCI; ASCA is the dependency [R-19]). B2C / B2E behavior does not change.

B2B starts selling CAP/CIP from the April 2027 plan revision, with at most one early case before that [R-18]. No B2B CAP/CIP charge exists in production today [R-3].

### Out of scope

- B2B refund **split** (Scope A: warning only, Req 4) [R-10].
- CIP (10025) conversion and refund for B2B — ASCI Spec 02.
- Fixes in LMS / bizmates.jp (e.g. if the student-replacement check fails) [CF §0.6 "Not included"].
- CSV changes — none needed: the batch CSVs do not filter on `plan_id`; the allocated amount is written into `paid_price` [R-20].
- B2B2C plans (G1 Q1).
- Any schema change — none needed [R-14].

## Glossary

- **B2B plan:** a department-course plan with `plan_id ≥ 20000000` [R-1].
- **CAP product combination:** Coaching 10005 or 10015 + App 10022 [S-4].
- **App-present rule:** a B2B coaching charge is a candidate only when an App 10022 charge exists for the same `student_id`, `plan_id`, `order_no` and `start_date` [R-4].
- **Existing CAP plans:** 1016–1027 (`CoachingAndAppPlanEnum`) [S-1].

---

## Requirements

### Requirement 1: Shared B2B plan-scope rule

**User Story:** As the accounting batch, I want one rule that recognizes B2B Coaching + App charges, so that CAP (this spec) and CIP (ASCI Spec 02) detect B2B bundles the same way.

#### Acceptance Criteria

1. THE system SHALL provide one reusable B2B plan-scope rule: a charge is in B2B scope WHEN its `plan_id ≥ 20000000` AND its product is a CAP or CIP coaching product or App 10022. [R-1, R-19]
2. THE rule SHALL NOT filter by `contract_type`. [R-1]
3. THE system SHALL enforce the App-present rule **inside the detection SQL**, so B2B coaching charges without an App are never loaded. [R-4; G-1]
4. THE existing CAP detection for plans 1016–1027 SHALL stay unchanged; the B2B rule SHALL be additive. [K-1119a; S-1, S-4]
5. WHERE a plan in the range has a coaching product but no App 10022 (e.g. B2B2C plans), THE App-present rule SHALL keep it out of detection. *(Pending G1 Q1.)* [R-2, R-4]
6. THE rule SHALL be exposed so ASCI Spec 02 can reuse it without copying it. [R-19]

### Requirement 2: B2B CAP bundle detection and allocation

**User Story:** As Accounting, I want B2B Coaching + App bundles split like B2C ones, so that the App revenue is booked for B2B CAP contracts.

#### Acceptance Criteria

1. WHEN detecting bundles, THE system SHALL also select B2B-scope charges (Req 1) with products 10005, 10015 and 10022. [G-1; S-4]
2. THE system SHALL group B2B charges with the existing key (`student_id`, `order_no`, `plan_id`, `start_date`, `end_date`), per Spec 01 Req 6.3–6.5. [R-12; C-1]
3. THE system SHALL treat a B2B group as a valid CAP bundle only WHEN it holds exactly one coaching charge (10005 or 10015) and exactly one App charge (10022), as for B2C. [C-1]
4. THE system SHALL allocate a valid B2B bundle with the existing 2-way formula and the existing reference prices (by `product_id`). [C-3, C-4]
5. THE system SHALL keep the existing balance rule: Coaching + App after allocation = the bundle total N. [Spec 01 Req 9.1 (V-1)]

### Requirement 3: Guards for B2B bundles

**User Story:** As the Lead, I want safety-net guards for cases Sales says should not happen, so that bad data is skipped visibly instead of booked wrongly.

#### Acceptance Criteria

1. IF a B2B group holds a CAP coaching charge (10005 / 10015) AND a Coaching Intensive charge (10025) for the same student, plan, `order_no` and `start_date`, THEN THE system SHALL skip it as V-3 with a warning and SHALL NOT allocate it. *(New logic: today the CAP query never reads 10025.)* [R-6, R-7; register §5 item 2]
2. IF a B2B bundle's App charge has a non-zero `paid_price`, THEN THE system SHALL skip it with the existing V-7 rule (V-3 skip + outcome row). [R-6, R-7; C-5]
3. IF a B2B group is incomplete or ambiguous, THEN THE system SHALL skip it with the existing detection V-3 warning and SHALL NOT fail the run. [C-1, C-2]
4. THE guards in 3.1 SHALL apply to B2B-scope plans only. *(Pending G1 Q2.)* [R-7]

### Requirement 4: B2B CAP refunds — Scope A (no split)

**User Story:** As Accounting, I want any B2B CAP refund made visible, so that it can be handled by hand while B2B refund support is out of scope.

#### Acceptance Criteria

1. WHEN a negative coaching charge (10005 / 10015) is found whose original charge is in B2B scope, THE system SHALL NOT split it into Coaching and App; the refund SHALL stay on the Coaching charge. [R-10]
2. THE system SHALL write a warning log for each such refund, with the student, plan, `order_no`, refund charge id and **refund amount**. *(New: today these refunds are ignored without a warning.)* [R-10, R-11; C-6; register §5 item 3]
3. THE warning SHALL NOT fail the run or any other bundle. [R-10, R-16]

### Requirement 5: No change for existing data

**User Story:** As Accounting, I want proof that B2C / B2E results do not change, since B2C / B2E CAP will already be live when B2B is released.

#### Acceptance Criteria

1. WHEN the DEV04 UAT data is run with the 12/14–12/17 release code and with the B2B code, THE results SHALL show **zero difference on every B2C / B2E row**. [R-16]
2. WHEN the November production data is run, THE results SHALL show no change on non-CAP/CIP rows, in particular B2B coaching-only charges. [R-16; R-4]
3. THE system SHALL NOT fail the whole month on a B2B check; a failing B2B check SHALL skip only that B2B bundle. [R-16]

### Requirement 6: Test data and DEV04 verification

**User Story:** As QA, I want B2B test data on DEV04 that covers the real ways B2B charges are created, so that B2B allocation can be verified before release.

#### Acceptance Criteria

1. THE team SHALL create DEV04 B2B test data: B2B plans with 10005 + 10022 and 10015 + 10022, multi-month contracts with the long-term discounts (6 months 5%, 12 months 10%), and B2B coaching-only charges. [R-9, R-4; CF D-8]
2. THE DEV04 cases SHALL include charges created through `post_regStudent()` and through the B2C→B2B switch (`prorated/refund.php addContract()`), and SHALL check that Coaching and App get the same dates through both. [R-13]
3. THE DEV04 run SHALL include a detection volume check with B2B coaching-only charges present. [R-4]
4. THE team SHALL run the student-replacement check (LMS 受講生の入れ替え on a B2B student with Coaching + App; compare `trn_charge` before / after for both charges: `student_id`, dates, `order_no`, `plan_id`, `paid_price`). It SHALL pass WHEN the new student's Coaching and App charges keep the same dates, `order_no` and `plan_id`. Proposed: on DEV04 after the test data in 6.1 exists, unless the staging run already gave a result. *(Pending G1 Q4.)* IF it fails, THEN the LMS / bizmates.jp fix is out of scope and estimated separately; the batch skips that bundle as V-3. [R-15; CF §0.5]

### Requirement 7: Release constraints

**User Story:** As SDM, I want the B2B change kept apart from the December release, so that the first live CAP/CIP batches are not put at risk.

#### Acceptance Criteria

1. THE B2B work SHALL be built on its own branch cut from `feature/ASCA/ASCA-master` and SHALL NOT be merged into the shared branch before the 12/14–12/17 release. [R-16, R-19]
2. BEFORE release, THE team SHALL confirm there are **0 production charges with `plan_id ≥ 20000000` and product 10022**. *(Cristoff-san's 2026-11-20 check found 0 [R-3]; re-run before release.)* [R-16]
3. IF the B2B release comes after the 202701 batch, THEN THE team SHALL also compare against the 202701 production output. [R-16]
4. THE release SHALL be separate, targeting the week of 2027-01-11 (tentative). [R-17]
5. WHEN the ASCA-8 Metabase query is built (post-deployment), it SHALL NOT filter on `plan_id` 1016–1027, so B2B allocated rows are included. [R-20]

---

## Amends (notes added to the signed-off specs only after this G1 passes)

| Spec | Requirement | Change |
|---|---|---|
| `asca-spec-01-foundation` | Req 2.1, 2.6, 6.1, 6.2 | CAP detection also accepts B2B-scope plans (Req 1–2 here); the enum membership check stays for 1016–1027 [S-1, S-2, S-4, S-5] |
| `asca-spec-01-foundation` | Req 10.1 | Test data also covers B2B plans (Req 6 here) [S-6] |
| `asca-spec-02a-cap-core-injection` | Scope | "CAP-only. Detection is CAP plans 1016–1027" → plus B2B-scope CAP plans [S-7] |
| `asca-spec-02b-refund-allocation` | Scope | B2B CAP refunds are not split; warning only (Req 4 here) [S-8] |
| `asca-spec-02c-allocation-detail-csv` | Req 2.2, 5.1 | Historical (CSV removed by ASCA-78); note only [S-9] |

Not changed: Spec 01 Req 6.3 (`order_no` grouping) — reused as written [R-12].

## Dependencies

1. ASCA / ASCI 12/14–12/17 release shipped first; B2B branch merged after it (Req 7.1).
2. ASCI Spec 02 depends on Req 1 of this spec.
3. DEV04 B2B test data (Req 6.1) before QA.
