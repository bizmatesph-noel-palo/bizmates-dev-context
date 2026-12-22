# ascm — Project Context

> Load this at the start of each session for ASC Monthly Plans project context.
> All project rules are in this file. Follow them exactly.
> If context gets compacted, re-read this file before continuing.

---

## Workspace Overview

| Directory | What it is |
|-----------|-----------|
| `accounting_related_system_for_freee` | **Main project (ASC).** Laravel batch system that calculates monthly/daily rate calculations, generates CSVs, and sends accounting data to Freee. |
| `bizmates.jp` | **Admin Portal (Legacy).** FuelPHP monolith — handles student enrollment, B2B/B2E changes, refund processing, and the charge batch. |
| `MBTI_backend` | **Student Portal Backend.** Laravel + GraphQL API serving MyBizmates (Bizmates and Zipan). Students buy plans, book lessons, request refunds. |
| `ls-database-migrations` | **Database Migrations (standalone).** Source of truth for all table structures. |
| `bizmates-dev-context/projects/ascm` | **Dev workspace.** Test cases, reports, documentation. |

---

## The Accounting System

### What It Does

- Runs batch commands (artisan) monthly to calculate revenue recognition
- Separates charges into **daily rate** (pro-rata by calendar days) and **monthly rate** (by lesson consumption)
- Generates CSV reports sent to Freee for journal entries
- Handles both **Bizmates** (mysql connection) and **Zipan** (zipan connection) tenants

### Key Commands

| Command | Purpose |
|---------|---------|
| `DailyRateCalculationPreCommand` | Pre (速報) — daily + monthly calculation, generates preliminary CSVs |
| `MonthlyRateCalculationCommand` | Final — monthly rate CTE calculation only |
| `MonthlyRateCalculationPreCommand` | Pre — monthly rate CTE calculation only |
| `SendJournalsDataCommand` | Final — daily calc + Freee journal sync + balance transition + CSVs |
| `DataCorrectionCommand` | Manual CSV-driven corrections |
| `ClearCalculationLogsCommand` | Cleanup log tables |

### Key Tables

| Table | Purpose |
|-------|---------|
| `log_monthly_rate_calculation` | Monthly lesson consumption data (Final) |
| `log_monthly_rate_calculation_pre` | Same (Pre/速報) |
| `log_daily_rate_calculation` | Daily pro-rata calculation (Final) |
| `log_daily_rate_calculation_pre` | Same (Pre) |
| `log_sum_calculation` | Aggregated summary (feeds CalculationSummary CSV) |
| `trn_charge` | Source of all charges (from student portal / admin) |
| `trn_ticket` | Lesson tickets per student_product |
| `trn_student_product` | Links students to charges and plans |
| `log_refund_history` | Refund linkage (refunded_charge_id → refund_charge_id) |
| `trn_prorated_refund_charge` | Prorated refund data (cooling-off, partial) |

### Monthly Rate CTE Pipeline

```
trn_ticket → TicketMonths (recursive) → MonthlyUsage → FilteredUsage → Grouped → FinalResult
```

The CTE calculates: total, carried_over, taken, expired, remaining, paid_price per charge per month.

After the CTE runs, additional queries are merged before DB insert:
- **Refund query** (ASC-276): fetches monthly-plan charges with paid_price < 0
- **Orphaned charge query** (ASC-280 + ASC-297): catches charges with deleted tickets

### FinalResult Expiry Conditions

The FinalResult CTE determines expired/remaining via CASE with these triggers:
1. `is_last_charge_in_order = 1` — B2B terminal charge
2. `is_last_charge_month = 1 AND charge_in_past = 1 AND max_ticket_end_datetime < DATE_ADD(...)` — B2C/FLP contract end
3. `is_ticket_expiry_month = 1` — ticket validity ends mid-order
4. `has_new_contract_after_refund = 1` — refund with successor

### Known issues (found 2026-12, ASCI-29…33)

Found in the ASCI QA regression (Glenn-san, 12-07) but in **base ASCM code**: the monthly files are the same on `main` and the ASCA / ASCI branches. Full analysis: `technical-notes/investigation/20261207-monthly-plan-regression-tickets/` (REPORT-00 initial, REPORT-01 code grounding, REPORT-02 follow-up and corrections; Slack record REF-01). Production impact: Kuroda-san's check of the production CSVs (Jun–Nov first: 7 charges, 29,128 JPY; then May: 3 early-expiry charges at 14,850 JPY each, Zipan 12658 and 12997). Months before May are still being checked, so the total is not final.

