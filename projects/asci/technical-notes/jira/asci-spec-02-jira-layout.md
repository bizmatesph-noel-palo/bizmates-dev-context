# ASCI JIRA Layout — Spec 02 (B2B CIP Extension) — DRAFT

> Draft only, not created in JIRA yet. Project key: **ASCI**. Same epic + 6-story pattern as ASCI Spec 01 (ASCI-8..14). Title prefix `[Spec 02] —`.
>
> **Updated 2026-12-18** to the signed-off spec (G1 signed off by Kuroda-san 2026-12-18). First draft 2026-12-03.
>
> **Depends on:** ASCA Spec 03 epic (shared B2B plan-scope rule) — layout `projects/asca/technical-notes/jira/asca-spec-03-jira-layout.md` (plan and dates are there).
> **Spec of record:** `projects/asci/specs/asci-spec-02-b2b-cip-extension/requirements.md` (Confluence AFH 4891377703).
> **When to create:** now, together with the ASCA Spec 03 epic.

## Structure

| Placeholder | Type | Parent | Summary | Owner | Gate | Dates | Estimate (pd) |
|---|---|---|---|---|---|---|---|
| ASCI-B0 | Epic | — | [Spec 02] — B2B CIP Extension | — | — | release by 1-15 | — |
| ASCI-B1 | Story | ASCI-B0 | [Spec 02] — Requirements + Sign-off | Lead (Noel) / PM (Kuroda-san) | G1 | **Done 12-18** | in ASCA-B1 |
| ASCI-B2 | Story | ASCI-B0 | [Spec 02] — Architecture (Design + Tasks) | **Harvey-san** / review: Lead | G2 | 12-18 → 12-22 | in ASCA-B2 |
| ASCI-B3 | Story | ASCI-B0 | [Spec 02] — Coding | **Harvey-san** (Throy-san if assigned) | — | 1-4 → 1-8 | 5.0 |
| ASCI-B4 | Story | ASCI-B0 | [Spec 02] — Code Review | Lead (Noel) | G3 | ~1-8 | in ASCA-B4 |
| ASCI-B5 | Story | ASCI-B0 | [Spec 02] — Dev/Manual Testing | Harvey-san (Dev) | — | 1-11 → 1-13 | in ASCA-B5 |
| ASCI-B6 | Story | ASCI-B0 | [Spec 02] — QA Testing | QA (Glenn) | — | 1-11 → 1-13 | in ASCA-B6 |

**Estimate:** ASCI share of Cristoff-san's 20.0 pd (Confluence §0.6), split by Kiro: D-3 3.75 (CIP conversion + pairing, App = ¥0 guard, lesson-included, multi-month discount tests) + D-5 0.5 (CIP refund) + D-9 0.75 = **5.0 pd**. D-9 = **pull the ASCA B2B branch into the ASCI B2B branch + resolve conflicts** (a code dependency, allowed by the branch rule). Not re-estimated for the round-2 changes (ErrorInfo listing on the CIP side, Req 2.3 / 6.4). Shared spec / review / DEV04 / QA time is counted under ASCA.

**Owners:** Harvey-san takes over B2B after G1 (Lead, 2026-12-18). Throy-san helping on CIP is the Lead's call.

---

## Ticket content (paste-ready)

### ASCI-B0 — Epic — [Spec 02] — B2B CIP Extension

