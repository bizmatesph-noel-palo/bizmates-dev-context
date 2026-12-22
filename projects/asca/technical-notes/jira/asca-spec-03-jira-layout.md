# ASCA JIRA Layout — Spec 03 (B2B CAP Extension)

> **CREATED in Jira 2026-12-22 (Kiro via MCP, Lead asked):** epic **ASCA-95**; stories **ASCA-96** (B1, G1 — To Do until the publish is committed, then Done), **ASCA-97** (B2, G2, Harvey-san), **ASCA-98** (B3, Coding, Harvey-san), **ASCA-99** (B4, G3, Lead), **ASCA-100** (B5, Dev/Manual Testing, Harvey-san), **ASCA-101** (B6, QA, Glenn-san). Priority Low (as ASCA-37…43). Optional sub-tasks not created. Requirements copied to `accounting_related_system_for_freee/.kiro/specs/asca-spec-03-b2b-cap-extension/` on `feature/ASCA/ASCA-master` (working tree, not committed).
>
> Originally a draft. Project key: **ASCA**. Same epic + 6-story pattern as ASCA Spec 01 / 02 and ASCI Spec 01 (`projects/asci/technical-notes/jira/asci-spec-01-jira-layout.md`). Title prefix `[Spec 03] —`.
>
> **Updated 2026-12-22:** Harvey-san takes over the **entire B2B work after the promotion** of the requirements (Lead, 2026-12-22): he generates design + tasks (G2) and executes them. G2 dates moved (requirements not published until 12-22); DEV04 note updated (production dump on DEV04, DEVOPS-7648); ASCI-42 / ASCI-43 linked; gate suffixes aligned with ASCI-9. Earlier: updated 2026-12-18 to the signed-off spec (G1 signed off by Kuroda-san 2026-12-18, REF-CAP-19 §4); first draft 2026-12-03.
>
> **Companion:** ASCI Spec 02 layout — `projects/asci/technical-notes/jira/asci-spec-02-jira-layout.md`.
> **Spec of record:** `projects/asca/specs/asca-spec-03-b2b-cap-extension/requirements.md` (Confluence AFH 4891639827). Evidence: `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md` (register, R-1 … R-33) and `REPORT-01-b2b-production-check-20261215.md`. Feedback: `research/CAP/REF-CAP-18-…` (round 1), `REF-CAP-19-…` (round 2 + sign-off).

## When to create

**Now.** G1 is signed off (2026-12-18). Precedent: epics + stories created after G1 (ASCI-8..14 on 2026-10-28). Create the epic and all 6 stories; set the Requirements story to Done.

## Plan (agreed with Kuroda-san, 2026-12-17 / 12-18)

| Step | Dates | Who |
|---|---|---|
| G1 sign-off | 2026-12-18 ✅ | Kuroda-san |
| Requirements reviewed by the new owner | 2026-12-21 ✅ (ASCI-42 / ASCI-43) | Harvey-san |
| Publish (promote) requirements on the B2B branches | **2026-12-22** | Lead (Noel) — last step before the handover |
| **Handover — Harvey-san owns B2B from here** | 2026-12-22 | Lead → Harvey-san |
| G2 design + tasks (generate) | **12-22 → 1-4** (working days 12-23, 12-28, 12-29; Lead on leave 12-23 → 1-3) | **Harvey-san**; Lead reviews **1-4** |
| Coding (task execution) | 1-4 → 1-8 | **Harvey-san** |
| G3 code review | about 1-8 | Lead |
| DEV04 checks + QA | 1-11 → 1-13 | Harvey-san (Dev) / Glenn-san (QA) |
| Release | 1-14 → 1-15 (must be before the 202701 Pre run on 2-1) | Harvey-san / DevOps |

