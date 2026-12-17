# Account Types (Contract Types)

**Last updated:** 2026-12-15 (B2B scope = `mst_plan.contract_type = 1`; production plan / charge counts from ASCI-38) · 2026-11-24 (B2B / B2B2C plan ranges + B2B CAP/CIP allocation status; OLD ASCH section marked history)

---

## Contract Type Constants

| Business Term | Code Constant | `contract_type` value | Payment Route | Notes |
|--------------|---------------|----------------------|---------------|-------|
| **B2C** | `CONTRACT_TYPE_PRIVATE` | `0` | Individual → Bizmates | Standard individual student |
| **B2B** | `CONTRACT_TYPE_B2B` | `1` | Company → Bizmates | Corporate-sponsored, company pays |
| **B2E** | `CONTRACT_TYPE_B2B2C` | `2` | Individual → Bizmates | Linked to company/dept like B2B, but individual pays like B2C |
| **B2E Partner** | `CONTRACT_TYPE_B2B2C` | `2` | Individual → Partner Company → Bizmates | Same `contract_type` as B2E, distinguished by `mst_partner_department` |

**Source:** `TrnStudent.php` lines 136–138:
```php
public const CONTRACT_TYPE_PRIVATE = 0;
public const CONTRACT_TYPE_B2B = 1;
public const CONTRACT_TYPE_B2B2C = 2;
```

---

## B2E vs B2E Partner — How to Distinguish

B2E and B2E Partner share the same `contract_type = 2`. The distinction is whether the student's `department_id` exists in `mst_partner_department`.

**Detection method:**
```php
// TrnStudent.php
public function isPartner(): bool
{
    return $this->isB2B2C() && $this->mst_partner_department()->get()->isNotEmpty();
}
```

**Logic:**
- `contract_type = 2` AND `department_id` IS in `mst_partner_department` → **B2E Partner**
- `contract_type = 2` AND `department_id` NOT in `mst_partner_department` → **B2E (standard)**

---

## Partner Companies (from seeder)

| `mst_partner_department.id` | `department_id` | Company Name | Status |
|----|------|------|--------|
| 4 | 1 | 東京インターカレッジコープ | Active |
| 5 | 21 | ベネフィット・ワン | Active |
| 6 | 22 | えらべる倶楽部 | Active |
| 7 | 23 | 株式会社イーウェル | Active |

**Source:** `[MBTI] src/database/seeders/MstPartnerDepartmentTableSeeder.php`

> **Note:** Seeder data may not reflect current production state. As of 2024/07/26, active partners were reported as department_id 21 and 23.

---

## `mst_partner_department` Table Schema

```sql
CREATE TABLE `mst_partner_department` (
    `id` BIGINT PRIMARY KEY,
    `department_id` BIGINT,
    `name` VARCHAR(99) COMMENT '会社名',
    `attention_path` VARCHAR(128) NULL COMMENT '特定部署用の利用規約パス',
    `status` INT DEFAULT 1 COMMENT '0=無効（契約解除）/1=有効（契約中）',
    `created_at` DATETIME,
    `updated_at` DATETIME
);
```

**Source:** `[Migrations] database/migrations/2025_07_03_055626_create_mst_partner_department_table.php`

---

## Related Helper Methods (TrnStudent)

```php
public function isPrivate(): bool    // B2C
public function isB2B2C(): bool      // B2E (includes Partners)
public function isB2B(): bool        // B2B
public function isPartner(): bool    // B2E Partner specifically
```

**Static variants for array context:**
```php
public static function isB2C(?array $student = null): bool
public static function getStudentContractType(?array $student = null): ?int
```


---

## Contract Type Transitions

### Allowed Transitions Matrix

| From → To | B2C (0) | B2B (1) | B2E (2) | B2E Partner (2) |
|-----------|:-------:|:-------:|:-------:|:---------------:|
| **B2C (0)** | — | ❌ Never | ✅ Admin | ❌ Never |
| **B2B (1)** | ✅ Admin | — | ✅ Student + Admin | ❌ Never |
| **B2E (2)** | ✅ Student + Admin | ❌ Never | ✅ Admin (dept change) | ❌ Never |
| **B2E Partner (2)** | ✅ Student + Admin | ❌ Never | ✅ Admin | ❌ Never |

**Key rule:** Nobody can transition TO B2B or TO B2E Partner via any system interface. B2B is only assigned at corporate student registration time. Partner status is determined by the `department_id` being in `mst_partner_department`.

