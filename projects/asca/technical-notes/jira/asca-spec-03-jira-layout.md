# ASCA JIRA Layout — Spec 03 (B2B CAP Extension) — DRAFT

> Draft only, not created in JIRA. Project key: **ASCA**. Mirrors the epic + 6-story pattern used for ASCA Spec 01 / 02 and ASCI Spec 01 (`projects/asci/technical-notes/jira/asci-spec-01-jira-layout.md`). Title prefix `[Spec 03] —`.
>
> **Companion:** ASCI Spec 02 layout — `projects/asci/technical-notes/jira/asci-spec-02-jira-layout.md`.
> **Spec of record:** `projects/asca/specs/asca-spec-03-b2b-cap-extension/requirements.md` (G1 draft 2026-12-02). Evidence: `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/REPORT-00-b2b-spec-grounding.md`.

## When to create (Lead to decide)

Precedent: epics + stories were created **after** G1 sign-off (ASCI-8..14 on 2026-10-28; Spec 02 epics after G1). For B2B, G1 is in progress now, so two options:
- **(a) Precedent:** create everything after Kuroda-san's G1 sign-off.
- **(b) Early:** create the epic + the Requirements story now (to log G1 time), the other 5 stories after G1.

## Structure

| Placeholder | Type | Parent | Summary | Owner (proposal) | Gate | Estimate (pd) |
|---|---|---|---|---|---|---|
| ASCA-B0 | Epic | — | [Spec 03] — B2B CAP Extension | — | — | — |
| ASCA-B1 | Story | ASCA-B0 | [Spec 03] — Requirements + Sign-off | Lead (Noel) / PM (Kuroda-san) | G1 | 2.25 |
| ASCA-B2 | Story | ASCA-B0 | [Spec 03] — Architecture (Design + Tasks) | Lead (Noel) / Dev (Cristoff) | G2 | 1.0 |
| ASCA-B3 | Story | ASCA-B0 | [Spec 03] — Coding | Dev (Cristoff) | — | 5.0 |
| ASCA-B4 | Story | ASCA-B0 | [Spec 03] — Code Review | Lead (Noel) | G3 | 1.0 |
| ASCA-B5 | Story | ASCA-B0 | [Spec 03] — Dev/Manual Testing | Dev (Cristoff) | — | 3.25 |
| ASCA-B6 | Story | ASCA-B0 | [Spec 03] — QA Testing | QA (Glenn) | — | 2.5 |
| | | | **Subtotal** | | | **15.0** |

**Owners:** from Kuroda-san's assignment proposal (Slack 11-20 13:11) as confirmed by Patrick-san (11-23): Cristoff-san = B2B, Throy-san helps on B2B CIP, Noel = specs / reviews, Glenn-san = QA for both.

**Estimates:** Cristoff-san's 20.0 pd (Confluence AFH 4872699994 §0.6, Scope A, buffer included), split across the two epics **by Kiro** using his item list. ASCA = S-1 0.5 + S-2 0.5 + S-3 1.25 (B1); S-4 1.0 (B2); D-1 3.75 + D-2 0.5 + D-4 0.5 + D-7 0.25 (B3); Q-1 1.0 (B4); D-6 1.5 + D-8 1.0 + Q-2 0.75 (B5); Q-3 2.5 (B6) = 15.0. ASCI = 5.0 (D-3, D-5, D-9 repurposed). Total 20.0. The split puts the shared spec, review, DEV04 and QA items under ASCA because ASCA is the dependency; adjust if you want them divided. D-1 / D-3 include their own tests and DEV04 run per his table. S-2 (clarification + prod checks) is already done.

---

## Ticket content (paste-ready on the Lead's go)

### ASCA-B0 — Epic — [Spec 03] — B2B CAP Extension

**Summary:** Extend CAP allocation to B2B students on department-course plans (`plan_id ≥ 20000000`). Today detection gates on `plan_id` 1016–1027, so a B2B student's Coaching keeps the full amount and the App stays ¥0. Accounting will not sell B2B CAP/CIP until this is released. Adds the shared B2B plan-scope rule that ASCI Spec 02 reuses.
**Release:** separate, week of 2027-01-11 (tentative, business-approved 11-24). Own branch cut from `feature/ASCA/ASCA-master`; merged only after the 12/14–12/17 ASCA / ASCI release.
**Spec of record:** `asca-spec-03-b2b-cap-extension/requirements.md`.
**Related:** ASCI Spec 02 epic (depends on this epic).

