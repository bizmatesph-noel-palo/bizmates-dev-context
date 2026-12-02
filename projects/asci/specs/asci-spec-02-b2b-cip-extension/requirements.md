# Requirements Document

**ASCI Spec 02 — B2B CIP Extension**

## Document Info

| | |
|---|---|
| **Spec** | ASCI Spec 02 — B2B CIP Extension (delta spec) |
| **Document type** | Requirements (G1) |
| **Phase** | G1 — **initial draft for Kuroda-san's review** |
| **Date** | 2026-12-02 (initial draft) |
| **Author** | Noel Palo, Lead (Kiro-assisted) |
| **PM (sign-off)** | Hayato Kuroda (PdM) — G1 pending |
| **SDM** | Patrick-san |
| **Audience** | PM (Kuroda-san), SDM (Patrick-san), Dev (Cristoff, Throy), QA (Glenn) |
| **Depends on** | `asca-spec-03-b2b-cap-extension` Req 1 (shared B2B plan-scope rule), pulled from ASCA into ASCI |
| **Evidence** | Grounding register `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` (G-, C-, S-, R- numbers below) |
| **Sources** | Kuroda-san, Slack #prj_asch 2026-11-17 13:28, 2026-11-19 12:03 and 18:03, 2026-11-24 11:33; Cristoff-san, Confluence AFH 4872699994 v7; code on `feature/ASCI/ASCI-master` @ `566cc6eb` |
| **Effort** | Included in the 20.0 pd for both specs [CF §0.6] |
| **Target** | Same separate release as ASCA Spec 03 (week of 2027-01-11, tentative) |

## G1 questions for Kuroda-san

1. **Lesson-included B2B CIP plans.** You asked us to check lesson-included combinations [K-1119a]. This draft converts only the Coaching Intensive + App pair and leaves the Lesson charge as it is, the same as plans 1029–1032. Is that the expected behavior for B2B plans that also carry Lesson products?
2. The ASCA Spec 03 questions on the B2B2C range (Q1), guards scope (Q2) and student replacement (Q4) apply here too.

## Introduction

The CIP conversion splits the Coaching Intensive (10025) site amount into Coaching and App before the daily proration, and the CIP refund split distributes a CIP refund to App. Both only accept `plan_id` 1028–1032 [G-4 to G-7]. A B2B student with 10025 + 10022 on a department-course plan is therefore not converted: Coaching Intensive keeps the full amount and App stays ¥0 [K-1117].

This spec applies the shared B2B plan-scope rule from ASCA Spec 03 to the CIP conversion and adds the CIP-only guards. The existing conversion ratio stays as is; it also applies to B2B long-term discounts [K-1119a].

### Out of scope

- B2B CIP refund **split** (Scope A: warning only, Req 5) [R-10].
- CAP (10005 / 10015) for B2B — ASCA Spec 03.
- The Lesson charge's own recognition (unchanged, see G1 Q1).
- The release, "no change" and test-environment conditions — defined once in ASCA Spec 03 Req 5–7 and apply here by reference (Req 6).

## Glossary

- **B2B scope:** as defined in ASCA Spec 03 Req 1 (`plan_id ≥ 20000000` + product combination, App-present rule) [R-1].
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
4. THE existing conversion for plans 1028–1032 SHALL stay unchanged, and the Lesson charge SHALL NOT be touched. *(Pending G1 Q1 for B2B plans with Lesson.)* [K-1119a; S-10]

### Requirement 2: App-present rule on the CIP side

**User Story:** As the Lead, I want B2B Coaching Intensive charges without an App left out of conversion, so that the batch log does not fill with skip lines every run.

#### Acceptance Criteria

1. THE system SHALL apply the App-present rule of ASCA Spec 03 Req 1.3 before a B2B Coaching Intensive charge is considered for conversion. [R-5]
2. WHERE a B2B Coaching Intensive charge has no App, THE system SHALL leave it unconverted without writing a conversion-skip log line. *(Today each unpaired charge writes a `[CIP_CONVERSION]` line per run; skips write no table.)* [R-5; C-8]

