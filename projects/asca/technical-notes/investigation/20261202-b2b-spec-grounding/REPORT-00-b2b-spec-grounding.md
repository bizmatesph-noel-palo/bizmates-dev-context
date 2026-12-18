# B2B CAP/CIP extension — grounding register for the G1 requirements drafts

## Document Info

| | |
|---|---|
| **Document type** | Investigation Report (evidence register for two spec drafts) |
| **Status** | Done — register + grounding check of both drafts (§6); **updated 2026-12-07 for Kuroda-san's G1 round-1 feedback (§7)**; **updated 2026-12-16 for the production check ASCI-38 (R-28, R-29; §8)** |
| **Date** | 2026-12-02 |
| **Author** | Noel Palo, Lead |
| **Assisted by** | **Kiro — code and spec reading, source matching and the grounding check were done by Kiro**; reviewed by the Lead |
| **Mode** | READ-ONLY. No code, spec or ticket changed. |
| **Branches read** | accounting `origin/feature/ASCA/ASCA-master` @ `454e0d94` (2026-11-10, ASCA-91) and `origin/feature/ASCI/ASCI-master` @ `566cc6eb` (2026-11-10, ASCI-19), fetched 2026-12-02 15:01. Same commits as Cristoff-san's v4 re-check (2026-11-23). |
| **Used by** | `projects/asca/specs/asca-spec-03-b2b-cap-extension/requirements.md`, `projects/asci/specs/asci-spec-02-b2b-cip-extension/requirements.md` |

**Status legend:** **Verified** = read by Kiro in code or spec on the branches above. **Reported** = stated by Kuroda-san or on Cristoff-san's page, not re-run by Kiro (e.g. production queries). **Open** = not settled → G1 question.

**Source keys:**
- **[K-1117]** Kuroda-san, Slack #prj_asch 2026-11-17 1:28 PM (scope gap) · **[K-1119a]** 2026-11-19 12:03 PM (estimate request / scope) · **[K-1119b]** 2026-11-19 6:03 PM (answers + follow-ups) · **[K-1124a]** 2026-11-24 11:33 AM (release conditions) · **[K-1124b]** 2026-11-24 5:21 PM (1/11 tentative) — export `ASC-XXX_CHATS-SLACK-20261111-20261123.md` (Lead's notes folder).
- **[CF §x]** Cristoff-san, Confluence AFH page 4872699994 "B2B CAP/CIP Allocation Support — Investigation & Estimate", **v7** (2026-11-23), section §x.
- **[L-1124]** Lead decision 2026-11-24 (code placement) — tracker 2026-11-24.
- **[K-1203]** Kuroda-san, G1 round-1 feedback, team Slack 2026-12-03 5:43 PM — captured verbatim in `research/CAP/REF-CAP-18-B2B-G1-Feedback-Round1-20261203.md`.
- **[K-1218]** Kuroda-san, **G1 sign-off**, team Slack 2026-12-18 10:00 AM — `research/CAP/REF-CAP-19-B2B-G1-Feedback-Round2-20261217.md` §4.
- **[K-1217]** Kuroda-san, G1 round-2 answers, ASCx channel 2026-12-17 10:00 AM, 2:49 PM and 3:20 PM — captured verbatim in `research/CAP/REF-CAP-19-B2B-G1-Feedback-Round2-20261217.md`.

---

## 1. Plan_id gates in the code (what B2B must pass)

