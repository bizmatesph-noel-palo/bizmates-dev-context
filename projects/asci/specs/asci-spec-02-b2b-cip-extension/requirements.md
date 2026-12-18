# Requirements Document

**ASCI Spec 02 — B2B CIP Extension**

## Document Info

| | |
|---|---|
| **Spec** | ASCI Spec 02 — B2B CIP Extension (delta spec) |
| **Document type** | Requirements (G1) |
| **Phase** | **G1 signed off by Kuroda-san, 2026-12-18** (REF-CAP-19 §4). Next: G2 design + tasks (Harvey-san, Lead reviews before 12/23) |
| **Date** | 2026-12-02 (initial draft) · 2026-12-07 (round-1 feedback folded in) · 2026-12-16 (round 2) · 2026-12-17 (round-2 answers) |
| **Author** | Noel Palo, Lead (Kiro-assisted) |
| **PM (sign-off)** | Hayato Kuroda (PdM) — **G1 signed off 2026-12-18**. Business-side contact if the release moves past 1/15: **Soli-san** |
| **SDM** | Patrick-san |
| **Audience** | PM (Kuroda-san), SDM (Patrick-san), Dev (Cristoff, Throy), QA (Glenn) |
| **Depends on** | `asca-spec-03-b2b-cap-extension` Req 1 (shared B2B plan-scope rule), pulled from ASCA into ASCI |
| **Evidence** | Grounding register `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` (G-, C-, S-, R- numbers below) |
| **Sources** | Kuroda-san, Slack #prj_asch 2026-11-17 13:28, 2026-11-19 12:03 and 18:03, 2026-11-24 11:33; **G1 round-1 feedback 2026-12-03 17:43 (`research/CAP/REF-CAP-18-B2B-G1-Feedback-Round1-20261203.md`)**; Cristoff-san, Confluence AFH 4872699994 v7; code on `feature/ASCI/ASCI-master` @ `566cc6eb` |
| **Effort** | Included in the 20.0 pd for both specs [CF §0.6] |
| **Target** | Same separate release as ASCA Spec 03: **by 2027-01-15**, before the 202701 Pre run on 2/1 |

## G1 round 1 — answers received (Kuroda-san, 2026-12-03, REF-CAP-18)

- **Lesson-included B2B CIP plans:** yes, as expected — only the Coaching Intensive + App pair is converted; the Lesson charge is unchanged (Req 1.4).
- **B2B scope:** `mst_plan.contract_type = 1` + product combination + App-present rule (ASCA Spec 03 Req 1) [R-21].
- **Guards:** B2B plans only [R-26].
- **Review points folded in:** CAP coaching + 10025 guard also on the CIP side (Req 3.4); multi-month example corrected to 12 months at 10% (Req 4.3); visibility of B2B skips / refunds follows ASCA Spec 03 Req 8 (Req 5.2, 6.4).
## G1 round 2 — changes (2026-12-16)

- **Production check done** (ASCI-38, 2026-12-15/16) — see ASCA Spec 03 "G1 round 2". For CIP: **one B2B order with Coaching Intensive 10025**: order 100317741, student 308126, plan 20024605, created 2026-12-03, three months from 2027-01-04. Each month: Monthly-12 (product 17) 21,120 + Coaching Intensive 36,575 + **App 10012** 1,375 (not the ¥0 App 10022). Coaching Intensive + App = 37,950, the CIP half price. [R-28, R-29]
- **Effect:** the rule looks for App 10022, so this order is not converted (Req 2.2) and stays booked as today. New Req 2.3 counts such charges in the B2B report so Accounting sees them. Req 6.3's "0 charges with 10025" condition is reworded for this known order.
- **Answered 2026-12-17 (REF-CAP-19):** order 100317741 is a real **Executive Plan (CEP)** order (half-price trial), not CIP. App 10012 and the Monthly-12 amount are intentional; **10025 was a registration mistake, Sales is fixing it to 10015 via Redmine**. Keep it out of the B2B CAP / CIP rule. After the fix it has no 10025, and the CAP App-present rule (App 10022) leaves it out too. [R-31]
- The shared answers apply here too: B2B exceptions in the Pre run's ErrorInfo CSV, fix requests from Accounting via Redmine before Final (ASCA Spec 03 Req 6.2, Req 8); release by 1/15, before the 202701 Pre run on 2/1.

## Introduction

