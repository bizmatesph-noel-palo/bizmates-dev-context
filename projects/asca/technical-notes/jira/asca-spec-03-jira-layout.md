# ASCA JIRA Layout — Spec 03 (B2B CAP Extension) — DRAFT

> Draft only, not created in JIRA yet. Project key: **ASCA**. Same epic + 6-story pattern as ASCA Spec 01 / 02 and ASCI Spec 01 (`projects/asci/technical-notes/jira/asci-spec-01-jira-layout.md`). Title prefix `[Spec 03] —`.
>
> **Updated 2026-12-18** to the signed-off spec (G1 signed off by Kuroda-san 2026-12-18, REF-CAP-19 §4). First draft 2026-12-03.
>
> **Companion:** ASCI Spec 02 layout — `projects/asci/technical-notes/jira/asci-spec-02-jira-layout.md`.
> **Spec of record:** `projects/asca/specs/asca-spec-03-b2b-cap-extension/requirements.md` (Confluence AFH 4891639827). Evidence: `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` (register, R-1 … R-33) and `REPORT-01-b2b-production-check-20261215.md`. Feedback: `research/CAP/REF-CAP-18-…` (round 1), `REF-CAP-19-…` (round 2 + sign-off).

## When to create

**Now.** G1 is signed off (2026-12-18). Precedent: epics + stories created after G1 (ASCI-8..14 on 2026-10-28). Create the epic and all 6 stories; set the Requirements story to Done.

## Plan (agreed with Kuroda-san, 2026-12-17 / 12-18)

| Step | Dates | Who |
|---|---|---|
| G1 sign-off | 2026-12-18 ✅ | Kuroda-san |
| Publish requirements on the B2B branch | 2026-12-18 | Lead (Noel) |
| G2 design + tasks | 12-18 → 12-22 | **Harvey-san**; Lead reviews before leave (Lead on leave 12-23 → 1-3) |
| Coding (task execution) | 1-4 → 1-8 | Harvey-san (with Cristoff-san / Throy-san if assigned) |
| G3 code review | about 1-8 | Lead (back 1-4) |
| DEV04 checks + QA | 1-11 → 1-13 | Dev / Glenn-san |
| Release | 1-14 → 1-15 (must be before the 202701 Pre run on 2-1) | Team / DevOps |

