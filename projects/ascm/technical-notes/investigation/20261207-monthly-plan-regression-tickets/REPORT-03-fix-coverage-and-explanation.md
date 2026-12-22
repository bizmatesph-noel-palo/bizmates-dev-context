# REPORT-03: How fix 1 and fix 2 resolve ASCI-29 to ASCI-33 (coverage and explanation)

| | |
|---|---|
| **Document type** | Investigation report (explanation of the planned fixes) |
| **Date** | 2026-12-11 |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Status** | Draft. Fix 1 scope decided by Kuroda-san: D-1 yes (Zipan included), D-2 no (order charges only) — REF-01 §21. Tickets: ASCI-35 (fix 2), ASCI-36 (fix 1), ASCI-37 (DEV04 verify) |
| **Audience** | Kuroda-san (PM), Patrick-san (SDM), Throy-san, Glenn-san |
| **Based on** | `DESIGN-01-fix1-fix2.md` (design), REPORT-00 / 01 / 02 (analysis), `REF-01-Slack-Glenn-Kuroda-20261207-08.md` (decisions) |
| **Code base** | accounting `origin/main` `06d44a09` (same monthly files on ASCA-master and ASCI-master) |

This report explains, in plain terms, what goes wrong in each ticket, what each fix changes, and what stays out of scope. The SQL is in DESIGN-01. No code, ticket, DB or config was changed.

## 1. Summary

| Fix | One-line rule (Accounting, 2026-12-09) | Tickets |
|---|---|---|
| **Fix 1** | After the old charge's remaining tickets have expired in its last month, output no row for it in later months | ASCI-29 |
| **Fix 2** | Count each ticket once, in the month of its first lesson; count only valid evaluation rows (`status = 1`); keep drafts (result 0) | ASCI-31, ASCI-32, ASCI-33 (covers "fix 3") |

- Every production case found so far is covered by fix 1 or fix 2.
- ASCI-30 needs no fix (closed: DEV04 data artifact).
- Out of scope: months already booked (Accounting corrects its books), the May early-expiry rows (already fixed for new runs by ASC-311), the one-day end-date overhang (separate ticket), and platform-side causes.

## 2. How the monthly batch counts a plan (background)

For each charge and month, the batch books units = **lessons taken + tickets expired**, at the charge price divided by the plan's ticket count. Two numbers drive this:
- **Lessons taken** comes from evaluation rows (`trn_evaluation`) on the charge's tickets.
- **Carried over** to the next month is the plan's ticket count minus all lessons taken so far. It does not subtract tickets already expired.

Both problems below come from these two rules.

## 3. Fix 1 — ASCI-29: the last charge is billed again

### What goes wrong
1. A student's charge is the **last charge of its order** (for example, the student renews under a new order).
2. In the charge's **end month**, the batch expires all remaining tickets and books them. This is correct.
3. The student can still use an old ticket after the contract ends (tickets stay valid for about 60 days). If a lesson falls in the next month, that month gets a row for the old charge, because months with a lesson are always kept.
4. That row carries over the same remaining tickets (carry-over ignores the expiry) and, because the charge is still flagged as "last in order", expires and books them **again**.

**Example (2906231, Bizmates, 8 tickets, 1,254 JPY each):**

| Month | Today | After fix 1 |
|---|---|---|
| June (end month) | taken 1, expired 7, 10,032 JPY | same |
| July | carried 7, taken 1, expired 6, **8,778 JPY** | **no row** |
| Total | 18,810 JPY for a 10,032 JPY charge | 10,032 JPY |

### What fix 1 changes
A new flag marks months **after** the end month of a charge that is last in its order. Those rows are removed at the very end of the query. The end month is not touched, so it still expires everything once.

### Coverage

| Case | Covered |
|---|---|
| Bizmates 2906231 (Jul), 3055177 (Aug); 2782285, 2785060 (April) | Yes |
| Zipan charges with the same pattern | **Yes** (D-1 = yes, Kuroda-san): same change in the Zipan query. None found in production |
| Charges **without** an order number (B2C/B2E last charge) | **No, not needed** (D-2 = no, Kuroda-san: the only B2C/B2E monthly-count plan has ticket validity = charge period, and booking checks validity; no prod case May–Nov). The "last in order" flag needs an order number. None known. A B2C version needs a different test and its own design (DESIGN-01 §4.4) |

## 4. Fix 2 — ASCI-31, 32, 33: one lesson counted more than once

### What goes wrong
The batch counts **evaluation rows**, not tickets. One ticket can have more than one row:

