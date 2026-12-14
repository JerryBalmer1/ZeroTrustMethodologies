---
doc_id: KICK-06-runbook
title: "Runbook: numbered steps with entry condition, exit condition and owner"
doc_type: runbook
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "In what order do things happen, what must be true to start and to finish each, and what can run in parallel?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Runbook: numbered steps with entry condition, exit condition and owner

| Step | What | Entry condition | Exit condition | Owner | Parallel with |
|---|---|---|---|---|---|
| 0 | Preflight | repository exists | every P item true; T0 tests seen to fail then pass; intent hash signed | Owner | — |
| 1 | Contract | step 0 done | T1 tests pass; vectors match in PowerShell; `DONE.json` all true | Builder, Gate | — |
| 2 | One chain | step 1 done | T2 tests pass; hook log ingested; chain verifies | Builder, Gate | — |
| 3 | Claims | step 2 done | T3 tests pass; one past run re-expressed as claims and evidence | Builder, Gate | step 4 |
| 4 | Decisions | step 2 done | T4 tests and trap suite pass | Builder, Gate | step 3 |
| 5 | Enforcement | step 4 done; Podman present | T5 tests pass from inside a container | Builder, Gate | — |
| 6 | Response | steps 3 and 5 done | T6 tests pass; bundle reproducible | Builder, Gate | — |
| 7 | Front door | step 6 done | T7 and TV.2 pass on Windows and Linux | Builder, Gate | — |
| G | Gate, after every step | step's tests pass | report, bundle, state updated; later: second grade, signed tag, push | Gate, then Second grader, then Owner | — |

## Lanes inside each step

Every step is split into lanes that touch disjoint files: schemas or data, module code, tests, build and docs. The agent prompts list the files per lane.

## When something is blocked

Follow KICK-08. In short: record, apply the documented remedy if it needs no approval, record the outcome, keep the other lanes moving.
