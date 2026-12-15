# Plans & Products — System Reference

## Document Info

| | |
|---|---|
| **Document type** | Domain Knowledge (system reference) |
| **Date** | 2026-08-14 (Created) · 2026-08-28 (product_id changes) · 2026-10-15 (synced to actual dev04 CAP/CIP seeders: product_type O-10 resolved, reference prices corrected to tax-excl, CIP no-engine per REF-CIP-05) · 2026-11-24 (CIP conversion + pairing described; B2B CAP/CIP detection row; immediate-REST pairing rule; `effective_from` flagged) · 2026-12-15 (B2B rule → `mst_plan.contract_type = 1`; plans 1020 / 1021 / 1024 / 1025 not in production `mst_plan`, ASCI-38) |
| **Author** | Noel Palo |
| **Assisted by** | Kiro |
| **Status** | Active |
| **Audience** | Dev team (all ASC projects), PM, SDM |
| **Source** | `ls-database-migrations` @ `deployment/dev04` CAP/CIP master-data seeders (`coaching-app-plans-db`, `coaching-intensive-plan-seeder`, `coaching-intensive-banner-seeder`, `coaching-intensive-honki-banner`) + `research/CAP/`, `research/CIP/` (REF-CIP-04, REF-CIP-05). Reconciliation trail: `projects/asca/technical-notes/investigation/20261015-plans-products-cap-cip-sync/REPORT-00-plans-products-cap-cip-sync.md` |
| **Scope** | All plan and product data relevant to the accounting system (ASC) |

---

## How ASC Routes Charges

The accounting system categorizes charges by `product_id` / `product_type` and routes them through different calculation pipelines:

```
trn_charge (all charges)
│
├─── product_id IN BizmatesMonthlyPlanEnum (16–23, 27–29)
│    → SKIP daily rate calculation
│    → MonthlyRateCalculationLogic (CTE pipeline)
│    → log_monthly_rate_calculation
│
├─── product_type = 8 (Bizmates Test)
│    → SKIP daily proration (NotDailyCalculationProductType)
│    → Writes full amount at start_date
│
├─── product_id = 10022 (App — new id, was 10021) with plan_id IN CAP/CIP plans
│    → Daily rate (writes ¥0)
│    → ★ ASC Allocation overwrites 0 → P_app
│
├─── product_id IN (10005, 10015) with plan_id IN CAP plans (1016–1027)
│    → Daily rate (writes N = full coaching amount)
│    → ★ ASC Allocation overwrites N → P_coaching  (CAP engine, 2-way)
│
│    NOTE: CIP coaching 10025 does NOT go through the engine (REF-CIP-05).
│    CIP books separate, already-priced charges (Coaching Intensive ¥71,920,
│    App ¥3,980, Lesson at its own price) through the EXISTING daily pro-ration.
│
└─── Everything else
     → CommonUtil::createDailyRateCalculation()
     → Daily proration: ceil(paid_price / total_days × contract_days)
     → log_daily_rate_calculation
```

---

## Bizmates — Product Types

| product_type | Category | Products | ASC Pipeline |
|---|---|---|---|
| 1 | Online Lesson | 1, 2, 3, 4, 16–23, 27–29 | Daily (1–4) or Monthly (16–29) |
| 5 | Full Video Package (FVP) | 10011 | Daily (always ¥0 companion) |
| 8 | Bizmates Test | (various) | Excluded from daily proration |
| 9 | Coaching (existing) | 10005, 10015 | Daily rate. Unchanged existing products |
| 100 | App (existing) | 10012 | Existing standalone App. Unchanged |

> **Existing vs new:** product_type **9** (Coaching) and **100** (App 10012) are the **existing** products, unchanged in the DB.
>
> ✅ **New CAP/CIP products — product_type RESOLVED (O-10, 2026-10-15).** The actual dev04 seeders settle it (the earlier CAP "618"/"469" proposal was never what shipped):
>
> | product | product_type (actual, dev04) | Source |
> |---|---|---|
> | 10022 (new App) | **100** (clone of legacy App 10012) | `coaching-app-plans-db` Req 8.2 |
> | 10025 (CIP coaching intensive) | **9** (same as existing coaching 10005/10015) | `coaching-intensive-plan-seeder` Req 1.1 |
>
> ASC still reads `product_type` from `mst_product` at runtime (V-6 validates against the expected value), so these are the confirmed values the engine validates against for CAP.