| # | Branch | File:line | What it does today | Status |
|---|---|---|---|---|
| G-1 | ASCA + ASCI | `app/Libs/RevenueAllocation/BundleDetectionService.php:159` | Detection SQL: `whereIn('c.plan_id', CoachingAndAppPlanEnum::toArray())` (1016–1027) and `product_id IN (10005, 10015, 10022)` (:161–164) | Verified |
| G-2 | ASCA + ASCI | `BundleDetectionService.php:189` | PHP re-check `CoachingAndAppPlanEnum::exists()` on every row (Spec 01 Req 2.6) | Verified |
| G-3 | ASCA + ASCI | `Refund/RefundLinkageResolver.php:111` | CAP refund linkage returns null unless the original plan is in `CoachingAndAppPlanEnum` and not in `CoachingIntensivePlanEnum` | Verified |
| G-4 | ASCI only | `Cip/CipChargeConverter.php:112` | Conversion only for product 10025 on `CoachingIntensivePlanEnum` (1028–1032) | Verified |
| G-5 | ASCI only | `Cip/CipBundlePairing.php:57` | Pairing returns null unless the CI charge's plan is in `CoachingIntensivePlanEnum` | Verified |
| G-6 | ASCI only | `Cip/CipRefundLinkageResolver.php:72` | CIP refund linkage returns null unless the original plan is in `CoachingIntensivePlanEnum` | Verified |
| G-7 | ASCI only | `Cip/CipRefundAllocator.php:101` | CIP refund query: `whereIn('c.plan_id', CoachingIntensivePlanEnum cases)` | Verified |

## 2. Current behavior relevant to B2B (verified in code)

| # | Fact | Evidence | Status |
|---|---|---|---|
| C-1 | Grouping key always = `student_id`, `order_no` (or `null`), `plan_id`, `start_date`, `end_date`; a valid CAP bundle is exactly 1 coaching (10005 / 10015) + 1 App (10022) | `BundleDetectionService.php` `groupKey()` :225–, `buildBundle()` :251–312 (`new BundleData` :304) | Verified |
| C-2 | Incomplete / ambiguous groups at detection are **logged as V-3 warnings only** — no `log_alloc_bundle_outcomes` row | `BundleDetectionService.php` `warnV3()` :347– (Log::warning only); `AllocationInjector` records outcome rows only for formed bundles (V-7 :364, no formula :388, V-1 :442 / :699) | Verified |
| C-3 | Formula is chosen by `BundleType` (CAP → `TwoWayAllocationFormula`), not by plan_id | `Formula/AllocationFormulaRegistry.php` `selectFor()` :116–127 | Verified |
| C-4 | Reference prices are resolved by `product_id` + `effective_from` only (no plan_id) | `ReferencePriceResolver.php` `resolve()` :45–54 | Verified |
| C-5 | V-7 (App `paid_price` ≠ 0 → skip as V-3 + outcome row) already exists for CAP | `AllocationValidator.php` `guardNonZeroApp()` :262–; `AllocationInjector.php` :355–370 | Verified |
| C-6 | Refund detection has **no plan filter**: negative coaching (10005 / 10015) rows; a refund whose original is not in scope is ignored **silently** (no warning) | `Refund/RefundChargeDetector.php` :116–120 (silent ignore), :156–158 (query) | Verified |
| C-7 | CIP conversion has **no App = ¥0 guard**: the paired App's `paid_price` is overwritten with the App booking amount | `Cip/CipChargeConverter.php` :89–93 | Verified |
| C-8 | CIP conversion skips (not exactly 1 CI + 1 App) write a log line only — no table | `Cip/CipSkipLog.php` `recordConversionSkip()` :43 (Log::info :50), `recordRefundSkip()` :65 (Log::warning :72); `CipChargeConverter.php` :79 | Verified |
| C-9 | CIP pairing key = `student_id`, `plan_id`, `start_date`, `order_no` (no `end_date`); refund rows (`paid_price < 0`) excluded | `Cip/CipBundlePairing.php` :64–85 | Verified |
| C-10 | CIP App booking = `intdiv(site × 3,980, 75,900)`, Coaching = site − App | `Cip/CipChargeConverter.php` :89–90 | Verified |
| C-11 | Wiring on ASCI-master: CIP conversion before the daily-rate write (`CommonUtil.php:407`), CAP injector (`:493`), CIP refund allocator (`:506`); ASCA-master has the injector only (`:475`) | `git show` of `app/Libs/CommonUtil.php` on both branches | Verified |
| C-12 | `BundleData::$orderNo` is `?int` | `Formula/BundleData.php` constructor doc | Verified |
| C-13 | Multi-month examples: **12 months at 10%: 75,900 × 12 × 0.9 = 819,720 → App 42,984 / Coaching 776,736** (replaces the 6-months-at-10% example, which did not match R-9 — [K-1203]); 6 months at 5%: 432,630 → App 22,686 / Coaching 409,944 | Python check of C-10 on 2026-12-02 and 2026-12-07 | Verified |