### ASCA-B1 — Story — [Spec 03] — Requirements + Sign-off (G1)

**Owner:** Lead (Noel); sign-off PM (Kuroda-san). **Gate:** G1.
**Done when:** `requirements.md` (7 requirements, 30 criteria) approved by Kuroda-san, and promoted to `accounting_related_system_for_freee/.kiro/specs/asca-spec-03-b2b-cap-extension/` with a valid `.config.kiro`.
**G1 questions:** B2B2C range inside `≥ 20000000`; new guards B2B-only or all plans; outlier plan 10005951; student replacement (where / when / who).
**After G1:** add "Amends" notes to Spec 01 (Req 2.1, 2.6, 6.1, 6.2, 10.1), 02a scope, 02b scope, 02c Req 2.2 / 5.1.

### ASCA-B2 — Story — [Spec 03] — Architecture (Design + Tasks) (G2)

**Owner:** Lead (Noel) / Dev (Cristoff). **Gate:** G2.
**Done when:** `design.md` + `tasks.md` generated with the spec UI ("Continue to Design") from the approved requirements, and reviewed.
**Design points from the grounding register:**
- Where the shared B2B plan-scope rule lives, so ASCI can reuse it without copying (Req 1.6).
- App-present rule inside the detection SQL (Req 1.3) — volume: ~4,000 B2B coaching-only charges / year.
- New logic for the "CAP coaching + 10025 in one group" V-3 guard — the CAP query never reads 10025 today (register §5 item 2).
- New Scope A refund warning — today a B2B CAP refund is dropped silently in `RefundChargeDetector` (register §5 item 3).
- Wording only: enum docblocks and the `log_alloc_bundles.plan_id` column comment still say "CAP = 1016–1027". Enums themselves unchanged.

### ASCA-B3 — Story — [Spec 03] — Coding

**Owner:** Dev (Cristoff). Branch: own B2B branch from `feature/ASCA/ASCA-master`.
**Scope (per requirements):**
- Shared B2B plan-scope rule + App-present SQL (Req 1).
- `BundleDetectionService`: B2B candidates with 10005 / 10015 / 10022; existing grouping and 1 + 1 rule (Req 2).
- Guards: V-3 for CAP coaching + 10025; V-7 reused for non-zero App (Req 3).
- Scope A: warning log with refund amount for B2B CAP refunds; no split (Req 4).
- Unit / property tests for each.
**Not in scope:** CIP (ASCI Spec 02), schema changes (none needed), LMS / bizmates.jp fixes.

### ASCA-B4 — Story — [Spec 03] — Code Review (G3)

**Owner:** Lead (Noel). **Gate:** G3. PR review against the requirements, plus a check that the 1016–1027 path is unchanged (Req 1.4) and no B2B check can fail the whole month (Req 5.3).

### ASCA-B5 — Story — [Spec 03] — Dev/Manual Testing (DEV04)

**Owner:** Dev (Cristoff).
**Done when:**
- DEV04 B2B test data created: B2B plans with 10005 + 10022 and 10015 + 10022, long-term discounts (6 months 5%, 12 months 10%), B2B coaching-only charges (Req 6.1).
- Cases through `post_regStudent()` and the B2C → B2B switch (`prorated/refund.php addContract()`) — Coaching and App get the same dates (Req 6.2).
- Detection volume check (Req 6.3).
- Student-replacement check, where / when G1 Q4 decides (Req 6.4).
- Regression: DEV04 UAT data run on the 12/14–12/17 release code and on the B2B code → zero difference on B2C / B2E rows; November production data → no change on non-CAP/CIP rows (Req 5.1–5.2).
- Follows the ASCA DB-safety rules for tests.

### ASCA-B6 — Story — [Spec 03] — QA Testing

**Owner:** QA (Glenn). B2B CAP scenarios in the DailyRateCalculation CSV and Freee journals; Scope A refund warning visible; B2C / B2E unchanged. Before release: confirm 0 production charges with `plan_id ≥ 20000000` and product 10022 (Req 7.2).

## Optional sub-tasks (create under the stories if useful)

| Under | Summary | Owner |
|---|---|---|
| ASCA-B5 | DEV04 - B2B CAP/CIP test data (D-8) | Cristoff |
| ASCA-B5 | Student-replacement check (受講生の入れ替え, R15) | per G1 Q4 |
| ASCA-B6 | Pre-release production check: 0 charges with `plan_id ≥ 20000000` + 10022 / 10025 | Cristoff / DevOps |