---

## Bizmates — Products

| product_id | Name | product_type | Category | Notes |
|---|---|---|---|---|
| 1 | 毎日25分プラン | 1 | Online Lesson (Daily) | Legacy daily + current 1-lesson |
| 2 | 毎日50分プラン | 1 | Online Lesson (Daily) | Legacy daily + current 2-lesson |
| 3 | 毎日75分プラン | 1 | Online Lesson (Daily) | Legacy daily + current 3-lesson |
| 4 | 毎日100分プラン | 1 | Online Lesson (Daily) | Legacy daily + current 4-lesson |
| 16 | 月8回プラン | 1 | Monthly (8L/month, 1/day) | `BizmatesMonthlyPlanEnum` |
| 17 | 月12回プラン | 1 | Monthly (12L/month, 1/day) | `BizmatesMonthlyPlanEnum` |
| 18 | 月16回プラン | 1 | Monthly (16L/month, 1/day) | `BizmatesMonthlyPlanEnum` |
| 19 | 月20回プラン | 1 | Monthly (20L/month, 1/day) | `BizmatesMonthlyPlanEnum` |
| 20 | 月8回1日2回プラン | 1 | Monthly (8L/month, 2/day) | `BizmatesMonthlyPlanEnum` |
| 21 | 月12回1日2回プラン | 1 | Monthly (12L/month, 2/day) | `BizmatesMonthlyPlanEnum` |
| 22 | 月16回1日2回プラン | 1 | Monthly (16L/month, 2/day) | `BizmatesMonthlyPlanEnum` |
| 23 | 月20回1日2回プラン | 1 | Monthly (20L/month, 2/day) | `BizmatesMonthlyPlanEnum` |
| 27 | 月10回プラン | 1 | Monthly (10L/month, 1/day) | `BizmatesMonthlyPlanEnum` |
| 28 | 月10回1日2回プラン | 1 | Monthly (10L/month, 2/day) | `BizmatesMonthlyPlanEnum` |
| 29 | 月15回プラン | 1 | Monthly (15L/month, 1/day) | `BizmatesMonthlyPlanEnum` — FLP |
| 10005 | Bizmates Coaching 15分 | 9 | Coaching | 15-minute sessions |
| 10011 | Full Video Package | 5 | FVP | Always ¥0 companion |
| 10012 | Bizmates App 標準コース | 100 | App (existing) | Existing standalone App — unchanged. product_type 100 = existing App |
| 10015 | Bizmates Coaching 30分 | 9 | Coaching | 30-minute sessions |
| 10022 | Bizmates Appプレミアム （自動付帯） | **100** | App (new, CAP/CIP) | New product (clone of 10012) — ¥0 companion in bundles. **id changed 10021→10022 (2026-08-19)**. product_type **100 RESOLVED (O-10)** — `coaching-app-plans-db` Req 8.2. |
| 10025 | コーチング短期集中 | **9** | Coaching Intensive (new, CIP) | New CIP product. **id changed 10022→10025 (2026-08-19)**. product_type **9 RESOLVED (O-10)** — `coaching-intensive-plan-seeder` Req 1.1. Solo plan ¥75,900 tax-incl. **Not engine-allocated (REF-CIP-05).** |

---

## Bizmates — Plans (By Category)

### Legacy Daily Plans (plan_id 1–4)

Single-product plans. No FVP, no coaching.

| plan_id | Name | package_price (tax-excl) | Products |
|---|---|---|---|
| 1 | 毎日25分プラン | ¥12,000 | product 1 |
| 2 | 毎日50分プラン | ¥18,000 | product 2 |
| 3 | 毎日75分プラン | ¥27,000 | product 3 |
| 4 | 毎日100分プラン | ¥36,000 | product 4 |

### Current Daily + FVP Plans (plan_id 1001–1004)

Lesson + Full Video Package bundle.

| plan_id | Name | package_price | Products |
|---|---|---|---|
| 1001 | 毎日1レッスンプラン | ¥14,850 | 1 + 10011 (FVP) |
| 1002 | 毎日2レッスンプラン | ¥21,450 | 2 + 10011 |
| 1003 | 毎日3レッスンプラン | ¥31,350 | 3 + 10011 |
| 1004 | 毎日4レッスンプラン | ¥41,250 | 4 + 10011 |