## 3. Signed-off requirements B2B changes

| # | Spec (accounting repo `.kiro/specs/`) | Requirement | Current text (short) | Status |
|---|---|---|---|---|
| S-1 | `asca-spec-01-foundation` | Req 2.1 | `CoachingAndAppPlanEnum` with plan_ids 1016–1027 | Verified |
| S-2 | Spec 01 | Req 2.6 | plan-ID membership check in `CoachingAndAppPlanEnum` always applied before a charge is treated as CAP | Verified |
| S-3 | Spec 01 | Req 2.7 | `CoachingIntensivePlanEnum` not used in Foundation detection | Verified |
| S-4 | Spec 01 | Req 6.1 | detection selects `plan_id` in `CoachingAndAppPlanEnum` (1016–1027) only, products {10005, 10015, 10022} | Verified |
| S-5 | Spec 01 | Req 6.2 | a CIP plan or any plan with no registered formula is skipped (V-3) | Verified |
| S-6 | Spec 01 | Req 10.1 | test-data seeder covers CAP plans 1016–1027 | Verified |
| S-7 | `asca-spec-02a-cap-core-injection` | Scope (line 20) | "CAP-only. Detection is CAP plans 1016–1027" | Verified |
| S-8 | `asca-spec-02b-refund-allocation` | Scope (line 15, 202) | CAP only | Verified |
| S-9 | `asca-spec-02c-allocation-detail-csv` | Req 2.2, Req 5.1 | CIP filtered out by plan_id before bundle formation | Verified (now historical: the CSV was removed by ASCA-78; the requirement text still exists) |
| S-10 | `asci-spec-01-cip-integration` | Introduction / Out of scope | CIP = plan_id 1028–1032 | Verified |
| S-11 | ASCI-01 | Req 2.7 | pair CI with App by `student_id` + `order_no` + `plan_id`; when `order_no` NULL, by `start_date` | Verified |

Not changed by B2B: Spec 01 Req 6.3 (group by `student_id`, `order_no`, `plan_id` when `order_no` is present) — B2B reuses it as written [K-1119a].

## 4. Agreed rules and facts (with source)