### Requirement 3: App = ¥0 guard in the converter

**User Story:** As the Lead, I want a non-zero App charge on a B2B CIP pair to be skipped, since the conversion would otherwise overwrite it.

#### Acceptance Criteria

1. IF the paired App charge of a B2B Coaching Intensive charge has a non-zero `paid_price`, THEN THE system SHALL NOT convert the pair, SHALL leave both charges unchanged and SHALL record the skip reason. *(New: today the converter overwrites the App amount.)* [R-6, R-7; C-7; register §5 item 4]
2. THE guard SHALL NOT fail the run or any other charge. [R-16]
3. THE guard SHALL apply to B2B-scope plans only. *(Pending ASCA Spec 03 G1 Q2.)* [R-7]

### Requirement 4: Rounding and multi-month totals

**User Story:** As Accounting, I want B2B multi-month CIP charges to keep their totals, so that Coaching + App always equals what the company paid.

#### Acceptance Criteria

1. FOR EACH converted B2B charge, Coaching booking + App booking SHALL equal the charge's `paid_price`. [R-8; C-10]
2. FOR EACH converted B2B charge, the sum of the monthly amounts after the existing daily proration SHALL equal the charge total (each month except the last rounded up; the last month takes the remainder). [R-8; CF §0.3]
3. THE tests SHALL include a multi-month B2B CIP charge with the long-term discounts, with expected values computed from the conversion rule — e.g. 6 months at 10% off: 75,900 × 6 × 0.9 = 409,860 → App 21,492 / Coaching 388,368; 6 months at 5% off: 432,630 → App 22,686 / Coaching 409,944. [R-8, R-9; C-13]

### Requirement 5: B2B CIP refunds — Scope A (no split)

**User Story:** As Accounting, I want any B2B CIP refund made visible, so that it can be handled by hand while B2B refund support is out of scope.

#### Acceptance Criteria

1. WHEN a negative Coaching Intensive charge (10025) is found whose original charge is in B2B scope, THE system SHALL NOT split it into Coaching and App; the refund SHALL stay on the Coaching Intensive charge. [R-10]
2. THE system SHALL write a warning log for each such refund, with the student, plan, `order_no`, refund charge id and **refund amount**. *(New: today the CIP refund query does not select B2B plans at all.)* [R-10, R-11; G-6, G-7; register §5 item 3]
3. THE warning SHALL NOT fail the run or any other refund. [R-10, R-16]

### Requirement 6: Shared conditions (by reference)

#### Acceptance Criteria

1. THE "no change for existing data" conditions of ASCA Spec 03 Req 5 SHALL also cover CIP rows (DEV04 UAT data, B2C / B2E CIP rows unchanged; November production data unchanged on non-CAP/CIP rows). [R-16]
2. THE DEV04 test data SHALL also include B2B plans with 10025 + 10022, multi-month long-term-discounted charges, and the two extra charge paths of ASCA Spec 03 Req 6.2. [R-9, R-13]
3. THE release constraints of ASCA Spec 03 Req 7 SHALL apply: the ASCI B2B branch is cut from `feature/ASCI/ASCI-master`, pulls the ASCA B2B branch, and is merged only after the 12/14–12/17 release; the 0-charge production check also covers product 10025. [R-3, R-16, R-19]

---

## Amends (notes added to ASCI-01 only after this G1 passes)

| Spec | Requirement | Change |
|---|---|---|
| `asci-spec-01-cip-integration` | Introduction / Out of scope | CIP = plan_id 1028–1032 **plus B2B-scope plans** (Req 1 here) [S-10] |
| `asci-spec-01-cip-integration` | Req 2.7 | Pairing key unchanged; B2B charges paired the same way [S-11] |
| `asci-spec-01-cip-integration` | Req 4 (refund split) | B2B CIP refunds are not split; warning only (Req 5 here) [R-10] |

## Dependencies

1. ASCA Spec 03 Req 1 (shared rule) available on the ASCA B2B branch and pulled into the ASCI B2B branch.
2. ASCA / ASCI 12/14–12/17 release shipped first.
3. DEV04 B2B CIP test data before QA.