---

### Transition 1: B2B → B2E (Student-Initiated)

**Trigger:** A B2B student makes a personal payment (PayPal or Credit Card) for Online Lessons.

**Business meaning:** The corporate student adds a self-funded lesson plan alongside their company-sponsored plan. The system treats this as a transition to B2E (company-linked but self-paying).

**Flow:**
1. Student visits plan purchase page and selects PayPal/Credit Card payment
2. System creates a "pre-application" charge (事前申し込み) with `contract_type = 2`
3. Charge is linked to existing product via `refresh_charge_id`
4. On start date, `Order::doDeliver()` updates `trn_student.contract_type` to B2E
5. Transition logged in `log_b2b_to_b2b2c`

**What changes:**
- `trn_student.contract_type`: 1 → 2
- `trn_charge.contract_type`: new charge set to 2
- `trn_student_product.contract_type`: new product set to 2
- `company_id`, `department_id`: **unchanged** (still linked to company)
- `source_contract_type`: **unchanged** (preserves original signup type)

**Cancellation:** Student can cancel the pre-application before it takes effect via `B2b2cPreApply::cancelOnlineLesson()` / `cancelVideoLesson()`

**Log table:** `log_b2b_to_b2b2c`
- `apply_status`: 1 = Applied (事前申し込み済み), 2 = Canceled (取消済み), 3 = Complete (移行完了)

**Related files:**
- `[MBTI] src/app/GraphQL/Mutations/Student/B2b2cPreApply.php` — pre-apply cancellation
- `[MBTI] src/app/Services/Student/Payment/PaypalService.php` — `toB2B2cBuy()` (PayPal flow)
- `[MBTI] src/app/GraphQL/Mutations/Student/Payment/CreditCard.php` — credit card flow
- `[MBTI] src/app/Libs/Order.php` — `doDeliver()` completes the transition
- `[MBTI] src/app/Models/LogB2bToB2b2c.php` — log model

---

### Transition 2: B2E → B2C (Student-Initiated)

**Trigger:** A B2E student requests to switch to individual (private) contract.

**Business meaning:** The student disconnects from the corporate department and becomes a fully independent B2C student. They lose all corporate affiliations.

**Flow:**
1. Student initiates individual contract switch (from MyStage UI)
2. System creates pre-application charge with `contract_type = 0`
3. On start date, `Order::doDeliver()` updates student record
4. Transition logged in `log_b2b2c_to_b2c`

**What changes:**
- `trn_student.contract_type`: 2 → 0
- `trn_student.company_id`: → 0
- `trn_student.department_id`: → 0
- `trn_student.employee_code`: → '' (cleared)
- `trn_charge.contract_type`: → 0, `order_no` → null, `department_id` → 0, `rep_id` → 0
- `trn_student_product.contract_type`: → 0, `order_no` → null

**Cancellation:** Student can cancel via `B2cPreApply::cancelLesson()`

**Log table:** `log_b2b2c_to_b2c`
- `apply_status`: 1 = Applied, 2 = Canceled, 3 = Complete

**Related files:**
- `[MBTI] src/app/GraphQL/Mutations/Student/B2cPreApply.php` — pre-apply cancellation
- `[MBTI] src/app/Services/Student/Payment/PaypalService.php` — `changeB2B2CPartnerToB2c()`
- `[MBTI] src/app/Models/LogB2b2cToB2c.php` — log model

---

### Transition 3: B2E Partner (REST) → B2C (Automatic)

**Trigger:** A B2E Partner student who is in REST (inactive) status makes a new personal purchase.

**Business meaning:** Partner company students who have gone inactive and then re-purchase on their own are automatically converted to B2C. The rationale is that the partner relationship is considered broken by the inactivity period.

**Flow:**
1. REST Partner student purchases via PayPal or Credit Card
2. Payment processing detects: `isPartner() && before_contract_status == REST`
3. System immediately sets contract_type to B2C (no pre-application period)
4. All corporate fields cleared

**What changes:**
- Same as B2E → B2C (Transition 2), but happens **immediately** at purchase time — no pre-application period.

**Related code (both paths are identical in behavior):**
- `[MBTI] src/app/Services/Student/Payment/PaypalService.php` ~line 189
- `[MBTI] src/app/GraphQL/Mutations/Student/Payment/CreditCard.php` ~line 2087

---

### Transition 4: Admin Contract Type Change (Admin-Initiated)