### Monthly 15 Plan (plan_id 1015)

| plan_id | Name | package_price | Products |
|---|---|---|---|
| 1015 | 毎月15回まとめてレッスンプラン | ¥14,850 | 29 + 10011 (FVP) |

Note: Product 29 (月15回プラン) is in `BizmatesMonthlyPlanEnum` — processed by monthly CTE, not daily rate.

### Coaching Standalone Plans (plan_id 71, 94)

| plan_id | Name | package_price | Products |
|---|---|---|---|
| 71 | Bizmates Coaching 15分 | ¥18,000 | 10005 |
| 94 | Bizmates Coaching 30分 | ¥39,600 | 10015 |

Note: plan_id 94 package_price is ¥39,600 (tax-inclusive). Inconsistent with plan 71 which is ¥18,000 (tax-exclusive).

### Coaching + Lesson + FVP Packages (plan_id 1005–1014)

Existing coaching packages. Lesson + FVP + Coaching (no App).

| plan_id | Name | package_price | Products | Coaching |
|---|---|---|---|---|
| 1005 | 毎日1レッスン + Coaching 15分 | ¥34,650 | 1 + 10005 + 10011 | 15min |
| 1006 | 毎日2レッスン + Coaching 15分 | ¥41,250 | 2 + 10005 + 10011 | 15min |
| 1007 | 毎日3レッスン + Coaching 15分 | ¥51,150 | 3 + 10005 + 10011 | 15min |
| 1008 | 毎日4レッスン + Coaching 15分 | ¥61,050 | 4 + 10005 + 10011 | 15min |
| 1009 | 初心者パッケージ + Coaching 15分 | ¥34,650 | 1 + 10005 + 10011 | 15min |
| 1010 | 毎日1レッスン + Coaching 30分 | ¥54,450 | 1 + 10015 + 10011 | 30min |
| 1011 | 毎日2レッスン + Coaching 30分 | ¥61,050 | 2 + 10015 + 10011 | 30min |
| 1012 | 毎日3レッスン + Coaching 30分 | ¥70,950 | 3 + 10015 + 10011 | 30min |
| 1013 | 毎日4レッスン + Coaching 30分 | ¥80,850 | 4 + 10015 + 10011 | 30min |
| 1014 | 初心者パッケージ + Coaching 30分 | ¥54,450 | 1 + 10015 + 10011 | 30min |

Note: Plans 1010/1011 are eligible for Honki Set campaign.

### CAP Plans (plan_id 1016–1027) — Coaching + App Bundles

New plans bundling Coaching + App. App charges at ¥0 (companion). **ASC allocation required.**

| plan_id | Name | package_price | Products | Coaching | App |
|---|---|---|---|---|---|
| 1016 | Solo C15 + App | ¥22,550 | 10005 + 10022 | 15min | ¥0 |
| 1017 | Solo C30 + App | ¥42,350 | 10015 + 10022 | 30min | ¥0 |
| 1018 | L25 + FVP + C15 + App | ¥37,400 | 1 + 10011 + 10005 + 10022 | 15min | ¥0 |
| 1019 | L50 + FVP + C15 + App | ¥44,000 | 2 + 10011 + 10005 + 10022 | 15min | ¥0 |
| 1020 | L75 + FVP + C15 + App | ¥53,900 | 3 + 10011 + 10005 + 10022 | 15min | ¥0 |
| 1021 | L100 + FVP + C15 + App | ¥63,800 | 4 + 10011 + 10005 + 10022 | 15min | ¥0 |
| 1022 | L25 + FVP + C30 + App | ¥57,200 | 1 + 10011 + 10015 + 10022 | 30min | ¥0 |
| 1023 | L50 + FVP + C30 + App | ¥63,800 | 2 + 10011 + 10015 + 10022 | 30min | ¥0 |
| 1024 | L75 + FVP + C30 + App | ¥73,700 | 3 + 10011 + 10015 + 10022 | 30min | ¥0 |
| 1025 | L100 + FVP + C30 + App | ¥83,600 | 4 + 10011 + 10015 + 10022 | 30min | ¥0 |
| 1026 | L15mo + FVP + C15 + App | ¥37,400 | 29 + 10011 + 10005 + 10022 | 15min | ¥0 |
| 1027 | L15mo + FVP + C30 + App | ¥57,200 | 29 + 10011 + 10015 + 10022 | 30min | ¥0 |