Business-side contact if the release moves past 1-15 (Kuroda-san's last working day): **Soli-san**.

## Structure

| Placeholder | Type | Parent | Summary | Owner | Gate | Dates | Estimate (pd) |
|---|---|---|---|---|---|---|---|
| ASCA-B0 | Epic | — | [Spec 03] — B2B CAP Extension | — | — | release by 1-15 | — |
| ASCA-B1 | Story | ASCA-B0 | [Spec 03] — Requirements + Sign-off (G1) | Lead (Noel) / PM (Kuroda-san) | G1 | **Done 12-18** (published 12-22) | 2.25 |
| ASCA-B2 | Story | ASCA-B0 | [Spec 03] — Architecture (Design + Tasks) (G2) | **Harvey-san** / review: Lead | G2 | 12-22 → 1-4 | 1.0 |
| ASCA-B3 | Story | ASCA-B0 | [Spec 03] — Coding | **Harvey-san** | — | 1-4 → 1-8 | 5.0 |
| ASCA-B4 | Story | ASCA-B0 | [Spec 03] — Code Review (G3) | Lead (Noel) | G3 | ~1-8 | 1.0 |
| ASCA-B5 | Story | ASCA-B0 | [Spec 03] — Dev/Manual Testing | Harvey-san (Dev) | — | 1-11 → 1-13 | 3.25 |
| ASCA-B6 | Story | ASCA-B0 | [Spec 03] — QA Testing | QA (Glenn) | — | 1-11 → 1-13 | 2.5 |
| | | | **Subtotal** | | | | **15.0** |

**Owners:** **Harvey-san owns the entire B2B work after the promotion** (Lead, 2026-12-22): G2 (generates design + tasks with the Kiro spec workflow), coding (executes the tasks), DEV04 dev testing and the release. The Lead keeps the G2 review (1-4) and G3. Earlier plan: Cristoff-san = B2B, Throy-san = CIP help (Kuroda-san 11-20 / Patrick-san 11-23) — superseded.

**Estimates:** Cristoff-san's 20.0 pd (Confluence AFH 4872699994 §0.6, Scope A, buffer included), split by Kiro: ASCA 15.0 / ASCI 5.0. **Not re-estimated** for the round-2 changes: Req 8 now lists B2B exceptions in the existing `09_ErrorINfo` CSV (instead of a warning log) — mapping B2B rows to the invoice-oriented columns, reading outcomes from the DB by `run_id`, and the Final-run path are extra work for G2 / Coding to size.

---

## Ticket content (paste-ready)

### ASCA-B0 — Epic — [Spec 03] — B2B CAP Extension

**Summary:** Extend CAP allocation to B2B students. B2B plans are identified by the **plan's** `mst_plan.contract_type = 1` + product combination (Coaching 10005 / 10015 + App 10022) + App-present rule — not a `plan_id` range (Admin can type any plan ID). Today detection gates on `plan_id` 1016–1027, so a B2B student's Coaching keeps the full amount and the App stays ¥0. B2B sells CAP / CIP from **February 2027** (orders signed in January; a January-paid order is processed in the 202701 Pre run on 2-1). Adds the shared B2B plan-scope rule that ASCI Spec 02 reuses.
**Release:** separate, **by 2027-01-15** (Kuroda-san's last working day) and before the 2-1 Pre run. Not in the 12/21 ASCA / ASCI release.
**Owner:** Harvey-san (whole B2B after the promotion, Lead 2026-12-22).
**Branch:** own B2B branch cut from the latest `feature/ASCA/ASCA-master` (= `main` `87838d7`, the 12/21 release); merged into ASCA-master when B2B is ready (Req 7.1 — the 12/21 release is done); then `release/ASC/production` → `main`.
**Spec of record:** `asca-spec-03-b2b-cap-extension/requirements.md` (G1 signed off 2026-12-18).
**Related:** ASCI Spec 02 epic (depends on this epic).

### ASCA-B1 — Story — [Spec 03] — Requirements + Sign-off (G1) — Done

**Owner:** Lead (Noel); sign-off PM (Kuroda-san). **Gate:** G1 — **signed off 2026-12-18**.
**Done:** round 1 (2026-12-03, REF-CAP-18) and round 2 (2026-12-16 → 12-17, REF-CAP-19) folded in; production check ASCI-38 / ASCI-40 (REPORT-01); requirements reviewed by Harvey-san (**ASCI-43**, Done 12-21 — link as "relates to").
**Remaining (Lead, 12-22):** publish `requirements.md` to `accounting_related_system_for_freee/.kiro/specs/asca-spec-03-b2b-cap-extension/` with a valid `.config.kiro`, on the ASCA B2B branch; then hand over to Harvey-san.
**After G1:** "Amends" notes to Spec 01 (Req 2.1, 2.6, 6.1, 6.2, 10.1), 02a scope + outcome recording, 02b scope, 02c Req 2.2 / 5.1 (historical).

### ASCA-B2 — Story — [Spec 03] — Architecture (Design + Tasks) (G2)

**Owner:** Harvey-san (generates). **Review:** Lead, 1-4. **Gate:** G2. **Dates:** 12-22 → 1-4 (working days 12-23, 12-28, 12-29).
**Done when:** `design.md` + `tasks.md` generated by Harvey-san with the Kiro spec workflow ("Continue to Design") from the published requirements on the ASCA B2B branch, grounded on the current code (`main` `87838d7`; the spec's code references were taken on `454e0d94`), re-estimated for the round-2 ErrorInfo work, and reviewed by the Lead.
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

**Owner:** Harvey-san (Dev). **Dates:** 1-11 → 1-13. **DEV04 state:** since 12-22 DEV04 holds the production dump (DEVOPS-7648, for ASCI-44); the earlier DEV04 data (UAT data, ASCH test data) is in `/home/dev04-user/asc_db/mysql_backup_2026-12-22_115551.tar.gz`. Agree with Glenn-san which DB to test on (restore the backup, or build the B2B data on the dump) before creating the B2B test data; Req 5.1 needs the DEV04 UAT data.
**Open decision (Req 6.4 timing):** the spec says the student-replacement check runs on DEV04 "right after the test data in 6.1 exists and **before G2**", which is no longer possible (G2 starts now, test data comes in B5). Either use Cristoff-san's staging result (asked 12-17), or run it here in B5 before G3 — Lead / Harvey-san to decide.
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
| ASCA-B1 | Publish requirements + `.config.kiro` on the ASCA B2B branch (12-22) | Lead |
| ASCA-B5 | DEV04 - B2B CAP/CIP test data | Harvey-san / Glenn-san |
| ASCA-B5 | Student-replacement check (受講生の入れ替え) on DEV04 | Glenn-san (LMS step) |
| ASCA-B6 | Pre-release production check: App 10022 / Coaching Intensive 10025 on `contract_type = 1` plans | Dev / Metabase |