| Pattern | Ticket | Example |
|---|---|---|
| A. Reverted row (status 0) next to the valid row | ASCI-31, ASCI-33 | Bizmates 2784950: reverted no-show + taught; Zipan 12114: reverted no-show + new no-show |
| B. Two taught lessons on one ticket (after an emergency) | ASCI-32, ASCI-33 | Bizmates 3205329; Zipan 12658, 13788, 11569 |
| C. Draft (result 0) and taught row for the same lesson | ASCI-33 | Zipan 13593, 15023, 12997 |

Each extra row adds one "lesson taken". On a plan that is **fully used**, that is one ticket billed above the charge price. On a plan that is not fully used, it only moves one ticket of revenue to an earlier month.

Since ASC-164 (2026-04-15) the filter also accepts status 0 and result 0 rows, which adds patterns A and C. Pattern B existed before that.

### What fix 2 changes
1. Only valid rows count (`status = 1`). Pattern A's reverted row drops out.
2. For each ticket, only the **earliest** remaining row counts. Patterns B and C become one lesson. The lesson counts in the month of that first row (Accounting's rule for a ticket used in two months).
3. Drafts stay counted when they are the only row (a lesson saved as Draft and never finalized still used the ticket).

**Example (13593, Zipan, 5 tickets, 2,750 JPY each):**

| Month | Today | After fix 2 |
|---|---|---|
| July | taken 6 on a 5-ticket plan, 16,500 JPY | taken 5, 13,750 JPY |

**Example (12658, Zipan, 15 tickets, 2,090 JPY each), a ticket used for two lessons in May:**

| Month | Today | After fix 2 |
|---|---|---|
| May | 7 counted on 6 tickets | 6, **−2,090 JPY** |
| June | carried 8, taken 9, 18,810 JPY | carried 9, taken 9, 18,810 JPY |

### Coverage

| Case | Covered |
|---|---|
| ASCI-31: 2784950, 2889463, 3073269 (Bizmates), 12114 (Zipan) | Yes |
| ASCI-31: ticket with only status 0 rows | Yes (counts 0) |
| ASCI-32: 3205329, 3033180 (Bizmates), 12658, 13788, 11569 (Zipan) | Yes |
| ASCI-33: 13593, 15023, 12997 (draft + taught) | Yes ("fix 3" not needed) |
| ASCI-33: duplicate student-product rows | Ruled out by Throy-san's data |

## 5. Full map

| Ticket | Fix | Status |
|---|---|---|
| ASCI-29 | Fix 1 | Bizmates and Zipan order charges covered (D-1 yes); B2C/B2E not covered by decision (D-2 no) |
| ASCI-30 | none | Closed 12-09 (DEV04 data artifact) |
| ASCI-31 | Fix 2 | Covered |
| ASCI-32 | Fix 2 | Covered |
| ASCI-33 | Fix 2 | Covered (all three patterns) |

## 6. Not fixed by fix 1 or fix 2

| Item | Why | Handling |
|---|---|---|
| Months already booked (May–Nov and earlier) | The batch does not rewrite months already sent to freee | Accounting corrects its books from Kuroda-san's production list |
| May early-expiry rows 3064794, 3064745, 3065690 (14,850 JPY each) | Already fixed for new runs by ASC-311 (on `main` since 7/23); the May rows stay as booked | Part of Accounting's correction |
| One-day end-date overhang (Zipan PayPal; seen on DEV04) | Different cause: the early-expiry correction and the next-month row read different end dates | Separate ticket (REPORT-02 §6c) |
| Platform causes (two taught lessons on one ticket after an emergency; Zipan's insert check ignores drafts) | The fixes stop the double count in the batch, not the extra rows on the platform | Platform items (Bizmates / Zipan), outside ASC |

## 7. Side effects to expect

- **Monthly split changes** on charges with a double-counted ticket whose plan was not fully used. The charge total stays the same.
- **No other row should change.** The DEV04 before/after diff (DESIGN-01 §7) checks this after each fix.
- **No DB change**, no new table, no change to CSV formats or freee sending.

## 8. Open

| ID | Question | Owner |
|---|---|---|
| D-1 | ~~Fix 1 in the Zipan query too?~~ **Yes** (REF-01 §21) | Decided |
| D-2 | ~~Fix 1 for B2C last charges?~~ **No** (REF-01 §21) | Decided |
| D-3 / D-4 / D-5 | Look-back window, order inside fix 2, where fix 1 removes rows (defaults in DESIGN-01 §2) | Throy-san (review) |
| D-6 | Branch and release path | Lead / Patrick-san |
