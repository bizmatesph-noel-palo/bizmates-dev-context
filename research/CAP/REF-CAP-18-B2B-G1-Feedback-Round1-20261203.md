# REF-CAP-18 — B2B CAP/CIP extension: Kuroda-san's G1 feedback, round 1 (2026-12-03)

## Document Info

| | |
|---|---|
| **Document type** | Research reference (stakeholder feedback capture, verbatim) |
| **Date** | 2026-12-07 (captured) · feedback posted 2026-12-03 17:43 |
| **Source** | Hayato Kuroda (PdM), team Slack channel, 2026-12-03 5:43 PM, cc Patrick-san — shared by the Lead on 2026-12-07 |
| **Reviewed drafts** | `projects/asca/specs/asca-spec-03-b2b-cap-extension/requirements.md`, `projects/asci/specs/asci-spec-02-b2b-cip-extension/requirements.md`, grounding register `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` (Confluence AFH 4891639827, 4891377703, 4891476025) |
| **Verdict** | Not signed off yet — answers to all G1 questions + 5 review points to fold in |
| **Captured by** | Noel Palo, Lead · assisted by Kiro |

---

## Verbatim

> Hi @Noel san cc: @Roi Patrick Florentino
> thank you for the G1 drafts and the grounding register.
> Answers and review points below.
>
> **Answers to the G1 questions:**
>
> **B2B2C range:** I checked how bizmates.jp assigns plan IDs, and a plan_id range cannot reliably separate B2B from B2B2C.
> ・B2B2C plans are created as 30000000 + department_id, with mst_plan.contract_type = 2 (api/admin/corp.php:424).
> ・Department courses: the default ID is MAX(plan_id < 30000000) + 1 for B2B (contract_type = 1), and MAX(plan_id) + 1 for B2B2C courses (#493, contract_type = 2). Admins can type any ID, which likely explains 10005951 and 2001378011. contract_type is set automatically by the button used on the screen.
> So I'd like the B2B scope to be mst_plan.contract_type = 1 + the product combination + the App-present rule, instead of a plan_id range. This is the plan's contract_type, not trn_charge's or the student's, so it does not conflict with R-1. Please make that clear in Req 1.2. Could @Cristoff Danganan san or @Throy san run a prod check: count of mst_plan by contract_type for plan_id >= 20000000, and the contract_type of 10005951 and 2001378011?
>
> **Guards:** B2B plans only, as in the draft. For B2C/B2E, CAP and CIP use different plans, so they can never be in the same group.
>
> **10005951:** agreed, out of scope. No need to close it in Admin; we want to avoid touching existing operations.
>
> **Student replacement:** OK to run it on DEV04, early, right after the B2B Coaching + App test data exists, so we know before G2 whether a fix is needed. Please first check with Cristoff whether the staging run was done. I suggest Glenn does the LMS step; please confirm the LMS works against DEV04. Please also add the original student's Coaching and App charges to the pass criteria (do they remain, are the dates shortened, paid_price), so we can see if revenue would be booked twice.
>
> **Lesson-included B2B CIP:** yes, as expected.
>
> **Review points:**
>
> **B2B CIP App in CAP detection:** Req 2.1 selects every B2B-scope 10022, and the App-present rule only filters coaching rows. In B2B, CAP and CIP share the same department-course plan, so the App of a B2B CIP bundle (10025 + 10022) is loaded by CAP and becomes an incomplete V-3 group every month. Please load a B2B App in CAP detection only when a CAP coaching charge shares its key.
>
> **CAP coaching + 10025 guard:** Req 3.1 skips it on the CAP side only. The CIP converter would still pair 10025 + 10022 and convert it, so the case ends up half-processed. Please add the same guard to ASCI-02, or state the expected result. Please also state that 10025 is read only for this check and never enters a CAP bundle (otherwise V-6 throws and the whole month stays unallocated, B2C included).
>
> **addContract dates:** R-13 says per-product end dates. Since the CAP key includes end_date, different end dates mean a V-3 skip. Req 6.2 only says to check it; please state what we do if they differ.
>
> **Visibility:** the Scope A refund warnings and B2B guard skips are log-only, detection skips are not counted in skipped_count, and the run still ends COMPLETED. The user story says Accounting handles these by hand, so please propose who checks them and how they reach Accounting (e.g. an outcome row or a count in the run summary, checked after each monthly run).
>
> **ASCI-02 Req 4.3:** "6 months at 10% off" does not match R-9 (6 months 5%, 12 months 10%). The arithmetic is right. Please change it to 12 months at 10%: 819,720, App 42,984, Coaching 776,736.
>
> Thank you.

---

## Verification of the review points (Kiro, read-only, 2026-12-07)

| Point | Check | Result |
|---|---|---|
| B2B2C plan id | bizmates.jp `deployment/dev04` (`071738dcfb`) `controller/api/admin/corp.php` ~424–440: `$b2b2c_plan_id = PlanModel::CORPORATE_B2B2C_PLAN_ID_START + $department_id`, inserted with `'contract_type' => PlanModel::CONTRACT_TYPE_B2B2C`; `model/planModel.php:20` `CORPORATE_B2B2C_PLAN_ID_START = 30000000`, `:25–26` `CONTRACT_TYPE_B2B = 1`, `CONTRACT_TYPE_B2B2C = 2`; department-course save reads `contract_type` from the form (default B2B) | **Confirmed** (the "#493" MAX(plan_id) default was not traced) |
| CAP loads every B2B 10022 | Draft Req 2.1 + `BundleDetectionService.php:159–164` (products 10005 / 10015 / 10022, App not filtered) | **Confirmed** |
| 10025 in a CAP bundle → V-6 fails the month | `AllocationInjector` pre-flight `runPreflightChecks()` validates every bundle product; `AllocationValidator::EXPECTED_PRODUCT_TYPE` has only 10005 / 10015 / 10022 → `unexpectedProduct` → run FAILED, whole month stays at N (B2C included) | **Confirmed** |
| Detection skips not in `skipped_count` | `AllocationInjector.php:282` `skipped_count = count($skipped)`; `$skipped` filled only for formed bundles (V-7 :364, no formula :388); detection V-3 = log only (`BundleDetectionService::warnV3()`) | **Confirmed** |
| 12 months at 10% | 75,900 × 12 × 0.9 = 819,720 → App `intdiv(819,720 × 3,980, 75,900)` = 42,984 / Coaching 776,736 | **Confirmed** |
