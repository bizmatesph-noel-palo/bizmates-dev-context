# ASC Projects — Master Timeline

## Document Info

| | |
|---|---|
| **Document type** | Project Timeline |
| **Date** | 2026-08-10 (Created) · 2026-08-20 (Consolidated — single authoritative timeline) · 2026-08-26 (Added Phase 0.5: Spec Preparation) · 2026-09-08 (Added Status/Actuals layer, ZPR row, refund scope-growth flag) · 2026-09-11 (Status update: G1 passed via REF-CAP-11, requirements done, on design.md; synced stale values — 11 tables, tax-excl prices, R-16 3-way CIP) · 2026-09-15 (Status update: ls-db `design.md` complete and reviewed against schema-ref/ADR/technical-design/G1-investigation/REF-CAP-11 — aligned; next action tasks.md) · 2026-09-16 (Status update: ls-db `design.md`+`tasks.md` complete; accounting-repo `design.md`+`tasks.md` in progress; ZPR DEV04 stale-DB blocker logged (09-14 reports → 09-15 missing product 38 → prod-DB re-import fix); spec `.config.kiro` specId fix noted) · 2026-09-16 (Status update: accounting-repo `asca-spec-01-foundation` `design.md`+`tasks.md` now COMPLETE — both Foundation halves fully specced; next action G2 sign-off (ASCA-15). Synced resolved items: O-10 product_type resolved (Round-3/REF-CAP-11: 10005/10015=9, 10022=100); CAP reference prices locked tax-excl (3,618 / 18,000 / 36,000); grouping key + `bundle_type` updated in Current Approach) · 2026-09-17 (Scope change: **REF-CIP-05 — CIP switches to residual-value pricing, dropping the allocation engine for CIP entirely** (supersedes R-16 3-way). Phase 3 (ASCI) shrinks to a master-price-record + pro-ration-verification task; CAP/Foundation unaffected. Lead decision: keep `AllocationFormulaInterface` + `TwoWayAllocationFormula`, drop the 3-way promise) · 2026-09-23 (Status + planning update: **Spec 01 Foundation now in EXECUTION** — both repos (Throy-san accounting, Cristoff-san ls-db) coding from approved tasks.md, awaiting PRs for review. **ASCA Spec 02 split CONFIRMED into 4 flat sub-specs** (02a Core Injection · 02b Refund · 02c AllocationDetail CSV · 02d DataCorrection); authoring order 02a→02b→02c→02d. **DEVOPS state recorded:** DEVOPS-6415 + 6596 sit on `deployment/dev04`, NOT yet in `main`/`feature/ASCA/ASCA-master` — Spec 02 needs them in its base (pull from `main` at the design phase once released). **Superseded docs archived** to root `archive/` (mirroring original paths) — see `archive/README.md`) · 2026-09-23 (DEVOPS status + release plan: ASCM Refactor (6415) + ASCM-ZPR (6596) dev complete, deployed + executed on DEV04, reports to QA; **QA testing done, UAT starts 2026-09-24** (per DSM). **Release decision: ship 6415 + 6596 TOGETHER** — they are stacked (6596 built on 6415) and were co-tested on DEV04; combined release inherits ZPR's hard pre-Oct-1 deadline, with ZPR-alone as break-glass fallback) · 2026-09-28 (Spec 02 progress: all 4 sub-spec `requirements.md` drafted (02a–02d) in `projects/asca/specs/` and **submitted to Kuroda-san for G1 review**; JIRA plan finalized as **4 separate epics** (one per sub-spec), tickets to be drafted, not yet created) · 2026-09-28 (**ASCM Refactor (DEVOPS-6415) + ZPR (DEVOPS-6596) DEPLOYED TO PRODUCTION together** — met the pre-Oct-1 deadline; recorded in `projects/ascm/documentation/02-asc-project-changelog.md` §8. **G1 review returned** on Spec 02 (Kuroda-san + Patrick-san) — captured verbatim in REF-CAP-12 + REF-CIP-06; 02d dropped, CIP-refund carve-out surfaced) · 2026-09-30 (**ZPR daily-table cleanup executed** by Yijun-san (DevOps) — 8 stale `product_id=38` rows removed, delete-only, before the 10/01 PRE; runbook renamed to convention → `projects/asca/technical-notes/investigation/20260928-zpr-daily-table-cleanup/REPORT-00-zpr-daily-table-cleanup.md`. **Spec 02 reduced to 3 sub-specs (02a–02c)** — 02d dropped at G1 per REF-CAP-12 §0; forward-looking docs swept to reflect the drop + CIP-refund on-hold status) · 2026-10-01 (**02d RETAINED by Lead decision** — reverses the REF-CAP-12 §0 drop, DEVOPS-6415-style drift risk, re-confirm with Kuroda-san → Spec 02 back to 4 sub-specs; **DEVOPS 6415/6596 merged `main` → `feature/ASCA/ASCA-master`**; DEV04 QA-prep tickets ASCA-30–33 created under ASCA-9) · 2026-10-12 (Status update: **Spec 02 G1 resolved** — 02a/02b/02d signed off (2026-10-05), 02c pending 2nd review. **02a now design-complete (G2)** — requirements committed on `ASCA-38-spec-2a-requirements`, design on `ASCA-39-spec-2a-architecture` (2026-10-12). **02a design surfaced three 02a→Spec 01 dependencies** needing sign-off before 02a tasks: `COMPLETED_WITH_ERRORS` run status + `finalizeWithErrors()`, the `log_alloc_bundle_outcomes` table (= the existing 02c-driven CR, now 02a too), and the reference-price `effective_from` → 2026-12-01 seeder fix — all stemming from the per-bundle failure-isolation decision (REF-CAP-13 #2). Spec 01 G3 still open on ASCA-34) · 2026-10-13 (**Spec 02 progress:** 02c Round-3 feedback (REF-CAP-14) ingested + folded into requirements — Kuroda-san: "once 1–3 are in, 02c is good"; awaiting final sign-off. **02a is now requirements+design+tasks complete** (tasks.md committed) — ready for the Coding story ASCA-40. **All four Spec 02 epics now created:** 02a ASCA-37, 02b ASCA-44 (both earlier), **02c ASCA-52 + 02d ASCA-59 created today** (6 stories each). **02d repurposed** from DataCorrection injection → decommission `DataCorrectionCommand` (confirmed Kuroda-san 2026-10-05). **Spec 01 change-request approved (Kuroda-san 2026-10-13) + ticketed:** [ASCA-66](https://bizmates.atlassian.net/browse/ASCA-66) `log_alloc_bundle_outcomes` table (ls-db) + [ASCA-67](https://bizmates.atlassian.net/browse/ASCA-67) reference-price `effective_from` → 2026-12-01 (**accounting repo** `ReferencePriceSeeder.php` — steering says ls-db, doc/code discrepancy flagged). **ASCA-66/67 are the critical-path blocker** — both must merge before 02a/02b can complete; 02b depends on 02a. A third extension (completed-with-errors treated as active Final in `v_alloc_prorations_active`/V-5/supersede, REF-CAP-14 #1) still needs a ticket home — fold into 02a Coding or a follow-up, reconcile with ASCA-34) · 2026-10-13 PM (**02c ✅ signed off (REF-CAP-15) + promoted to the code repo**; Kuroda-san's two follow-ups handled — run-status/view ticket raised as **ASCA-68** (the third extension now has a home), and 02a Req 2.5 + design.md CIP wording corrected (doc-only, no code/tasks impact, rides the ASCA-40 PR). Spec 01 CR is now **three** sub-tasks under ASCA-18: ASCA-66/67/68) |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro (AI-assisted timeline consolidation and document generation) |
| **Status** | Active |
| **Audience** | Dev team (Noel, Throy, Cristoff), Glenn (QA), Patrick-san (SDM), Kuroda-san (PM) |
| **JIRA** | [ASCA](https://bizmates.atlassian.net/jira/software/c/projects/ASCA/summary) · [ASCI](https://bizmates.atlassian.net/jira/software/c/projects/ASCI/summary) · [DEVOPS-6415](https://bizmates.atlassian.net/browse/DEVOPS-6415) · [DEVOPS-6596](https://bizmates.atlassian.net/browse/DEVOPS-6596) |
| **Supersedes** | `archive/projects/asca/documentation/asc-alloc-scenario-d-injection-timeline-20260811.md` (timeline content; archived 2026-09-23), `archive/docs/asc-cap-cip-combined-estimate-20260808.md` (Scenario C estimate; archived 2026-09-23) |

---

**Deadline:** ASCA + ASCI = 2026/12/17  
**Start date:** Aug 24, 2026 (Monday) — per Kuroda-san's ASAP directive.  
**Work schedule:** Mon–Fri only. PH holidays skipped. No weekend work. **PH and JP holiday calendars are independent** — each team works through the other's holiday unless the date is a holiday in BOTH. **Upcoming:** Mon **2026-11-02 (PH)** — PH dev team off, JP/Kuroda-san works; Tue **2026-11-03 (JP)** — Kuroda-san/PM off, PH dev team works. They do not stack: dev loses only 11-02, PM turnaround unavailable only 11-03. Both sit just before the Lead's 2026-11-11–23 leave, so they still compress the pre-leave ASCI-11 Coding + G3 window.

### JIRA Projects

| Code | Project | Board | Backlog |
|---|---|---|---|
| ASC | ASCM (Accounting System Changes — Monthly) | [Board](https://bizmates.atlassian.net/jira/software/c/projects/ASC/summary) | [Backlog](https://bizmates.atlassian.net/jira/software/c/projects/ASC/boards/1186/backlog) |
| ASCH | ASC Honki Set (canceled) | [Board](https://bizmates.atlassian.net/jira/software/c/projects/ASCH/summary) | [Backlog](https://bizmates.atlassian.net/jira/software/c/projects/ASCH/boards/1753/backlog) |
| **ASCA** | **ASC for CAP** (active — builds foundation) | [Board](https://bizmates.atlassian.net/jira/software/c/projects/ASCA/summary) | [Backlog](https://bizmates.atlassian.net/jira/software/c/projects/ASCA/boards/2792/backlog) |
| **ASCI** | **ASC for CIP** (active — CIP uses residual-value pricing, not the allocation engine, per REF-CIP-05) | [Board](https://bizmates.atlassian.net/jira/software/c/projects/ASCI/summary) | [Backlog](https://bizmates.atlassian.net/jira/software/c/projects/ASCI/boards/2793/backlog) |
| DEVOPS | ASCM Refactor (ArchiverService/MailerService extract + DataCorrectionLogic drift fix) — billed under DEVOPS-6415, linked to ASCA-7 | [DEVOPS-6415](https://bizmates.atlassian.net/browse/DEVOPS-6415) | — |
| DEVOPS | ZPR accounting change (Zipan Price Revision) — add product 38 to Zipan enum; billed under DEVOPS, no ASC project | [DEVOPS-6596](https://bizmates.atlassian.net/browse/DEVOPS-6596) | — |

> **Work branches (both code repos — `accounting_related_system_for_freee` + `ls-database-migrations`):** ASCA → **`feature/ASCA/ASCA-master`**; ASCI → **`feature/ASCI/ASCI-master`** (branched from `feature/ASCA/ASCA-master`, 2026-10-28). Historical `feature/ASCA/ASCA-master` references throughout this doc are ASCA's branch and are correct as-is.

---

## ⚠️ Status / Actuals (as of 2026-12-21)

> The baseline plan below is **preserved** (planned dates unchanged). This section tracks **actual** progress against it. Variance is intentional — it signals the schedule and scope situation for a re-baseline conversation with Kuroda-san / Patrick-san.

### Snapshot — 2026-12-21 (✅ ASCM / ASCA / ASCI released to production; first run on the new code still to watch; Lead's last 2 days before leave)

- **Released 12/21** (baseline deadline 12/17 → 2 working days late, agreed with Kuroda-san / Glenn-san). LDRM-3031, DevOps Yuxuan Liu, release plan AFH 4924375048 (v14).
  - Lead merged the master → release PRs ~10:05 JST (accounting #343 / #344 / #345, ls-db #1080 / #1081). `release/ASC/production` was 0 behind `main` and ls-db `deployment/production`.
  - **ls-db #1082** merged 14:52 JST; 13 alloc migrations (12 tables + FK / unique keys) ran on container start, batch 40.
  - **Reference prices:** ls-db `Database\Seeders\Bizmates\ReferencePriceSeeder` run ~16:05 JST, 3 rows (10005 = 18,000; 10015 = 36,000; 10022 = 3,618; effective_from 2026-12-01). The 1st attempt with `--database=bizmates_mysql` failed (connection refused, no data); the alloc tables are on the default `mysql` connection.
  - **Accounting #346** merged 16:15 JST (engine + ASCI-29…33 fix ASCI-35 / 36 + ASCA-94); deployed by `git pull` on prod-manage (HEAD `87838d7`); **verified** — the accounting app (`php81`) reads the same 3 reference prices; ls-db and accounting both on `bizmates_new` @ `rds-bizmates.bizmates.internal`.
  - Not done in this release: view `v_alloc_prorations_active` (not used by the accounting code; `db:migrate-view-table` recreates every view).
- **Next production runs on the new code (from the prod crontab):** **Pre Fri 2027-01-01 06:00 JST** (`pre.sh`: MonthlyRateCalculationPre → DailyRateCalculationPre) and **Final 2027-01-05 18:00** (`send.sh`; December data, CAP allocation for 202612 per ASCA-94); first CIP / CAP sales data in the 202701 batch (2/1 06:00 Pre, 2/2 18:00 Final). Proposed: Lead checks the 1/1 Pre log on 1/4, before the 1/5 Final.
- **ASCI-29…33 May–Nov (Kuroda-san 12-21, REF-01 §34):** **no production DB fix** (cause was the accounting logic). Corrected May–Nov CSVs: production dump → dev04 → fixed batch for 202605 → 202611 in order → CSVs to Kuroda-san for a diff by `charge_id` + `target_ym`. **Update 12-22:** DEVOPS-7648 (Harvey-san) Done — dev04 backed up (`/home/dev04-user/asc_db/mysql_backup_2026-12-22_115551.tar.gz`) and the latest production dump restored; Throy-san ran the batch (ASCI-44) and backed up `mst_admin_settings` (tokens). CSVs due to Accounting by the end of this week (fiscal year end); results not yet posted on ASCI-44. dev04 restore (ASCH / B2B data) to plan.
- **Open:** `price_flag = 4` prices in `mst_new_price_listing` since 12-01 (10005 = 20,500, 10015 = 38,500) vs the seeded `price_flag = 2` values — ask Kuroda-san; `send.sh` order double-check (DEVOPS-7251); Miyachi-san / Soli-san not recorded; ASCI-35 / 36 not in the plan's Jira list.
- **B2B:** G1 signed off 12-18; G2 by Harvey-san 12/18–12/22; dev 1/4–1/8; QA 1/11–1/13; release 1/14–1/15. **ASCH:** dev04 freeze ends with the release → HCI sync and testing can start (LDRM-3028 HCI v1.1 also due 12-21).
- **Lead on leave 12/23 → 1/3**, back 1/4.

### Snapshot — 2026-12-17 (release 12/21 confirmed; ASCI fix QA passed; B2B G1 round 2 answered, release by 1/15; Lead on leave 12/23–1/3)

- **ASCA / ASCI release: Mon 12/21**, confirmed by Glenn-san (QA regression finishes Fri 12/18) and Kuroda-san; it includes the ASCI-29…33 fix. Release prep not started in git (no PR to `release/ASC/production`). Code freeze not stated.
- **ASCI-29…33 fix:** ASCI-36 Done; ASCI-29 passed; Kuroda-san's 3 regression checks pass; result 22 confirmed correct (no change); open: lesson check for the 12 unnamed charges (ids not shared yet), PRE vs SEND diff. May–Nov Freee data fixed by Accounting by hand; DB correction can wait (plan for January); corrected May–Nov CSVs requested (method open).
- **B2B:** round 2 answered (REF-CAP-19): exceptions in the Pre run's `09_ErrorINfo` CSV, Accounting requests fixes via Redmine; order 100317741 is a CEP order, out of scope; sales from February. **Release by 1/15** (Kuroda-san's last working day), before the 2/1 Pre run. G1 sign-off not yet explicit. Plan (Lead's leave 12/23–1/3): G1 12/18 → G2 design + tasks 12/18–12/22 → handover to Harvey-san → dev 1/4–1/8 → DEV04 + QA 1/11–1/13 → release 1/14–1/15.
- **ASCH:** Kuroda-san asks when we know if a fix is needed (by 12/21?). Not knowable by 12/21; dev04-only cases first (~12/22–12/23), HCI cases after the sync (early January); answer by ~1/8 for a fix by 1/15. ASCI-39 To Do.
- **Lead on leave 12/23 → 1/3**, back 1/4.

### Snapshot — 2026-12-16 (both ASCI-29…33 fixes on DEV04 and passing run 2; release date open; B2B round 2 in preparation; ASCH = no separate release)

- **ASCI-29…33 fix:** **ASCI-35** (fix 2) Done, merged (PR #339) and on DEV04 (PR #341, 12-14). **ASCI-36** (fix 1) merged into ASC-master (PR #340, 12-15 11:22) and `deployment/dev04` (PR #342, 12-15 14:01); Jira still In Progress. ASCI-34 (baseline) Done. **DEV04 run 2 (Throy-san, 12-16 10:58, exeDate 0201–1201): ASCI-29 fixed** (the 4 next-month rows are gone, −4 rows, −21,978 JPY, nothing else changed), ASCI-31 / 32 / 33 identical to run 1, controls unchanged. Open: Glenn-san's retest; ASCI-36 Zipan question (D-1; not testable on DEV04); PRE vs SEND row-by-row diff; ASCI-37 closure; Kiro has not reviewed the ASCI-35 / 36 code.
- **ASCA / ASCI release:** no release PR or release-branch activity in git (`release/ASC/production` `15ff3a56` 09-24, `main` `06d44a09` 10-22). Date 12/17 (this timeline) vs 12/21 (Kuroda-san / Glenn-san, "the ASCx release") and code freeze 12/18 vs 12/21 still to settle; Patrick-san on leave 12-15, Jasser-san covering. Release plan, LDRM ticket, Miyachi-san's sign-off, `send.sh` order (DEVOPS-7251), Soli-san's OK: not started.
- **B2B (paused as a build since 12-07; G1 round 2 in preparation):** ASCI-38 (Cristoff-san, production read-only, 12-15) confirmed Kuroda-san's scope rule (`mst_plan.contract_type = 1`; plans 1016–1032 = 0; 14,663 B2B plans) and found one real paid B2B CIP order (student 308126, plan 20024605, order 100317741, created 12-03; per month Monthly-12 21,120 + Coaching Intensive 36,575 + **App 10012 (not 10022) 1,375**, 3 months; ASCI-38 Q6 corrected an earlier "no App" statement). Needs: ASCI-40 (Q7, Cristoff-san), Lead's Req 6.2 / Req 8 decisions, Confluence refresh, round-2 message to Kuroda-san. **Week-of-1/11 target needs a recheck:** 20 pd against the working days left (12/16–12/18, 12/21–12/23, 12/28–12/29, then 1/4–1/8) while the fix, the 12/21 release and ASCH testing use the same people.
- **ASCH 2027:** **no separate release** (no ASCH-specific code; Kuroda-san 12-11). It runs on the ASCA / ASCI code that ships on 12/21. Per the 12-11→12-14 thread (REF-ASCH2027-05): testing starts **after 12/21**, Daily + Monthly CSV, dev04 only; **HCI-master synced to dev04 after 12/21** (bizmates.jp, MBTI_backend, MBTI_frontend + HCI DB migrations) so the Honki list has 10022 / 10025; before the sync dev04 covers P1, P4, P8, P10, P11, P12 and controls. Any ASCH bug found goes to January with B2B (no time before 12/21). **Lead's proposal 12-16 (not agreed):** start ASCH testing this week; needs Kuroda-san's and Glenn-san's OK (his request protects the final ASCx testing and the ASCI / ASCA B2B data on dev04). **Ticket drafted** for Cristoff-san: CDB / HCI branches and commands needed for the ASCH test data (not created yet, MCP disconnected).
- **Branch flow (Lead, 12-16):** no cross-project merges unless it is a code dependency or a large conflict is likely; DEV04 and release merges are done per master (ASC / ASCA / ASCI → DEV04 deployment branch; ASC / ASCA / ASCI → `release/ASC/production` → `main`). Details and the branch-name check (`deployment/ASC/dev04` does not exist, `deployment/dev04` does): `projects/ascm/project-context.md` → "Branching and Deployment Flow".
- **Unchanged:** one-day overhang → separate ticket; first CAP production month to confirm (2026-12 per ASCA-94 vs 202701).

### Snapshot — 2026-12-14 (week of 12/7 closed: ASCI-29…33 fix designed and ticketed; ASCA / ASCI release window opens)

- **ASCI-29…33 fix:** design `DESIGN-01` done; tickets **ASCI-35** (fix 2, Throy-san) **Done 12-14** — merged into ASC-master (PR #339); **ASCI-36** (fix 1, Throy-san, In Progress; Bizmates + Zipan, order charges only per Kuroda-san), **ASCI-37** (DEV04 verify), **ASCI-34** (DEV04 baseline, in progress). Branches from `feature/ASC/ASC-master` (updated to `main` 12-11), independent of the ASCA / ASCI release. Coding slipped from 12/10–12/11 to 12/14; fix 2 merged 12/14. Estimate about 6 days; target release 12/21 if a release on the code-freeze day is allowed.
- **ASCA / ASCI release 12/14–12/17 (tentative):** QA regression ended 12/11 with no ASCA / ASCI bugs recorded. ASCA-master / ASCI-master updated from `main` (STRP-4) on 12-11; ASCI-master = `deployment/dev04` as of 12-11. **`effective_from` resolved 12-14:** Kuroda-san's ASCA-94 sets the CAP reference-price start to **2026-12-01** (commit: a 2027-01-01 start would leave December 2026 CAP failing V-4 and unallocated); merged into ASCA-master `884b66a0` and ASCI-master `f751f7ff`. Still to do: release plan + LDRM ticket, Miyachi-san's sign-off, `send.sh` order, Soli-san's OK. **To confirm:** the first CAP production month — 2026-12 (ASCA-94 commit message) vs the 202701 batch in early February (Kuroda-san 11-24, Phase 3 note below).
- **Code freeze:** 12/18 in this timeline vs 12/21 per Kuroda-san; to confirm (Patrick-san asking Soli-san).
- **Unchanged:** ASCH release in January (testing only); B2B paused, week-of-1/11 target to recheck; one-day overhang → separate ticket.

### Snapshot — 2026-12-10 (ASCI-29…33 fix takes priority over ASCH; December release target; B2B paused)

- **New work: ASCI-29…33 monthly-plan fix** (found in the ASCI QA regression 12-07; base ASCM code, not caused by ASCA / ASCI). Decided 12-09 with Kuroda-san / Accounting: fix 1 (ASCI-29, no row after the last charge's expiry) + fix 2 (ASCI-31/32/33, count each ticket once in the month of its first lesson, `e.status = 1`, keep result 0). **Estimate about 6 days** (5.5 + 0.5 buffer). ASCI-30 closed (DEV04 data artifact). Analysis: `projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/` (REPORT-00 / 01 / 02).
- **Priority:** this fix comes **before ASCH** (Kuroda-san 12-09). **ASCH release moves to January 2027** (by end of January; business approval pending). ASCH stays testing only (no code changes planned).
- **Release target for the fix:** within December (Accounting). Working target **12/21** if a release on the code-freeze day is allowed (Patrick-san asking Soli-san). Possible plan (REPORT-02 §7a): 12/10–12/11 dev, 12/14 DEV04 rerun + diff, 12/15–12/17 QA, 12/18 sign-off, 12/21 release. Not agreed; Glenn-san's QA estimate pending.
- **After the fix:** rerun the fixed batch for May–Nov so Kuroda-san can send Accounting the per-charge differences (Accounting corrects its books). Where to run it is open: DEV04 has QA test data, and the Final batch only inserts, so not on production.
- **Calendar (PH):** working days to the holidays 12/10–12/11, 12/14–12/18, 12/21–12/23; 12/24–25 and 12/30–31 holidays. **Code freeze date to confirm:** from 12/18 in this timeline (11-25 snapshot) vs 12/21 per Kuroda-san (12-09).
- **Unchanged:** ASCA / ASCI release 12/14–12/17 (tentative); QA regression to 12/11. The fix uses the same people and DEV04 in the same week.
- **B2B CAP/CIP:** paused by the Lead on 12-07 (G1 round-2 items open). The week-of-1/11 target needs a recheck: B2B G1 / G2 does not move while the team works on the fix.
- **New follow-up (separate ticket proposed):** one-day student-product end-date overhang (Zipan PayPal, seen on DEV04 from August) causes a double expiry when there is no later charge; no production case May–Nov.

### Snapshot — 2026-12-03 (B2B spec approach decided; G1 requirements drafted for ASCA + ASCI; JIRA layout drafted; team building 12/3–12/4)

- **B2B CAP/CIP — spec approach decided (Lead, 12-01): two delta specs**, not change requests (B2B amends signed-off requirements in Spec 01, 02a, 02b, 02c and ASCI-01, adds new behavior, and has its own release): `asca-spec-03-b2b-cap-extension` (shared B2B plan-scope rule + CAP) and `asci-spec-02-b2b-cip-extension` (CIP only, depends on ASCA Spec 03). Code placement unchanged (11-24): shared logic in ASCA, pulled into ASCI.
- **G1 requirements drafted (12-02, Kiro-assisted, dev-context):** ASCA Spec 03 — 7 requirements, 30 criteria; ASCI Spec 02 — 6 requirements, 18 criteria. Every criterion traced to its source in the grounding register (`projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/`). G1 questions: B2B2C range inside `≥ 20000000`; guards B2B-only or all plans; outlier plan 10005951; student replacement (proposal: DEV04 after the B2B test data); lesson-included B2B CIP plans. **G1 was due 12/1; drafts announced at the 12-02 DSM; sending to Kuroda-san not confirmed.**
- **No enum change** needed for B2B or ASCH: B2B is a range rule next to the existing enums (Admin can create any plan_id); ASCH uses the existing CAP / CIP plans.
- **JIRA layout drafted (12-03, not created):** one epic + 6 stories per project (`[Spec 03] —` ASCA, `[Spec 02] —` ASCI). Estimate stays **20.0 pd** (Cristoff-san, Scope A): ASCA 15.0 (incl. shared spec / review / DEV04 / QA), ASCI 5.0. Creation timing (after G1 or epic + Requirements story now) is the Lead's decision.
- **B2B schedule (revised view):** G1 slipped from 12/1 (drafts out ~12/2–12/7); G2 cannot start before 12/7 (12/3–4 team building, 12/8 holiday) instead of 12/2–12/4; dev 12/7–12/18 starts later accordingly. Release target unchanged: **week of 2027-01-11 (tentative)** — to re-check once G1 is signed off.
- **Non-working:** 12/3 IT team building; 12/4 team building + company Christmas party; resume Mon 12/7; 12/8 PH holiday. QA regression days left: 12/7, 12/9–12/11.
- **Unchanged:** ASCA / ASCI release 12/14–12/17 (tentative); QA regression to 12/11; code freeze from 12/18.

### Snapshot — 2026-12-01 (SendJournal schedule change in force from 12/2; release-plan check added)

- **DEVOPS-7251** (SendJournal → 18:00 JST on the 2nd business day): **Done** (2026-11-19), deployed to production 2026-11-13; first run **2026-12-02 18:00 JST**. DevOps-owned, not ASC-team work. The `send.sh` command order (MonthlyRate before SendJournal) and `pre.sh` are not confirmed in the ticket → **added to the ASCA / ASCI release plan as a double-check (Lead)**.
- **Runs to watch after the release:** **2027-01-05 18:00** — first SendJournal on the released ASCA / ASCI code (December data, no CAP/CIP); **2027-02-02 18:00** — first run with CAP/CIP data (202701).
- CAP-382 → Done (12-01). No other plan or date changes since 11-25.

### Non-working days — PH dev team, 2026-11-26 → 2027-01-15 (added 2026-11-26)

> Source: Patrick-san's lists (Slack 2026-11-13 and #prj_asch 2026-11-24) + the baseline PH holiday table below. Weekends are always off. The baseline table further down (Aug 31, Nov 2, Nov 30, Dec 8) is preserved as planned; this table is the current list.

| Date | Day | Reason |
|---|---|---|
| 2026-11-30 | Mon | PH holiday (Bonifacio Day) |
| 2026-12-03 – 12-04 | Thu – Fri | IT team building (12-04 also the company Christmas party) |
| 2026-12-08 | Tue | PH holiday (Immaculate Conception) |
| 2026-12-24 – 12-25 | Thu – Fri | PH holiday (Christmas Eve / Christmas Day) |
| 2026-12-30 – 12-31 | Wed – Thu | PH holiday (Rizal Day / last day of the year) |
| 2027-01-01 | Fri | New Year's Day |

**Working days left in key windows (PH team):** 11/26 → 12/1 (B2B G1): 3 (11/26, 11/27, 12/1). 11/25 → 12/11 (QA regression): 9 by this table, including 11/25 (Patrick-san counted "9 days, 10 if we include today"; QA committed 10 days). 12/14 → 12/17 (release): 4. 12/18 → 1/8 (code freeze, B2B dev / G3 / QA): 11.
**JP side:** JP holidays and the JP year-end break for this period are **not recorded** (Kuroda-san / Accounting availability) — to confirm before the 12/14–12/17 release and the January B2B schedule. JP and PH calendars are independent (see the work-schedule note above).

### Snapshot — 2026-11-25 (phased plan agreed; release 12/14–12/17 tentative; one QA regression 11/25–12/11; B2B week of 1/11)

- **Phase 1 — ASCA / ASCI release (without B2B): tentative 12/14–12/17** (Kuroda-san's summary in #prj_asch 11-25, confirmed by the Lead; Patrick-san had first proposed the week of 12/7). Steps: QA sign-off → release plan → LDRM ticket (Patrick-san). CIP retest running under ASCI-26.
- **Phase 2 — ASCH: no separate release.** One QA regression for ASCM / ASCA / ASCI / ASCH **11/25–12/11** (QA committed 10 days, Katie Medina). If the ASCH patterns pass, the ASCA / ASCI release covers ASCH. ASCH issues do not block that release. A logic change, if QA finds one, is estimated and scheduled; per the Lead it is released in January 2027.
- **Code freeze from 12/18** (no release; development continues).
- **Phase 3 — B2B CAP/CIP: release week of 1/11/2027** (tentative, approved by the business side 11-24). Kuroda-san's conditions: own branch, not merged into the shared branch before the release; zero difference on B2C/B2E rows on DEV04; no change on non-CAP/CIP rows with November production data; skip only the B2B bundle; 0 production charges with plan_id ≥ 20000000 + 10022. Code placement (Lead 11-24): shared logic in ASCA then pulled into ASCI. Spec approach still to decide. B2B sells CAP/CIP from the April 2027 plan revision.
- **First production batch with CAP/CIP data: the 202701 batch in early February 2027** (CAP/CIP sales start in January; the 1/1 batch has no CAP/CIP data — Kuroda-san 11-24).
- **Other dates:** CDB code to DEV04 11/25–11/27; CAP beta 12/1, CIP beta 12/2, beta takedown about 12/9–12/10 (unconfirmed); holidays 11/30, 12/3–4 (team building), 12/8, 12/24–25, 12/30–31, 1/1.

### Snapshot — 2026-11-24 (Lead back; CAP retest passed; CIP-218 on dev04; B2C/E UAT done; B2B CAP/CIP extension added; ASCH test sheet received)

- **ASCA (CAP):** CAP-382 (immediate REST also ends the App) merged into `deployment/dev04` via ASCI-24 (Cristoff-san, 11-13); **Glenn-san's ASCA retest passed on DEV04 (11-20), CAP-382 → QA (Passed)**. JIRA Done: ASCA-18, 86, 87, 90, 91, 93 (master/main synced into dev04 on 11-13). Still open: ASCA-81 (In Progress, admin). dev04 not re-synced since 11-13 (production releases merged into master / main on 11-18).
- **ASCI (CIP):** JIRA Done: ASCI-12, 17, 19, 20, 21, 22, 23 (11-11 rerun, CSVs match the ASCI-19 values), 24, **25** (CIP-base merged into `deployment/dev04`, PR #21310, Cristoff-san, 11-23; CIP-218 `489f4b0` in dev04 per git; CIP-220 not confirmed). CIP-218 / CIP-220 STG (QA PASSED). **Next: CIP retest** (Throy-san reruns, Glenn-san retests). Still open: ASCI-13 (unassigned), ASCI-14 (Glenn-san).
- **B2C/E UAT:** done by the business side (~11-19/20) on Cristoff-san's 11-17 all-months DEV04 rerun; Glenn-san created the missing 1-1 / 1-3 / 3-2 cases. Five students with App ¥0 raised by Kuroda-san (2886, 303174, 471, 7185, 8208) — Kiro's read: test-data pairing, not the formula; not confirmed on DEV04; reply not sent.
- **NEW — B2B CAP/CIP allocation extension.** B2B CAP/CIP is not detected (detection gates on `plan_id` 1016–1032). Accounting: B2B CAP/CIP not sold until released. Agreed with Kuroda-san: `plan_id ≥ 20000000` + product combination, App-present check in SQL, Scope A (no B2B refund split, warning log). Estimate **20 pd** (Cristoff-san, Confluence v6). **Schedule: G1 11/24–12/1, G2 12/2–12/4, dev 12/7–12/18, G3 + DEV04 12/21–12/23, QA 1/5–1/8, separate release week of 1/12/2027.** Owner Cristoff-san; Throy-san helps on CIP. **Code placement decided (Lead, 11-24):** logic shared by CAP and CIP goes into ASCA and is pulled into ASCI; unique logic goes into its own project; ASCA is the dependency for ASCI. **Still to decide:** delta spec vs change requests (B2B changes the plan_id requirements in Spec 01, 02a, 02b, ASCI-01). Staging student-replacement test (R15) pending. Not part of the 12/17 ASCA / ASCI deadline.
- **ASCH (NEW 2027):** Kuroda-san's provisional calculation patterns received 11-23 (P2, P4–P7 and new P9–P12; P1 / P3 / P8 on the requirements page). His three notes checked against the code — all match, no new logic. Testing only, start **12/7**; Throy-san test design and expected values, Glenn-san DEV04 data and QA. The 11-10 estimate (finish about 12/16–12/21) covered P1–P8 only; P9–P12 not yet estimated. CIP cases P10b / P10d / P11b were waiting on ASCI-25 (now Done).
- **Ops:** DEVOPS-7251 — SendJournal (Final) moves to 18:00 JST on the 2nd business day from 2026-12-02; deployed to production 11-13.
- **Calendar:** PH 12/3–12/4 team building, 12/8, 12/24–25, 12/30–31 (per Patrick-san). The 12/1–12/4 DEV04 pull window overlaps 12/3–12/4.
- **Assignments (Kuroda-san's proposal, Patrick-san 11-23):** Cristoff-san B2B; Throy-san ASCH + B2B CIP help; Lead specs / reviews; Glenn-san QA for both.

### Snapshot — 2026-11-10 (ASCI-19 QA PASS on DEV04; ASCI-22 ticketed; ASCA-90/91 assigned; ASCH start moved to 12/7; last working day before leave)

- **ASCI-19 (CIP refund / conversion fix):** deployed to DEV04 and the batch run on 11-10. **QA PASS (Glenn-san, JIRA 11-10 19:22)** on the September–November CSVs: originals converted (1341 October + November = 71,920 / 3,980; 303197 half-price = 35,960 / 1,990; 1332 / 1824 / 2883 converted); refunds split in November for all five students (full −71,920 / −3,980, half-price −35,960 / −1,990), not netted. Limitation: 303197 is not in the DB log (CSV matches). **ASCI-20 / ASCI-21 passed, not reproduced** (Glenn-san, Slack 11-10 6:41 PM); his regression / similar-records check is in progress. Left: that check and the Jira status moves for ASCI-17 / 19 / 20 / 21 / 22.
- **ASCI-22** created (Task under ASCI-15, Throy-san) for the ASCI-19 DEV04 deploy and rerun; updated to run both 2026-10 (report 20261101) and 2026-11 (20261201), because 1341 / 303197 start 10-20 and their October rows are unconverted.
- **DB-safety:** ASCA-90 (Throy-san) and ASCA-91 (Cristoff-san) merged and deployed to DEV04 on 11-10 afternoon, together with ASCI-19 (per Lead).
- **CAP positive-side gap:** unchanged from 11-09. Retest waits for the CAP team's immediate-REST fix (CAP-382); Kuroda-san will announce the deployment, and the retest gets a ticket then.
- **ASCH (NEW 2027):** start agreed at **Mon 12/7** (DSM): the CAP/CIP team is fixing immediate REST (CAP-382); 11/30 is a PH holiday; 12/1–12/4 pull the CAP/CIP/CDB changes into DEV04. Test sheet requested from Kuroda-san as early as 11/23. Glenn-san's QA estimate: 3–4 days. Reply drafted (sending not confirmed): QA wait removed; work 4.5–6.5 days; buffer 2.5–4 days; finish about **12/16–12/21** (about 12/15–12/18 if QA prepares data before 12/7). Planned as testing only; a logic change is not included. Details: `projects/asch/technical-notes/research/ASCH-2027/asch-2027-development-estimate-20261029.md` (11-10 update).
- **Leave 11-11 → 11-23:** Throy-san covers ASCI-19 verification (ASCI-22), ASCI-17 / 20 / 21 closing, ASCA-90, and the CAP retest rerun when announced; Cristoff-san covers ASCA-91.

### Snapshot — 2026-11-09 (CAP gap decided — no Spec 01 change, upstream CAP fix; ASCI-19 fix pushed; DB-safety follow-ups ticketed; ASCH estimate re-answered; 2 working days to leave)

- **CAP positive-side gap — DECIDED (Kuroda-san, 11-09).** No Spec 01 change on the ASC side; keep the V-3 skip and its outcome logging. Cause confirmed: the 即時休会 (immediate REST) action ends the Coaching charge on the execution date but not the App (10022), so the dates differ and the original charges are not paired. The business team confirmed the App should end with the Coaching; the CAP team (Soli-san) is asked to fix immediate REST upstream. After that fix is deployed, QA retests on DEV04 with a new CAP student (the Lead is on leave, so Glenn-san with Throy-san). Report: `projects/asca/technical-notes/investigation/20261109-cap-positive-side-gap-decision/`.
- **ASCI-19 (CIP refund / conversion fix):** Throy-san pushed the fix (commit `4b4e667a`), matching the ticket; Lead's static review: approve. Not yet merged or deployed to DEV04. ASCI-17 / ASCI-20 / ASCI-21 close after the DEV04 rerun and QA retest.
- **DB-safety follow-ups ticketed:** **ASCA-90** (ls-db: remove the migration round-trip test and its guard, keep a simplified no-DDL check) and **ASCA-91** (accounting: test-DB guard accepts only in-memory SQLite or `_test`). Both test-only, unassigned, announced to the team for Throy-san / Cristoff-san during the leave.
- **ASCH (NEW 2027) — estimate re-answered (reply sent to Kuroda-san on 11-09).** Kuroda-san challenged the buffer size and asked for the work split, levers and a finish date. The buffer (about 5–6.5 days) is now grounded on this project's actual DEV04 verification history (QA rechecks, ZPR's 8-day QA cycle, a stale DEV04 DB, a fix not pulled on DEV04). Roles corrected: expected values come from Kuroda-san's requirements / detailed test sheet; QA prepares data and tests; Dev runs the DEV04 commands. Work 4.5–6.5 days (Lead 0.5–1, QA 3–4 to be confirmed by Glenn-san, Dev 1–1.5); mostly sequential. **Start 11/30 → finish about 12/11–12/16; about 12/8–12/10 if the test sheet, the QA test data and ASCI-19 are ready before the start.** Testing only; a logic change (full spec workflow, about 4–5 weeks) and holidays are not included.
- **Critical window:** Lead leave 11-11 → 11-23. Before then: ASCI-19 PR and merge, Throy-san's ASCI coverage and handover, assign ASCA-90 / ASCA-91. (ASCH reply sent 11-09.)

### Snapshot — 2026-11-06 (CAP refund fix VERIFIED on DEV04; CIP refund defect found → ASCI-19; CAP positive-side decision pending; ASCH reply on hold; 3 working days to leave)

- **ASCA-81 / ASCA-86 — VERIFIED on DEV04 (QA PASS, Glenn-san 11-06).** Students 471 and 7185 now get the negative App row (−1,934 / −3,868) and all 12 CAP refunds in the October file balance to the refund amount. Per Throy-san, the DEV04 server had not pulled the fix until the 11-06 rerun; the code was on the deploy branch from 11-04. JIRA closing is admin only.
- **CAP positive-side gap found by QA — decision pending.** For bundles whose Coaching charge was shortened (its end date differs from the App's; 2 of the 12 CAP refunds on DEV04) the original charges are not split, while the refund now is. At product level, Coaching shifts by +1,934 (student 471) and +3,868 (7185) and App by the same amount negative; totals net to 0. This is the other side of the refund-path-only fix (positive path deliberately unchanged, Spec 01 Req 10.6). **Accounting / Kuroda-san to decide:** accept as a known limitation, or raise a Spec 01 change request (tight with the Lead's leave and the 12-17 ASCA deadline). No ticket yet.
- **CIP (ASCI-17) — NOT verified; defect found, fix ticket ASCI-19.** DEV04 logs and the November file show CIP bundles that have a refund are skipped: `CipBundlePairing` counts the refund charge as a second Coaching Intensive, so both the conversion of the original and the refund split skip (students 1332, 1341, 2883, 303197, 1824). Not caused by ASCI-17; the refund links in `log_refund_history` are present. **ASCI-19** (Sub-task under ASCI-11, High) raised with the PR due Mon 11-09 so the Lead can review before leave. ASCI-17 stays open until ASCI-19 is verified on DEV04. CIP charges without a refund convert correctly (QA confirmed the half-price first-month split). QA's bugs **ASCI-20 / ASCI-21** (plans 1029 and 1030, filed by Glenn-san the same evening) describe the same defect; they stay open until ASCI-19 is verified on DEV04 and QA retests, then close.
- **ASCH (NEW 2027):** Kuroda-san accepted the estimate. The Lead's reply to his dated plan is on hold while he and Soli-san align on the CDB dependencies (his CDB questions are captured; none change ASC logic). Deadline clarified as end of January 2027. **Kuroda-san then asked five estimate questions** (leave, buffer split, phase total, the new CAP half-price refund case, man-month conversion). Changes (reply drafted, sending to be confirmed; numbers provisional): the leave is not inside the 2–2.5 weeks; the phase total is **4–5.5 days, not 3–5** (arithmetic error in our estimate doc); the new CAP half-price refund cases add about **+1 day**, so work is **5–6.5 days (0.25–0.33 man-months)**; the buffer is a judgment range of about 5–6.5 days; the ASCI wait is removed (ASCI-11 is merged and on DEV04; CIP refund cases wait for ASCI-19); QA inserts the half-price test charges on DEV04 until the CDB release (about 12/17), QA time to confirm; elapsed stays about **2–2.5 weeks**. **Any logic change** (for example the CAP positive-side point if Accounting wants it fixed) is Scenario B, about +4–5 weeks from the decision and not included.
- **Critical window:** Lead leave 11-11 → 11-23 (3 working days left). Before then: ASCI-19 PR and review, Throy-san's ASCI coverage, and the CAP positive-side decision raised with Kuroda-san.

### Snapshot — 2026-11-05 (DB-safety reviewed; Lead continues ASCA-82 work; ASCA-83 clear to merge after one fix; ~4 working days to leave)

- **Unit-test scope (Lead):** DB-safety / test work is **ASCA + ASCI tests only**; old unrelated tests are untouched unless a project change broke them.
- **ASCA DB-safety — both MERGED + deployed to DEV04 (later 11-05).** **ASCA-82** (accounting) and **ASCA-83** (ls-db) merged to their ASCA-master branches and deployed to DEV04 (deploy not strictly needed for a test-only guard; done anyway). ASCA-82 forces mysql/zipan → SQLite at bootstrap + fail-closed assertion + hard-drop removed; ASCA-83 guard trait + tripwire + round-trip `bundle_outcomes` fix. 2 minor ASCA-82 hardening items roll into the removal follow-on.
- **Root cause identified — unplanned actual work (follow-on planned).** The DB-wipe risk traces to the migration round-trip test (`AllocMigrationRoundTripTest`, ASCA-16): an integration test (real migrate+rollback) filed in the unit folder, needing the `ALLOC_ROUNDTRIP_TEST` flag + `_roundtrip_test` DB-name machinery. Verified over-engineered (439 other ls-db structure tests are read-only; nothing depends on it; production rolls forward so clean-rollback isn't used). Investigation report written (`.../investigation/20261105-roundtrip-test-overengineering/`); 3 prior DB-safety reports kept as valid records (findings stand; only their fix recommendation superseded). Fix tickets drafted (one per repo) to remove the round-trip test; interim guards (82/83) ship first. Team informed via Slack (educational/no-blame).
- **ASCH (NEW 2027) — requirements re-baselined by Kuroda-san (2026-11-04); estimate accepted.** New authoritative page captured as REF-ASCH2027-02; REF-01 superseded. Scope unchanged (testing-only, rides CAP/ASCA + CIP/ASCI). Three risks closed (shareholder-App-share, App 10022 confirmed, −181 approved); one upstream dependency remains (CDB half-price price flag, Paolo). Deadline clarified: **ASC in production by end of January 2027** (first Honki close = Jan, run early Feb) — looser than the prior 2027-01-01 assumption; Scenario A ~2–2.5 wk estimate still holds. Lead reply to Kuroda-san's dated plan owed (before 11/10).
- **Still open (later 11-05; superseded by the 11-06 snapshot above):** DEV04 verification of the ASCA-86/ASCI-17 fixes — commands re-run and report generated; Lead to review the report files with the devs to confirm the 471/7185 + CIP-refund negative App rows, then close ASCA-81/86/ASCI-17. Create the drafted DB-safety removal tickets in JIRA. ASCH awaiting Kuroda-san. Throy leave coverage to confirm next week. *(ASCI-11 G3/ASCI-12: satisfied in substance — merged + deployed; JIRA status is admin only.)*

### Snapshot — 2026-11-04 (ASCA-86 / ASCI-17 fixes merged + deployed to DEV04; verification pending; G3 due before leave)

- **Update (later 11-04):** the ASCA-86 and ASCI-17 refund fixes were approved by the Lead, merged to ASCA-master / ASCI-master by Throy-san, and **deployed to DEV04** (one go: new branch from DEV04 with both masters merged, then merged to DEV04). **Batch commands are being re-executed on DEV04 today** (time-logging tickets **ASCA-87** under ASCA-9 and **ASCI-18** under ASCI-15). Next: verify the negative App row for students 471/7185 and a CIP refund, then close ASCA-81 / ASCA-86 / ASCI-17.
- **ASCA-81 resolved:** real Spec 02b defect (CAP refund drops the negative App row — `end_date` pairing). CIP repeats it. Fix tickets **ASCA-86** (under ASCA-47) + **ASCI-17** (under ASCI-11) created, **unassigned**. (Superseded: fixes since merged + deployed to DEV04, see update above.)
- **Spec docs corrected + committed (Lead):** ASCA (02b Req 9.7 + design + tasks; Spec 01 Req 6.5 note — refund-path exception only, positive path unchanged) and ASCI (Req 2.7 + design + T2: pair on `start_date` only). ls-db unaffected.
- **ASCI:** G2 cleared; Coding done by Throy-san and **merged to ASCI-master, included in the 2026-11-04 DEV04 deployment** (with the ASCI-17 fix). Formal **G3 (ASCI-12) not yet recorded as done** — Lead to confirm/complete before the 11-11 leave. New Ops epic **ASCI-15** with **ASCI-16** (DEV04 deployment, Throy).
- **ASCA DB-safety:** **ASCA-82 work carries forward into a new Lead-owned ticket (key TBD); Lead (Noel) picks up the remaining items to close before the 11-11 leave**, Throy-san to review. Cristoff-san's guard + test fixes are kept; two items remain (tighten the guard to `sqlite :memory:` / `_test` only; force SQLite in `phpunit.xml`). **ASCA-83** (ls-db, Throy, commit `074b710`) is a separate repo and proceeds independently.
- **ASCH 2027:** estimate + code-check sent to Kuroda-san (Slack + Confluence); awaiting feedback.
- **Critical window:** Lead leave Nov 11–23 (~5 working days incl. today). Needed before then: ASCI-11 G3, DEV04 verification of the ASCA-86/ASCI-17 fixes, the new Lead-owned DB-safety ticket (continues ASCA-82) + ASCA-83 closed, Throy's coverage confirmed.

### Snapshot — 2026-11-03 (ASCI Coding reported done/no-PR; ASCA DB-safety + new ASCA-81; JP holiday)

- **Today = JP holiday (Culture Day):** Kuroda-san/PM off; PH dev team working. Lead leave (Nov 11–23) ~6 working days out.
- **ASCI-11 Coding — Throy-san reports DONE (2026-11-03 DSM), PR not yet raised.** Critical-path next step is the PR → G3 (Lead owns G3; target before 11-11). Not git-verified from the local checkout.
- **ASCA DB-safety — ASCA-82 (accounting, Cristoff) + ASCA-83 (ls-db, Throy) PRs both still open, issues to fix;** ASCA-82's `drop table` finding is the blocker to clear; 83 waits on 82.
- **ASCA-81 (investigation) — RESOLVED to a real Spec 02b defect.** CAP refunds drop the negative App row: `RefundLinkageResolver` pairs the App companion on `end_date`, which differs for refunds (App runs to month-end). Independently validated (REPORT-00/01 in `projects/asca/.../20261030-asca81-cap-refund-no-app-row/`): diagnosis confirmed, but the fix is NOT in any branch, and **CIP (ASCI) repeats the same bug** in `CipBundlePairing`. Fix tickets raised, both UNASSIGNED: **ASCA-86** (under ASCA-47) + **ASCI-17** (under ASCI-11). Spec-doc wording corrections (Spec 01 Req 6.4 / ASCI Req 2.7) are separate Lead tasks.
- **ASCH 2027 — estimate + code-check SENT to Kuroda-san** (Slack + Confluence); awaiting feedback (PM on JP holiday). Rough ~2–2.5 wk, no new ASC code (code-verified), pending upstream CDB confirmations.
- **Leave coverage (Nov 11–23):** Throy-san oversees ASCI (also carrying ASCI-11); confirm formally before leave.

### Snapshot — 2026-10-30 (ASCI Coding started; ASCA DB-safety in progress; ASCH 2027 estimate grounded)

- **ASCI — G2 CLEARED, Coding in progress.** ASCI-9 (Requirements) + ASCI-10 (Design + Tasks) **merged to `feature/ASCI/ASCI-master`**; **Throy-san picked up ASCI-11 Coding** (owner changed from the earlier-planned Cristoff). ASCI is the active critical path. Goal: Coding + G3 before the 2026-11-11 leave (Lead owns G3). *(Merge reported by Lead; local checkout not yet fetched — verify on next pull.)*
- **ASCA DB-safety (ASCA-70 follow-on) — both in progress, PRs OPEN.** **ASCA-82** (accounting, High, Cristoff-san): ⚠️ test issues + **Kiro-generated code still contains a `drop table`** — the exact hazard the guard exists to prevent; must be fixed before merge. **ASCA-83** (ls-db, Medium, Throy-san): held pending ASCA-82.
- **DEV04 QA rerun (Throy-san):** regenerated reports for the **2026/02/01 (Jan data) → 2026/12/01 (Nov data)** window for QA.
- **ASCH 2027 — estimate grounded + investigation done.** Scoped as **downstream test-and-verify riding ASCA/ASCI, no new ASC code** (code-verified, REPORT-00: `CommonUtil`/`BundleDetectionService`/`TwoWayAllocationFormula`/`getContractDateInfoList` + ASCI campaign-agnostic conversion). Estimate: **Scenario A ~2–2.5 weeks** (3–5 testing-days + 1–2wk buffer); **Scenario B ~4–5wk contingency** only if a §7 run finds a gap. Sequence after ASCI-11. Residual risk is upstream (CDB clean charges + App 10021→10022). Requirements captured (REF-ASCH2027-01); Slack reply to Kuroda-san drafted, under Lead review. Docs: `projects/asch/technical-notes/research/ASCH-2027/` + day-to-day in the task tracker.
- **Slack reply to Kuroda-san (ASCH 2027 Q1–3 + estimate):** drafted, **not yet sent** (Lead reviewing).
- **Leave coverage (Nov 11–23):** Throy-san oversees ASCI — now also carrying ASCI-11 Coding; confirm formally before leave.

### Snapshot — 2026-10-29 (ASCI at G2 review — critical-path gate; leave window ~2 weeks out)

- **ASCI is the critical path.** ASCA is dev-complete + DEV04-verified + 02c-removed; the only ASCA remainder is assigning ASCA-82/83 (DB-safety guards). So ASCI Spec 01 is the sole work between now and the **2026/12/17** deadline / **2027/01/01** first prod run.
- **ASCI blocked on G2 sign-off.** Yesterday's G2 artifacts are in review: **ASCI-9** (Requirements PR) + **ASCI-10** (Design + Tasks PR), both on the `feature/ASCI/ASCI-master` base, both format-validated. Nothing downstream (Coding ASCI-11 → G3 ASCI-12 → testing) can start until the Lead + Cristoff approve these two PRs.
- **Priority (leave-window-driven):** (1) **clear ASCI G2 sign-off now** — cheapest action, unblocks everything; (2) **start ASCI-11 Coding (Cristoff)** immediately after, targeting Coding + G3 **done before Nov 11** (Lead owns G3 and is on leave Nov 11–23); (3) **formally confirm Throy-san's ASCI coverage this week**; (4) assign ASCA-82/83 as parallel pre-leave work; (5) defer the NEW ASCH (2027) review past the leave unless a quick first pass fits before Nov 11.
- **Unchanged:** CIP-179-to-target-env + Wada-san's −181 blessing remain pending human checks (not code blockers). Day-to-day in `docs/asc-projects-task-tracker.md`.

### Snapshot — 2026-10-28 (ASCI-01 G1 APPROVED; epic + stories created; DB-safety tickets created)

- **ASCI-01 — ✅ G1 APPROVED (Kuroda-san, 2026-10-28).** Round-2 reply captured verbatim (REF-CIP-09 Comment 4). Two additions folded into `requirements.md`: **A** = Req 2 App-charge pairing (reuse CAP G1 1-5; skip/V-3 on ambiguity, skipped pair stays 75,900/0); **B** = Req 4 App-refund-row inserted in the execution month via ASCA 02b Req 9. Plus a wording fix (refund basis = original charge's booking amount **before day-proration**) and the flag-2 "stays vs removed" open item **closed** (Kuroda confirmed CIP-179 removes it). 3 items deferred to design (missing-link handling, cumulative App-refund cap, non-divisible ¥50,000 test).
- **ASCI JIRA created (2026-10-27):** Epic **ASCI-8** + 6 stories **ASCI-9..14** (Requirements/Architecture/Coding/Code Review/Dev Testing/QA), all unassigned. Layout file backfilled with real keys.
- **ASCI work branch created (2026-10-28):** `feature/ASCI/ASCI-master` in **both** repos (`accounting_related_system_for_freee`, `ls-database-migrations`), branched from `feature/ASCA/ASCA-master` (the ASCA foundation base). (ASCA work stays on `feature/ASCA/ASCA-master`.)
- **ASCI G2 artifacts done (2026-10-28, later):** `requirements.md` **promoted** to `accounting_related_system_for_freee/.kiro/specs/asci-spec-01-cip-integration/` (valid `.config.kiro`; reformatted to the Kiro spec-format validator), and `design.md` + `tasks.md` **generated** (grounded in live code; both pass `validate_spec_format`; no-engine invariant preserved; all 4 design-phase notes resolved; 10-task plan). **PRs raised: ASCI-9 (Requirements), ASCI-10 (Design + Tasks).**
- **Next for ASCI:** **G2 review + sign-off** (Lead + Dev Cristoff) on the ASCI-9 / ASCI-10 PRs → then **Coding (ASCI-11)** on `feature/ASCI/ASCI-11-...` → PR to `feature/ASCA/ASCA-master`. Day-to-day status in `docs/asc-projects-task-tracker.md`.
- **ASCA-70 DB-safety fix — ✅ TICKETS CREATED (2026-10-27):** **ASCA-82** (accounting, High, under ASCA-17) + **ASCA-83** (ls-db, Medium, under ASCA-16), both unassigned, both "relates to" ASCA-70, each with a paste-ready dev-Kiro prompt + grounding report. Handover files renamed to real keys. **Next: assign to a dev.**
- **Pending human checks (ASCI):** CIP-179 released to the target env (DB); Accounting (Wada-san) to bless the −181 half-price tax-exemption figure.
- **NEW ASCH (2027):** still **not yet reviewed** by Lead.
- **Leave coverage (Nov 11–23):** Throy-san to oversee ASCI (confirm before leave).

### Snapshot — 2026-10-27 (ASCI G1 feedback folded + sent back; DB-safety ready to delegate)

- **ASCI-01 G1 feedback — ✅ ingested, folded in, and SENT BACK to Kuroda-san.** Kuroda-san's 3 Confluence comments captured verbatim as **REF-CIP-09**; verdict **approved-with-changes** ("once B-1 is reflected, I'll sign off"); **refund home CONFIRMED inside ASCI-01**. `requirements.md` revised to **5 requirements** (added Req 2 = B-1 site→booking conversion, campaign-agnostic; reworded Req 1 record-exists-via-CIP-179; Req 4 explicit refund types + full refund + basis = month's booked App amount via `log_refund_history`; shareholder no-in-batch-cap/Coaching-only confirmed; Req 5 first+6th-month tests). **Sent back to Kuroda-san for final G1 confirmation + announced on the team Slack channel (2026-10-27).** Awaiting his tick → then promote to the code-repo `.kiro/specs/` + create the ASCI epic/stories.
- **CIP-179 verified (Jira):** Task "Add price_flag for 10025", Jefferson, QA Passed 2026-10-12, tier1 65,382 / tier2 32,691 — and its ACs **remove** the 10025 flag-2 rows (→ **open item** raised to Kuroda-san: W-2 said "stays," ticket removes). No ASCI seeder creates the record (grep-confirmed). flag-2/CIP-179 facts synced across master-timeline, plans-and-products, ASCA technical-design.
- **ASCI JIRA tickets — drafted (NOT created).** 1 epic + 6 stories fleshed out in `projects/asci/technical-notes/jira/asci-spec-01-jira-layout.md` with `ASCI-XX#` placeholders. Gated on final G1 tick.
- **DB-safety fix (ASCA-70 follow-on) — ✅ ready to delegate.** Both guard tickets fully fleshed + grounded on live HEAD (accounting `07ab9ab6`, ls-db `94ec95d`) with paste-ready dev-Kiro prompts; live-code claims verified (`CreatesApplication::createApplication()` body + the hard `->drop()` at `Dev04CapTestDataSeederTest.php:307`). **Pending: Lead go → create the two JIRA sub-tasks (accounting under ASCA-17 = High; ls-db under ASCA-16 = Medium) → implement.** Cleanup: supersede the stale `ASCA-16/17-SUB-TBA` template drafts.
- **Spec 01 + Spec 02 code:** ✅ all MERGED to ASCA-master; DEV04 deployed + verified (ASCA-24, ASCA-71). Unchanged.
- **NEW ASCH (2027):** still **not yet reviewed** by Lead.
- **Pending human checks (ASCI):** CIP-179 released to the target env (DB); Accounting (Wada-san) to bless the −181 half-price tax-exemption figure.
- **Leave coverage (Nov 11–23):** Throy-san to oversee ASCI (confirm before leave).

### Snapshot — 2026-10-26 (02c removal DONE; ASCI G1 feedback received)

- **Spec 01 + Spec 02 code:** ✅ all MERGED to ASCA-master; DEV04 deployed + verified (ASCA-24, ASCA-71).
- **02c AllocationDetail CSV removal ([ASCA-78](https://bizmates.atlassian.net/browse/ASCA-78)) — ✅ DONE** (Throy, weekend). Surgical removal; `tests/Unit/RevenueAllocation` green at 126 tests / 43,662 assertions. Allocated value still lands in the daily-rate table (02a overwrite); existing DailyRateCalculation CSV carries it.
- **CEIL steering note ([ASCA-79](https://bizmates.atlassian.net/browse/ASCA-79)) — ✅ merged.**
- **DEV04 re-run ([ASCA-80](https://bizmates.atlassian.net/browse/ASCA-80)) — ✅ done** (Throy, reported at 2026-10-26 DSM): redeployed + re-ran batch to **regenerate QA reports** after the 02c removal. Month wording reconciled — batch processes the previous month, so "Sept/Oct data" → "Oct/Nov report" (same run).
- **DB-safety fix (ASCA-70 follow-on):** two sub-tickets drafted + grounded (accounting→ASCA-17, ls-db→ASCA-16) with dev-Kiro prompts; awaiting Lead review → JIRA creation.
- **NEW ASCH (2027) requirements:** Kuroda-san/Patrick-san provided new requirements for a **2027 ASCH** project (⚠️ NOT the 2026 canceled predecessor — name reused only). Lead to review and determine overlap with the old canceled ASCH vs. new scope, then give feedback. Not yet reviewed.
- **ASCI-01 requirements → G1 feedback RECEIVED from Kuroda-san** (shared at DSM). Now being ingested/processed; then promote requirements + create the ASCI epic/stories → design/build. (Supersedes the 2026-10-23 "awaiting sign-off" line.)
- **Leave coverage (Nov 11–23):** **Throy-san to oversee ASCI** during the Lead's leave (confirm before leave). ASCA is dev-complete + 02c-removed → minimal leave risk.

### Snapshot — 2026-10-23 (02c removal handed off; ASCI-01 at G1)

- **Spec 01 + Spec 02 code:** ✅ all coding MERGED to ASCA-master (PR #313 HEAD). DEV04 deployed + verified (ASCA-24, ASCA-71).
- **02c AllocationDetail CSV removal → handed to devs.** **[ASCA-78](https://bizmates.atlassian.net/browse/ASCA-78)** created (sub-task under ASCA-55, Priority High, Dec-1 deadline), with a grounded line-level footprint trace + paste-ready dev-Kiro prompt + QA-scope note. **Handover announced on Slack 2026-10-23; assigned to Throy-san.** Status check planned Monday 2026-10-27 (no micromanaging).
- **CEIL steering note → [ASCA-79](https://bizmates.atlassian.net/browse/ASCA-79)** (Task under ASCA-9): one-file edit to `batch-execution-flow.md`; Lead to merge + log time.
- **ASCI-01 requirements → submitted to Kuroda-san for G1 (2026-10-23).** Polished + cross-checked (no blockers; refund logic verified against REF-CIP-07/08 + REF-CAP-17 and against live ASCA code — CIP cannot enter the allocation engine). **Awaiting G1 sign-off; Lead to follow up Monday 2026-10-27.**
- **Leave coverage (Nov 11–23):** **Throy-san to oversee ASCI** during the Lead's leave (confirm formally as the last pre-leave item). ASCA itself is dev-complete + verified, so it carries minimal leave risk.
- **Methodology upkeep (non-billable, GitHub-only):** CR-to-completed-spec workflow + CR template added to the toolkit; knowledge-bucket taxonomy codified + ASCA `knowledge/`→`knowledge-base/` aligned in dev-context. Committed.

### Snapshot — 2026-10-21 (DEV04 verified; CR unblocked)

- **Spec 01 + Spec 02 code:** ✅ all coding MERGED to ASCA-master (unchanged from 2026-10-19; PR #313 HEAD).
- **DEV04:** ✅ **deployed (both repos) + command execution done (ASCA-24) + QA allocation verification done/PASS (ASCA-71, Glenn-san 2026-10-21).** CAP App allocation confirmed correct in the DailyRateCalculation CSV (¥2,921 / ¥2,994 worked examples balance to N). Earlier "App ¥0" defect resolved.
- **freee-400 on real-send:** DEV ENVIRONMENT issue (DEV04 mailer not configured) — **not a code bug, no project impact.** Stripe-related errors are out of ASCA scope (responsible team's).
- **02c removal CR:** **UNBLOCKED** — the REF-CAP-17 DEV04-verification gate is satisfied. **No dependency on ASCA-8/Metabase** (the system never reads from Metabase). Next action: create the CR under ASCA-55; scope = AllocationDetail CSV removal only; hard deadline **2026-12-01** (CAP beta). QA scope note to Glenn (ASCA QA): DailyRateCalculation CSV in, AllocationDetail CSV out (being removed).
- **ASCI-01:** requirements draft near-ready; polish → publish to Confluence for Kuroda-san G1 (runs parallel to the ASCA CR).
- **⚠️ Lead leave 2026-11-11 → 11-23** — unchanged risk; name a G2/G3 delegate for anything landing during the leave.

### Snapshot — 2026-10-19 (critical path + blockers) [git-verified]

- **Spec 01 Foundation:** ✅ code-complete + merged. ASCA-34 (G3 fix) merged + Done. Spec 01 G3 (ASCA-18) admin-close only.
- **Spec 02 G1:** all four sub-specs signed off (02a/02b/02d 2026-10-05; 02c 2026-10-13, REF-CAP-15). G2 complete for 02a/02b/02c; 02d design/tasks on ASCA-61.
- **ALL Spec 02 coding MERGED to ASCA-master (2026-10-19):** 02a (ASCA-40, PR #307), 02b (ASCA-47, PR #311), 02c AllocationDetail CSV (ASCA-48, PR #312 — `RevenueAllocationCsvService` + config present), 02d DataCorrection decommission (ASCA-61, PR #313 — `DataCorrectionCommand` now a guarded `@deprecated` no-op). ASCA-master is **feature-complete for CAP integration**.
- **Epics:** all four Spec 02 epics exist — 02a ASCA-37, 02b ASCA-44, **02c ASCA-52, 02d ASCA-59** (02c/02d created 2026-10-13). 02d = decommission, low priority.
- **✅ No open blockers.** All three Spec 01 CR tickets MERGED (git-verified): ASCA-66 (ls-db outcomes table, PR #976), ASCA-67 (effective_from, PR #302), ASCA-68 (ls-db view `status IN (2,4)` + accounting `scopeActiveFinal`, PR #985). 02a Coding MERGED (PR #307).
- **Sequence:** ASCA-66/67/68 ✅ + 02a/02b/02c/02d all MERGED → **next milestone: deploy ASCA-master (accounting + ls-db) to DEV04** (new dev ticket under ASCA-9) → G3/QA + controlled Pre test-run. No blockers remain.
- **Open:** CIP-refund home undecided (REF-CIP-07); 02a CIP wording fix (doc-only, Req 2.2/2.5 + design.md) to ride the ASCA-40 Coding PR; 02d design/tasks generation in progress (ASCA-61).
- **⚠️ Lead leave 2026-11-11 → 11-23** — target was 02a–02d dev-complete + through G3 before Nov 11; near-term sequencing is tight against it. Name a G2/G3 delegate for anything landing during the leave.

### Where we actually are

| Baseline expectation (by W2, Sep 7) | Actual (2026-09-23) |
|---|---|
| Foundation (Spec 01) coding started | ✅ **In EXECUTION (both repos).** G2 passed; coding underway from approved `tasks.md`: **ls-db half (`asca-spec-01-database-migration`)** — Cristoff-san; **accounting half (`asca-spec-01-foundation`)** — Throy-san. **Awaiting PRs for code review (G3).** (Prior 09-16 state: both halves fully specced, awaiting G2.) |
| ASCA Spec 01 requirements signed off (G1) | ✅ **Approved to proceed** — Kuroda-san, REF-CAP-11 (Round 3, 2026-09-10), Round-3 items A (pairing key) + B (V-5 anchor) folded into both requirements.md |
| ASCA Spec 01 requirements.md (both repos) | ✅ Done — accounting (`asca-spec-01-foundation`) + ls-db (`asca-spec-01-database-migration`), aligned with REF-CAP-11 |
| Steering files done | ✅ Done (promoted to accounting repo) + aligned to REF-CAP-11 (tax-excl prices, product_type=100, 11 tables, Round-3 pairing key) |
| Investigations (G1 open items) | ✅ Done (product/plan data from CAP+CIP verified) |
| JIRA + MCP tooling | ✅ Live (ASCA-9 Scaffolding, ASCA-10 steering) |
| ASCA Spec 02 shape | ✅ **4 sub-specs (02a–02d), all G1 signed off + promoted.** 02a/02b/02d signed off 2026-10-05; 02c signed off 2026-10-13 (REF-CAP-15). **02d repurposed to decommission `DataCorrectionCommand`** (Kuroda-san 2026-10-05). All 4 JIRA epics created (02a ASCA-37, 02b ASCA-44, 02c ASCA-52, 02d ASCA-59) + Spec 01 CR ASCA-66/67/68. **Status 2026-10-19 (git-verified):** ASCA-66/67/68 + ALL Spec 02 coding MERGED — 02a (PR #307), 02b (PR #311), 02c (ASCA-48, PR #312), 02d (ASCA-61, PR #313). ASCA-master feature-complete; next milestone is DEV04 deployment (both repos) + G3/QA. **CIP-refund split home** still on hold (REF-CIP-07 identification resolved; extend 02b / new sub-spec / ASCI TBD). |

**Net:** Foundation coding is now **in flight in both repos** (Throy-san accounting, Cristoff-san ls-db), G1+G2 cleared — critical-path next action is **G3 code review** once PRs land ([ASCA-18](https://bizmates.atlassian.net/browse/ASCA-18)). Still ~1.5–2 weeks behind the original Foundation-coding baseline, but the Dec 17 deadline stays achievable on the W12–W15 buffer, and ASCI scope is reduced by REF-CIP-05. Spec 02 planning is settled ahead of Foundation completion (**4 sub-specs 02a–02d**; 02d was dropped at G1 then retained by Lead decision 2026-10-01, re-confirm with Kuroda-san — REF-CAP-12 §0) so requirements authoring can start as soon as the team is ready.

### DEVOPS branch/merge state (recorded 2026-09-23)

> **✅ UPDATE 2026-09-28: DEVOPS-6415 + 6596 are now DEPLOYED TO PRODUCTION (released together).** The "not yet in main" state below was the 09-23 snapshot. For the Spec 02 design/tasks phase, the refactored files are now available from the released mainline. See `projects/ascm/documentation/02-asc-project-changelog.md` §8.
>
> **✅ UPDATE 2026-10-01: the "not yet in main" state below is superseded.** DEVOPS-6415 + 6596 released to prod 2026-09-28, and **`main` merged into `feature/ASCA/ASCA-master` on 2026-10-01** — the refactored files (ArchiverService/MailerService + refactored `DataCorrectionLogic`) are now present directly in the ASCA base. On Spec 02 shape: 02d (DataCorrection) was dropped at G1 (REF-CAP-12 §0) then **retained by Lead decision 2026-10-01** (re-confirm with Kuroda-san), so the "02d injects into the refactored `DataCorrectionLogic`" line below **does still apply**. See the Status/Actuals section and the Spec Overview for the current shape.

Verified against the accounting repo (`github.com/bizmatesinc/accounting_related_system_for_freee`) — snapshot as of 2026-09-23:

| Item | State |
|---|---|
| **DEVOPS-6415** (ArchiverService + MailerService extraction + DataCorrectionLogic drift fix) | Merged into `deployment/dev04` (via `release/DEVOPS/dev04`). Deployed + executed on DEV04. **NOT in `main`, NOT in `feature/ASCA/ASCA-master`.** Still 13 commits ahead of `main`. |
| **DEVOPS-6596** (ZPR — Zipan 20-lesson plan → `ZipanMonthlyPlanEnum`) | Merged into `deployment/dev04` on top of 6415. Deployed + executed on DEV04. **NOT in `main`/`ASCA-master`.** |
| `feature/ASCA/ASCA-master` vs `deployment/dev04` | 18 commits behind (= exactly the 6415 + 6596 code: `ArchiverService.php`, `MailerService.php`, refactored `DailyRateCalculationPreLogic`/`SendJournalsDataLogic`/`DataCorrectionLogic`, `ZipanMonthlyPlanEnum`, + their tests), 28 ahead (ASCA docs/spec/steering). |
| Release packaging | **6415 + 6596 release together** (decided 2026-09-23). 6596 is stacked on 6415 on `deployment/dev04` and both were co-tested there — a combined release ships the validated artifact; splitting ZPR out would mean rebasing/re-testing. Combined package inherits ZPR's pre-Oct-1 deadline; ZPR-alone is the break-glass fallback. |

**Impact on Spec 02:** the DEVOPS refactor reshapes the exact injection surface Spec 02 writes against — 02c rides the extracted `ArchiverService`/`MailerService`; 02d injects into the refactored `DataCorrectionLogic`. **Plan:** author Spec 02 requirements now on `feature/ASCA/ASCA-master` (requirements describe behavior, not line-level code, so they don't need the refactored files present). Before the **design/tasks** phase, pull the released DEVOPS updates from `main` (verify 6415 + 6596 have merged there first; fallback = the DEVOPS feature branches or a temp integration branch). The earlier idea of a dedicated `feature/ASCA/ASCA-DEVOPS-updates` branch is not required if the updates are released to `main` by then.

> **Spec tooling note (2026-09-16):** the spec-UI "Continue to Design/Tasks" flow was crashing with `i.map is not a function`. Root cause: the spec's `.config.kiro` was missing its `specId` (hand-authored via draft→promote, never registered through the UI). Fixed by writing a valid single-line `.config.kiro` (specId + `workflowType: requirements-first` + `specType: feature`) for both `asca-spec-01-database-migration` (ls-db) and `asca-spec-01-foundation` (accounting). Also fixed a malformed requirement heading (`Requirement 13a` → renumbered 14/15/16) in the ls-db requirements.md.

**Foundation JIRA (created 2026-09-09):** Epic [ASCA-13] `[Spec 01] — Foundation` with 7 stories — ASCA-14 Requirements+Sign-off (G1), ASCA-15 Architecture (G2), ASCA-16 Coding (ls-db migrations), ASCA-17 Coding (accounting), ASCA-18 Code Review (G3), ASCA-19 QA Testing, ASCA-20 Dev/Manual Testing. Stories prefixed `[Spec 01] —`. Scaffolding epic [ASCA-9] carries ASCA-10 (steering, done) + ASCA-11/12 (DEV04 env).

### ZPR (DEVOPS-6596) — Zipan 20-lesson plan — actuals

| Date | Event |
|---|---|
| 2026-09-14 | Ran the batch commands on DEV04 and generated the reports for QA testing. |
| 2026-09-15 | **Blocker found:** the Zipan 20-lesson plan (`product_id 38`) was missing on DEV04. **Root cause: DEV04's DB was outdated — not synced from the latest prod DB**, so the new plan's charges weren't present to test against (environment/data issue, not the enum change). |
| — | **Fix path:** (1) get latest **prod DB dump** (Zipan required, Bizmates optional), (2) re-import to DEV04, (3) re-run the commands and collect the reports for QA. |
| 2026-09-28 | ✅ **Released to production** — ASCM Refactor (6415) + ZPR (6596) together, met the pre-Oct-1 deadline. |
| 2026-09-30 | ✅ **Data cleanup executed** by Yijun-san (DevOps) — 8 stale `product_id=38` daily rows (charges 14265–14268) removed from the Zipan daily tables (`log_daily_rate_calculation_zipan` + `_pre_zipan`, 4 each). Delete-only, inside a transaction, before the 10/01 PRE. Runbook: `projects/asca/technical-notes/investigation/20260928-zpr-daily-table-cleanup/REPORT-00-zpr-daily-table-cleanup.md`. |
| 2026-10-01 | ✅ **PRE batch ran; Noel verified** (Metabase) that `product_id=38` now lands in the monthly-rate table, not the daily table — the 20-lesson plan is routed through the monthly pipeline as intended. (Expected refs: 202609 rows for 14265/14266 total=20 / ¥41,580 each; order 10030672 PRE sum ¥112,860.) |
| ⏳ 2026-10-02 18:00 JST | **September FINAL run** (MonthlyRateCalculationCommand + SendJournalsDataCommand) — moved by Kuroda-san for quarterly closing (any earlier "10/03 FINAL" reference now means this). Scheduled; not yet run. |

> **Schedule risk:** ZPR must **release before Oct 1** (Oct 1 PRE batch). The DEV04 refresh eats into the Sep 14–18 QA/UAT box, but the Sep 21–30 buffer still covers it. Complete the DEV04 prod-DB refresh this week so QA can re-verify against correct data. Flag to Patrick-san: this is an **environment (stale DEV04 DB)** issue, not a code defect.
>
> **Status update (2026-09-23):** DEV04 refresh done; **QA testing complete for both ASCM Refactor (6415) and ASCM-ZPR (6596); UAT starts 2026-09-24** (per DSM). Only UAT remains before release.
>
> **Release plan (decided 2026-09-23):** **release ASCM Refactor (6415) + ASCM-ZPR (6596) together.** Rationale: on `deployment/dev04`, 6596 is stacked on top of 6415, and both were deployed, executed, and QA-tested as one combined set — a combined release ships exactly the validated artifact and avoids the extra work/risk of splitting ZPR back out. The combined package therefore **inherits ZPR's hard pre-Oct-1 deadline** — if UAT surfaces a Refactor-side issue late, the break-glass fallback is to release ZPR alone to protect Oct 1 (more work given the stacking, so it is a contingency, not the plan). The Refactor is the higher-risk half (shared batch path: ArchiverService/MailerService + DataCorrectionLogic across Pre/Final/Correction); ZPR is a Zipan-only enum add — focus UAT + post-deploy monitoring on the Refactor.
>
> **Status update (2026-10-02):** ✅ **Released to prod 2026-09-28** (6415 + 6596 combined). ✅ **Data cleanup executed by Yijun-san 2026-09-30** — the 8 stale `product_id=38` rows the pre-Oct-1 runs wrote to the Zipan daily tables were removed (delete-only, per the runbook), ahead of the 10/01 PRE. ✅ **10/01 PRE verified (Noel)** — Metabase confirms `product_id=38` now lands in the monthly-rate table, not daily. Remaining: the **September FINAL (10/02 18:00 JST, today)**.
>
> **DEV04 QA test-data prep (2026-09-30):** QA requested the CAP (and CIP) upstream code deployed to DEV04 to prepare ASCA test data. 4 tasks drafted under **ASCA-9** (Scaffolding) and created in JIRA — [ASCA-30](https://bizmates.atlassian.net/browse/ASCA-30) DB reimport → [ASCA-31](https://bizmates.atlassian.net/browse/ASCA-31) repos main/master → [ASCA-32](https://bizmates.atlassian.net/browse/ASCA-32) CAP (`feature/CAP/CAP-base`) → [ASCA-33](https://bizmates.atlassian.net/browse/ASCA-33) CIP (branch TBA). Delegated (assigned manually); runs in parallel with Spec 02 G1, not on the critical path.

### Scope growth (not just delay)

New requirements landed after the baseline was set — these expand scope, so the slip is partly re-baseline territory, not pure delay:

| Change | Source | Impact |
|---|---|---|
| **Refund allocation** (negative amounts, same pipeline, true floor toward −∞) | REF-CAP-09 (Kuroda-san, 2026-09-08) | Now its own sub-spec — **ASCA Spec 02b (Refund Allocation)**, confirmed 2026-09-23 |
| ~~CIP 1029–1032 3-way~~ → **CIP dropped from the allocation engine entirely (residual-value pricing)** | REF-CIP-05 (2026-09-17), supersedes R-16 | **Scope REDUCTION, not growth.** CIP books separate already-priced charges (Lesson / App ¥3,980 / Coaching Intensive ¥71,920) through existing pro-ration — no split, no engine. ASCI shrinks to a master-price-record task. |
| Tax-**exclusive** weights (App 3,618, Coaching 66,500) | REF-CAP-09 | Reconcile against earlier tax-incl figures (¥3,980 / ¥19,800) in design/schema |
| product_type conflict (O-10): CAP 618/469 vs CIP DB 100/9 | Terry/Jefferson data | Data, not code blocker — final migration decides |

**Recommendation:** ASCI scope is now a *reduction* (REF-CIP-05 drops the CIP allocation engine), so the earlier R-16 re-baseline driver is gone. Refund remains a Spec 02 scope item. Foundation (Spec 01) is unaffected and can start now.

**Note:** "ASC" is the JIRA code for ASCM. The original project was named just "ASC" before subsequent projects (ASCH, ASCA, ASCI) were created.

---

## Overview

```
ASCH (Honki Set):                    Jul 30 ═══ Aug 7 ╳ CANCELED
ASCM Refactor (DEVOPS-6415):         Aug 24–28 (W0) — prep + regression
ZPR (DEVOPS, Cristoff):              Sep 9–18 — Zipan 20L enum add; ★ release before Oct 1 (PRE batch)
Spec Preparation (Lead):             Aug 31–Sep 5 (W1) — steering files + spec session (parallel with QA)
ASCM QA Verification:                Aug 31–Sep 5 (W1) — gate to Foundation
ASCA (Foundation + CAP Integration): Sep 7–Oct 30 (W2–W9) — shared framework + CAP logic
ASCI (CIP Integration):              Nov 2–13 (W10–W11) — plugs CIP into working framework
QA (overlapping):                    Oct 5–Dec 11 (W6–W15) — planning, execution, regression
Buffer:                              Nov 16–Dec 11 (W12–W15) — absorbed into QA schedule
Upstream CAP (Keith's team):         In progress ════════════════════ Late Nov / Early Dec
Upstream CIP (Jefferson's team):     In progress ════════════════════ Late Nov / Early Dec
Production deadline:                 Dec 17
First real batch:                    Jan 1, 2027
```

**What we're building:** A shared allocation framework that splits Coaching charge revenue between Coaching and App products, injected into the existing accounting batch commands.

**Architecture:** Scenario D (injection into existing commands) + Option 1 (Overwrite N→P). Single injection point in `CommonUtil::createDailyRateCalculation()`. Shared `log_alloc_*` / `mst_alloc_*` tables with a `bundle_type` TINYINT discriminator (1=CAP, 2=CIP; O-9).

**Technical design:** `projects/asca/documentation/asc-allocation-framework-technical-design.md` (authoritative)

---

## Terminology

| Term | Full Name | What it is | Owner |
|---|---|---|---|
| **CAP** | Coaching and App Plan | Upstream project — creates new plans 1016–1027 in MBTI_backend | CAP team (Keith, Terry) |
| **CIP** | Coaching Intensive Plan | Upstream project — creates new product **10025** with plans 1028–1032 in MBTI_backend | CIP team (Jefferson) |
| **ASCA** | ASC for CAP | Our project — allocates CAP coaching charge revenue | Noel's team |
| **ASCI** | ASC for CIP | Our project — allocates CIP coaching charge revenue | Noel's team |
| **ZPR** | Zipan Price Revision | Upstream project (already in prod) — added Zipan plans incl. new 20-lesson plan (`product_id 38`) | Zipan/shared-platform team |
| **ZPR (accounting)** | — | Our change — add product 38 to `ZipanMonthlyPlanEnum` so the new plan routes through the existing monthly-rate pipeline. Billed under DEVOPS (like ASCM refactor). Zipan-only, no computation change. | Cristoff (Noel lead) |

**The upstream projects create the charges. Our projects allocate the revenue.** (ZPR is the exception — it only needs a Zipan enum addition; no allocation.)

---

## People & Roles

**Management Partners (JP ↔ PH):**

| Japan (JP) | Philippines (PH) | Scope |
|---|---|---|
| Hayato Kuroda (PM) | Roi Patrick Florentino (SDM) | ASC / Accounting projects |
| Soli Sahukar (PM) | Jasser Balido (SDM) | CAP / CIP upstream projects |

**Development Teams:**

| Project | Lead | Sub-Lead | Developer(s) | SDM |
|---|---|---|---|---|
| **CAP** (upstream) | Keith Manuntag | — | Terry Balahadia | Jasser-san |
| **CIP** (upstream) | Jefferson Gernale | — | Haggai Rei Cacacho | Jasser-san |
| **ASCA** (first) | Noel Palo | — | Throy Embudo, Cristoff Danganan | Patrick-san |
| **ASCI** (second) | Noel Palo | — | Throy Embudo, Cristoff Danganan | Patrick-san |
| **CDB** (upstream) | Paolo Sandoval | — | Efren Petarte | Patrick-san |
| **ASCM** (completed) | Noel Palo | — | Team (deployed Jun 2026) | Patrick-san |
| **ASCH** (canceled) | Noel Palo | — | — | Patrick-san |

**QA Team Assignments:**

| Phase | QA Owner | Scope |
|---|---|---|
| ASCM Refactor verification | QA Team | Manual report comparison |
| ASCA CAP scenarios | Glenn | CAP allocation testing (ASCA QA — corrected 2026-10-21; Miko was never deployed to ASCA) |
| ASCI CIP scenarios | Glenn | CIP allocation testing |
| Integration + Regression | Glenn | Cross-project, failure isolation |

---

## Current Approach (Scenario D + Option 1)

| Decision | Chosen | Why |
|---|---|---|
| Architecture | Scenario D — inject into existing commands | Saves ~3 weeks vs standalone. Proven pattern (monthly rate). Same email/zip. |
| Timing | Option 1 — Overwrite N→P inside CommonUtil | 1 Freee API call. Zero downstream changes. Idempotent. |
| Injection point | `CommonUtil::createDailyRateCalculation()` | Covers Pre, Final, and DataCorrection batches. |
| N definition | Σ(paid_price) across bundle (coaching + app) | Idempotent by construction — safe on re-runs. |
| Bundle grouping | student_id + order_no + plan_id (order_no present); student_id + plan_id + start_date + end_date (order_no NULL — B2C/B2E, Round-3 A) | Handles cancel+repurchase, simultaneous plans; date-matched pairing when order_no is NULL. |
| Detection | product_id 10022 (App, new id) + plan_id enums | Anchor on App id. Works for both CAP and CIP. (App id changed 10021→10022 on 2026-08-19) |
| Execution order | ASC-CAP first → ASC-CIP second | CAP requirements more concrete. CIP reuses foundation. |

### Why Scenario D Over Scenario C

| Saved effort | Days saved | Reason |
|---|---|---|
| No unified email orchestrator | 5 days | Uses existing email. CSVs added to existing zip. |
| No dedicated Freee thin sender | 4 days | Option 1 Overwrite — single Freee API call. |
| No command skeleton / cron setup | 2 days | No new commands. Injection into existing ones. |
| No zip/archive infrastructure | 2 days | Existing `createSendMailAttacheFile()` handles it. |
| Simpler testing (E2E = run existing command) | 3 days | No separate command integration tests needed. |
| **Total saved** | **~16 days (~3 weeks)** | |

---

## Implementation Phases — Detailed

### Phase 0: ASCM Refactor (DEVOPS-6415) — W0, Aug 24–28 (3–5 days)

**Billed under:** [DEVOPS-6415](https://bizmates.atlassian.net/browse/DEVOPS-6415) (maintenance). Linked to ASCA via [ASCA-7](https://bizmates.atlassian.net/browse/ASCA-7).

Scope: Refactoring and fixing EXISTING code only. No new features, no new tables.

| # | Category | Owner | Task | Detail |
|---|---|---|---|---|
| 1 | **Fix** | Lead | Fix DataCorrectionLogic drift | Add `BizmatesMonthlyPlanEnum::exists()` skip at top of `createDailyRateCalculation()`. Add missing `$condition` fields: `tax_free`, `country_id`, `gross_amount`. |
| 2 | **Extract** | Lead | Extract zip into ArchiverService | Move `ZipArchive` creation + file cleanup into `ArchiverService::create($fileNameList, $suffix)`. |
| 3 | **Extract** | Lead | Extract email into MailerService | Move email dispatch into `MailerService::send($zipFilePath, $fileNameList, $mailType)`. |
| 4 | **Refactor** | Lead | Update 3 Logic files to call services | Replace inline zip+email with `app(ArchiverService::class)->create(...)` + `app(MailerService::class)->send(...)`. |
| 5 | **Test** | Lead | Unit test ArchiverService + MailerService | Zip creation, file cleanup, email dispatch tested in isolation. |
| 6 | **Test** | Lead | Verify DataCorrectionLogic fix via smoke test | Run DataCorrection on DEV04 to confirm monthly plans skipped + fields present. |
| 7 | **Verify** | Lead | Run Pre + Final + Correction commands on DEV04 | Check: no runtime errors, reports generated, email dispatch logged. |
| 8 | **Verify** | Lead | Collect generated reports/CSVs | Hand off to QA Team for manual verification. |
| 9 | **Verify** | QA Team | Manual verification of generated reports | Compare against known-good baseline. Confirm no regression. |

**NOT in DEVOPS-6415:** DB migrations, models, allocation service, test data seeder, reference prices — those are ASCA Spec 01.

**Deliverables:**
- `ArchiverService` class (zip creation + file cleanup)
- `MailerService` class (email dispatch)
- DataCorrectionLogic aligned with CommonUtil (skip + fields)
- Baseline documentation (CSV list, smoke test results)
- All 3 commands verified working on DEV04 after changes
- QA manual verification sign-off

---

### Phase 0.1: ZPR — Zipan Price Revision (accounting change) — Sep 9–18

**Billed under:** DEVOPS (like the ASCM refactor — no ASC project). **Assignee:** Cristoff-san (via Patrick-san). **Lead:** Noel.

**Scope (accounting system only):** add the new Zipan 20-lesson plan (`product_id = 38`) to `ZipanMonthlyPlanEnum` (+ unit test). No computation change (Wu-san via Harvey-san). Zipan-only. Upstream ZPR is already in production.

**🔴 Hard deadline: released before Oct 1, 2026** — the **PRE batch runs Oct 1**. If product 38 isn't in the enum by then, that run mishandles the new plan's charges. This is the driving date.

Runs in parallel with ASCA (different developer, isolated 1-file change) — does not consume ASCA/Foundation capacity.

| # | Category | Owner | Task | Detail |
|---|---|---|---|---|
| 1 | **Dev** | Cristoff | Add `MONTHLY_PLAN_PRODUCT_20LPM_1LPD = 38` to `ZipanMonthlyPlanEnum` + update unit test | Reference snippets in the grooming ticket. Real work ≈ 1 day. |
| 2 | **Verify** | Cristoff | Deploy to DEV04, run batch commands, recover reports for QA | Same flow as ASCM refactor. ~1 day. |
| 3 | **QA** | QA Team | Verify reports + UAT | Confirm product 38 lands in monthly-rate (not daily); no Bizmates regression. |
| 4 | **Release** | Lead | Release before Oct 1 — **combined with ASCM Refactor (DEVOPS-6415)** | Ship 6415 + 6596 together (stacked + co-tested on DEV04). Ahead of the Oct 1 PRE batch; combined package inherits this hard deadline (ZPR-alone = break-glass fallback). |

**Box schedule:**

| Box | Dates | Focus |
|---|---|---|
| Dev + DEV04 | **Sep 9–11** | Enum case + test; deploy DEV04; run commands; recover reports (≈1 day work + 1 day deploy/run) |
| QA + UAT | **Sep 14–18** | QA verifies reports; UAT (generous box for a 1-line change) |
| Buffer | **Sep 21–30** | Absorbs issues; release before Oct 1 |

**JIRA:** [DEVOPS-6596](https://bizmates.atlassian.net/browse/DEVOPS-6596). **Docs:** `projects/zpr/project-context.md`, `research/ZPR/REF-ZPR-01-project-spec-20260908.md`, ticket `projects/zpr/technical-notes/jira/tickets/DEVOPS-6596-add-zipan-20lesson-plan-to-enum.md`.

---

### Phase 0.5: Spec Preparation — W1, Aug 31–Sep 5 (4 days, parallel with QA gate)

**Billed under:** [ASCA](https://bizmates.atlassian.net/jira/software/c/projects/ASCA/boards/2792/backlog)

**Purpose:** While QA verifies ASCM Refactor reports, Lead prepares the Foundation phase for immediate execution on W2 Day 1. This eliminates a week of idle dev time and ensures Throy (Dev 1) has a clear task list when Foundation begins.

**Prerequisite chain:** Steering files must exist before the spec session can produce correct, convention-aligned output. The spec session (requirements → design → tasks) uses steering rules to enforce naming, file placement, and architecture decisions.

| # | Category | Owner | Task | Detail |
|---|---|---|---|---|
| 1 | **Steering** | Lead | Create `accounting_related_system_for_freee/.kiro/steering/` files | Codify patterns from technical design: file structure (`RevenueAllocation/` dirs), naming conventions, enum pattern (int-backed + `HasEnumHelperTrait`), log tag `[REVENUE_ALLOCATION]` (ASCM UPPER_SNAKE style), error handling, testing expectations. Scoped to new `RevenueAllocation` code only — existing code untouched. |
| 2 | **Spec** | Lead | ASCA Spec 01: requirements.md | Formalize Foundation requirements from the technical design doc. Covers: DB schema (11 tables + 1 view), models, enums, allocation service, run lifecycle, reference prices, test data seeder. |
| 3 | **Gate 1** | PM | Requirements sign-off | Kuroda-san approves scope, allocation formula, reference prices, plan detection before design begins. |
| 4 | **Spec** | Lead | ASCA Spec 01: design.md | Technical design decisions specific to implementation — class responsibilities, method signatures, injection points, validation invariants, DTO shapes (if needed). References the authoritative technical design doc. Starts after G1 pass (can spill into early W2). |
| 5 | **Spec** | Lead | ASCA Spec 01: tasks.md | Executable task list derived from design. Each task scoped to a single PR, with clear acceptance criteria. Maps to Gantt steps in Phase 1. |
| 6 | **Gate 2** | Lead + Dev | Design & tasks approval | Lead reviews with Throy — confirm architecture is sound and tasks are clear before execution begins. |

**Dependency:** Step 1 (steering files) must complete before Steps 2–6 (spec session). The spec session runs with steering loaded to ensure generated artifacts follow the conventions. G1 (PM sign-off on requirements) must pass before design begins. G2 (Lead + Dev approval) must pass before task execution.

**Deliverables:**
- Steering files in `accounting_related_system_for_freee/.kiro/steering/`
- `requirements.md` — ASCA Foundation requirements (submitted for G1)
- G1 pass — PM approves requirements
- `design.md` — implementation design decisions (after G1)
- `tasks.md` — executable task list for W2+ (after G1)
- G2 pass — Lead + Dev confirm tasks are ready for execution

**Why this matters:**
- Throy starts W2 with a ready task list (no "what do I build?" delay)
- Steering files ensure all W2+ code follows consistent patterns from Day 1
- Spec documents serve as the single reference for PR reviews during Foundation
- QA gate runs in parallel — no dev idle time wasted

---

### Phase 1: ASC Shared Foundation — W2–W5 (Sep 7 – Oct 2)

**Billed under:** [ASCA](https://bizmates.atlassian.net/jira/software/c/projects/ASCA/boards/2792/backlog)

Scope: New DB tables, models, enums, services. The shared infrastructure that both ASCA and ASCI use.

| Step | What | Owner | Effort | Blocked by |
|---|---|---|---|---|
| 1 | 11 migrations + 1 view + structure tests (`log_alloc_*`) | Dev 1 | 1 week | ✅ None |
| 2 | Models / enums / run lifecycle service | Lead | 3–4 days | None |
| 3 | Reference-price master + price resolution + seeder | Lead | 2–3 days | None |
| 4 | Detection strategy + bundle generation | Dev 1 | 3–4 days | None |
| 5 | Allocation engine + ΣN computation + validations V-1 to V-5 | Dev 1 | 4–5 days | None |
| 6 | Test data seeder (mock CAP/CIP charges for DEV04) | Lead | 1 day | None |

**DB Schema (Step 1 deliverable — 11 tables + 1 view; the 10 core tables + `log_alloc_run_anchors` V-5 anchor added per G1 1-1 / REF-CAP-11 B):**

| # | Table | Prefix | Role |
|---|---|---|---|
| 1 | `log_alloc_calculation_runs` | `log_*` | Run lifecycle (status, timing, error messages) |
| 2 | `log_alloc_source_documents` | `log_*` | Immutable input snapshots (original N before overwrite) |
| 3 | `log_alloc_bundles` | `log_*` | Bundle header (primary_charge_id, match_rule) |
| 4 | `log_alloc_bundle_charges` | `log_*` | Products per bundle (always 2 today) |
| 5 | `log_alloc_groups` | `log_*` | One bundle × one month (ΣN, ΣP, is_balanced) |
| 6 | `log_alloc_prorations` | `log_*` | Core: one row per product per group (L, ratio, N, P) |
| 7 | `mst_alloc_reference_prices` | `mst_*` | Allocation weights (effective-dated) — master data |
| 8 | `log_alloc_sum_calculation` | `log_*` | Freee aggregation |
| 9 | `log_alloc_sum_calculation_history` | `log_*` | Trace: summary → allocation rows |
| 10 | `log_alloc_deliveries` | `log_*` | Freee/CSV/email attempt tracking |
| 11 | `log_alloc_run_anchors` | `log_*` | Lock-only V-5 anchor (one row per `bundle_type`+`target_ym`; no `active_run_id` — REF-CAP-11 B) |
| 12 | `v_alloc_prorations_active` | `v_*` | View for active-run queries |

---

### Phase 2: ASCA CAP Integration — W6–W9 (Oct 5 – Oct 30)

**Billed under:** [ASCA](https://bizmates.atlassian.net/jira/software/c/projects/ASCA/boards/2792/backlog)

**Spec:** ASCA Spec 02 — CAP Integration, **split into 4 sub-specs (confirmed 2026-09-23):** 02a CAP Core Injection · 02b Refund Allocation · 02c AllocationDetail CSV · 02d DataCorrection Integration. (02d **dropped at G1** 2026-09-28 then **retained by Lead decision 2026-10-01**, REF-CAP-12 §0 — re-confirm with Kuroda-san.) Each is its own `.kiro/specs/` folder, branch, PR, and G1/G2/G3 gate set. Authoring order 02a→02b→02c→02d (see Spec Overview sizing note). Implementation order below is unchanged — the split adds sign-offs, not time.

**Prerequisites:** (1) Phase 1 Foundation complete (G3 passed — all Foundation PRs merged); (2) DEVOPS updates (6415 + 6596) present in the ASCA base — 02c touches `ArchiverService`/`MailerService`, 02d touches the refactored `DataCorrectionLogic`. ✅ Released to prod 2026-09-28 and merged `main` → `feature/ASCA/ASCA-master` 2026-10-01 — refactored files now in-branch for design/tasks.

| # | Category | Owner | Task | Detail |
|---|---|---|---|---|
| 1 | **Spec** | Lead | ASCA Spec 02: requirements.md | Formalize CAP injection requirements — CommonUtil overwrite, detection strategy, AllocationDetail CSV format, DataCorrectionLogic scoped allocation, refund handling. Written during W5 (overlaps with Foundation completion). |
| 2 | **Gate 1** | PM | Requirements sign-off | Kuroda-san approves CAP injection scope, CSV format, refund handling rules. |
| 3 | **Spec** | Lead | ASCA Spec 02: design.md + tasks.md | Implementation plan — injection point, detection query, CSV columns, refund sign-flip logic. If scope splits, each sub-spec gets its own design + tasks. |
| 4 | **Gate 2** | Lead + Dev | Design & tasks approval | Lead reviews with Dev — confirm task list is executable. |
| 5 | **Execute** | Lead | Injection into CommonUtil (Option 1 Overwrite) | ~2 days |
| 6 | **Execute** | Dev 1 | CAP Detection Strategy + bundle generation | Included with injection |
| 7 | **Execute** | Lead | AllocationDetail CSV generation + config | ~2–3 days |
| 8 | **Execute** | Dev 1 | DataCorrectionLogic: add `allocateForCharge()` call | ~1 day — 02d. Dropped at G1 → retained by Lead 2026-10-01 (re-confirm w/ Kuroda-san). |
| 9 | **Execute** | Lead + Dev 1 | Refund allocation (record_kind = 1) | ~3–4 days |
| 10 | **Gate 3** | Lead | Code review — CAP Integration PRs | PR approved before merge. |
| 11 | **Verify** | Lead + Dev 1 | ASCA dev testing on DEV04 (full pipeline Pre + Final) | ~2–3 days |

---

### Phase 3: ASCI CIP Integration — W10–W11 (Nov 2 – Nov 13)

**Billed under:** [ASCI](https://bizmates.atlassian.net/jira/software/c/projects/ASCI/boards/2793/backlog)

**Spec:** ASCI Spec 01 — CIP Integration ⚠️ (may split if CIP introduces edge cases not present in CAP)

**Prerequisite:** Phase 2 CAP Integration complete (G3 passed) — proves the allocation engine works end-to-end with real injection.

| # | Category | Owner | Task | Detail |
|---|---|---|---|---|
| 1 | **Spec** | Lead | ASCI Spec 01: requirements.md | Formalize CIP residual-value requirements (REF-CIP-05) — add Coaching Intensive `price_flag=3` master record (¥71,920 tax-incl) for `product_id 10025`; CIP books separate already-priced charges (Lesson / App ¥3,980 / Coaching Intensive) through existing pro-ration. **No allocation engine, no split formula for CIP.** Written during W9. |
| 2 | **Gate 1** | PM | Requirements sign-off | Kuroda-san approves the CIP residual-value approach (already confirmed in REF-CIP-05): Coaching Intensive booking price ¥71,920, App ¥3,980, Lesson at its own price — separate charges, no split. |
| 3 | **Spec** | Lead | ASCI Spec 01: design.md + tasks.md | Implementation plan — add the `product_id 10025` `price_flag=3` master price record; verify existing daily pro-ration + first-month-discount logic produce the expected independent CIP charges. **No CIP detection, no allocation formula, no `mst_alloc_reference_prices` CIP rows.** |
| 4 | **Gate 2** | Lead + Dev | Design & tasks approval | Lead reviews with Dev (Cristoff) — confirm the master-price-record + pro-ration-verification scope (no allocation engine for CIP, per REF-CIP-05). |
| 5 | **Execute** | Dev (Cristoff) | Add Coaching Intensive `price_flag=3` master price record + verify pro-ration/discount produces the expected separate CIP charges (residual-value, REF-CIP-05) | ~1–2 days |
| 6 | **Gate 3** | Lead | Code review — CIP Integration PRs | PR approved before merge. |
| 7 | **Verify** | Lead | ASCI dev testing on DEV04 | ~1–2 days |

---

### Phase 4: Post-Release — W12+ (Nov 16+)

| Step | What | Priority |
|---|---|---|
| 16 | Reversal (record_kind = 2) | Ships after first prod run — not on critical path |
| 17 | Metabase saved query for Accounting (allocation breakdown) | Post-deployment |

---

## Development Gantt

```
                          Aug    Sep         Oct              Nov         Dec
                          24     |           |                |           17
Upstream:                 ║══════════════════════════════════════════════║
  CAP project             ║━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━║→ Prod late Nov
  CIP project             ║━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━║→ Prod late Nov

Dev Team:                 ║══════════════════════════════════════════════║
  ASCM Refactor           ║■■■■┓                                        ║
  ZPR (Cristoff, DEVOPS)       ┃  ┣■■┓ → release before Oct 1            ║
  Spec Prep (Lead)             ┣■┓                                      ║
  QA Verification              ┣■┓                                      ║
  Foundation                     ┣━━━━━━━━━━━━━━━━┓                     ║
  ASCA CAP Integration                            ┣━━━━━━━━━━━━━━━━┓    ║
  ASCI CIP Integration                                              ┣━━━┓║
  QA (CAP scenarios)                          ┣━━━━━━━━━━━━━━━━━━━━━━━━━║
  QA (CIP scenarios)                                            ┣━━━━━━━║
  Regression + Sign-off                                              ┣━━║
                                                                     Dec 17
```

> **Actuals overlay (as of 2026-10-05 — planned baseline above is unchanged):**
> - **ASCM Refactor + ZPR** → ✅ shipped to production together **2026-09-28** (met the pre-Oct-1 deadline).
> - **ZPR daily-table cleanup + September FINAL** → ✅ complete. Cleanup 2026-09-30 (Yijun-san). PRE verified 10/01. FINAL crashed 10/02 (Zipan path bug) → fixed by DEVOPS-6274 + DEVOPS-6284 → re-run completed.
> - **Foundation (Spec 01)** → ✅ code complete. ASCA-16 (ls-db) + ASCA-17 (accounting) merged to ASCA-master. G3 review done — one fix pending (ASCA-34, Cristoff). ~1.5–2 wks behind baseline, absorbed by W12–W15 buffer.
> - **Steering files (ASCA-10)** → ✅ updated + PR sent 2026-10-05.
> - **ASCA Spec 02** → at G1. 4 open items; Spec 02 G1 DSM today (2026-10-05, Kuroda-san back). Design/tasks start once G1 resolves.
>
> **Update 2026-10-12 (W7):**
> - **Spec 02 G1 resolved** — **02a, 02b, 02d signed off** by Kuroda-san (2026-10-05); **02c** approved pending a 2nd review of the latest edits (sent 2026-10-09, awaiting reply).
> - **02a (CAP Core Injection) now design-complete (G2).** `requirements.md` committed on `feature/ASCA/ASCA-38-spec-2a-requirements` (ASCA-38, pushed); `design.md` generated + committed on `feature/ASCA/ASCA-39-spec-2a-architecture` (ASCA-39, 2026-10-12). Design validated against the authoritative technical design §8/§9 — aligned with current REF-CAP-12/13 decisions.
> - **02a design surfaced three 02a→Spec 01 dependencies (open, need sign-off before 02a tasks):** (1) `COMPLETED_WITH_ERRORS` run status + `RunLifecycleService::finalizeWithErrors()`; (2) `log_alloc_bundle_outcomes` table — the **same** table already tracked as the 02c-driven Spec 01 CR (`ASCA-PROPOSAL-20261008`), now needed by 02a too; (3) reference-price `effective_from` → **2026-12-01** in the CAP seeder (2027-01-01 would leave the first close, `target_ym = 2026-12`, with no resolvable price). These make 02a larger than the original "thin call" framing — all three follow from the per-bundle failure-isolation decision (REF-CAP-13 #2). **Next:** confirm the three with PM/engineering, then generate 02a `tasks.md` (run manually).
> - **Spec 01 G3** still open on **ASCA-34** (`v_alloc_prorations_active` fix, Cristoff — committed, not yet merged).

### Detailed Dev Gantt (Week by Week)

**Spec Overview:**

| Spec | Full Name | What it delivers |
|---|---|---|
| **ASCA Spec 01** | Foundation | New DB tables (`log_alloc_*`, `mst_alloc_*`), Eloquent models, plan detection enums, allocation engine (formula + idempotency), run lifecycle service, reference price seeder, test data seeder |
| **ASCA Spec 02** | CAP Integration — **split into 4 sub-specs (02a–02d)**, confirmed 2026-09-23 | Injection into `CommonUtil::createDailyRateCalculation()` (overwrite N→P), CAP bundle detection (plans 1016–1027), AllocationDetail CSV for Accounting, `allocateForCharge()` in DataCorrectionLogic, refund allocation — delivered as four independently shippable sub-specs (see the split table below). 02d (DataCorrection) was dropped at G1 then **retained by Lead decision 2026-10-01** (DEVOPS-6415-style drift risk), re-confirm with Kuroda-san. |
| ↳ **Spec 02a** | CAP Core Injection | Inject `RevenueAllocationService::allocate()` into `CommonUtil::createDailyRateCalculation()` (step [b] between existing [a]/[c], try/catch failure isolation) + CAP bundle detection wiring (plans 1016–1027). The spine the other three build on. |
| ↳ **Spec 02b** | Refund Allocation | Negative-N handling through the same pipeline (REF-CAP-09): true floor toward −∞, execution-month lump (not spread back), overlap/cooling-off/tax-exemption/shareholder scenarios, ¥19,800 coaching cap, atomic Coaching+App write. CAP-only. |
| ↳ **Spec 02c** | AllocationDetail CSV | `allocationDetailFile` config in `config/const.php` + `RevenueAllocationCsvService::createAllocationDetailFile()`; one file added to `$fileNameList` via the extracted `ArchiverService`/`MailerService` (reporting only). |
| ↳ **Spec 02d** | DataCorrection Integration | `allocateForCharge()` call in `DataCorrectionLogic::createDailyRateCalculation()` after the addDaily INSERT (scoped single-charge allocation). **Dropped at G1 → retained by Lead decision 2026-10-01** (DEVOPS-6415-style drift risk), re-confirm with Kuroda-san. |
| **ASCI Spec 01** | CIP Integration (residual-value pricing — REF-CIP-05) | **No allocation engine for CIP.** Add the Coaching Intensive booking record (`product_id 10025`, `price_flag=3`, ¥71,920 tax-incl / 65,382 tax-excl = CIP Solo 75,900 − App 3,980) to `mst_new_price_listing`; CIP then books separate already-priced charges (Lesson at its own price, App ¥3,980, Coaching Intensive ¥71,920) through existing daily pro-ration. No bundle detection, no split formula, no `mst_alloc_reference_prices`/run/anchor for CIP. Verify pro-ration + first-month discount produce the expected independent charges. |

> ✅ **Spec sizing note (ASCA Spec 02 split — CONFIRMED 2026-09-23; 4 sub-specs):**
>
> Per spec-driven development standards, each spec targets 5–15 tasks and a design document of 1–3 pages, and follows one-feature/one-spec/one-PR. ASCA Spec 02 covers **4 distinct concerns (injection, refund, CSV, DataCorrection)** across four flat sub-specs, matching the Spec 01 folder precedent (`asca-spec-01-foundation`):
> - **Spec 02a — CAP Core Injection** (`asca-spec-02a-cap-core-injection`): `CommonUtil` overwrite + CAP detection. The prerequisite spine.
> - **Spec 02b — Refund Allocation** (`asca-spec-02b-refund-allocation`): negative-N via REF-CAP-09 (true floor, execution-month lump, cap). CAP-only.
> - **Spec 02c — AllocationDetail CSV** (`asca-spec-02c-allocation-detail-csv`): reporting layer via `ArchiverService`/`MailerService`.
> - **Spec 02d — DataCorrection Integration** (`asca-spec-02d-datacorrection-integration`): `allocateForCharge()` in `DataCorrectionLogic`. **Dropped at G1 (REF-CAP-12 §0) → retained by Lead decision 2026-10-01** (DEVOPS-6415-style drift risk — keep the correction path in step with `CommonUtil`), re-confirm with Kuroda-san.
>
> **Authoring/label order = 02a → 02b → 02c → 02d.** Refund (02b) is authored second — right after the core-injection spine — to front-load its risk-carrying G1 sign-off (REF-CAP-09 is dense and still has open items, e.g. the shareholder cap). 02c/02d are thin and stable. **Implementation order in the Gantt is unchanged** (injection W6, CSV + DataCorrection W7, refund W8) — the split changes only the number of G1 sign-offs Kuroda-san receives, not the W6–W9 time box.
>
> **Dependencies:** 02a is the prerequisite for 02b/02c/02d. All depend on (1) **Spec 01 merged** (engine + tables) and (2) the **DEVOPS updates** (6415 + 6596) present in the ASCA base — 02c touches `ArchiverService`/`MailerService`, 02d touches the refactored `DataCorrectionLogic`. ✅ 6415/6596 released to prod 2026-09-28 and merged `main` → `feature/ASCA/ASCA-master` 2026-10-01, so the refactored files are now present in the ASCA base for design/tasks.
>
> **G1 feedback (2026-09-28, REF-CAP-12) — pending resolution before sign-off:** 02b CAP refund→bundle pairing (**blocker**: link via `log_refund_history`, 1+1 interaction, where negative P_app is written, R-12 no-netting, tests for same-month + later-month); 02a mid-run failure-state (#2) + re-run vs V-7 (#3); 02c linking columns (`charge_id` + bundle/group id + row-kind, #4). **CIP refunds ARE split** by a fixed per-type rule (REF-CIP-06) — home (extend 02b / new sub-spec / ASCI) **on hold** pending Kuroda-san's CIP refund-type-identification answer.
>
> **ASCI Spec 01** is no longer an allocation-engine change at all (REF-CIP-05): it is a master-price-record addition (`product_id 10025`, `price_flag=3`, ¥71,920) plus verification that existing daily pro-ration produces the expected independent CIP charges. Likely a single small spec.

| Category | Owner | Task | W0 (Aug 24) | W1 (Aug 31)🔴 | W2 (Sep 7) | W3 (Sep 14) | W4 (Sep 21) | W5 (Sep 28) | W6 (Oct 5) | W7 (Oct 12) | W8 (Oct 19) | W9 (Oct 26) | W10 (Nov 2)🔴 | W11 (Nov 9) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **ASCM Refactor** | Lead | Fix DataCorrectionLogic drift | ■ | | | | | | | | | | | |
| **ASCM Refactor** | Lead | Extract ArchiverService + MailerService (from 3 files) | ■ | | | | | | | | | | | |
| **ASCM Refactor** | Lead | Unit test extracted services | ■ | | | | | | | | | | | |
| **ASCM Regression** | Lead | Smoke test Pre + Final + Correction on DEV04 | ■ | | | | | | | | | | | |
| **ASCM Regression** | QA Team | Manual verification: compare reports | | ■ | | | | | | | | | | |
| ══ **GATE** ══ | QA Team | **ASCM Regression gate pass** | | ■ | | | | | | | | | | |
| **ZPR** (DEVOPS) | Cristoff | Add product 38 to Zipan enum + test; deploy DEV04 + run commands | | | ■ | | | | | | | | | |
| **ZPR** (DEVOPS) | QA Team | ZPR QA + UAT (reports) — ★ release before Oct 1 (PRE batch) | | | | ■ | | | | | | | | |
| **Spec Prep** | Lead | Create steering files for `accounting_related_system_for_freee` | | ■ | | | | | | | | | | |
| **Spec Prep** | Lead | ASCA Spec 01 (Foundation): requirements.md | | ■ | | | | | | | | | | |
| ══ **GATE 1** ══ | PM | **Requirements sign-off — Foundation scope, formula, reference prices** | | ■ | | | | | | | | | | |
| **Spec Prep** | Lead | ASCA Spec 01 (Foundation): design.md + tasks.md | | | ■ | | | | | | | | | |
| ══ **GATE 2** ══ | Lead + Dev | **Design & tasks approval — Foundation architecture + task list** | | | ■ | | | | | | | | | |
| **Foundation** | Dev 1 | DB migrations (11 tables + 1 view) + structure tests | | | ■ | ■ | | | | | | | | |
| **Foundation** | Lead | Models / enums / run lifecycle service | | | | ■ | | | | | | | | |
| **Foundation** | Lead | Reference-price master + price resolution + seeder | | | | | ■ | | | | | | | |
| **Foundation** | Dev 1 | Allocation engine + ΣN computation + validations | | | | | ■ | ■ | | | | | | |
| **Foundation** | Lead | Test data seeder (mock CAP/CIP charges) | | | | | | ■ | | | | | | |
| ══ **GATE 3** ══ | Lead | **Code review — Foundation PRs (DB + models + engine)** | | | | | | ■ | | | | | | |
| **Spec Prep** | Lead | ASCA Spec 02 (CAP Integration): requirements.md → design.md → tasks.md | | | | | | ■ | | | | | | |
| ══ **GATE 1** ══ | PM | **Requirements sign-off — CAP injection scope, CSV format, refund handling** | | | | | | ■ | | | | | | |
| ══ **GATE 2** ══ | Lead + Dev | **Design & tasks approval — CAP integration task list** | | | | | | ■ | | | | | | |
| **ASCA Integration** | Lead | Injection into CommonUtil (Option 1 Overwrite) | | | | | | | ■ | | | | | |
| **ASCA Integration** | Dev 1 | CAP Detection Strategy + bundle generation | | | | | | | ■ | | | | | |
| **ASCA Integration** | Lead | AllocationDetail CSV generation + config | | | | | | | | ■ | | | | |
| **ASCA Integration** | Dev 1 | DataCorrectionLogic: add `allocateForCharge()` | | | | | | | | ■ | | | | |
| **ASCA Integration** | Lead + Dev 1 | Refund allocation (record_kind = 1) | | | | | | | | | ■ | | | |
| ══ **GATE 3** ══ | Lead | **Code review — CAP Integration PRs (injection + CSV + refund)** | | | | | | | | | ■ | | | |
| **ASCA Integration** | Lead + Dev 1 | ASCA dev testing on DEV04 (full pipeline) | | | | | | | | | | ■ | | |
| **Spec Prep** | Lead | ASCI Spec 01 (CIP Integration): requirements.md → design.md → tasks.md | | | | | | | | | | ■ | | |
| ══ **GATE 1** ══ | PM | **Requirements sign-off — CIP plans 1028–1032, product 10025, L_coaching (O-5) + split arity (O-8)** | | | | | | | | | | ■ | | |
| ══ **GATE 2** ══ | Lead + Dev | **Design & tasks approval — CIP detection strategy + config** | | | | | | | | | | ■ | | |
| **ASCI Integration** | Dev 2 | CIP Detection Strategy + reference prices | | | | | | | | | | | ■ | ■ |
| ══ **GATE 3** ══ | Lead | **Code review — CIP Integration PRs (detection + config)** | | | | | | | | | | | | ■ |
| **ASCI Integration** | Lead | ASCI dev testing on DEV04 | | | | | | | | | | | | ■ |

🔴 = week with PH holiday (1 lost workday): W1 = National Heroes Day (Aug 31), W10 = All Souls' Day (Nov 2)

**Gate legend:**
- **GATE 1** = PM requirements sign-off (Kuroda-san approves scope before design begins)
- **GATE 2** = Lead + Dev design/tasks approval (architecture confirmed, Dev understands scope before coding)
- **GATE 3** = Lead code review (PR approved before merge)
- **Regression gate** = QA confirms no regression from refactor (blocks Foundation start)

---

## QA Gantt

| Category | Owner | Task | W1 (Aug 31) | W2 (Sep 7) | W3 (Sep 14) | W4 (Sep 21) | W5 (Sep 28) | W6 (Oct 5) | W7 (Oct 12) | W8 (Oct 19) | W9 (Oct 26) | W10 (Nov 2)🔴 | W11 (Nov 9) | W12 (Nov 16) | W13 (Nov 23) | W14 (Nov 30)🔴 | W15 (Dec 7)🔴 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| QA | QA Team | ASCM Refactor: Manual report verification | ■ | | | | | | | | | | | | | | |
| QA | QA Team | **ZPR: report verification + UAT (Zipan 20L)** — ★ before Oct 1 | | | ■ | | | | | | | | | | | | |
| QA | QA Team | Test planning + strategy | | ■ | ■ | | | | | | | | | | | | |
| QA | QA Team | Test case creation + data prep (CAP + CIP) | | | ■ | ■ | ■ | | | | | | | | | | |
| QA | Miko | Test execution: ASCA CAP scenarios (10 cases) | | | | | | | ■ | ■ | ■ | ■ | | | | | |
| QA | Glenn | Test execution: ASCI CIP scenarios (11 cases) | | | | | | | | | | | ■ | ■ | | | |
| QA | QA Team | Integration testing (cross-project, failure isolation) | | | | | | | | | | | | | ■ | ■ | |
| QA | QA Team | Regression testing | | | | | | | | | | | | | | | ■ |
| QA | Dev + QA | Bug fix / retest (ongoing) | | | | | | ■ | ■ | ■ | ■ | ■ | ■ | ■ | ■ | ■ | |
| QA | QA Team | Release sign-off | | | | | | | | | | | | | | | ■ |

🔴 = week with PH holiday: W10 = All Souls' Day (Nov 2), W14 = Bonifacio Day (Nov 30), W15 = Immaculate Conception (Dec 8)

**QA total:** W1–W15 (~15 weeks including planning). Active testing: W7–W15. Buffer absorbed into QA schedule.

---

## Calendar Mapping

**Start date:** Aug 24, 2026 (Monday) — per Kuroda-san's ASAP directive.  
**Work schedule:** Mon–Fri only. No weekends. PH holidays skipped.  
**Total available workdays to deadline:** 80 days (Aug 24 – Dec 17)  
**Project needs:** ~55 workdays (11 weeks × 5 days) — leaves ~25 workdays (~5 weeks) buffer.

### PH Holidays in Project Period (Workdays Lost)

| Date | Day | Holiday | Impact |
|---|---|---|---|
| Aug 31 | Mon | National Heroes Day | W1 reduced to 4 days |
| Nov 2 | Mon | All Souls' Day | W10 reduced to 4 days |
| Nov 30 | Mon | Bonifacio Day | W14 reduced to 4 days |
| Dec 8 | Tue | Feast of the Immaculate Conception | W15 reduced to 4 days |

### Week-by-Week Calendar (Actual Dates)

> **Status column** added 2026-09-08 to track planned vs actual (see the Status/Actuals section at the top). ✅ done · 🔄 in progress · ⚠️ slipped/at risk · (blank) not yet reached.

| Week | Dates | Workdays | Phase (planned) | Status (2026-09-08) |
|---|---|---|---|---|
| **W0** | Aug 24–28 | 5 | ASCM Refactor (DEVOPS-6415) | ✅ Done |
| **W1** | Aug 31–Sep 5 | 4 | QA verification + Lead: steering files + spec session | ✅ Steering done · investigations done · 🔴 Aug 31 holiday |
| **W2** | Sep 7–11 | 5 | Foundation: migrations + structure tests | ⚠️ Slipped ~1.5–2 wks vs baseline. **Update 09-23: Foundation now IN EXECUTION** (G1+G2 passed; Throy-san + Cristoff-san coding both repos, awaiting PRs). **ZPR dev (Cristoff) Sep 9–11.** |
| **W3** | Sep 14–18 | 5 | Foundation: models, enums, run lifecycle | ⚠️ Behind baseline. **ZPR QA+UAT Sep 14–18.** |
| **W4** | Sep 21–25 | 5 | Foundation: reference prices, engine | ZPR buffer → ★ release before Oct 1 |
| **W5** | Sep 28–Oct 2 | 5 | Foundation complete → CAP Integration starts | ⚠️ Behind baseline by ~1.5–2 wks. Update 09-23: Foundation in execution (coding both repos, awaiting PRs → G3). Deadline still achievable with buffer; ASCI scope reduced by REF-CIP-05 |
| **W6** | Oct 5–9 | 5 | ASCA: injection + detection | |
| **W7** | Oct 12–16 | 5 | ASCA: CSV, DataCorrection allocateForCharge | |
| **W8** | Oct 19–23 | 5 | ASCA: refund allocation | |
| **W9** | Oct 26–30 | 5 | ASCA dev testing (DEV04) + ASCI starts | |
| **W10** | Nov 2–6 | 4 | ASCI CIP integration | 🔴 Nov 2 = All Souls' Day (Mon off) |
| **W11** | Nov 9–13 | 5 | ASCI dev testing + QA CAP scenarios | Dev complete |
| — | — | — | **--- Buffer zone starts below ---** | |
| **W12** | Nov 16–20 | 5 | QA: CAP + CIP scenario testing | Buffer / QA |
| **W13** | Nov 23–27 | 5 | QA: Integration testing | Buffer / QA |
| **W14** | Nov 30–Dec 4 | 4 | QA: Regression | 🔴 Nov 30 = Bonifacio Day (Mon off) |
| **W15** | Dec 7–11 | 4 | QA: Final regression + sign-off | 🔴 Dec 8 = Immaculate Conception (Tue off) |
| **W16** | Dec 14–17 | 4 | **Production release** | Deadline week (Mon–Thu) |

### Key Observations

- **Dev complete by W11 (Nov 13)** — 5 full weeks before the Dec 17 deadline
- **QA has W6–W15** (~10 weeks overlapping with dev + buffer) for test planning, execution, and regression
- **Buffer is generous:** W12–W15 (4 weeks) available for QA overflow, bug fixes, and surprises
- **Holiday impact is minimal:** 4 lost workdays spread across the project. Only W1 (Refactor week) and W10 (CIP) are affected during dev. The remaining 2 holidays hit buffer/QA weeks.
- **Worst case:** Even if dev slips 2 weeks, QA still has W13–W15 (3 weeks) for testing before deadline

### Comparison to Previous Scenarios

| Start | Dev Complete | Buffer to Deadline | Verdict |
|---|---|---|---|
| **Aug 24 (actual)** | **~Nov 13** | **~5 weeks** | ✅ Very comfortable |
| Sep 15 (old recommendation) | ~Dec 5 | ~1 week | Adequate |
| Oct 1 (latest acceptable) | ~Dec 15 | 2 days | ⚠️ No room for error |

---

## Milestones

| Milestone | Week | Date | Notes | Status (2026-09-08) |
|---|---|---|---|---|
| **Project starts** | **W0** | **Aug 24** | ASCM Refactor begins | ✅ |
| ASCM Refactor complete | W0 | Aug 28 | No blockers | ✅ |
| ASCM QA verification passes | W1 | Sep 5 | Gate to Foundation (1 day lost to holiday) | ✅ |
| **ASCM Refactor + ZPR released (combined)** | — | **2026-09-28** | ★ Met the pre-Oct-1 deadline (Oct 1 PRE batch). 6415 + 6596 shipped together (stacked + co-tested on DEV04). Cristoff/Lead, DEVOPS. | ✅ **Deployed to production 2026-09-28** (dev + QA + UAT all passed) |
| ASCA Spec 01 requirements sign-off (G1) | W1–W2 | (baseline Sep 5) | Foundation requirements approved by Kuroda-san | ✅ Passed (REF-CAP-11, 2026-09-10) |
| ASC Shared Foundation complete | W5 | Oct 2 | All tables + engine ready | 🔄 In execution (09-23: coding both repos, awaiting PRs → G3) |
| ASCA CAP dev complete | W9 | Oct 30 | Full pipeline tested on seeded data |
| ASCI CIP dev complete | W11 | Nov 13 | CIP tested on seeded data |
| QA active testing begins | W6 | Oct 5 | CAP scenarios (parallel with dev) |
| Upstream CAP/CIP go to prod | — | Late Nov / early Dec | Real charges start flowing |
| QA sign-off | W15 | Dec 12 | All regression passing |
| **ASC production release** | **W16** | **Dec 14–17** | **Ready for deadline** | ✅ **Released 2026-12-21** (LDRM-3031; with the ASCI-29…33 fix) |
| **Deadline** | — | **Dec 17** | |
| First real batch run | — | Jan 1, 2027 | On real upstream charges |

---

## Parallel Development Model

**What's parallel:**
- QA starts planning/prepping while Foundation is being built
- QA tests CAP scenarios while CIP integration is being built
- Upstream CAP/CIP teams develop independently from our ASC work

**What's sequential (dependencies):**
- ASCM Refactor → Regression gate → ASC Shared Foundation
- Foundation must finish before CAP Integration (needs tables + models + engine)
- ASCA CAP must be proven before ASCI CIP starts (CIP reuses the framework)
- Final Regression → after all dev complete

**Critical path:**
```
ASCM Refactor → Regression gate + Spec Prep (parallel) → Foundation → ASCA CAP Integration → ASCI CIP → QA → Regression → Buffer → Dec 17
```

---

## Sign-Off Gates (Schedule View)

Each phase runs through 3 mandatory gates. Full gate definitions, JIRA structure, branch strategy, and roles live in the **development workflow doc** — this section shows only *when* each gate falls in the schedule.

**→ Full workflow: `projects/asca/documentation/asca-development-workflow.md`**

| Gate | Who Approves | What's Approved |
|---|---|---|
| **G1** | PM (Kuroda-san) | Requirements — scope, formula, reference prices, plan detection |
| **G2** | Lead + Dev | Design & tasks — architecture sound, task list executable |
| **G3** | Lead | Code review — correct, follows standards, no regressions |

### Gate Timing (Mapped to Weeks)

```
W1:  ┣━━━━ Steering + Spec 01 requirements → ══ G1: PM Sign-Off ══
W2:  ┣━━━━ Spec 01 design + tasks (after G1) → ══ G2: Lead + Dev Review ══
W2:  ┣━━━━ Task execution begins (after G2)
W5:  ┣━━━━ All Spec 01 PRs → ══ G3: Code Review ══ → Foundation complete
W6:  ┣━━━━ Spec 02 sub-specs (02a→02b→02c→02d) each: requirements → ══ G1 ══ → design → ══ G2 ══ → execution
W9:  ┣━━━━ All Spec 02 PRs → ══ G3 ══ → CAP Integration complete
W10: ┣━━━━ ASCI Spec 01 requirements → ══ G1 ══ → design → ══ G2 ══ → execution
W11: ┣━━━━ All ASCI PRs → ══ G3 ══ → CIP Integration complete → Dev done
```

**Gate failure impact:** G1 rejection = 1–2 days slip. G2 = 0.5–1 day. G3 = 0.5 day per round. All absorbed by the W12–W15 buffer.

---

### Upstream Independence

ASC is NOT blocked by upstream timelines:

| What ASC needs from upstream | Status |
|---|---|
| Plan IDs for CAP/CIP | ✅ Confirmed (CAP: 1016–1027, CIP: 1028–1032) |
| Reference prices (L values) | ✅ Confirmed |
| Upstream DB schema | ✅ Not needed — reads existing `trn_charge` |
| Actual charges in DEV04 | Self-seeded (test data seeder in Foundation) |
| Upstream in production | Not needed until first batch run (Jan 1, 2027) |

---

## Blockers & Open Items

| ID | Item | Owner | Status | Blocks |
|---|---|---|---|---|
| **O-3** | **Table prefix** | **Engineering** | **✅ Resolved (2026-08-17)** — `log_alloc_*` for batch-generated, `mst_alloc_*` for reference prices. Approved by Kuroda-san. | — |
| O-1 | CAP App product_id | CAP team | ✅ Resolved — was 10021; changed to **10022** on 2026-08-19 (see O-7) | — |
| O-2 | Asymmetric discount (CIP RA-04) | Accounting | Low risk — if rejected, proration_basis returns | — |
| O-4 | B2B App reversal logic | Accounting + CAP | Post-release (Phase 4) | — |
| O-5 | CIP coaching reference price | Accounting | ✅ **MOOT for allocation (REF-CIP-05, 2026-09-17)** — CIP uses no allocation weight. Instead a real Coaching Intensive charge price ¥71,920 tax-incl (65,382 tax-excl / tier2 32,691) is added as `product_id 10025` `price_flag=3` in `mst_new_price_listing` via **CIP-179** (Jefferson; QA Passed 2026-10-12 — verified in Jira). ⚠️ The old 66,500 `price_flag=2` row is **removed by CIP-179** (its ACs delete the 10025 flag-2 rows 66,500/33,250) — not "retained." REF-CIP-09 W-2 said it "stays"; the ticket removes it — **open item to confirm with Kuroda-san** (does not affect CIP, which uses flag-3). | ASCI (CIP-179 verifies; no ASCI seeder) |
| O-6 | Allocation breakdown for Accounting | Accounting | ✅ Resolved — CSV in zip + Metabase (2026-08-17) | — |
| O-7 | Product ID changes | Business (Go-san) | ✅ **Confirmed FINAL (2026-08-19)** — CAP App `10021→10022`, CIP Coaching Intensive `10022→10025`. | Detection + seeder + Freee mapping |
| O-8 | CIP split arity | Accounting (Kuroda-san) | ✅ **MOOT (REF-CIP-05, 2026-09-17)** — CIP no longer uses proportional allocation at all (residual-value pricing: separate already-priced charges + existing pro-ration). Neither 2-way nor 3-way applies to CIP. | ASCI (no engine) |
| O-9 | `project_code` → `bundle_type` rename+retype | Kuroda-san | ✅ **Confirmed (2026-09-02)** — TINYINT enum (1=CAP, 2=CIP). | Migrations |
| O-10 | New product_type conflict | CAP/CIP teams (Kuroda-san) | ✅ **Resolved (Round-3, REF-CAP-11, 2026-09-10)** — Coaching `10005=9`, `10015=9`; App `10022=100` (same as existing App 10012); CIP `10025=9` (ASCI). ASC reads `product_type` from `mst_product` at runtime and validates the exact expected value per product (V-6). | — |
| R-16 | CIP 3-way allocation | Accounting (Kuroda-san) | ✅ **SUPERSEDED (REF-CIP-05, 2026-09-17)** — 3-way split withdrawn; CIP books three independently-priced charges (Lesson / App / Coaching Intensive ¥71,920) through existing pro-ration, no split. Shrinks ASCI. | ASCI (no engine) |
| Refund | Refund allocation requirements | Accounting (Kuroda-san) | ✅ **Delivered (REF-CAP-09, 2026-09-08)** — same pipeline for +/−, true floor toward −∞, execution-month lump. Unblocks ASCA Spec 02 refund requirements. | ASCA Spec 02 (refund) |
| G1-02 | Spec 02 G1 review outcome | PM (Kuroda-san) + SDM (Patrick-san) | ⏳ **Returned 2026-09-28 (REF-CAP-12).** 02d dropped (DataCorrection fix batch outdated) → **retained by Lead decision 2026-10-01** (DEVOPS-6415-style drift risk), re-confirm with Kuroda-san → Spec 02 stays 02a–02d. 4 items to resolve: **02b CAP refund→bundle pairing (blocker)** — link via `log_refund_history`, 1+1 interaction, where negative P_app is written (open decision), R-12 no-netting, tests (i)+(ii); **02a** #2 mid-run failure-state + #3 re-run vs V-7; **02c** #4 `charge_id` + bundle/group id + row-kind. | ASCA Spec 02 G1 sign-off |
| CIP-Refund | CIP refund split (fixed rule) | Accounting (Kuroda-san) | ⏳ **REF-CIP-06 (2026-09-28):** CIP refunds ARE split by a fixed per-type rule (cooling-off App −3,582 / Coaching −64,728; tax-exemption App −362 / Coaching −6,538; shareholder Coaching-only, ¥19,800 cap). Refund-type identification is **open** (Kuroda-san confirming). Home (extend 02b / new sub-spec / ASCI) **on hold**. | ASCI / Spec 02b scope decision |

**Blockers for ASCA Foundation:** cleared — Foundation is project-agnostic; unaffected by CIP price, refund, or O-10. Can start now.
**Blockers for ASCA Spec 02:** refund requirements now delivered (REF-CAP-09) — unblocked.
**Blockers for ASCI:** none of the old allocation-weight blockers apply — **REF-CIP-05 (2026-09-17) drops the allocation engine for CIP entirely** (residual-value pricing). ASCI shrinks to: add the Coaching Intensive `price_flag=3` master record (¥71,920 tax-incl) + verify existing pro-ration/discount produces the expected independent charges. O-10 product_type resolved (10005/10015=9, 10022=100, 10025=9).

**ZPR (DEVOPS):** no blockers — 1-file enum add. Hard date: release before Oct 1 (PRE batch).

---

## Risk Assessment

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Existing ASC commands break | LOW | HIGH | try/catch isolation, ~25 lines added. Failure = today's behavior. |
| Allocation can't run independently | LOW | LOW | Thin debug command: `php artisan asc:allocation-debug {exeDate}` (~15 lines) |
| QA finds edge cases late | MEDIUM | MEDIUM | Buffer week. Property-based tests catch invariant violations early. |
| CIP reference prices change | LOW | LOW | Effective-dated config in `mst_alloc_reference_prices`. No code change needed. |
| Product ids changed (O-7, done) | — | LOW | App 10021→10022, CIP coaching 10022→10025 (2026-08-19, final). Detection whereIn + seeder + Freee mapping use new ids. |
| Upstream delays (CAP/CIP not in prod by late Nov) | LOW | ZERO | ASC uses seeded test data. Real validation happens Jan 1. |

---

## Key Dates (History + Future)

| Date | Event |
|---|---|
| 2026/08/07 | ASCH canceled |
| 2026/08/10 | DB design received from Kuroda-san |
| 2026/08/11 | Scenario D proposed |
| 2026/08/12 | CAP pricing + plan_ids confirmed (REF-CAP-05/06/08) |
| 2026/08/13 | CIP project spec received — new product 10022, plans 1028–1032 |
| 2026/08/14 | Option 1 (Overwrite) proposed. Idempotency design (ΣN). |
| 2026/08/17 | O-3/O-5/O-6 resolved. JIRA projects created. Bundle grouping (order_no). |
| 2026/08/20 | Timeline consolidated. Kuroda-san directive: start ASAP. |
| **2026/08/24** | **W0 — ASCM Refactor starts (DEVOPS-6415)** |
| 2026/08/28 | O-8 resolved (2-way) — later reversed by R-16 |
| 2026/08/31 | 🔴 National Heroes Day (W1 loses 1 day) |
| ~2026/09/05 | ASCM QA verification passes; steering files done |
| 2026/09/02 | O-9 confirmed (`bundle_type` TINYINT) |
| 2026/09/07 | JIRA + Atlassian MCP live; ASCA-9 (Scaffolding) + ASCA-10 (steering) created |
| 2026/09/08 | CAP data (Terry) + CIP data (Jefferson) received & verified. **REF-CAP-09 refund requirements + R-16 (CIP 3-way) from Kuroda-san.** O-10 product_type conflict surfaced. ZPR (Zipan Price Revision) accounting change identified. |
| 2026/09/09 | ASCA Foundation epic + stories created (ASCA-13…20, `[Spec 01] —` prefix). ZPR ticket **DEVOPS-6596** created. |
| **2026/09/09–11** | **ZPR dev + DEV04 (Cristoff, DEVOPS-6596)** |
| **2026/09/14–18** | **ZPR QA + UAT** |
| 2026/09/10 | Spec 01 G1 passed (REF-CAP-11, Round 3) |
| 2026/09/23 | Foundation in EXECUTION (both repos coding, awaiting PRs → G3). ASCA Spec 02 split confirmed into 4 sub-specs (02a–02d). DEVOPS 6415/6596 recorded as on `deployment/dev04`, not yet in `main`/`ASCA-master`. Superseded docs archived to root `archive/`. |
| 2026/09/25 | All 4 Spec 02 sub-spec `requirements.md` drafted in `projects/asca/specs/` (02a–02d) + `specs/README.md` index. |
| 2026/09/28 | Spec 02 requirements submitted to Kuroda-san for G1 review. JIRA plan: 4 separate epics (one per sub-spec), tickets to be drafted (not yet created). |
| **2026/09/28** | **✅ ASCM Refactor (DEVOPS-6415) + ZPR (DEVOPS-6596) deployed to production together** — met the pre-Oct-1 (Oct 1 PRE batch) deadline. |
| **2026/09/28** | **G1 review returned on Spec 02** (Kuroda-san + Patrick-san, REF-CAP-12 + REF-CIP-06): **02d dropped** (DataCorrection fix batch outdated); 4 items to resolve (02b refund-pairing blocker; 02a failure-state + re-run/V-7; 02c linking columns); CIP-refund split home on hold. |
| **2026/09/30** | **✅ ZPR daily-table cleanup executed** by Yijun-san (DevOps) — 8 stale `product_id=38` rows removed from the Zipan daily tables (delete-only), before the 10/01 PRE. Spec 02 doc-alignment sweep (02d drop → 3 sub-specs; CIP-refund on-hold status). |
| **2026/10/01** | **02d RETAINED by Lead decision** (reverses the REF-CAP-12 §0 drop; DEVOPS-6415-style drift risk, re-confirm w/ Kuroda-san) → Spec 02 back to 4 sub-specs. **DEVOPS 6415/6596 merged `main` → `feature/ASCA/ASCA-master`.** DEV04 QA-prep tickets ASCA-30–33 created under ASCA-9. |
| 2026/10/01 | ✅ ZPR **PRE batch ran**; Noel verified (Metabase) `product_id=38` now in the monthly-rate table, not daily. |
| ✅ **2026/10/02** | **September FINAL resolved** — initially crashed (Zipan product-type resolution null in `ZipanUtil.php`); fixed by DEVOPS-6274 (Harvey-san) + DEVOPS-6284 (Yijun-san), deployed alongside 6415/6596. DevOps re-ran; both monthly + send-journal commands completed. Investigation: `projects/ascm/technical-notes/investigation/20261002-sendjournals-othersales-product-type-null/`. |
| ✅ **2026/10/02** | **Spec 01 G3 review completed** — ASCA-16 (ls-db) + ASCA-17 (accounting) confirmed merged to ASCA-master. Repo 1 (engine): RECOMMEND PASS conditional. Repo 2 (schema): RECOMMEND CHANGES — `v_alloc_prorations_active` missing `run_type = Final` (Req 14.2). ASCA-34 raised for Cristoff (G3 fix). Report: `projects/asca/technical-notes/investigation/20261002-spec01-g3-code-review/REPORT-00-spec01-g3-code-review.md`. |
| ✅ **2026/10/05** | **Steering files updated** (ASCA-10) — aligned to REF-CIP-05 + REF-CAP-11. PR sent to `feature/ASCA/ASCA-master` (branch `feature/ASCA/ASCA-10-steering-files-update`). |
| ⏳ **2026/10/05** | **Spec 02 G1 DSM** — Kuroda-san back from sick leave. 4 items to resolve: 02b refund→bundle pairing (blocker), 02a failure-state + re-run/V-7, 02c linking columns, 02d retain re-confirmation. Requirements.md updates + G1 pass pending this DSM. |
| ~2026/10/02 | ASC Shared Foundation complete (✅ code done; G3 pending ASCA-34 merge) |
| ~2026/10/30 | ASCA CAP dev complete |
| ~2026/11/02 | 🔴 All Souls' Day (W10 loses 1 day) |
| ~2026/11/13 | ASCI CIP dev complete |
| Late Nov | Upstream CAP/CIP go to production |
| 2026/11/30 | 🔴 Bonifacio Day |
| 2026/12/08 | 🔴 Feast of Immaculate Conception |
| ~2026/12/12 | QA sign-off |
| **2026/12/17** | **Production deadline** (baseline; actual release 12/21) |
| ✅ **2026/12/21** | **ASCM / ASCA / ASCI released to production** (LDRM-3031): ls-db #1082 14:52 JST (13 migrations, batch 40) → ls-db `ReferencePriceSeeder` ~16:05 JST (3 rows) → accounting #346 16:15 JST. Includes the ASCI-29…33 fix and ASCA-94. |
| 2026/12/21 | **ASCI-29…33: no production DB fix** (Kuroda-san). Corrected May–Nov CSVs from a production dump on dev04 (fixed batch 202605 → 202611); dump requested after the release. |
| **2027/01/01** | **First batch run on the released code: Pre 06:00 JST** (prod crontab `pre.sh`); Final 1/5 18:00 (`send.sh`); Lead checks the Pre log on 1/4 |

---

## Current Status

> **Current status has moved to the [Status / Actuals (as of 2026-09-08)](#-status--actuals-as-of-2026-09-08) section at the top of this document.** The W0 snapshot below is retained as history.

**Historical snapshot — 2026-08-27 (W0, ASCM Refactor):**

| Item | Status (as of 2026-08-27) |
|---|---|
| DataCorrectionLogic drift fix | ✅ Complete — monthly plan skip + missing fields added |
| ArchiverService + MailerService extraction | ✅ Complete — all 3 Logic files refactored |
| Unit tests | ✅ Complete — ArchiverServiceTest + MailerServiceTest |
| Smoke test on DEV04 | ✅ Done (W0) |
| QA manual verification (W1) | ✅ Passed (W1) |

*(For live status — Foundation in execution (coding both repos, awaiting PRs → G3), ASCA Spec 02 = 4 sub-specs (02a–02d; 02d dropped at G1 then retained by Lead 2026-10-01, re-confirm w/ Kuroda-san), DEVOPS 6415/6596 deployed to prod 2026-09-28 + merged into ASCA-master 2026-10-01 + ZPR daily-table cleanup done 2026-09-30, ASCI scope reduced by REF-CIP-05 — see the Status/Actuals section at the top.)*

---

## Reference: Confirmed Data

> Aligned with `domain-knowledge/plans-and-products.md` (updated 2026-09-08). Where that doc and this differ, the domain-knowledge file is authoritative.

| Item | CAP | CIP |
|---|---|---|
| Plan IDs | 1016–1027 (12 plans) | 1028–1032 (5 plans) |
| Coaching product_id | 10005 (15min) / 10015 (30min) | **10025** (Intensive — changed from 10022 on 2026-08-19) |
| App product_id | **10022** (changed from 10021 on 2026-08-19) | **10022** (same as CAP) |
| product_type (new products) | ✅ **O-10 resolved (Round-3/REF-CAP-11, 2026-09-10)** — Coaching 10005/10015 = 9; App 10022 = 100 (same as existing App 10012); CIP 10025 = 9 (ASCI). ASC reads from `mst_product` at runtime; V-6 validates the exact value per product. |
| Bundle composition | 2 products (1016/1017) or 3–4 (1018–1027 add Lesson+FVP) | 2 products (1028) or 4 (1029–1032 add Lesson+FVP) |
| Split arity | 2-way (Coaching + App) — proportional allocation | **CIP: NO split (REF-CIP-05, 2026-09-17).** CIP books separate already-priced charges (App ¥3,980 + Coaching Intensive ¥71,920, plus Lesson for 1029–1032) through existing pro-ration. |
| Allocation weights (CAP only, tax-**excl**) | Coaching 18,000 (15min) / 36,000 (30min) : App 3,618 | **CIP uses no allocation weights** — real charge prices instead (App ¥3,980; Coaching Intensive ¥71,920 tax-incl / 65,382 tax-excl, `price_flag=3`). REF-CIP-05. |
| App charge in trn_charge | ¥0 (companion) | ¥0 (companion) |
| Date filter needed? | No (new plans) | No (new plans) |
| Upstream prod date | Late Nov / early Dec | Late Nov / early Dec |

> **🔴 Product ID change (2026-08-19, Go-san approved, FINAL):** CAP App `10021→10022`, CIP Coaching Intensive `10022→10025`. Note `10022` now = App (was CIP coaching).
> **✅ O-10 (resolved Round-3/REF-CAP-11, 2026-09-10):** product_types confirmed — Coaching 10005/10015 = 9, App 10022 = 100, CIP 10025 = 9. ASC reads `product_type` from `mst_product` at runtime and validates the exact expected value per product (V-6).
> **✅ R-16 (CIP 3-way) SUPERSEDED by REF-CIP-05 (2026-09-17):** CIP no longer uses proportional allocation at all — it books separate, already-priced charges (App ¥3,980; Coaching Intensive ¥71,920 from a new `product_id 10025` `price_flag=3` record; Lesson at its own price for 1029–1032) through existing daily pro-ration. No 2-way or 3-way split for CIP. CAP is unchanged (still 2-way proportional).
> **✅ O-5 (MOOT for allocation — REF-CIP-05, 2026-09-17):** CIP uses no allocation weight, so the old CIP coaching reference price (¥84,020 / 66,500) no longer feeds any formula. Instead a real Coaching Intensive charge price ¥71,920 tax-incl (65,382 tax-excl) is added as `product_id 10025` `price_flag=3` in `mst_new_price_listing` (ASCI seeder). CAP weights remain tax-excl (App 3,618 / C15 18,000 / C30 36,000).
> **Weights are tax-EXCLUSIVE** per REF-CAP-09 — earlier docs used tax-inclusive (¥3,980 / ¥19,800); reconcile in design/schema.

---

## Source Documents

| Document | What it covers |
|---|---|
| `projects/asca/documentation/asc-allocation-framework-technical-design.md` | **Authoritative technical design** — formula, data flow, code, injection |
| `projects/asca/documentation/asc-alloc-db-schema.md` | **DB schema reference** — full field list, types, descriptions for all 11 tables + view |
| `projects/asca/documentation/asca-development-workflow.md` | **Development workflow** — spec lifecycle, gates, JIRA structure, branch strategy, roles |
| `archive/projects/asca/documentation/asc-alloc-scenario-d-injection-timeline-20260811.md` | Historical (archived 2026-09-23) — original Scenario D proposal (timeline now consolidated here) |
| `projects/asca/documentation/ASCA-ADR-20260817-table-prefix-decision.md` | O-3 decision: `log_alloc_*` prefix |
| `archive/docs/asc-cap-cip-combined-estimate-20260808.md` | Historical (archived 2026-09-23) — Scenario C estimate (superseded) |
| `research/CAP/REF-CAP-04` | Kuroda-san DB design |
| `research/CAP/REF-CAP-05` | Confirmed pricing (Slack thread) |
| `research/CAP/REF-CAP-06` | CAP price mechanism (Confluence) |
| `research/CAP/REF-CAP-07` | Option 1 Overwrite (Confluence + verified) |
| `research/CAP/REF-CAP-08` | CAP requirements decision log |
| `research/CAP/REF-CAP-09-Refund-Allocation-Requirements-20260908.md` | **Refund allocation requirements + R-16 (CIP 3-way) — Kuroda-san, normative** |
| `research/CIP/REF-CIP-03` | CIP project spec (Jefferson) |
| `research/CIP/REF-CIP-04` | CIP product_id + price updates |
| `research/ZPR/REF-ZPR-01-project-spec-20260908.md` | **ZPR (Zipan Price Revision) upstream spec — verbatim** |
| `projects/zpr/project-context.md` | ZPR accounting-scope context (add product 38 to enum) |
| `projects/zpr/technical-notes/jira/tickets/DEVOPS-6596-add-zipan-20lesson-plan-to-enum.md` | ZPR ticket ([DEVOPS-6596](https://bizmates.atlassian.net/browse/DEVOPS-6596), Cristoff) |
| `projects/asca/technical-notes/investigation/20260904-g1-open-questions-code-investigation/` | G1 code investigation (bundle key, product_type, composition) |
| `domain-knowledge/plans-and-products.md` | Full plan/product reference (authoritative — updated 2026-09-08) |
| `projects/ascm/knowledge-base/` | ASCM lessons learned |