> **Not in production `mst_plan` (2026-12-15):** plans **1020, 1021, 1024, 1025** (L75 / L100) did not appear in a `plan_id BETWEEN 1016 AND 1032` query on Bizmates production (ASCI-38 Q3, Cristoff-san). They are still cases in `CoachingAndAppPlanEnum` (accounting repo) — harmless, since no charge can carry a plan that does not exist. Whether they were dropped from the catalog or are still to be created was not checked.
>
> **App product_id = 10022** (changed from 10021 on 2026-08-19). Package prices above are tax-inclusive and match the `coaching-app-plans-db` seeder catalog (PO-confirmed). The App is a ¥0 companion in every bundle; its ¥3,618 tax-excl standalone value lives only at `mst_new_price_listing` price_flag 2 for accounting (see reference-price table below).

**Upstream project:** CAP (Coaching and App Plan)  
**ASC project:** ASC-CAP  
**package_price:** Tax-inclusive  
**Source:** REF-CAP-08 (PO-confirmed plan spreadsheet)

### CIP Plans (plan_id 1028–1032) — Coaching Intensive + App Bundles

New premium coaching product. **NOT engine-allocated (REF-CIP-05, 2026-09-17)** — no allocation formula, no reference-price lookup, no run/anchor tracking. **How CIP is booked (ASCI-01, G1 2026-10-28; on DEV04, QA passed 2026-11-10):** on the site the Coaching Intensive charge carries the whole Coaching + App amount (¥75,900) and the App 10022 charge is ¥0. The ASC batch **converts** it before day-proration to Coaching ¥71,920 / App ¥3,980 (App = `FLOOR(site × 3,980 / 75,900)`; half-price month 37,950 → 35,960 / 1,990). Pairing (`CipBundlePairing`) matches the App companion on `start_date` only and ignores refund (negative) charges (ASCI-17 / ASCI-19). A CIP refund booked as one negative on the Coaching Intensive charge is split into Coaching and App by the month's booked ratio (full −71,920 / −3,980; half-price −35,960 / −1,990), in the execution month. Lesson is a separate charge, untouched. The code is on `feature/ASCI/ASCI-master` (not yet `main`).

> package_price below is **tax-inclusive** (consistent with the `coaching-intensive-plan-seeder` `mst_plan` catalog and REF-CIP-04), not tax-exclusive as an earlier revision stated.

| plan_id | Name | package_price (tax-incl) | Products | Coaching | App |
|---|---|---|---|---|---|
| 1028 | Coaching Intensive (Solo) | ¥75,900 | 10025 + 10022 | Intensive | ¥0 |
| 1029 | 1L + FVP + Coaching Intensive | ¥90,750 | 1 + 10011 + 10025 + 10022 | Intensive | ¥0 |
| 1030 | 2L + FVP + Coaching Intensive | ¥97,350 | 2 + 10011 + 10025 + 10022 | Intensive | ¥0 |
| 1031 | 3L + FVP + Coaching Intensive | ¥107,250 | 3 + 10011 + 10025 + 10022 | Intensive | ¥0 |
| 1032 | 4L + FVP + Coaching Intensive | ¥117,150 | 4 + 10011 + 10025 + 10022 | Intensive | ¥0 |

> **Updated 2026-08-24 (REF-CIP-04):** Coaching Intensive product_id = **10025** (was 10022). App = **10022** (was 10021). Solo (1028) ¥75,900 tax-incl.
> **⚠️ SUPERSEDED — CIP no longer uses the allocation engine (REF-CIP-05, 2026-09-17).** The earlier "O-8 → 2-way split" and its "R-16 → 3-way" reversal are both withdrawn. CIP books App ¥3,980 (tax-incl, its real list price), Coaching Intensive ¥71,920 (tax-incl, from a new `mst_new_price_listing` price_flag 3 record = ¥65,382 tax-excl), and Online Lesson at its own standalone price — each pro-rated independently by the existing daily-rate logic. No allocation formula is applied to CIP. *(Since G1 2026-10-28 the 71,920 / 3,980 amounts come from the batch-side conversion described above, because the site charges carry 75,900 / ¥0.)*

