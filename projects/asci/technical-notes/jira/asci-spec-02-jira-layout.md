# ASCI JIRA Layout — Spec 02 (B2B CIP Extension) — DRAFT

> Draft only, not created in JIRA. Project key: **ASCI**. Same epic + 6-story pattern as ASCI Spec 01 (ASCI-8..14). Title prefix `[Spec 02] —`.
>
> **Depends on:** ASCA Spec 03 epic (shared B2B plan-scope rule) — layout `projects/asca/technical-notes/jira/asca-spec-03-jira-layout.md`.
> **Spec of record:** `projects/asci/specs/asci-spec-02-b2b-cip-extension/requirements.md` (G1 draft 2026-12-02).
> **When to create:** same decision as ASCA Spec 03 (after G1, or epic + Requirements story now).

## Structure

| Placeholder | Type | Parent | Summary | Owner (proposal) | Gate | Estimate (pd) |
|---|---|---|---|---|---|---|
| ASCI-B0 | Epic | — | [Spec 02] — B2B CIP Extension | — | — | — |
| ASCI-B1 | Story | ASCI-B0 | [Spec 02] — Requirements + Sign-off | Lead (Noel) / PM (Kuroda-san) | G1 | in ASCA-B1 |
| ASCI-B2 | Story | ASCI-B0 | [Spec 02] — Architecture (Design + Tasks) | Lead (Noel) / Dev (Throy) | G2 | in ASCA-B2 |
| ASCI-B3 | Story | ASCI-B0 | [Spec 02] — Coding | Dev (Throy, with Cristoff) | — | 5.0 |
| ASCI-B4 | Story | ASCI-B0 | [Spec 02] — Code Review | Lead (Noel) | G3 | in ASCA-B4 |
| ASCI-B5 | Story | ASCI-B0 | [Spec 02] — Dev/Manual Testing | Dev (Throy) | — | in ASCA-B5 |
| ASCI-B6 | Story | ASCI-B0 | [Spec 02] — QA Testing | QA (Glenn) | — | in ASCA-B6 |

**Estimate:** ASCI share of Cristoff-san's 20.0 pd (Confluence §0.6), split by Kiro: D-3 3.75 (CIP conversion + pairing, App = ¥0 guard, lesson-included, multi-month discount tests) + D-5 0.5 (CIP refund warning) + D-9 0.75 = **5.0 pd**. D-9 was "build CIP on ASCI-master, merge into ASCA-master"; under the Lead's 11-24 rule it becomes **"pull the ASCA B2B branch into the ASCI B2B branch + resolve conflicts"** (same size kept). Shared spec / review / DEV04 / QA time is counted under ASCA (see the ASCA layout) — log time on whichever story the work is for.

**Owners:** Kuroda-san's proposal (11-20) / Patrick-san (11-23): Throy-san helps Cristoff-san on the B2B CIP part. Who leads the ASCI coding is a Lead decision.

---

## Ticket content (paste-ready on the Lead's go)

### ASCI-B0 — Epic — [Spec 02] — B2B CIP Extension

**Summary:** Extend the CIP conversion (Coaching Intensive 10025 → Coaching / App) to B2B students on department-course plans (`plan_id ≥ 20000000`). Today the conversion, pairing and refund split only accept plan_id 1028–1032, so a B2B CIP charge keeps the full amount and the App stays ¥0. Reuses the shared B2B rule from ASCA Spec 03.
**Release:** same separate release as ASCA Spec 03 (week of 2027-01-11, tentative). Own branch from `feature/ASCI/ASCI-master`, pulls the ASCA B2B branch; merged only after the 12/14–12/17 release.
**Related:** ASCA Spec 03 epic (blocks this epic).

### ASCI-B1 — Story — [Spec 02] — Requirements + Sign-off (G1)

**Owner:** Lead (Noel); sign-off PM (Kuroda-san). **Gate:** G1 (same session as ASCA Spec 03).
**Done when:** `requirements.md` (6 requirements, 18 criteria) approved and promoted to `accounting_related_system_for_freee/.kiro/specs/asci-spec-02-b2b-cip-extension/`.
**G1 question:** B2B CIP plans that also carry Lesson — convert only the Coaching Intensive + App pair, Lesson unchanged? (plus the shared ASCA Spec 03 questions).
**After G1:** "Amends" notes to ASCI-01 (Introduction / Out of scope, Req 2.7, Req 4).

### ASCI-B2 — Story — [Spec 02] — Architecture (Design + Tasks) (G2)

**Owner:** Lead (Noel) / Dev (Throy). **Gate:** G2.
**Design points:**
- How the CIP classes (`CipChargeConverter`, `CipBundlePairing`, `CipRefundLinkageResolver`, `CipRefundAllocator`) call the shared ASCA rule instead of `CoachingIntensivePlanEnum` only.
- New App = ¥0 guard in the converter — today the converter overwrites the App amount (register §5 item 4).
- App-present rule on the CIP side, so unpaired B2B 10025 charges write no `[CIP_CONVERSION]` skip line.
- New Scope A warning — today B2B CIP refunds are not selected at all by `CipRefundAllocator` (register §5 item 3).

### ASCI-B3 — Story — [Spec 02] — Coding

**Owner:** Dev (Throy, with Cristoff). Branch: ASCI B2B branch from `feature/ASCI/ASCI-master` + the ASCA B2B branch pulled in.
**Scope (per requirements):** B2B conversion + pairing (Req 1); App-present on the CIP side (Req 2); App = ¥0 guard (Req 3); rounding + multi-month long-term-discount tests — e.g. 409,860 → App 21,492 / Coaching 388,368 (Req 4); Scope A CIP refund warning with amount (Req 5). Pull of the ASCA B2B branch and conflict resolution (ex-D-9).

### ASCI-B4 — Story — [Spec 02] — Code Review (G3)

**Owner:** Lead (Noel). **Gate:** G3. Check the 1028–1032 path is unchanged, the Lesson charge is untouched, and Coaching + App = paid_price for every converted charge.

### ASCI-B5 — Story — [Spec 02] — Dev/Manual Testing (DEV04)

**Owner:** Dev (Throy). DEV04 B2B CIP data (10025 + 10022, long-term discounts, extra charge paths); B2C / B2E CIP rows unchanged on the DEV04 UAT data; run on the ASCI B2B branch (it has both CAP and CIP changes).

### ASCI-B6 — Story — [Spec 02] — QA Testing

**Owner:** QA (Glenn). B2B CIP scenarios in the DailyRateCalculation CSV and Freee journals; Scope A warning visible; B2C / B2E unchanged. Pre-release check includes 0 production charges with `plan_id ≥ 20000000` and 10025.
