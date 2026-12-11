# ASCI-36 — Dev Handover Prompt (fix 1: no row after the last charge's end month)

> **Created in JIRA 2026-12-11 as [ASCI-36](https://bizmates.atlassian.net/browse/ASCI-36)** (Task under ASCI-15). This file is the source of record. In Jira the dev handover prompt is in the description (section "Dev handover prompt"), because Jira comments break underscores in code blocks.

> **Purpose:** paste-ready context + instructions for the assigned dev's Kiro, so their session works from the same sources and applies the change exactly. Replace `ASCI-36` (this ticket) and `ASCI-35` (fix 2) with the real keys.
>
> **How to use:** wait until the fix 2 PR is merged into `feature/ASC/ASC-master`, create the branch below, then paste the prompt into a fresh Kiro session. Check the ticket's D-1 line (Zipan yes / no) first.

---

## Branch

```
git checkout feature/ASC/ASC-master
git pull
git checkout -b feature/ASC/ASCI-36-fix-1
```

---

## Paste this into the dev's Kiro (one message)

```
Context load (ASCM monthly batch):
Learn the agentic-toolkit and bizmates-dev-context, then read projects/ascm/project-context.md (section "Known issues (found 2026-12, ASCI-29…33)"), then learn the accounting repo accounting_related_system_for_freee.

Task: ASCI-36 — fix 1 for ASCI-29: in the monthly batch query, do not output any row for the last charge of an order in the months after its end month (its remaining tickets were already expired in the end month).

Zipan scope (D-1): [fill in from the ticket: "Bizmates only" or "Bizmates and Zipan"].

Authoritative sources to read first (do not act from memory):
- The ticket: projects/ascm/technical-notes/jira/tickets/DRAFT-ASCI-fix1-no-row-after-last-charge-expiry.md (the "Changes to apply" section has the exact find / replace text)
- Design: projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md §4
- Decision: projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/REF-01-Slack-Glenn-Kuroda-20261207-08.md §18

CRITICAL — verify before you change:
1. This branch starts after fix 2 is merged, so the ticket's line numbers (origin/main 06d44a09) have moved down by about 20 lines. Find each block by its text and CTE name, not by line number.
2. Each snippet exists in both generateBizmatesQuery() and generateZipanQuery(), in both app/Libs/MonthlyRateCalculationLogic.php (Final) and app/Libs/MonthlyRateCalculationPreLogic.php (Pre). Changes 1–3 go in generateBizmatesQuery() of both files. Changes 4–6 go in generateZipanQuery() of both files, only if D-1 = yes.
3. Drop the rows ONLY in the final SELECT. Do not filter them in FilteredUsage or any earlier CTE: OrderedMonths' total_rows and Grouped's rn = total_rows depend on the full row set.
4. Zipan's FinalResult reads FROM AllMonthsWithCarryover g. If D-1 = yes, add the flag to AllMonthsWithCarryover too (Change 5a), not only to FinalResult.

Changes (all from the ticket):
- Change 1: GroupedWithOrderCheck: after the is_last_charge_in_order CASE, add the is_after_last_charge_expiry CASE (same test with `<` instead of `<=`).
- Change 2: FinalResult: add `g.is_after_last_charge_expiry,` after `g.target_ym,`.
- Change 3: final SELECT: add `AND is_after_last_charge_expiry = 0` after the target_ym condition. Do not add the flag to the selected columns.
- Changes 4–6 (Zipan, only if D-1 = yes): same as 1–3, plus `g.is_after_last_charge_expiry,` in AllMonthsWithCarryover after `g.is_last_charge_in_order,`.

Do NOT:
- change is_last_charge_in_order itself;
- touch fix 2's changes (EvaluationFilter, EvaluationFirstPerTicket, MonthlyUsage);
- touch correctPrematureExpiry, the refund query, the orphaned-charge query, CSV code, SendJournalsDataLogic, or ls-db;
- try to cover charges without an order number (out of scope, D-2);
- run the batch or any tests locally (local DB is mysql:5.7; the query needs MySQL 8) or against production.

Check after editing (read-only):
- Diff generateBizmatesQuery() and generateZipanQuery() between the Final and Pre files: they must still match (only the existing trailing-space difference in a Bizmates comment).
- grep -c "is_after_last_charge_expiry" in each file → 3 (Bizmates only) or 7 (Bizmates + Zipan).

Then commit, push feature/ASC/ASCI-36-fix-1, and open a PR into feature/ASC/ASC-master, mentioning the fix 2 ticket key. Verification happens on DEV04 through the DEV04 verify ticket, after the fix-2-only run.
```