The CIP conversion splits the Coaching Intensive (10025) site amount into Coaching and App before the daily proration, and the CIP refund split distributes a CIP refund to App. Both only accept `plan_id` 1028–1032 [G-4 to G-7]. A B2B student with 10025 + 10022 on a department-course plan is therefore not converted: Coaching Intensive keeps the full amount and App stays ¥0 [K-1117].

This spec applies the shared B2B plan-scope rule from ASCA Spec 03 to the CIP conversion and adds the CIP-only guards. The existing conversion ratio stays as is; it also applies to B2B long-term discounts [K-1119a].

### Out of scope

- B2B CIP refund **split** (Scope A: warning only, Req 5) [R-10].
- CAP (10005 / 10015) for B2B — ASCA Spec 03.
- The Lesson charge's own recognition (unchanged, see G1 Q1).
- The release, "no change" and test-environment conditions — defined once in ASCA Spec 03 Req 5–7 and apply here by reference (Req 6).

## Glossary

- **B2B scope:** as defined in ASCA Spec 03 Req 1 (plan with `mst_plan.contract_type = 1` + product combination, App-present rule) [R-21].
- **CIP product combination:** Coaching Intensive 10025 + App 10022 [S-10, S-11].
- **Conversion:** App booking = FLOOR(site × 3,980 / 75,900); Coaching booking = site − App [C-10].

---

## Requirements

### Requirement 1: B2B CIP conversion and pairing

**User Story:** As Accounting, I want B2B Coaching Intensive charges converted like B2C ones, so that the App revenue is booked for B2B CIP contracts.

#### Acceptance Criteria

1. THE system SHALL treat a Coaching Intensive charge (10025) as convertible WHEN its plan is a CIP plan (1028–1032) OR it is in B2B scope per ASCA Spec 03 Req 1. [G-4; R-1, R-19]
2. THE system SHALL pair a B2B Coaching Intensive charge with its App charge using the existing CIP pairing key (`student_id`, `plan_id`, `start_date`, `order_no`; refund rows excluded), and SHALL convert only WHEN exactly one Coaching Intensive + one App charge are found. [G-5; C-9; S-11]
3. THE system SHALL use the existing conversion ratio for B2B charges, including long-term-discounted months. [K-1119a; C-10]
4. THE existing conversion for plans 1028–1032 SHALL stay unchanged, and the Lesson charge SHALL NOT be touched — also for B2B plans that carry Lesson products (confirmed in G1 round 1). [K-1119a; S-10; REF-CAP-18]

### Requirement 2: App-present rule on the CIP side

**User Story:** As the Lead, I want B2B Coaching Intensive charges without an App left out of conversion, so that the batch log does not fill with skip lines every run.

#### Acceptance Criteria

1. THE system SHALL apply the App-present rule of ASCA Spec 03 Req 1.3 before a B2B Coaching Intensive charge is considered for conversion. [R-5]
2. WHERE a B2B Coaching Intensive charge has no App 10022, THE system SHALL leave it unconverted without writing a conversion-skip log line per charge. *(Today each unpaired charge writes a `[CIP_CONVERSION]` line per run; skips write no table.)* [R-5; C-8]
3. *(New, round 2 — proposal, kept as a safety net.)* THE system SHALL still **list** B2B Coaching Intensive charges left unconverted by 2.2 in the ErrorInfo CSV of ASCA Spec 03 Req 8.4, because a B2B 10025 without App 10022 is not a normal sale (the only case found, order 100317741, was a registration mistake that Sales is correcting to 10015). Unlike CAP, where coaching-only B2B charges are normal (13,883 in production) and stay out of the list. [R-28, R-29, R-31; C-8]

### Requirement 3: App = ¥0 guard in the converter

**User Story:** As the Lead, I want a non-zero App charge on a B2B CIP pair to be skipped, since the conversion would otherwise overwrite it.

#### Acceptance Criteria

1. IF the paired App charge of a B2B Coaching Intensive charge has a non-zero `paid_price`, THEN THE system SHALL NOT convert the pair, SHALL leave both charges unchanged and SHALL record the skip reason. *(New: today the converter overwrites the App amount.)* [R-6, R-7; C-7; register §5 item 4]
2. THE guard SHALL NOT fail the run or any other charge. [R-16]
3. THE guard SHALL apply to B2B-scope plans only (confirmed in G1 round 1). [R-7, R-26]
4. IF a B2B Coaching Intensive charge (10025) and a CAP coaching charge (10005 / 10015) exist for the same student, plan, `order_no` and `start_date`, THEN THE system SHALL NOT convert the 10025 + 10022 pair — the same case ASCA Spec 03 Req 3.1 skips on the CAP side — so **neither** side processes it and both charges stay at their site amounts; it is recorded per ASCA Spec 03 Req 8. [R-6, R-7, R-23]