**Summary:** Extend the CIP conversion (Coaching Intensive 10025 → Coaching / App) to B2B students, using the shared B2B rule from ASCA Spec 03 (the **plan's** `mst_plan.contract_type = 1` + 10025 + App 10022 + App-present rule). Today the conversion, pairing and refund split only accept plan_id 1028–1032, so a B2B CIP charge keeps the full amount and the App stays ¥0.
**Release:** same separate release as ASCA Spec 03 — **by 2027-01-15**, before the 202701 Pre run on 2-1.
**Branch:** own B2B branch cut from the latest `feature/ASCI/ASCI-master`, pulls the ASCA B2B branch; merged into ASCI-master only after the 12/21 release; then `release/ASC/production` → `main`.
**Related:** ASCA Spec 03 epic (blocks this epic).

### ASCI-B1 — Story — [Spec 02] — Requirements + Sign-off (G1) — Done

**Owner:** Lead (Noel); sign-off PM (Kuroda-san). **Gate:** G1 — **signed off 2026-12-18**.
**Done:** round-1 answer (lesson-included B2B CIP: convert only Coaching Intensive + App, Lesson unchanged); round 2 (order 100317741 = CEP order, out of scope; Sales fixing 10025 → 10015).
**Remaining (Lead):** publish `requirements.md` to `accounting_related_system_for_freee/.kiro/specs/asci-spec-02-b2b-cip-extension/` with a valid `.config.kiro`, on the ASCI B2B branch.
**After G1:** "Amends" notes to ASCI-01 (Introduction / Out of scope, Req 2.7, Req 4).

### ASCI-B2 — Story — [Spec 02] — Architecture (Design + Tasks) (G2)

**Owner:** Harvey-san. **Review:** Lead (before 12-23). **Gate:** G2. **Dates:** 12-18 → 12-22.
**Design points:**
- How the CIP classes (`CipChargeConverter`, `CipBundlePairing`, `CipRefundLinkageResolver`, `CipRefundAllocator`) call the shared ASCA rule instead of `CoachingIntensivePlanEnum` only.
- New App = ¥0 guard in the converter — today the converter overwrites the App amount (Req 3).
- CAP coaching + 10025 guard on the CIP side too, so neither side processes it (Req 3.4).
- App-present rule on the CIP side; unpaired B2B 10025 left unconverted without a per-charge skip line (Req 2.2), but **listed in ErrorInfo** (Req 2.3).
- CIP has no run table today (skips are log lines only): how CIP B2B cases reach the ErrorInfo listing (Req 6.4; ASCA Spec 03 Req 8.6).

### ASCI-B3 — Story — [Spec 02] — Coding

**Owner:** Harvey-san. **Dates:** 1-4 → 1-8. **Branch:** ASCI B2B branch + the ASCA B2B branch pulled in.
**Scope (per requirements):** B2B conversion + pairing (Req 1); App-present on the CIP side + ErrorInfo listing of unconverted B2B 10025 (Req 2); App = ¥0 guard and CAP + 10025 guard (Req 3); rounding + multi-month long-term-discount tests — **12 months at 10%: 819,720 → App 42,984 / Coaching 776,736**; 6 months at 5%: 432,630 → App 22,686 / Coaching 409,944 (Req 4); Scope A CIP refunds not split, recorded with the amount (Req 5). Pull of the ASCA B2B branch and conflict resolution.

### ASCI-B4 — Story — [Spec 02] — Code Review (G3)

**Owner:** Lead (Noel, back 1-4). **Gate:** G3. Check the 1028–1032 path is unchanged, the Lesson charge is untouched, and Coaching + App = `paid_price` for every converted charge.

### ASCI-B5 — Story — [Spec 02] — Dev/Manual Testing (DEV04)

**Owner:** Harvey-san (Dev). **Dates:** 1-11 → 1-13. DEV04 B2B CIP data on `contract_type = 1` plans (10025 + 10022, long-term discounts, the extra charge paths); B2C / B2E CIP rows unchanged on the DEV04 UAT data; run on the ASCI B2B branch (it has both CAP and CIP changes). dev04 holds ASCH test data — do not overwrite it.

### ASCI-B6 — Story — [Spec 02] — QA Testing

**Owner:** QA (Glenn). **Dates:** 1-11 → 1-13. B2B CIP scenarios in the DailyRate CSV and Freee journals; B2B exceptions in ErrorInfo; B2C / B2E unchanged. **Before release:** 0 production charges with 10025 on `contract_type = 1` plans (after Sales corrects order 100317741 to 10015; Req 6.3).
