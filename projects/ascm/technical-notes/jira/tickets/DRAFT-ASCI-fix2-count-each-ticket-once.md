# ASCI-35 — [CR] Monthly batch: count each ticket once (fix 2 for ASCI-31 / 32 / 33)

> **Status 2026-12-14:** Done in Jira; `feature/ASC/ASCI-35-fix-2` merged into `feature/ASC/ASC-master` (PR #339, `790d2ca6`). DEV04 deploy branch `feature/dev04/ASCI-35-fix-2`.

> **Created in JIRA 2026-12-11 as [ASCI-35](https://bizmates.atlassian.net/browse/ASCI-35)** (Task under ASCI-15). This file is the source of record. In Jira the dev handover prompt is in the description (section "Dev handover prompt"), because Jira comments break underscores in code blocks.

> **Draft, not created in JIRA yet (2026-12-11).** Replace `ASCI-35` with the real key everywhere once created. This file is the source of record; the JIRA ticket carries the same content (this Jira renders Markdown).
>
> **Handover to the dev:** the paste-ready dev-Kiro prompt is `DRAFT-ASCI-fix2-dev-handover-prompt.md` (same folder). The dev follows that prompt so their Kiro works from the same sources.

**Type:** Task
**Parent:** ASCI-15 ([Ops] — DEV04, Investigations, Debugging & Deployment)
**Priority:** High
**Assignee:** Throy-san
**Target:** December release (working target 12/21, if a release on the code-freeze day is allowed)
**Git:** base `feature/ASC/ASC-master` (= `main` `06d44a09`, updated by the Lead 2026-12-11) → `feature/ASC/ASCI-35-fix-2` → PR into `feature/ASC/ASC-master`
**Order:** **fix 2 first.** Fix 1 (`feature/ASC/ASCI-36-fix-1`) branches after this PR is merged.
**Source (decisions):** `projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/REF-01-Slack-Glenn-Kuroda-20261207-08.md` §11 (Kuroda-san 12-09 2:18 PM) and §18 (Accounting OK, 6:01 PM)
**Design:** `.../20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md` §3
**Related:** ASCI-31, ASCI-32, ASCI-33 (reported issues), ASCI-34 (DEV04 baseline), fix 1 ticket, DEV04 verify ticket

---

## Summary

The monthly batch counts every **evaluation row** on a ticket as one lesson. When a ticket has more than one row (a reverted row next to the valid one, two taught lessons, or a draft next to the taught row), a fully used plan is billed one extra ticket.

Change the monthly query so it:
1. counts only valid evaluation rows (`status = 1`),
2. counts each ticket **once**, in the month of its **first** counted lesson,
3. keeps drafts (result 0) when they are the only row.

Accounting's rule (Kuroda-san, 2026-12-09): "count each ticket once and add e.status = 1, keep result 0, and if one ticket's lessons fall in two different months, count it in the month of the first lesson."

## Context

- Production cases (Kuroda-san / Throy-san): Bizmates 3205329; Zipan 12658, 13788, 13593, 15023, 12997, 11569, 12114; Bizmates 2784950, 2889463, 3073269 (status 0 pattern).
- Cause in code: `MonthlyUsage` joins `EvaluationFilter` and sums one per joined row. The filter has accepted `status IN (0, 1)` since ASC-164 (`0227a737`, 2026-04-15).
- No DB change, no migration, no new table. Only query text in two files.
- The monthly files are identical on `main`, `feature/ASC/ASC-master`, ASCA-master and ASCI-master (checked 2026-12-11), so the line numbers below hold.

## Scope — accounting repo (`accounting_related_system_for_freee`)

Two files, two query functions each, **four copies** in total:

| File | Function | Line range |
|---|---|---|
| `app/Libs/MonthlyRateCalculationLogic.php` (Final) | `generateBizmatesQuery()` | 302-870 |
| `app/Libs/MonthlyRateCalculationLogic.php` (Final) | `generateZipanQuery()` | 875-1405 |
| `app/Libs/MonthlyRateCalculationPreLogic.php` (Pre) | `generateBizmatesQuery()` | 321-889 |
| `app/Libs/MonthlyRateCalculationPreLogic.php` (Pre) | `generateZipanQuery()` | 894-1424 |

- [ ] Change 1 — `EvaluationFilter`: add `e.id`, change `e.status IN (0, 1)` to `e.status = 1` (all 4 copies)
- [ ] Change 2 — add the `EvaluationFirstPerTicket` CTE after `EvaluationFilter` (all 4 copies)
- [ ] Change 3 — `MonthlyUsage`: join `EvaluationFirstPerTicket` instead of `EvaluationFilter` (all 4 copies)
- [ ] Change 4 — Zipan only: ASC-232 check in `FilteredUsage`, `ef2.status IN (0, 1)` → `ef2.status = 1` (2 copies: Final and Pre `generateZipanQuery()`)
- [ ] Change 5 — Bizmates only: fix the stale ASC-157 comment in `EvaluationFilter` (2 copies)

## Changes to apply

Most snippets below appear **twice in each file** (once in `generateBizmatesQuery()`, once in `generateZipanQuery()`). Each change says where it applies. Line numbers are for the **Final** file; in the **Pre** file the same code is **19 lines later**.

### Change 1 — `EvaluationFilter` (Bizmates 372-390, Zipan 937-950; Pre 391 / 956)

In **both** functions, find:

```sql
            EvaluationFilter AS (
                SELECT
                    e.ticket_id,
                    e.student_id,
                    e.lesson_datetime,
                    e.lesson_date
                FROM trn_evaluation e
                WHERE e.ticket_type = 3
                    AND e.status IN (0, 1)
                    AND e.result IN (0, 1, 2, 3, 4)
```

Replace with:

```sql
            EvaluationFilter AS (
                SELECT
                    e.id,
                    e.ticket_id,
                    e.student_id,
                    e.lesson_datetime,
                    e.lesson_date
                FROM trn_evaluation e
                WHERE e.ticket_type = 3
                    -- FIX ASCI-31: count valid evaluation rows only (status 0 = reverted / replaced).
                    AND e.status = 1
                    AND e.result IN (0, 1, 2, 3, 4)
```

Leave the `lesson_date BETWEEN ...` lines below it unchanged. Do **not** remove result 0.

### Change 2 — new CTE `EvaluationFirstPerTicket`

In **both** functions, right after the `EvaluationFilter` CTE's closing `),` (Bizmates after 390, Zipan after 950), insert:

```sql
            -- FIX ASCI-31/32/33: count each ticket once, in the month of its first
            -- counted lesson. ef.id breaks ties when two rows share the same time.
            EvaluationFirstPerTicket AS (
                SELECT ticket_id, student_id, lesson_datetime
                FROM (
                    SELECT
                        ef.ticket_id,
                        ef.student_id,
                        ef.lesson_datetime,
                        ROW_NUMBER() OVER (
                            PARTITION BY ef.ticket_id, ef.student_id
                            ORDER BY ef.lesson_datetime, ef.id
                        ) AS rn
                    FROM EvaluationFilter ef
                ) x
                WHERE x.rn = 1
            ),
```

### Change 3 — `MonthlyUsage` join (Bizmates 505-506, Zipan 1069-1070; Pre 524 / 1088)

In **both** functions, find:

```sql
                LEFT JOIN EvaluationFilter ef
                    ON ef.ticket_id = tm.ticket_id AND ef.student_id = tm.student_id
```

Replace with:

```sql
                LEFT JOIN EvaluationFirstPerTicket ef
                    ON ef.ticket_id = tm.ticket_id AND ef.student_id = tm.student_id
```

Keep the alias `ef`. The `SUM(CASE WHEN ef.lesson_datetime ...)` above it does not change.

### Change 4 — Zipan only: ASC-232 check (Final 1118, Pre 1137)

In `generateZipanQuery()` only, inside `FilteredUsage`, find:

```sql
                            AND ef2.ticket_type = 3
                            AND ef2.status IN (0, 1)
                            AND ef2.result IN (0, 1, 2, 3, 4)
```

Replace with:

```sql
                            AND ef2.ticket_type = 3
                            AND ef2.status = 1
                            AND ef2.result IN (0, 1, 2, 3, 4)
```

### Change 5 — Bizmates only: stale comment (Final 382-387, Pre 401-406)

In `generateBizmatesQuery()` only, replace the comment block that starts `-- FIX ASC-157: Extend the trailing edge of the evaluation window by 2 days` with:

```sql
                    -- FIX ASC-157: Extend the trailing edge of the evaluation window by 2 days
                    -- beyond the last day of the target month, so lessons on the 1st-2nd of
                    -- the next month are visible. MonthlyUsage then counts them in the
                    -- calendar month they occurred in (the target month ends at LAST_DAY + 1 DAY).
```

### After the edits

- Diff `generateBizmatesQuery()` and `generateZipanQuery()` between the Final and Pre files. Apart from the one existing trailing-space difference in a Bizmates comment, they must still match.
- `grep -n "EvaluationFilter ef" app/Libs/MonthlyRateCalculation*.php` must now show only the line inside `EvaluationFirstPerTicket` (`FROM EvaluationFilter ef`), four times in total.
- `grep -n "e.status IN\|ef2.status IN" app/Libs/MonthlyRateCalculation*.php` must return nothing. (`sp.status IN (0, 1)` stays: 4 lines per file, student-product status — Final 329, 902, 1533, 1580; Pre 348, 921, 1544, 1591.)

## Out of scope / do NOT touch

- Do not remove result 0 from the filter (Accounting: keep result 0).
- Do not change the `lesson_date` window or the per-month bounds in `MonthlyUsage`.
- Do not touch fix 1 (`GroupedWithOrderCheck`, `FinalResult`, final `SELECT`): separate ticket.
- Do not touch `correctPrematureExpiry`, the refund query, the orphaned-charge query, `StudentProduct` (`sp.status IN (0, 1)` there is student-product status, not evaluation status), CSV generation, `SendJournalsDataLogic`, ls-db.
- **Do not run the batch locally or against production.** The local Docker DB is `mysql:5.7`; this query needs MySQL 8 (`WITH RECURSIVE`, window functions). Verification is on DEV04 only.

## QA scope note (Glenn-san)

QA on DEV04 after the DEV04 verify ticket. Test data to prepare:
- two taught rows on one ticket (same month, and in two months);
- a draft (result 0) and a taught row for the same lesson;
- a status 0 row next to a status 1 row on one ticket;
- a ticket whose only row is status 0;
- a ticket whose only row is a draft.

Expected values for the production cases: DESIGN-01 §6.

## Acceptance Criteria (Definition of Done)

- [ ] All five changes applied in all their copies (Final and Pre; Bizmates and Zipan as listed).
- [ ] Final and Pre query functions still match each other.
- [ ] On DEV04 (via the verify ticket): a ticket with several counted rows counts once, in its first lesson's month; a status-0-only ticket counts 0; a draft-only ticket counts 1.
- [ ] On DEV04: every other difference against the ASCI-34 baseline is one of the allowed kinds (lower taken / paid on multi-row tickets; month shifts with the same charge total; rows removed after a contract's end month when their only counted lesson was an extra row).
- [ ] PR merged into `feature/ASC/ASC-master`.

## Verification

DEV04 only, through the DEV04 verify ticket (Throy-san runs, Glenn-san checks): merge `feature/ASC/ASCI-35-fix-2` into `deployment/dev04`, rerun 202605–202611, compare with the ASCI-34 baseline.

## Dependencies / timing

- ASC-master updated to `main` (done 2026-12-11).
- ASCI-34 baseline posted before the DEV04 rerun.
- Fix 1 branches after this PR is merged.

## References

- Design: DESIGN-01 §3 (change), §6 (expected results), §7 (DEV04 steps)
- Explanation: REPORT-03 §4
- Analysis: REPORT-00 §5 / §11, REPORT-01 (code grounding), REPORT-02 §5 / §6

---

## Handover — how the dev executes this

**Paste-ready dev-Kiro prompt:** `DRAFT-ASCI-fix2-dev-handover-prompt.md` (same folder).

**The one trap (do NOT miss):** each snippet exists in **both** `generateBizmatesQuery()` and `generateZipanQuery()`, in **both** files. Editing only the first match in a file leaves the Zipan query (and the other file) unfixed. After editing, run the two `grep` checks above.

**Defaults to confirm in review (DESIGN-01 §2):** D-3 the first lesson is chosen within the existing evaluation window; D-4 `status = 1` is applied before choosing the earliest row.