Business-side contact if the release moves past 1-15 (Kuroda-san's last working day): **Soli-san**.

## Structure

| Placeholder | Type | Parent | Summary | Owner | Gate | Dates | Estimate (pd) |
|---|---|---|---|---|---|---|---|
| ASCA-B0 | Epic | — | [Spec 03] — B2B CAP Extension | — | — | release by 1-15 | — |
| ASCA-B1 | Story | ASCA-B0 | [Spec 03] — Requirements + Sign-off | Lead (Noel) / PM (Kuroda-san) | G1 | **Done 12-18** | 2.25 |
| ASCA-B2 | Story | ASCA-B0 | [Spec 03] — Architecture (Design + Tasks) | **Harvey-san** / review: Lead | G2 | 12-18 → 12-22 | 1.0 |
| ASCA-B3 | Story | ASCA-B0 | [Spec 03] — Coding | **Harvey-san** | — | 1-4 → 1-8 | 5.0 |
| ASCA-B4 | Story | ASCA-B0 | [Spec 03] — Code Review | Lead (Noel) | G3 | ~1-8 | 1.0 |
| ASCA-B5 | Story | ASCA-B0 | [Spec 03] — Dev/Manual Testing | Harvey-san (Dev) | — | 1-11 → 1-13 | 3.25 |
| ASCA-B6 | Story | ASCA-B0 | [Spec 03] — QA Testing | QA (Glenn) | — | 1-11 → 1-13 | 2.5 |
| | | | **Subtotal** | | | | **15.0** |

**Owners:** Harvey-san takes over B2B after G1 (Lead, 2026-12-18; message to Kuroda-san). Whether Cristoff-san / Throy-san help on coding is the Lead's call (originally Cristoff-san = B2B, Throy-san = CIP help, per Kuroda-san 11-20 / Patrick-san 11-23).

**Estimates:** Cristoff-san's 20.0 pd (Confluence AFH 4872699994 §0.6, Scope A, buffer included), split by Kiro: ASCA 15.0 / ASCI 5.0. **Not re-estimated** for the round-2 changes: Req 8 now lists B2B exceptions in the existing `09_ErrorINfo` CSV (instead of a warning log) — mapping B2B rows to the invoice-oriented columns, reading outcomes from the DB by `run_id`, and the Final-run path are extra work for G2 / Coding to size.

---

## Ticket content (paste-ready)

### ASCA-B0 — Epic — [Spec 03] — B2B CAP Extension

**Summary:** Extend CAP allocation to B2B students. B2B plans are identified by the **plan's** `mst_plan.contract_type = 1` + product combination (Coaching 10005 / 10015 + App 10022) + App-present rule — not a `plan_id` range (Admin can type any plan ID). Today detection gates on `plan_id` 1016–1027, so a B2B student's Coaching keeps the full amount and the App stays ¥0. B2B sells CAP / CIP from **February 2027** (orders signed in January; a January-paid order is processed in the 202701 Pre run on 2-1). Adds the shared B2B plan-scope rule that ASCI Spec 02 reuses.
**Release:** separate, **by 2027-01-15** (Kuroda-san's last working day) and before the 2-1 Pre run. Not in the 12/21 ASCA / ASCI release.
**Branch:** own B2B branch cut from the latest `feature/ASCA/ASCA-master`; merged into ASCA-master only after the 12/21 release (Req 7.1); then `release/ASC/production` → `main`.
**Spec of record:** `asca-spec-03-b2b-cap-extension/requirements.md` (G1 signed off 2026-12-18).
**Related:** ASCI Spec 02 epic (depends on this epic).

### ASCA-B1 — Story — [Spec 03] — Requirements + Sign-off (G1) — Done

**Owner:** Lead (Noel); sign-off PM (Kuroda-san). **Gate:** G1 — **signed off 2026-12-18**.
**Done:** round 1 (2026-12-03, REF-CAP-18) and round 2 (2026-12-16 → 12-17, REF-CAP-19) folded in; production check ASCI-38 / ASCI-40 (REPORT-01).
**Remaining (Lead):** publish `requirements.md` to `accounting_related_system_for_freee/.kiro/specs/asca-spec-03-b2b-cap-extension/` with a valid `.config.kiro`, on the ASCA B2B branch.
**After G1:** "Amends" notes to Spec 01 (Req 2.1, 2.6, 6.1, 6.2, 10.1), 02a scope + outcome recording, 02b scope, 02c Req 2.2 / 5.1 (historical).

### ASCA-B2 — Story — [Spec 03] — Architecture (Design + Tasks) (G2)

**Owner:** Harvey-san. **Review:** Lead (before 12-23). **Gate:** G2. **Dates:** 12-18 → 12-22.
**Done when:** `design.md` + `tasks.md` generated with the Kiro spec workflow ("Continue to Design") from the published requirements on the ASCA B2B branch, and reviewed by the Lead.
**Design points (spec Req 8.6 + register):**
- Where the shared B2B plan-scope rule lives (`mst_plan.contract_type = 1`), so ASCI can reuse it without copying (Req 1.6).
- App-present rule inside the detection SQL (Req 1.3) — production: 13,883 B2B coaching-only charges (10005 = 12,617, 10015 = 1,266) must stay out.
- Load a B2B App 10022 in CAP detection only when a CAP coaching charge shares its key, so a CIP pair's App is not loaded (Req 2.1).
- CAP coaching + 10025 guard (V-3) on both sides; 10025 never enters a CAP bundle (V-6 would fail the whole month) (Req 3.1–3.2).
- Outcome rows with a B2B reason code for guard skips, incomplete groups and Scope A refunds (Req 8.1) — `log_alloc_bundle_outcomes` already has the columns; no migration.
- **ErrorInfo (Req 8.4, 8.6):** (a) meaning of the amount columns for B2B rows (header is invoice-oriented: 請求番号, 取引先ID, 取引先名, …); (b) passing the allocation result to where the CSV is built (`errorList` in `DailyRateCalculationPreLogic` / `SendJournalsDataLogic`); (c) filter by `run_id`; **(d) the Final run can skip the daily-rate step, so read the B2B cases from the DB by `run_id`**; (e) what happens to a B2B case that cannot be fixed before Final.
- Wording only: enum docblocks and the `log_alloc_bundles.plan_id` column comment still say "CAP = 1016–1027". Enums unchanged.

### ASCA-B3 — Story — [Spec 03] — Coding

**Owner:** Harvey-san. **Dates:** 1-4 → 1-8. **Branch:** ASCA B2B branch.
**Scope (per requirements):**
- Shared B2B plan-scope rule (`mst_plan.contract_type = 1`) + App-present SQL (Req 1).
- `BundleDetectionService`: B2B candidates with 10005 / 10015 and App 10022 only when it shares the coaching key; existing grouping and 1 + 1 rule; 2-way formula (Req 2).
- Guards: V-3 for CAP coaching + 10025; V-7 reused for non-zero App; incomplete / ambiguous groups skipped, never failing the run (Req 3).
- Scope A: B2B CAP refunds not split; recorded with the refund amount (Req 4).
- Outcome rows + run-end B2B counts; B2B exceptions in the Pre / Final `09_ErrorINfo` CSV (Req 8).
- Unit / property tests for each; ASCA DB-safety rules for tests.
**Not in scope:** CIP (ASCI Spec 02); schema changes (none needed); LMS / bizmates.jp fixes; CEP orders (e.g. order 100317741 — excluded because its App is 10012, not 10022).

### ASCA-B4 — Story — [Spec 03] — Code Review (G3)

**Owner:** Lead (Noel, back 1-4). **Gate:** G3. PR review against the requirements, plus: the 1016–1027 path unchanged (Req 1.4); no B2B check can fail the whole month (Req 5.3); B2C / B2E plans (all `contract_type = 0`) never match the B2B rule.

### ASCA-B5 — Story — [Spec 03] — Dev/Manual Testing (DEV04)

**Owner:** Harvey-san (Dev). **Dates:** 1-11 → 1-13. dev04 is frozen until 12/21 and holds ASCH test data — do not overwrite it.
**Done when:**
- DEV04 B2B test data on `contract_type = 1` plans: 10005 + 10022 and 10015 + 10022, multi-month with long-term discounts (6 months 5%, 12 months 10%), B2B coaching-only charges (Req 6.1).
- Cases through `post_regStudent()` and the B2C → B2B switch (`prorated/refund.php addContract()`); same Coaching / App dates; if they differ → V-3 skip listed in ErrorInfo (Req 6.2).
- Detection volume check with coaching-only charges present (Req 6.3).
- Student replacement (LMS 受講生の入れ替え) on DEV04 after the test data exists: Glenn-san does the LMS step; check both the new and the original student's charges (Req 6.4). Staging result: asked of Cristoff-san 12-17.
- Regression: DEV04 UAT data on the 12/21 release code vs the B2B code → zero difference on B2C / B2E rows; November production data → no change on non-CAP/CIP rows (Req 5.1–5.2).

### ASCA-B6 — Story — [Spec 03] — QA Testing

**Owner:** QA (Glenn). **Dates:** 1-11 → 1-13. B2B CAP scenarios in the DailyRate / MonthlyRate CSVs and Freee journals; B2B exceptions listed in the Pre run's `09_ErrorINfo`; B2C / B2E unchanged. **Before release:** re-run the production check — 0 charges with App 10022 on `contract_type = 1` plans (Req 7.2; 0 on 2026-12-15).

## Optional sub-tasks

| Under | Summary | Owner |
|---|---|---|
| ASCA-B1 | Publish requirements + `.config.kiro` on the ASCA B2B branch | Lead |
| ASCA-B5 | DEV04 - B2B CAP/CIP test data | Harvey-san / Glenn-san |
| ASCA-B5 | Student-replacement check (受講生の入れ替え) on DEV04 | Glenn-san (LMS step) |
| ASCA-B6 | Pre-release production check: App 10022 / Coaching Intensive 10025 on `contract_type = 1` plans | Dev / Metabase |