| # | Rule / fact | Source | Status |
|---|---|---|---|
| R-1 | B2B plan range: `plan_id ≥ 20000000` + product combination; **no `contract_type` filter** (first request said ≥ 30000000; corrected). **Superseded by R-21 for the scope rule (2026-12-03); the no-contract_type-filter part still holds for `trn_charge` / the student** | [K-1119b] item 1; [CF §0.1 #1] | Reported (decision) — partly superseded |
| R-2 | Production `mst_plan`: B2B department-course plans 20000001–20024537 (14,545); B2B2C 30000001–30013186 (3,204); outliers 10005951 (below range) and 2001378011. **Updated 2026-12-15 → see R-28** | [CF §0.2 Q1-a, Q1-b, Q1-d] | Reported (prod query by Cristoff-san, 11-20) — superseded by R-28 |
| R-3 | 0 charges with 10022 / 10025 on plan_id ≥ 20000000 (B2B CAP/CIP not sold yet). **Re-checked 2026-12-15 on `contract_type = 1` plans: 10022 = 0, 10025 = 3 (one order, created 12-03, after this check) → see R-29** | [CF §0.2 Q1-e], 2026-11-20 | Reported — partly superseded by R-29 |
| R-4 | ~4,000 B2B coaching-only charges per year (10005 / 10015) on plan_id ≥ 20000000 → **App-present rule required, in the detection SQL** | [CF §0.2 Q1-f] | Reported |
| R-5 | CIP side also needs the App-present rule (otherwise a `[CIP_CONVERSION]` skip line every run) | [CF §v4.2 #2]; C-8 | Reported + Verified (skip writes log only) |
| R-6 | Sales answers: App on a B2B contract always ¥0; Coaching and App same start/end dates; never CAP coaching + 10025 together; long-term discount is in `paid_price` typed by admin | [K-1119b] "Answers from Sales" | Reported |
| R-7 | Keep safety-net guards anyway: App-present rule, App = ¥0 guard in the CIP converter, V-3 skip if CAP coaching and 10025 are in one group | [K-1119b] | Reported (decision) |
| R-8 | Rounding: follow existing logic (CIP App = FLOOR, Coaching = total − App, then the existing monthly proration); Coaching + App = paid_price; Σ monthly = charge total; add a multi-month long-term-discount test | [K-1119b] item 3; C-10, C-13 | Reported + Verified |
| R-9 | Long-term discounts: 6 months 5%, 12 months 10%; same list prices as B2C | [K-1117] | Reported |
| R-10 | Refunds: no flow refunds a B2B charge in prod → **Scope A** (no B2B refund support + warning log) | [K-1119b] item 4; [CF §0.4] | Reported (decision) |
| R-11 | Prod admin REFUND has a `manual` amount (DEVOPS-6003): the warning log should include the refund amount | [CF §v4.2 #6, R24] | Reported |
| R-12 | Reuse the existing `order_no` grouping; update guards / Validator | [K-1119a] | Reported (decision) |
| R-13 | Two more B2B charge-creation paths: `post_regStudent()` and the B2C→B2B switch `prorated/refund.php addContract()` (one charge per month per product, per-product end dates) → DEV04 case | [CF §v4.2 #3, R23] | Reported |
| R-14 | No migration needed (plan_id columns hold B2B values) | [CF §v4.2 #7] | Reported |
| R-15 | Student replacement (LMS 受講生の入れ替え) not verified. The check needs LMS + Bizmates DB (`trn_charge` before / after), not the accounting batch; pass = new student's Coaching and App keep the same dates, `order_no`, `plan_id`; fail = LMS / bizmates.jp fix estimated separately, batch skips the bundle as V-3. Staging run planned 11/20–11/27, no result recorded. Whether LMS replacement works against DEV04: not checked | [K-1119a], [K-1119b] item 5; [CF §0.5] "In progress" | **Open** (proposal: run on DEV04 after the B2B test data exists) |
| R-16 | Release conditions: own branch, not merged into the shared branch before the Dec 17 release; DEV04 UAT data zero difference on all B2C/B2E rows (Dec code vs B2B code); November production data, no change on non-CAP/CIP rows (esp. B2B coaching-only); do not fail the whole month on B2B checks — skip only the B2B bundle; 0 production charges with plan_id ≥ 20000000 and 10022; compare with the 202701 output if released after it | [K-1124a] | Reported (condition) |
| R-17 | Release: week of 1/11/2027, tentative, business-approved | [K-1124b] | Reported |
| R-18 | B2B sells CAP/CIP from the April 2027 plan revision (at most one early case before); student replacement may happen. **Corrected 2026-12-17: from February 2027** (orders signed in January, contracts start in February) → see R-32 | [K-1117]; [K-1217] | Reported — corrected |
| R-19 | Code placement: shared logic in ASCA, pulled into ASCI; unique logic per project; ASCA is the dependency | [L-1124] | Decision |
| R-21 | **B2B scope = `mst_plan.contract_type = 1` + product combination + App-present rule** (not a plan_id range). Reason: B2B2C plans are created as 30000000 + `department_id` with `mst_plan.contract_type = 2`; department courses get a default MAX+1 id and Admin can type any id (explains 10005951, 2001378011); `contract_type` is set by the screen button. It is the plan's contract type, not the charge's or student's | [K-1203]; bizmates.jp `deployment/dev04` `controller/api/admin/corp.php` ~424–440 (`CORPORATE_B2B2C_PLAN_ID_START + department_id`, `CONTRACT_TYPE_B2B2C`), `model/planModel.php:20, 25–26` | Reported (decision) + Verified (B2B2C creation); MAX+1 default ("#493") not traced; prod count requested |
| R-22 | In B2B, CAP and CIP share the same department-course plan; CAP detection must load a B2B App only when a CAP coaching charge shares its key, or a CIP pair's App becomes an incomplete V-3 group every month | [K-1203]; G-1 (`BundleDetectionService.php:159–164` selects all 10022) | Reported + Verified |
| R-23 | A 10025 charge in a CAP bundle fails V-6 at pre-flight → run FAILED, whole month at N (B2C included): `EXPECTED_PRODUCT_TYPE` has only 10005 / 10015 / 10022, `validateProductTypes()` throws `unexpectedProduct` | [K-1203]; `AllocationValidator.php` `EXPECTED_PRODUCT_TYPE`, `validateProductTypes()`; `AllocationInjector.php` `runPreflightChecks()` | Verified |
| R-24 | Detection V-3 skips are log-only and not in `skipped_count` (`AllocationInjector.php:282` counts `$skipped`, filled only for formed bundles); run still ends COMPLETED → Accounting cannot see B2B skips / Scope A refunds unless recorded. Kuroda-san asks for a proposal (who checks, how it reaches Accounting) | [K-1203]; C-2 | Verified (code) + **Settled 2026-12-17 (R-30: ErrorInfo CSV + Redmine)** |
| R-25 | Student replacement: run on DEV04 early, right after the B2B Coaching + App test data, before G2; check first with Cristoff-san whether the staging run was done; Glenn-san does the LMS step (confirm LMS works against DEV04); pass criteria also cover the original student's Coaching and App charges (remain? dates shortened? paid_price) to detect double booking | [K-1203] | Reported (decision) |
| R-26 | Guards apply to B2B plans only: for B2C / B2E, CAP and CIP use different plans and can never share a group | [K-1203] | Reported (decision) |
| R-27 | Plan 10005951: out of scope; not closed in Admin (avoid touching existing operations). **2026-12-15: it is `contract_type = 1`, so the rule covers it with no special handling (R-28)** | [K-1203] | Reported (decision) |
| R-28 | **Production `mst_plan` by `contract_type` (2026-12-15):** 0 = 127 plans (1–2001); 1 = 14,663 (10005951–2001378011; 14,662 at `plan_id ≥ 20000000`); 2 = 3,213 (30000001–30013195). CAP / CIP plans 1016–1019, 1022, 1023, 1026–1032 are all `0` (1020, 1021, 1024, 1025 do not exist); 10005951 and 2001378011 are `1`. Charges on `contract_type = 1` plans: 10005 = 12,617, 10015 = 1,266, 10022 = 0, 10025 = 3 | ASCI-38 Q1–Q4 (Cristoff-san, Metabase, Bizmates production, read-only); `REPORT-01-b2b-production-check-20261215.md` | Reported (prod query) |
| R-29 | **B2B order 100317741** (student 308126, plan 20024605, created 2026-12-03, paid, status 1): 3 monthly periods 2027-01-04 → 04-03; each month product 17 (Monthly-12) 21,120 + **10025** Coaching Intensive 36,575 + **10012** (old standalone App, not 10022) 1,375. Coaching Intensive + App = 37,950 = CIP half price. The B2B rule (App 10022 present) does not pair it. **Explained 2026-12-17 → R-31** | ASCI-38 Q5–Q6; REPORT-01 | Reported (prod query) — closed by R-31 |
| R-30 | **B2B exceptions → existing `{YYYYMM}_09_ErrorINfo` CSV** of the Pre run (1st business day, early morning) and Final run; already in the zip sent to Accounting, no mail change. **Accounting checks it and sends fix requests with figures to IT via Redmine before Final** (2nd business day, 18:00); no relay. Accounting agreed. G2 points: amount columns for B2B rows; passing the allocation result to the CSV build; filter by `run_id` | [K-1217] | Reported (decision) |
| R-31 | **Order 100317741 = real Executive Plan (CEP) order**, half-price trial, registered by hand in Admin; Monthly-12 with a changed amount and App 10012 intentional (Zoom sessions); 10025 a registration mistake, **Sales fixing it to 10015 via Redmine**; keep it **out of the B2B CAP / CIP rule**. CEP month-end `paid_price` corrections: separate topic (Kuroda-san with Accounting) | [K-1217] | Reported (decision) |
| R-33 | **G1 signed off (Kuroda-san, 2026-12-18).** G2 notes: the Final run can skip the daily-rate step, so allocation does not run in Final → read the ErrorInfo B2B cases from the DB by `run_id`; decide what happens to a B2B case that cannot be fixed before Final; wording "ships first". Plan accepted; business-side contact if the release moves past 1/15: Soli-san | [K-1218] (REF-CAP-19 §4) | Reported (decision) |
| R-32 | **Timing:** a January-paid B2B order is processed in the 202701 Pre run (2/1) because the daily logic picks charges by `paid_at` month → B2B must be in production **before 2/1**. **Release by 1/15** requested (Kuroda-san's last working day; business team wants ASCx completed before he leaves); Patrick-san acknowledged | [K-1217] | Reported (condition) |
| R-20 | Downstream (asked in [K-1119a]): DailyRate / MonthlyRate / CalculationSummary CSVs do not depend on the plan_id range (log tables have no plan_id; allocation is written into paid_price); TrnCharge CSV only outputs plan_id; AllocationDetail CSV removed (ASCA-78); Metabase ASCA-8 not built yet and must not filter plan_id 1016–1027; `TrnCharge::getTrnChargeList()` filters only paid / status / paid_at | [CF §2.7]; `getTrnChargeList()` also C-11 / ASCM report 2026-11-26 | Reported (CF §2.7); getTrnChargeList Verified |

**Not used (outdated on the Confluence page):** D-9 branch plan (ASCI → ASCA merge), "week of Jan 12 / Jan 2 FINAL", G2 Dec 2–4. Superseded by R-19, R-17 and the non-working days (12/3–4).

## 5. Findings that differ from the Confluence page

1. **V-3 at detection writes no outcome row (C-2).** [CF §0.2 Q1-f] says that without the App-present rule each B2B coaching-only charge "would become a V-3 'incomplete bundle' warning + outcome row every month". In the code, detection-level V-3 skips are **log warnings only**. The App-present rule is still needed (≈ 4,000 warnings/year and query volume), but the "outcome row" part is not accurate.
2. **CAP coaching + 10025 in one group cannot be detected today (G-1).** The CAP query only selects 10005 / 10015 / 10022, so a 10025 charge never enters a CAP group. The R-7 V-3 guard needs new logic, not a change to an existing check.
3. **B2B refunds are ignored silently today (C-6, G-7).** CAP: detected, then dropped without a warning when the original is not a CAP plan. CIP: not selected at all (plan filter in the query). Scope A's warning log is new behavior on both sides.
4. **CIP converter has no App = ¥0 guard (C-7).** The CAP side has V-7 (C-5); the CIP side needs a new guard [R-7].

---

## 6. Grounding check of the two drafts

Checked 2026-12-02 after both drafts were written. Every acceptance criterion was matched to a row above.

| Draft criterion | Basis | Result |
|---|---|---|
| ASCA-03 Req 1 (range rule, product combination, App-present in SQL, no contract_type filter, existing ranges unchanged) | R-1, R-4, R-19; G-1, G-2; S-1, S-2, S-4 | Pass |
| ASCA-03 Req 1.5 (B2B2C range) | R-2 | Open → G1 Q1 (kept as a question) |
| ASCA-03 Req 2 (grouping, 2-way formula, reference prices) | R-12; C-1, C-3, C-4; Spec 01 Req 6.3 | Pass |
| ASCA-03 Req 3 (V-3 CAP + 10025 guard; V-7 reused; detection skips logged) | R-7; C-2, C-5; §5 items 1–2 | Pass |
| ASCA-03 Req 4 (Scope A warning with amount, never fails the run) | R-10, R-11; C-6; §5 item 3 | Pass |
| ASCA-03 Req 5 (no change for existing data) | R-16 | Pass |
| ASCA-03 Req 6 (test data / DEV04) | R-4, R-9, R-13; S-6 | Pass |
| ASCA-03 Req 7 (release constraints) | R-3, R-16, R-17, R-19 | Pass |
| ASCI-02 Req 1 (CIP B2B detection, reuse shared rule) | R-1, R-19; G-4, G-5; S-10, S-11 | Pass |
| ASCI-02 Req 2 (App-present on CIP side) | R-5; C-8 | Pass |
| ASCI-02 Req 3 (App = ¥0 guard in converter) | R-6, R-7; C-7 | Pass |
| ASCI-02 Req 4 (rounding + multi-month test, worked numbers) | R-8, R-9; C-10, C-13 | Pass (arithmetic re-computed) |
| ASCI-02 Req 5 (CIP Scope A warning) | R-10, R-11; G-6, G-7; §5 item 3 | Pass |
| ASCI-02 Req 6 (no change / release by reference) | R-16 | Pass |
| Lesson-included B2B plans (ASCI-02 Req 1.4) | [K-1119a] asks to check; CF §2.4 not re-read by Kiro | Open → G1 question |
| ASCA-03 Req 7.5 + Out of scope (CSV / Metabase) | R-20 | Pass (from CF §2.7; was a G1 question, removed 12-02) |
| Student replacement | R-15 | Open → G1 question |

**Mechanical check:** 48 acceptance criteria (ASCA-03: 30, ASCI-02: 18) on 12-02; **56 after the round-1 revision on 12-07 (ASCA-03: 36, ASCI-02: 20)**, **0 without a source tag**; every cited G- / C- / S- / R- id exists in this register. No acceptance criterion relies on an estimate. The 20.0 pd estimate [CF §0.6] is cited only in the Document Info "Effort" line as Cristoff-san's figure.

---

## 7. G1 round-1 changes (2026-12-07, Kuroda-san's feedback of 2026-12-03, REF-CAP-18)

| Feedback point | Verified? | Change made |
|---|---|---|
| B2B scope by `mst_plan.contract_type = 1`, not plan_id range | B2B2C creation verified in bizmates.jp (R-21) | ASCA-03 Req 1.1, 1.2 (clarified: plan's contract type, not the charge's / student's), 1.5 (B2B2C out by rule), new 1.7 (enums unchanged); Glossary; Out of scope; Req 7.2 production check re-scoped |
| Production check (mst_plan by contract_type for plan_id ≥ 20000000; contract_type of 10005951, 2001378011) | — | Open for round 2 (Cristoff-san / Throy-san) |
| Guards B2B only | — | ASCA-03 Req 3.5; ASCI-02 Req 3.3 |
| 10005951 out of scope, not closed in Admin | — | ASCA-03 Out of scope |
| Student replacement on DEV04 early, Glenn-san LMS step, original student in pass criteria | — | ASCA-03 Req 6.4 rewritten |
| Lesson-included B2B CIP as expected | — | ASCI-02 Req 1.4 |
| CAP must not load a CIP pair's App | Verified (R-22) | ASCA-03 Req 2.1 |
| CAP + 10025 guard also on the CIP side; 10025 never in a CAP bundle (V-6) | Verified (R-23) | ASCA-03 Req 3.1, 3.2; ASCI-02 Req 3.4 |
| `addContract()` different end dates | — | ASCA-03 Req 6.2: V-3 skip, recorded, dates aligned by hand — **proposal, Lead to confirm** |
| Visibility of B2B skips / Scope A refunds | Verified (R-24) | New ASCA-03 Req 8 (outcome rows + run-end counts + dev check after each run → Accounting via Kuroda-san) — **proposal, Lead to confirm**; ASCI-02 Req 5.2, 6.4 by reference |
| ASCI-02 Req 4.3 example → 12 months at 10% | Verified (C-13) | ASCI-02 Req 4.3 |

## 8. G1 round-2 changes (2026-12-16, production check ASCI-38 + Lead's decisions)

| Input | Change made |
|---|---|
| Production check Q1–Q4 (R-28) | ASCA-03: Introduction counts; Out of scope (10005951 covered by the rule); Req 7.2 re-run result (10022 = 0); new section "G1 round 2" with the result table |
| Order 100317741 with 10025 + App 10012 (R-29) | ASCA-03 Introduction; round-2 questions R2-3 to R2-5. ASCI-02: new "G1 round 2" section; **new Req 2.3** (count B2B 10025 left unconverted in the B2B report — proposal); **Req 6.3 reworded** ("no B2B 10025 other than the known order", was "0 charges with 10025") |
| Lead 12-16: Accounting cannot align dates or handle B2B items themselves; make the limitation clear | ASCA-03 Req 6.2 rewritten with a **Limitation** paragraph and the `addContract()` code check; new Req 8.5 limitation |
| Lead 12-16: the owner (who checks, who tells Accounting, who fixes) is for upper management to decide | ASCA-03 Req 8 title "owner pending"; Req 8.4 check **after Pre** + "0 items" message, owner = management decision; round-2 question **R2-1**; delivery option **R2-2** (dev-checked list vs batch email) |
| Schedule (20 pd vs week of 1/11) | ASCA-03 / ASCI-02 Target "at risk"; round-2 question **R2-6** |
| Release date wording | ASCA-03 Dependencies: "current ASCA / ASCI release (12/21, to confirm)" |

**Not changed:** Req 1–5 rules; Req 6.4 student replacement (still open: staging result, LMS on DEV04). Published to Confluence by the Lead on 2026-12-16 and sent as round 2.

## 9. G1 round-2 answers (2026-12-17, REF-CAP-19)

| Answer | Change made |
|---|---|
| B2B exceptions in the Pre run's ErrorInfo CSV; Accounting requests fixes via Redmine before Final (R-30) | ASCA-03 Req 8 title, 8.4 (ErrorInfo, no relay), 8.5 (limitation via Redmine), new 8.6 (G2 points); Req 6.2 limitation; round-2 section answers table. ASCI-02 Req 2.3 → listed in ErrorInfo |
| Order 100317741 is a CEP order, keep out of the rule, Sales fixing 10025 → 10015 (R-31) | ASCA-03 Out of scope (CEP orders) and Introduction; ASCI-02 round-2 section; **ASCI-02 Req 6.3 back to "0 B2B 10025"** after Sales' fix |
| February sales start; B2B in production before the 2/1 Pre run; release by 1/15 (R-18, R-32) | ASCA-03 Introduction, Target, Req 7.4; ASCI-02 Target |
| ASCA / ASCI release date 12/21 (Kuroda-san, 2026-12-17) | ASCA-03 Req 5.1, 7.1, Dependencies 1; ASCI-02 Dependencies 2 |

**R-24 status:** visibility settled by R-30 (no longer a proposal). **ASCI-40** is no longer needed for the spec (order explained in R-31).