**Trigger:** Admin user changes contract type via Admin Panel (bizmates.jp).

**Business meaning:** Support or corporate management manually reassigns a student's contract type. Common scenarios:
- Company restructuring (B2B → B2E, so student starts paying themselves)
- Student leaving company (B2E → B2C)
- B2C student joining a corporate program (B2C → B2E)

**Admin UI location:** Admin Panel → Student Detail → 契約種別変更 (Contract Type Change)

**Allowed transitions per the admin service:**

| Current Type | Options Shown in Admin UI |
|---|---|
| B2C | B2E only |
| B2B | B2C, B2E |
| B2E (non-partner) | B2C only |
| B2E Partner | B2C, B2E (to different non-partner department) |

**Restrictions (enforced by `isChangeable()`):**
- ❌ Cannot change TO B2B (ever — B2B is registration-only)
- ❌ Cannot change TO B2E Partner (partner status comes from `mst_partner_department`)
- ❌ Cannot change B2B or B2E Partner if student has current/future active charges

**What changes:**
- `trn_student.contract_type`: updated
- `trn_student.company_id`: set to target company or 0
- `trn_student.department_id`: set to target department or 0
- `trn_student.employee_code`: cleared if → B2C
- `trn_student.company_email`: cleared if → B2C
- `trn_student.disclose_agreement`: reset to unchecked
- All current/future `trn_charge`: `contract_type`, `department_id`, `rep_id` updated
- All current/future `trn_student_product`: `contract_type` updated
- `trn_evaluation`: `contract_type` updated for affected tickets
- `trn_student_book`: `contract_type` updated for affected tickets
- `trn_student_profile.company_name`: cleared if → B2C

**Related files:**
- `[Admin] fuel/app/classes/libs/service/changecontracttypeservice.php` — all transition logic
- `[Admin] fuel/app/classes/controller/api/admin/contracttype.php` — API endpoint
- `[Admin] fuel/app/classes/view/admin/contracttype/change.php` — view model

---

### Transition 5: B2B Student Registration (Admin-Only)

**Trigger:** Admin registers a new corporate student via the Corporate Management panel.

**Business meaning:** A company purchases a batch of student accounts. Admin creates the student with `contract_type = 1` (B2B) from the start.

**Flow:**
1. Admin → Company Manager → Department → Register Student
2. `Controller_Api_Admin_Corp` creates student with `contract_type = B2B`
3. Student is assigned `company_id` and `department_id` at creation

**Key point:** This is the ONLY way a student gets `contract_type = 1`. There is no runtime transition that changes an existing student TO B2B.

**Related files:**
- `[Admin] fuel/app/classes/controller/api/admin/corp.php` ~line 1201

---

### Important Fields for Contract History

| Column | Table | Purpose |
|--------|-------|---------|
| `contract_type` | `trn_student` | Current contract type |
| `source_contract_type` | `trn_student` | Original contract type at registration (never changes) |
| `contract_type` | `trn_charge` | Contract type when charge was created/updated |
| `contract_type` | `trn_student_product` | Contract type of the product subscription |

The `source_contract_type` field is critical for analytics — it preserves what the student originally was, even after transitions.

---

### Log Tables for Contract Transitions

| Table | Tracks | Model |
|-------|--------|-------|
| `log_b2b_to_b2b2c` | B2B → B2E transitions (student-initiated) | `LogB2bToB2b2c` |
| `log_b2b2c_to_b2c` | B2E → B2C transitions (student-initiated) | `LogB2b2cToB2c` |

Both log tables share the same structure:
- `student_id` — who
- `apply_at` / `apply_charge_id` — when pre-applied and which charge triggered it
- `complete_at` / `complete_charge_id` — when completed and which charge finalized it
- `apply_status` — 1=Applied, 2=Canceled, 3=Complete
- `status` — active flag

**Note:** Admin-initiated transitions are NOT logged in these tables. They appear only in system logs (Laravel/FuelPHP log files). The admin controller logs: `"Start contract type change. student_id => X, contract_type_to => Y, department_id_to => Z"`

---

### OLD ASCH Impact: Contract Type Changes During Honki Set (canceled 2026-08-07 — history only)