**Upstream project:** CIP (Coaching Intensive Plan)  
**ASC project:** ASCI (no allocation engine — REF-CIP-05)  
**package_price:** Tax-inclusive  
**Source:** `coaching-intensive-plan-seeder` (dev04) + REF-CIP-04, REF-CIP-05

> **CIP payment-complete banners (dev04):** `InsertCoachingIntensiveSoloPlanBannerSeeder` seeds the tier1 (regular) + tier2 (discounted) banners (`coaching-intensive-banner-seeder`), plus a `coaching-solo-honki` group banner (`coaching-intensive-honki-banner`). UI data only — no allocation impact.

---

## Zipan — Products

Zipan is a Japanese-language training service. All products are lesson-based (product_type = 1). No coaching, no App.

| product_id | Name | product_type | lesson_volume | Notes |
|---|---|---|---|---|
| 16 | 月5回プラン | 1 | 5 | `ZipanMonthlyPlanEnum` |
| 17 | 月10回プラン | 1 | 10 | `ZipanMonthlyPlanEnum` |
| 18 | 月15回プラン | 1 | 15 | `ZipanMonthlyPlanEnum` |
| 19 | 2 times/month for demo | 1 | 2 | Trial/demo only |
| 20 | ビデオプラン | 1 | — | Video plan (demo) |
| 25 | 1 time/month for demo | 1 | 1 | Trial/demo only |
| 30 | 3 time/month for demo | 1 | 3 | Trial/demo only |
| 31 | 4 time/month for demo | 1 | 4 | Trial/demo only |
| 32 | 5 time/month for demo | 1 | 5 | Trial/demo only |

### Zipan Plan Structure

| Category | plan_id range | Count | Notes |
|---|---|---|---|
| Standard B2C | 16 | 1 | 月5回プラン, ¥13,500 |
| B2B Corporate (日本語研修) | 20000001–20000201 | ~200 | All ¥0 (company-paid), products 16/17/18 |
| B2B2C Partner | 30000021–30012009 | ~700+ | All ¥0, product 16 only |
| Demo/Trial | 20000003, 20000012, etc. | ~50 | Products 19/25/30/31/32 |

**Key difference from Bizmates:** Zipan is B2B-only (Japanese companies paying for foreign employees to learn Japanese). The only paid B2C plan is plan_id 16 (月5回プラン). Everything else is corporate-sponsored at ¥0.

**ASC impact:** All Zipan products are monthly-plan type. They go through `ZipanUtil::createDailyRateCalculation()` and `ZipanMonthlyPlanEnum` — completely separate from Bizmates. No coaching or App products exist on Zipan. CAP/CIP allocation does NOT apply to Zipan.

---

## ASC Allocation Reference Prices

Only **CAP (ASCA)** charges go through the allocation engine. **CIP (ASCI) does not** — it books separate already-priced charges (REF-CIP-05), so it has no reference-price weights.

Reference prices (L) are **tax-exclusive**, from `mst_new_price_listing`, seeded into `mst_alloc_reference_prices` (accounting repo `ReferencePriceSeeder`; `effective_from` set to 2026-12-01 by ASCA-67 — ⚠️ **to verify (2026-11-23 finding):** Spec 01 Req 4.7 and the seeder read `2027-01-01`, 02a Req 2.6 reads `2026-12-01`):

| Project | Product | product_id | L (tax-excl) | price_flag source | Used as |
|---|---|---|---|---|---|
| ASCA (CAP) | App Premium | **10022** | **¥3,618** | price_flag 2 | Numerator weight |
| ASCA (CAP) | Coaching 15min | 10005 | **¥18,000** | price_flag 4 basis | Denominator component |
| ASCA (CAP) | Coaching 30min | 10015 | **¥36,000** | price_flag 4 basis | Denominator component |

Formula (CAP only): `P_app = floor(N × L_app / (L_coaching + L_app))`, `P_coaching = N − P_app`.

