# ASCI-35 — Dev Handover Prompt (fix 2: count each ticket once)

> **Created in JIRA 2026-12-11 as [ASCI-35](https://bizmates.atlassian.net/browse/ASCI-35)** (Task under ASCI-15). This file is the source of record. In Jira the dev handover prompt is in the description (section "Dev handover prompt"), because Jira comments break underscores in code blocks.

> **Purpose:** paste-ready context + instructions for the assigned dev's Kiro, so their session works from the same sources and applies the change exactly. Replace `ASCI-35` with the real key.
>
> **How to use:** open the accounting repo multi-root workspace (per `docs/workspace-setup.md`), create the branch below, then paste the prompt into a fresh Kiro session.

---

## Branch

```
git checkout feature/ASC/ASC-master
git pull
git checkout -b feature/ASC/ASCI-35-fix-2
```

---

## Paste this into the dev's Kiro (one message)

```
Context load (ASCM monthly batch):
Learn the agentic-toolkit and bizmates-dev-context, then read projects/ascm/project-context.md (section "Known issues (found 2026-12, ASCI-29…33)"), then learn the accounting repo accounting_related_system_for_freee.

Task: ASCI-35 — fix 2 for ASCI-31 / ASCI-32 / ASCI-33: in the monthly batch query, count each ticket once, in the month of its first counted lesson, using only valid evaluation rows (status = 1). Keep result 0 (drafts).

Authoritative sources to read first (do not act from memory):
- The ticket: projects/ascm/technical-notes/jira/tickets/DRAFT-ASCI-fix2-count-each-ticket-once.md (the "Changes to apply" section has the exact find / replace text)
- Design: projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/DESIGN-01-fix1-fix2.md §3
- Decisions: projects/ascm/technical-notes/investigation/20261207-monthly-plan-regression-tickets/REF-01-Slack-Glenn-Kuroda-20261207-08.md §11 and §18

CRITICAL — verify before you change:
1. Every snippet exists in BOTH generateBizmatesQuery() and generateZipanQuery(), in BOTH app/Libs/MonthlyRateCalculationLogic.php (Final) and app/Libs/MonthlyRateCalculationPreLogic.php (Pre). Apply each change in every copy the ticket lists. Do not edit only the first match.
2. The ticket's line numbers are for origin/main 06d44a09 (Final); Pre is 19 lines later. Re-confirm each block against your checkout before editing. If anything shifted, trust the code text and CTE names, not the line numbers.
3. StudentProduct has `sp.status IN (0, 1)`. That is student-product status. Do NOT change it. Only change e.status (EvaluationFilter) and ef2.status (Zipan FilteredUsage).

Changes (all from the ticket):
- Change 1: EvaluationFilter: add `e.id,` as the first column; `AND e.status IN (0, 1)` → `AND e.status = 1`. Keep result IN (0, 1, 2, 3, 4) and the lesson_date window. (4 copies)
- Change 2: add the EvaluationFirstPerTicket CTE right after EvaluationFilter, exactly as in the ticket. (4 copies)
- Change 3: in MonthlyUsage, `LEFT JOIN EvaluationFilter ef` → `LEFT JOIN EvaluationFirstPerTicket ef` (same ON). (4 copies)
- Change 4: generateZipanQuery() only, FilteredUsage ASC-232 check: `AND ef2.status IN (0, 1)` → `AND ef2.status = 1`. (2 copies)
- Change 5: generateBizmatesQuery() only: replace the stale ASC-157 comment in EvaluationFilter with the ticket's text. (2 copies)

Do NOT:
- remove result 0, change the lesson_date window, or change the per-month bounds in MonthlyUsage;
- touch GroupedWithOrderCheck / FinalResult / the final SELECT (that is fix 1, a separate ticket);
- touch correctPrematureExpiry, the refund query, the orphaned-charge query, CSV code, SendJournalsDataLogic, or ls-db;
- run the batch or any tests locally (local DB is mysql:5.7; the query needs MySQL 8) or against production.

Check after editing (read-only):
- Diff generateBizmatesQuery() and generateZipanQuery() between the Final and Pre files: they must still match (only the existing trailing-space difference in a Bizmates comment).
- grep -n "EvaluationFilter ef" app/Libs/MonthlyRateCalculation*.php → only `FROM EvaluationFilter ef` inside EvaluationFirstPerTicket, 4 matches.
- grep -n "e.status IN\|ef2.status IN" app/Libs/MonthlyRateCalculation*.php → must return nothing. The 8 `sp.status IN (0, 1)` lines (4 per file) stay.

Then commit, push feature/ASC/ASCI-35-fix-2, and open a PR into feature/ASC/ASC-master. Verification happens on DEV04 through the DEV04 verify ticket.
```
