# DRAFT — ASCH test prerequisites: CDB / HCI branches and test-data commands (investigation)

## Document Info

| | |
|---|---|
| **Document type** | Jira ticket draft (not created: Atlassian MCP disconnected on 2026-12-16) |
| **Date** | 2026-12-16 |
| **Author** | Noel Palo, Lead Developer |
| **Assisted by** | Kiro |
| **Project / parent** | ASCI, Task under **ASCI-15** (same place as ASCI-38; move to the ASCH project if the Lead prefers) |
| **Assignee** | Cristoff-san (`712020:6ee550db-a39b-474f-a18b-c1476e9311dd`) |
| **Priority** | Medium |
| **Source** | Slack thread 12-11 → 12-14 (`research/ASCH-2027/REF-ASCH2027-05-…`) |

## Title

DEV04 - ASCH test prerequisites: which CDB / HCI branches the ASCx team needs, and which commands create the test data (investigation only)

## Description

### Background

ASCH 2027 (Honki set) is testing only. ASCA / ASCI testing is about to finish, so QA (Glenn-san) may start ASCH testing soon. The ASCH test data (patterns P1–P12) is created through the CDB and HCI projects on dev04, then Throy-san runs the ASC batch to produce the Daily and Monthly CSVs.

From the Slack thread (12-14):
- dev04 has CDB but not HCI. The dev04 Honki product list in bizmates.jp and MBTI_backend is the old one (Coaching 10015 only, App 10012 only). HCI-master adds Coaching 10025 and App 10022 (Glenn-san / Devin's analysis, not yet verified in code).
- Kuroda-san asked for `feature/HCI/HCI-master` to be synced to dev04 **after the ASCx release on 12/21**, for all three repos (bizmates.jp, MBTI_backend, MBTI_frontend), HCI DB migrations included. DevOps (Paolo) says it is a sync with main after the Dec 15 deployment.
- Glenn-san noted that HCI-master also brings newer CAP/CIP changes, so it must be checked with the HCI team first.
- Test data needs more than the deploy: charges get today's dates and are shifted with SQL, the charge batch runs with a target date, and 6th-month eligibility rows may need SQL.

### Scope: investigation only (read-only)

- **Do not deploy, merge or run anything on dev04.** The deploy waits until after 12/21 (Kuroda-san), and ASCI / ASCA B2B data on dev04 must stay unaffected.
- **Do not run commands against production.** Read code and docs; ask the HCI / CDB team where code is not enough.
- If the Lead gets Kuroda-san's OK to start ASCH testing earlier, this ticket's answer is what decides what can run on dev04 without HCI.

### Part 1 — Branches

For each repo, fill one row of the table in the deliverable:

1. **bizmates.jp**, **MBTI_backend**, **MBTI_frontend**: the exact branch(es) needed on dev04 for the ASCH prerequisites (expected: `feature/HCI/HCI-master`, plus the CDB branch). State what is on `deployment/dev04` now (head commit, date) and what is missing.
2. **ls-database-migrations**: which HCI / CDB migrations are not yet applied on dev04 (campaign tables, eligibility table, any new columns), and the branch they live on.
3. **accounting_related_system_for_freee**: confirm nothing from HCI / CDB is needed there (the ASC batch only reads `trn_charge`).
4. **What else HCI-master brings** beyond the Honki list (newer CAP / CIP changes, e.g. CAP-382 and CIP-218 are already on dev04). Check for conflicts with the ASCA / ASCI code and data already on dev04. List the HCI tickets involved (the thread names HCI-52, HCI-11, HCI-62, HCI-100; confirm or correct).
5. **Deploy path:** which branch DevOps merges into `deployment/dev04` per repo, whether it is "sync with main" or "merge HCI-master", and what has to be true first (Dec 15 production deploy finished, main contains HCI).

### Part 2 — Commands and special steps

For each step needed to get the ASCH test data in place **before Throy-san runs the ASC batch**, give: the exact command or SQL, the repo / server / platform that runs it, who can run it, the order, the inputs (target date, campaign ids), and how to check it worked.

Start from these (from the thread, to confirm or correct):
- `php oil r charge <target_date>` in bizmates.jp, the charge batch with a target date, to simulate renewals and the 6th-month half-price charge.
- `cdb:store-honkiset-eligible-students --campaign-ids=1,2` in MBTI_backend. It only finds purchases inside the campaign periods (schedule rows 324 and 334).
- Inserting `trn_campaign_discount_eligibility` rows by SQL for January test students, with the payout date equal to the 6th Coaching charge date.
- The CDB store and maintain batches: names, order, schedule, how to trigger them on dev04.
- Shifting charge dates to the workbook dates with SQL.
- Whether the CAP 6th month is skipped when App 10022 is missing from the Honki list (Kuroda-san asked to check this with the HCI team).

Also answer:
- Are there **seeders, config or env flags** on dev04 for the Honki campaign (campaign period rows, product list, price tier 2 / half price)?
- Is anything needed on **other platforms** (LMS, Admin, the CDB service, MyStage)? Which one creates the charges for patterns P1–P12 (student registration, purchase flow, Admin REFUND with a typed amount, REFUND DATE, immediate REST, switch to B2B)?
- Which patterns can be created **now** on dev04 without HCI (thread: P1, P4, P8 CAP and CIP, P10, P11, P12, controls) and which need the sync (P2, P3, P5, P9 CAP 6th month; CIP 6th month; P6; P7; lesson-bundled CIP refund)? Confirm or correct.

### Deliverable

Post one comment on this ticket (and, if long, a markdown file in dev-context under `projects/asch/technical-notes/research/ASCH-2027/`) with:

1. A table: **repo | branch needed | on dev04 now? | migrations | what is missing**.
2. An ordered list of **commands** (step, command, where it runs, who, how to verify), ready for Throy-san and Glenn-san to follow.
3. A list of **risks to ASCA / ASCI data and testing on dev04** and how to avoid them.
4. A list of **questions for the HCI team / DevOps (Paolo)** that the code could not answer.
5. Any statement that differs from the thread summary above.

### Done when

- [ ] Branch table filled for all repos, including migrations
- [ ] Ordered command list posted
- [ ] Risks and open questions posted
- [ ] Lead notified (so the DevOps sync request can be raised right after 12/21)

## Notes for the Lead

- Create the ticket when the Atlassian MCP is reconnected, or paste this into Jira by hand.
- Target: the answer before the 12/21 release, so the HCI sync request can go to DevOps the same day.
- Starting ASCH testing before 12/21 is **not agreed**: Kuroda-san (12-14) asked to start after 12/21 to protect the final ASCx testing and the ASCI / ASCA B2B data on dev04. Get his and Glenn-san's OK first.