| Issue | Cause in code | Fix (decided 2026-12-09) |
|---|---|---|
| Last charge re-billed in the next month (ASCI-29) | `is_last_charge_in_order` uses `end month <= month_start`, so it stays 1 after the end month; carry-over is `LAG(remaining_before)`, which ignores expiry; rows with a lesson are always kept | Fix 1: no row for the old charge after its last-month expiry (Accounting) |
| Evaluation rows counted, not tickets (ASCI-31 / 32 / 33) | `MonthlyUsage` counts every joined `EvaluationFilter` row; the filter accepts `status IN (0, 1)` and `result IN (0, 1, 2, 3, 4)` (since ASC-164 `0227a737`) | Fix 2: count each ticket once, in the month of its first lesson; add `e.status = 1`; keep result 0 |
| Day 1–2 early expiry, before ASC-311 reached `main` (May cases) | Lookahead branch of `is_ticket_expiry_month`; ASC-301 / ASC-311 reached `main` only on 7/23 | Already fixed for runs after 7/23; May rows stay as booked |
| One-day end-date overhang (Zipan PayPal, DEV04) | Lookahead and the next-month row use `trn_student_product.end_date`; ASC-311's correction filters on `trn_charge.end_date` | Proposed as a separate ticket |

**Status 2026-12-16:** fix 2 = **ASCI-35** (Done; commit `733976c1`, ASC-master PR #339 `790d2ca6`, DEV04 PR #341); fix 1 = **ASCI-36** (commit `66ec13fd`, ASC-master PR #340 `71edb1dd`, DEV04 PR #342 `a5d3a67f`, 12-15; Jira In Progress); baseline ASCI-34 Done; verify ASCI-37 pending. **DEV04 run 1** (fix 2 only, exeDate 0201–1201): ASCI-31 / 32 / 33 charges OK, ASCI-29 still double-billed (expected). **DEV04 run 2** (fix 1 + fix 2, Throy-san 12-16): ASCI-29's four next-month rows gone (Bizmates charges 2906231, 3055177, 2782285, 2785060); monthly rows 12,602 → 12,598, paid total −21,978 JPY (= 1,320 + 9,240 + 2,640 + 8,778), 0 rows added, 0 values changed; ASCI-31 / 32 / 33 and the controls 3064794 / 3064745 / 3065690 identical to run 1. **Zipan side of fix 1 (D-1): in the code.** `MonthlyRateCalculationLogic.php` has separate `generateBizmatesQuery()` / `generateZipanQuery()`, and `66ec13fd` changes both (Kiro, 12-16). It is not exercised on DEV04 (no Zipan ASCI-29 case). **QA (Glenn-san, 12-16):** ASCI-29 passed; Kuroda-san's 3 regression checks (carry-over on same-order renewal, true last-charge expiry, Zipan unchanged) pass with caveats; open: 12 charges changed by fix 2 but not in any ticket (lesson check; ids not shared yet). **Result 22 closed 12-17:** Kuroda-san — result 22 (admin emergency, lesson not completed) must not count as taken; the ticket is counted when reused or expires; the current rule `e.status = 1 AND e.result IN (0–4)` is correct, no change. Slack record: REF-01 §22–§25. PRE vs SEND not compared row by row. Code of ASCI-35 / 36 not yet fully reviewed by Kiro.

Notes: the Final batch only inserts (no delete per month), so a rerun on production duplicates rows. Zipan's evaluation insert check ignores drafts (result 0). The June 2026 Final rows for 11 charges were corrected by hand on 7/3 under DEVOPS-6115.

### Multi-Tenancy

- **Bizmates:** mysql connection, BizmatesMonthlyPlanEnum (product_id 16-23, 27-29)
- **Zipan:** zipan connection, ZipanMonthlyPlanEnum (product_id 16-18)
- Both run through the same code path with different DB connections

### Table-to-Connection Mapping (⚠️ Naming Inconsistency)

| Table | Bizmates (`mysql`) | Zipan (`zipan`) | Notes |
|---|---|---|---|
| Daily rate (Final) | `log_daily_rate_calculation` | `log_daily_rate_calculation_zipan` | ⚠️ Has `_zipan` suffix |
| Daily rate (Pre) | `log_daily_rate_calculation_pre` | `log_daily_rate_calculation_pre_zipan` | ⚠️ Has `_zipan` suffix |
| Monthly rate (Final) | `log_monthly_rate_calculation` | `log_monthly_rate_calculation` | ⚠️ NO suffix — same name, different DB |
| Monthly rate (Pre) | `log_monthly_rate_calculation_pre` | `log_monthly_rate_calculation_pre` | ⚠️ NO suffix |

**Rule:** Always verify table names from model `$table` property. Never pattern-match.

---

## Branching and Deployment Flow (accounting repo; Lead, 2026-12-16)

**Rule 1 — no cross-project merging.** Nothing in an ASCx project repo (ASCM / ASCA / ASCI / ASCH) pulls or merges another project's code, unless it is a real code dependency or a large code conflict is likely. Example of a dependency: ASCI pulls ASCA (ASCA-master is already in ASCI-master, verified 12-16); a B2B CIP branch pulls the B2B CAP branch. Shared logic is built in ASCA and pulled into ASCI (Lead, 11-24).

**Rule 2 — DEV04:** each project master is merged into the DEV04 deployment branch on its own:

```
feature/ASC/ASC-master   → deployment/ASC/dev04
feature/ASCA/ASCA-master → deployment/ASC/dev04
feature/ASCI/ASCI-master → deployment/ASC/dev04
```

**Rule 3 — release:** each project master is merged into the release branch on its own, then the release branch into the repo's production branch:

```
accounting_related_system_for_freee:
feature/ASC/ASC-master   → release/ASC/production
feature/ASCA/ASCA-master → release/ASC/production
feature/ASCI/ASCI-master → release/ASC/production
release/ASC/production   → main

ls-database-migrations:
feature/ASCA/ASCA-master → release/ASC/production
feature/ASCI/ASCI-master → release/ASC/production
release/ASC/production   → deployment/production
```

The Lead merges the master → `release/ASC/production` PRs by hand, then creates the release PR(s) (`release/ASC/production` → `main` / `deployment/production`) for the release plan and LDRM ticket. **Deploy order: ls-database-migrations first** (tables before code).

**12/21 release (Lead, 2026-12-18):** PRs accounting #343, #344, #345 and ls-db #1080, #1081 (master → release; to be merged by the Lead, not by Kiro); release plan AFH 4924375048 ("(DRAFT)[Release Plan] ASC[M/A/I] Changes - (20261221)"); LDRM-3031 "[ASC - (M/A/I)] Release - 20261221" (due 12-21). **Kiro does not run git commands or merge anything for the release.**

**Fix branches (ASCI-35 / 36 pattern):** `feature/ASC/ASCI-XXX-fix-N` from ASC-master → PR into ASC-master → release/ASC/production → main. For DEV04: merge it into `feature/dev04/ASCI-XXX-fix-N`, PR into the DEV04 deployment branch (as done for ASCI-35 PR #341 and ASCI-36 PR #342).

**Branch name check (git fetch, 2026-12-16):** the accounting repo has **`deployment/dev04`**, `deployment/dev10`, `deployment/production` and `release/ASC/production`. **There is no `deployment/ASC/dev04`.** The docs use the existing `deployment/dev04` for it until the Lead confirms whether a new branch is meant.

**State on 2026-12-16 (accounting repo):** ASCA-master is contained in ASCI-master; ASC-master is **not** contained in ASCA-master or ASCI-master (it carries the ASCI-35 / 36 fixes); none of the three masters is an ancestor of `deployment/dev04` (DEV04 got the fixes through the `feature/dev04/…` PRs and the 11-13 / 12-11 syncs). At release, merging ASCI-master also brings ASCA-master, so the merge order and the overlap with ASC-master (monthly batch files) should be checked in the release plan.

**Not an ASCx repo, so not covered by these rules:** HCI / CDB code in bizmates.jp, MBTI_backend, MBTI_frontend and ls-database-migrations. For ASCH testing, DevOps syncs HCI-master to dev04 in those repos; the accounting repo needs nothing from HCI.

---

## Testing & Verification

### How To Run Test Case Simulations

Test cases in `testcases/` contain expected values for specific charge_ids.
CSV files in `generated-files/` contain actual system output.

**Workflow (no DB access needed):**
1. Read the test case `.md` file — find charge_id(s) and expected values in [Expected]
2. Search for that charge_id in the corresponding CSV in `generated-files/`
3. Compare CSV values (total, carried_over, taken, expired, remaining, paid_price) against expected
4. For "NOT present" assertions, confirm charge_id does NOT appear in CSV
5. Report results as PASS/FAIL scorecard

**Important:** We do NOT run SQL, artisan commands, or connect to any database during simulations.

### Test Case Simulation Levels

| Level | Command | What it runs |
|---|---|---|
| **Smoke** | "Run smoke test" | Execute batch command locally, check logs for errors |
| **Unit** | "Run test case simulation" | Only the specific TC for the change |
| **Functional** | "Run functional test case simulation" | Target TC + related TCs sharing same code path |
| **Acceptance** | "Run full test case simulation" | Entire active suite (use -a overrides, skip non-a) |

### Smoke Test (Manual)

```bash
make php-root
php artisan command:MonthlyRateCalculationCommand {exeDate}
tail -30 storage/logs/laravel.log | grep -E "ERROR|FAILED|COMPLETED"
```

**Pass:** `DATA CREATION COMPLETED SUCCESSFULLY!`
**Fail:** SQL error, PHP error, or `EXECUTION FAILED!`

---

## Recent Work

| JIRA | What | Status |
|------|------|--------|
| ASC-254–267 | Monthly CTE fixes (expiry, carry-over, filtering) | ✅ Deployed |
| ASC-276 | Move refund logic into monthly commands | ✅ Deployed |
| ASC-280 | Orphaned charges — deleted tickets | ✅ Deployed |
| ASC-285 | NULL order_no premature expiry | ✅ Deployed |
| ASC-287 | 2-day lookahead double-attribution | ✅ Deployed |
| ASC-296 | FLP expiry boundary fix | ✅ Deployed |
| ASC-297 | Orphaned charge start-month visibility | ✅ Deployed |
| ASC-301 | Premature expiry lookahead (CTE gate) | ❌ Replaced by ASC-311 |
| ASC-304 | PaypalPaymentSum CSV missing monthly data | ✅ QA Passed, ready for prod |
| ASC-307 | Pre command delete scoping (target_ym instead of created_at) | ✅ QA Passed, ready for prod |
| ASC-311 | Post-processing correction for premature expiry | ✅ On `main` since 2026-07-23 (`3a191e66`; with ASC-301's gate removed) |
| DEVOPS-6115 | Manual SQL fix of June 2026 Final rows (Sizhe-san, 7/3) | ✅ Done |
| ASCI-29 / 31 / 32 / 33 | Monthly-plan regressions found in ASCI QA (base ASCM code); fix tickets ASCI-35 (fix 2), ASCI-36 (fix 1, Bizmates + Zipan, order charges only), ASCI-37 (DEV04 verify); design `DESIGN-01`; fix 1 + fix 2 decided 12-09, priority over ASCH, December release target | ✅ **Released to production 2026-12-21** (accounting #346, LDRM-3031). ASCI-35 / 36 Done; DEV04 run 2 passed 12-16; ASCI-29 / 31 / 32 / 33 QA PASSED (12-21). Open: ASCI-32 platform part, ASCI-33 lesson check. May–Nov: no prod DB fix (Kuroda-san 12-21); corrected CSVs from a prod dump on dev04, batch 202605 → 202611 (REF-01 §34) |
| LDRM-3031 | ASCM / ASCA / ASCI production release 12-21: ls-db #1082 (14:52 JST, 13 migrations batch 40) → ls-db `ReferencePriceSeeder` (~16:05 JST, no `--database`) → accounting #346 (16:15 JST). Release plan AFH 4924375048 | ✅ Released + verified (accounting HEAD `87838d7` on prod-manage via `git pull`; prices readable from the accounting app). First run: Pre 2027-01-01 06:00, Final 1/5 18:00 |
| ASCI-30 | Zipan re-billing on DEV04 | ✅ Closed 12-09 (DEV04 data artifact) |

---

## Environment

- **Local:** Docker environment (container: `accounting-system`)
- **DEV04:** Shared test environment with production-like data
- **Production:** No direct DB access — queries via Metabase
- **No direct DB connection in sessions** — data checked via CSV files or manual queries