> **CIP has no allocation weights.** For reference, the CIP residual booking price is Coaching Intensive 10025 = ¥65,382 tax-excl / ¥71,920 tax-incl (`mst_new_price_listing` price_flag 3; tier2 ¥32,691) — a real charge amount, not a weight. The old "¥84,020 / O-5" row is removed: it belonged to the withdrawn engine-split design.
>
> **price_flag=3 for 10025 is created by CIP-179** (Jefferson; QA Passed 2026-10-12 — verified in Jira). Note CIP-179's acceptance criteria **also remove** the 10025 `price_flag=2` rows (66,500 tier1 / 33,250 tier2). ⚠️ REF-CIP-09 W-2 described the flag-2 row as "stays, unused for CIP" — the ticket removes it; a Kuroda-comment-vs-ticket **open item**. This concerns only the **10025** flag-2 rows; the App 10022 `price_flag=2` = ¥3,618 row below is a different product and is untouched.

### price_flag reference (CAP/CIP master pricing)

| price_flag | Meaning | Example |
|---|---|---|
| 2 | Standalone list price (ex-tax) — accounting reference, NOT billed inside a bundle | App 10022 = ¥3,618 |
| 3 | Post-VPP / bundled companion (or CIP residual booking price) | App 10022 = ¥0; CIP 10025 = ¥65,382 ex-tax |
| 4 | CAP bundle price (App fee folded into coaching) | 10005 ¥20,500/¥10,250; 10015 ¥38,500/¥19,250 |

---

## Cross-Reference: How to Identify Plan Categories in Code

| Category | Detection method | Where used |
|---|---|---|
| Monthly plans | `BizmatesMonthlyPlanEnum::exists($productId)` | CommonUtil line 401 (skip in daily rate) |
| Zipan monthly | `ZipanMonthlyPlanEnum::exists($productId)` | ZipanUtil (skip in daily rate) |
| CAP bundles | `CoachingAndAppPlanEnum::exists($planId)` (plans 1016–1027) + App anchor `product_id = 10022` | RevenueAllocationService (CAP only) |
| CIP bundles | **Not engine-detected (REF-CIP-05).** ASCI pairs the Coaching Intensive 10025 + App 10022 charges of plans 1028–1032 (`CipBundlePairing`, `start_date` only, refunds excluded) for the conversion and refund split | ASCI (`CommonUtil::createDailyRateCalculation()` path) |
| B2B CAP / CIP | **Not detected today** — detection gates on plan_id 1016–1032; B2B uses company / department-course plans. Planned rule (**changed 2026-12-03**): the plan's `mst_plan.contract_type = 1` + product combination + App present (not a `plan_id` range; Admin can type any plan ID). Prod 2026-12-15: plans 1016–1032 are `contract_type = 0`; 14,663 plans are `1` | B2B CAP/CIP extension (release planned week of 2027-01-11, tentative) — see `account-types.md` |
| Excluded from proration | `NotDailyCalculationProductType` config (product_type 8) | CommonUtil (full amount at start_date) |

---

## Key Rules

1. **product_id determines the ASC pipeline** — not plan_id. Monthly plan enum checks product_id. Allocation detects by App product_id 10022 (changed from 10021 on 2026-08-19).
2. **plan_id determines bundle membership** — for distinguishing CAP vs CIP vs existing coaching.
3. **Zipan never has coaching or App** — CAP/CIP allocation is Bizmates-only.
3a. **Bundle pairing depends on matching dates.** CAP pairs Coaching + App on `start_date` + `end_date` (refunds on `start_date` only, ASCA-86); CIP pairs on `start_date` only. A bundle whose App dates differ is skipped (V-3) and books App ¥0. **Immediate REST (即時休会)** now ends the App 10022 charge on the same day as the Coaching — CAP-382 (CAP; ASCA retest passed on DEV04 2026-11-20) and CIP-218 (CIP; merged to DEV04 2026-11-23, retest pending). Cases created by immediate REST before these fixes stay unpaired.
3b. **A charge is prorated once, by the batch of its payment month** (`TrnCharge::getTrnChargeList` selects by `paid_at`); a refund is one lump in its execution month.
4. **¥0 companions (FVP, App) still create log rows** — they're not filtered out by any price check in getTrnChargeList() or getContractDateInfoList().
5. **Monthly plan products (16–29) are EXCLUDED from daily rate** — they go through the separate MonthlyRateCalculationLogic CTE pipeline.
6. **package_price inconsistency** — some plans store tax-exclusive (plan 71: ¥18,000), some store tax-inclusive (plan 94: ¥39,600, CAP plans). Always verify per plan.
