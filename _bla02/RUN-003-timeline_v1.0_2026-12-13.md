---
doc_id: RUN-003-timeline
title: "Run 003 timeline: outside disclosures against Anthropic's documents, by date"
version: 1.0
date: 2026-12-13
supersedes: none
status: current
---

# Run 003 timeline: outside disclosures against Anthropic's documents, by date

Source numbers match the Sources table in `RUN-003-anthropic-restrictions_v1.3_2026-12-13.md`, where each has a link and a snapshot hash. "Kind" says whether the outside source is a measurement, a capture, or testimony. No law is cited: nothing opened in this run ties these facts to a statute.

| # | Outside source and date | Kind | What it shows | Anthropic document and date | Which came first | Gap |
|---|---|---|---|---|---|---|
| 1 | X9, Longpre and 22 others, 2024-03-07 | position paper | AI companies' terms and enforcement deter good-faith research (abstract; Anthropic not named in the part read) | none opened | outside | unmatched |
| 2 | X7, US and UK AI Safety Institutes, 2024-11 | measurement | known attacks got harmful compliance 77.8% first try | A4, 2025-08-12, describes safeguards without rates | outside | about 9 months |
| 3 | X3, OR-Bench v5, 2025-06-15 | measurement | Claude 3 models refused 91% to 96% of safe hard prompts; Claude 3.5 Sonnet 43.8% | A4, 2025-08-12, gives no false-positive rate | outside | about 2 months, rate never matched |
| 4 | user reports from early August 2025 (per A3 and X6) | reports | degraded responses | A3, 2025-09-17, admits three bugs from 2025-08-05 | outside | about 6 weeks |
| 5 | X5 citing the AMD audit of 6,852 sessions, reports building from early April 2026 | measurement, via press | degraded reasoning in Claude Code | A2, 2026-04-23, admits changes live from 2026-03-04 | outside | 7 weeks from first change to disclosure |
| 6 | X10, Ji and others, 2026-04-04 | measurement | classifier wrongly blocked 31.9% of graded safe actions, missed 81.0% of dangerous ones | A8, 2026-03-25: 0.4% and 17% | Anthropic | 10 days; figures conflict |
| 7 | G1, GitHub issue 66547, 2026-06-09 | first-hand report | ip_reminder block added 15+ times, told model not to mention it | A11, entry 2026-11-09, names ip_reminder for claude.ai; a commenter says an entry dated 2026-09-01 also does (not opened) | outside | at least 12 weeks; nothing for Claude Code |
| 8 | X11, TechCrunch, 2026-06-10 | testimony, named | Fable blocks benign security tasks and falls back to another model | A12, updated 2026-10-06, concedes blocks on allowed security work | not known: A12's first publication date is not shown | not known |
| 9 | X12, TechCrunch, 2026-07-23 | testimony, named | guardrails impede offensive security research at four firms | A12, updated 2026-10-06 | not known | not known |
| 10 | X1, Sho Naka, 2026-07-27 | first-hand count | 437 occurrences of the tag in one session log | A11, 2026-11-09 | outside | about 15 weeks |
| 11 | X4, Cloud Security Alliance note, 2026-09-08 | test, 5 trials each | injection chain passed the classifier 3 of 5 and 4 of 5 | A9, 2026-05-25: classifier is one layer, not a substitute | Anthropic | consistent with A9 |
| 12 | G2, GitHub issue 95941, 2026-09-21; wire capture 2026-10-02 | capture | outgoing request lacks the tag, reply lists it; six users, four models | none for Claude Code; issue open with no Anthropic reply as of 2026-11-29 | outside | unanswered, 12 weeks and counting |
| 13 | X8, Backslash, 2026-09-27 | test | denials routed around in 9 of 16 cases | A1 (no date shown): policy wording unpublished | not known | not known |
| 14 | E0 and E1, this chat, 2026-12-13 | first-hand | install denied with a category only, then allowed on approval | A1 (no date shown) names the category and says the wording is not listed | Anthropic | consistent with A1 |

## Strength, plainly

- Measurements and captures: rows 2, 3, 5, 6, 7, 10, 12.
- Testimony without numbers: rows 8, 9.
- A position paper that does not name Anthropic in the part read: row 1.
- Rows where Anthropic's document came first and the outside finding agrees with it: 11, 14.
