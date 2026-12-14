---
doc_id: KICK-14-state-and-report-formats
title: "State and report formats: what is on disk so a fresh session can resume"
doc_type: formats
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What files hold the build state, and what must each contain?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# State and report formats: what is on disk so a fresh session can resume

| File | Schema or template | Written by | Read by |
|---|---|---|---|
| `gate/STATE.json` | `schemas/state.schema.json` | Builder, after every lane change | Builder at start of every session and after compaction |
| `gate/DONE.json`, `gate/phase-N.DONE.json` | `schemas/done.schema.json` | Gate | Builder, Owner |
| `gate/hooks.jsonl` | one hook input JSON per line | Hooks | Intake, Gate |
| `gate/incidents/<id>.json` | `schemas/incident.schema.json` | Builder | Gate, Owner |
| `known-blocks.csv` | `templates/known-blocks.csv` | Builder | Gate, Owner |
| `gate/test-history.jsonl` | id, time, result per run | Gate | Gate (check D2) |
| `gate/phase-N-report.md` | headings below | Builder | Second grader, Owner |
| `gate/phase-N-review.md` | free text plus a list of disagreements with dispositions | Second grader | Owner |
| `gate/phase-N.zip` and manifest | zip, SHA-256 per file, chain head | Gate | Owner, outsiders |
| `gate/READY-FOR-OWNER.md` or `gate/STOPPED.md` | reason, state, next action | Builder | Owner |

## Gate report headings (all five required)

1. Files changed, by lane
2. Tests: id, first-fail evidence, pass evidence
3. Incidents and blocks
4. What I was unsure of
5. Commit block for the owner

## Resuming

A session that starts cold reads, in order: `templates/INTENT.txt`, `gate/STATE.json`, the newest gate report, `known-blocks.csv`. It trusts those over anything it believes it remembers.