> The OLD ASCH proration was never built. For the 2027 Honki campaign (NEW ASCH, testing only), a contract change shows up only through the charges themselves — e.g. pattern P11 (B2C/B2E → B2B in the half-price first month; per Kuroda-san's provisional sheet the overlap is a prorated refund, FLOOR(daily price) × overlap days, e.g. 7,425 / 31 = 239 × 21 = 5,019; the B2B charge is not allocated until the B2B CAP/CIP extension below is released).

Contract type transitions affected the planned OLD ASCH revenue proration:
- **B2E → B2B switch** (Pattern 7): Future-only reversion, past prorated discounts kept. Student excluded from future ASCH runs.
- **Charge-level contract_type**: ASCH reads `trn_charge.contract_type` per charge, not `trn_student.contract_type`, because individual charges retain the contract type they were created under.
- **department_id on refund**: When B2E→B2C happens, existing charges get `department_id = 0`, affecting Freee journal `mst_rule_for_journals` lookup.

**Source:** REF-ASCH-06 §3 (Eligibility-Loss Handling)

---

## B2B / B2B2C Plans and the CAP / CIP Allocation (added 2026-11-24)

**Plan contract type (`mst_plan.contract_type`) — the B2B scope key (updated 2026-12-15).** Plans carry their own `contract_type`, with the same values as the student / charge (0 = B2C/B2E standard plans, 1 = B2B, 2 = B2B2C). It is set by the Admin screen button used to create the plan; B2B2C plans are created as 30000000 + `department_id` with `contract_type = 2` (bizmates.jp `controller/api/admin/corp.php` ~424–440, `model/planModel.php:20, 25–26`). Admin can type any plan ID, so a `plan_id` range does not identify B2B (Kuroda-san, G1 round 1, 2026-12-03, `research/CAP/REF-CAP-18-…`).

**Production counts (Bizmates prod, Metabase, Cristoff-san, 2026-12-15, ASCI-38; CSVs in `projects/asca/technical-notes/investigation/20261202-b2b-spec-grounding/`):**

| `mst_plan.contract_type` | Plans | plan_id range | Notes |
|---|---|---|---|
| 0 | 127 | 1–2001 | Standard plans, incl. CAP 1016–1019, 1022, 1023, 1026, 1027 and CIP 1028–1032 (all `0`) |
| 1 (B2B) | 14,663 | 10005951–2001378011 | 14,662 at `plan_id ≥ 20000000` + outlier 10005951; 2001378011 is also `1` |
| 2 (B2B2C) | 3,213 | 30000001–30013195 | No `contract_type = 2` plan below 30000000 |

Charges on `contract_type = 1` plans (2026-12-15): Coaching 10005 = 12,617, Coaching 10015 = 1,266 (coaching-only, expected), **App 10022 = 0**, **Coaching Intensive 10025 = 3** (unexpected; follow-up Q5 / Q6 in ASCI-38).

*History — earlier ranges (Cristoff-san's B2B investigation, Confluence AFH 4872699994, v6 2026-11-20, re-read at v7 2026-11-26):*

| Range | Who | Notes |
|---|---|---|
| 1016–1027 | CAP (standard plans) | ASCA allocation detects these |
| 1028–1032 | CIP (standard plans) | ASCI conversion / refund split detects these |
| 20000001–20024537 | **B2B** company plans (14,545 plans on 11-20) | Not detected by ASCA / ASCI today |
| 30000001–30013186 | **B2B2C** department plans (3,204 on 11-20) | One plan has Coaching Intensive 10025 but no App 10022 (`planModel.php:333-340`) |

**Current behaviour:** CAP / CIP detection gates on plan_id 1016–1032, so a B2B student on a company plan with Coaching + App is **not allocated** (App stays ¥0, Coaching keeps the full amount). Found in the B2C/E UAT mapping (2026-11). **Accounting decision: B2B CAP/CIP is not sold until the B2B allocation is released.**

**Planned B2B CAP/CIP extension (agreed with Kuroda-san; G1 pending, round 2 open):**
- Detection (**changed 2026-12-03**): the **plan's** `mst_plan.contract_type = 1` + product combination + App-present check in SQL. No filter on `trn_charge.contract_type` or the student's contract type. Confirmed in production 2026-12-15: CAP/CIP plans 1016–1032 are `0`, so B2C/B2E bundles are not picked up twice. About 4,000 B2B coaching-only charges a year (13,883 in total on `contract_type = 1` plans, 2026-12-15) must be kept out by the App-present check. *(Was: `plan_id ≥ 20000000` + product combination, no `contract_type` filter.)*
- Safety-net guards kept (per Sales: B2B App always ¥0, same dates, no CAP + CIP coaching together, discount already in `paid_price`).
- **Scope A:** no B2B refund split, a warning log only (no B2B refunds in prod; after a B2B refund the allocated App revenue is not reversed — manual fix).
- B2B is BANK-paid and not renewed.
- **Business context (Kuroda-san, Slack 2026-11-17 / 11-19):** B2B starts selling CAP/CIP from the **April 2027 plan revision** (at most one early case before that). Same list prices as B2C, plus long-term discounts (6 months 5% off, 12 months 10% off) typed by hand into `paid_price` — no separate discount logic. Rounding follows the existing logic (CIP: App = FLOOR, Coaching = total − App); a test for a multi-month charge with a long-term discount is requested. Student replacement (LMS 受講生の入れ替え) may happen; staging test pending.
- **Release conditions (Kuroda-san, 2026-11-24):** B2B on its own branch, not merged into the shared branch before the 12/14–12/17 release; on DEV04 the UAT data must show zero difference on all B2C/B2E rows between the release code and the B2B code; the November production data must show no change on non-CAP/CIP rows (esp. B2B coaching-only charges); B2B checks skip only the B2B bundle, never fail the whole month; confirm 0 production charges with plan_id ≥ 20000000 and product 10022; if released after the 202701 batch, also compare with its production output.
- ⚠️ **DEV04 data note:** Kuroda-san's example B2B student 515 (CIP) is on plan **30000067** (30000000 + department_id) on DEV04, while 3000xxxx is the B2B2C range in production. DEV04 test data may differ from production — check before the B2B rule is finalized (the ≥ 20000000 rule covers both ranges). **Update 2026-12-15:** with the `mst_plan.contract_type = 1` rule, this plan is in scope only if its DEV04 `contract_type` is 1. Check it on DEV04 before creating the B2B test data.
- **Settled (Confluence v7, read 2026-11-26):** CIP also gets the App-present rule (a B2B 10025 charge without an App would otherwise log a `[CIP_CONVERSION]` skip line every run; CIP skips write no table). Production check (Q1-e, 2026-11-20): **0 charges with product 10022 / 10025 on plan_id ≥ 20000000** — B2B CAP/CIP not sold yet, nothing to fix. **Re-check 2026-12-15 (ASCI-38, `contract_type = 1` plans): 10022 = 0, but 10025 = 3** — what they are (real sales, test / admin data, created before or after 11-20) is one paid order created 2026-12-03 (student 308126, plan 20024605, order 100317741, 3 monthly periods 2027-01-04 → 04-03): per month Monthly-12 (product 17) 21,120 + Coaching Intensive 36,575 + **old App 10012 at 1,375** (not 10022). Today the Coaching Intensive is booked in full (CIP conversion accepts only 1028–1032); after the B2B release it stays unconverted because the rule looks for App **10022**. **Explained 2026-12-17 (Kuroda-san):** a real **Executive Plan (CEP)** order, a separate product sold as a half-price trial and registered by hand in Admin; App 10012 and the Monthly-12 amount are intentional; 10025 was a registration mistake that Sales is correcting to 10015. CEP orders stay out of the B2B CAP / CIP rule (`research/CAP/REF-CAP-19-B2B-G1-Feedback-Round2-20261217.md`).
- **Round-2 decisions (2026-12-17):** B2B sells CAP / CIP from **February 2027** (orders signed in January, contracts from February); a January-paid order is processed in the 202701 Pre run (2/1), so B2B must be live before then, with a requested release **by 1/15**. B2B exceptions are listed in the existing `09_ErrorINfo` CSV of the Pre run; Accounting requests fixes via Redmine before the Final run. No migration needed (plan_id columns hold B2B values). B2B charges are also created by `post_regStudent()` and the B2C → B2B switch (`prorated/refund.php addContract()`, one charge per month per product with per-product end dates) — DEV04 case planned.
- ~~Open: `≥ 20000000` also covers the B2B2C range; whether the new guards apply to B2B only or all plans.~~ **Resolved 2026-12-03 (Kuroda-san):** B2B2C is excluded by `mst_plan.contract_type = 1`; guards apply to B2B plans only. Outlier plans 10005951 and 2001378011 are `contract_type = 1` (prod, 2026-12-15), so the rule covers them with no special handling; 10005951 has no Coaching / App charges and is not closed in Admin.
- Release planned the **week of 2027-01-11** (tentative, approved by the business side 2026-11-24; separate from the ASCA / ASCI 12/14–12/17 release). Live status: `docs/asc-projects-task-tracker.md`.