### Requirement 4: Rounding and multi-month totals

**User Story:** As Accounting, I want B2B multi-month CIP charges to keep their totals, so that Coaching + App always equals what the company paid.

#### Acceptance Criteria

1. FOR EACH converted B2B charge, Coaching booking + App booking SHALL equal the charge's `paid_price`. [R-8; C-10]
2. FOR EACH converted B2B charge, the sum of the monthly amounts after the existing daily proration SHALL equal the charge total (each month except the last rounded up; the last month takes the remainder). [R-8; CF §0.3]
3. THE tests SHALL include a multi-month B2B CIP charge with the long-term discounts, with expected values computed from the conversion rule — **12 months at 10% off: 75,900 × 12 × 0.9 = 819,720 → App 42,984 / Coaching 776,736**; 6 months at 5% off: 432,630 → App 22,686 / Coaching 409,944. [R-8, R-9; C-13; REF-CAP-18]

### Requirement 5: B2B CIP refunds — Scope A (no split)

**User Story:** As Accounting, I want any B2B CIP refund made visible, so that it can be handled by hand while B2B refund support is out of scope.

#### Acceptance Criteria

1. WHEN a negative Coaching Intensive charge (10025) is found whose original charge is in B2B scope, THE system SHALL NOT split it into Coaching and App; the refund SHALL stay on the Coaching Intensive charge. [R-10]
2. THE system SHALL record each such refund per ASCA Spec 03 Req 8, with the student, plan, `order_no`, refund charge id and **refund amount**. *(New: today the CIP refund query does not select B2B plans at all.)* [R-10, R-11, R-24; G-6, G-7; register §5 item 3]
3. THE warning SHALL NOT fail the run or any other refund. [R-10, R-16]

### Requirement 6: Shared conditions (by reference)

#### Acceptance Criteria

1. THE "no change for existing data" conditions of ASCA Spec 03 Req 5 SHALL also cover CIP rows (DEV04 UAT data, B2C / B2E CIP rows unchanged; November production data unchanged on non-CAP/CIP rows). [R-16]
2. THE DEV04 test data SHALL also include B2B plans with 10025 + 10022, multi-month long-term-discounted charges, and the two extra charge paths of ASCA Spec 03 Req 6.2. [R-9, R-13]
3. THE release constraints of ASCA Spec 03 Req 7 SHALL apply: the ASCI B2B branch is cut from `feature/ASCI/ASCI-master`, pulls the ASCA B2B branch (a code dependency, allowed by the branch rule), and is merged only after the current ASCA / ASCI release. The production check before release SHALL find **0 B2B charges with 10025** once Sales has corrected order 100317741 to 10015 (Kuroda-san, 2026-12-17). *(Production on 2026-12-15 had 3, all in that CEP order.)* IF any remain, THEN they are listed per Req 2.3 and raised with Accounting before release. [R-3, R-16, R-19, R-28, R-29, R-31]
4. THE visibility rules of ASCA Spec 03 Req 8 SHALL also cover the CIP B2B skips (Req 3) and CIP Scope A refunds (Req 5). *(CIP has no run table today: skips are log lines only (C-8). How CIP records reach the count — e.g. a run-end summary line — is a G2 design point.)* [R-24; C-8]

---

## Amends (notes added to ASCI-01 only after this G1 passes)

| Spec | Requirement | Change |
|---|---|---|
| `asci-spec-01-cip-integration` | Introduction / Out of scope | CIP = plan_id 1028–1032 **plus B2B-scope plans** (Req 1 here) [S-10] |
| `asci-spec-01-cip-integration` | Req 2.7 | Pairing key unchanged; B2B charges paired the same way [S-11] |
| `asci-spec-01-cip-integration` | Req 4 (refund split) | B2B CIP refunds are not split; warning only (Req 5 here) [R-10] |

## Dependencies

1. ASCA Spec 03 Req 1 (shared rule) available on the ASCA B2B branch and pulled into the ASCI B2B branch.
2. The ASCA / ASCI 12/21 release ships first.
3. DEV04 B2B CIP test data before QA.
