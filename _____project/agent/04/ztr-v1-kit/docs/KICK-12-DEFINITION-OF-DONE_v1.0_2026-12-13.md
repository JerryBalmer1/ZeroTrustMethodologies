---
doc_id: KICK-12-definition-of-done
title: "Definition of done: each check with its command, file and expected value"
doc_type: acceptance criteria
version: 1.0
date: 2026-12-13
supersedes: DONE-001-definition-of-done v1.0
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "How does an agent know, from checks it can run, that a phase and version 1 are done?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself. Done here is what the gate computes. It is accepted only when the owner signs and pushes."
---

# Definition of done: each check with its command, file and expected value

Done is `gate/DONE.json` with `allTrue` = true, written by `Invoke-Build Done`. The file follows `schemas/done.schema.json`.

## Per phase

| Id | Check | Command | File looked at | Expected |
|---|---|---|---|---|
| D1 | Every catalogue test for the phase exists | `Invoke-Build Done` (step Catalogue) | `templates/tests.catalogue.csv`, `tests/**` | every id found as a Pester test name |
| D2 | First fail precedes first pass | step FirstFail | `tests/_first-fail/<id>.txt`, `gate/test-history.jsonl` | file exists, non-empty, timestamp earlier than first pass |
| D3 | Tests pass | `Invoke-Build Test` | Pester result | 0 failed, 0 skipped unless catalogue marks deferred |
| D4 | Schemas valid; version bumps present | `Invoke-Build Validate` | `schemas/**` | exit 0 |
| D5 | Chain verifies | `Invoke-Build VerifyChain` | `data/chain.jsonl` | every hash and link recomputes (phase 2 on) |
| D6 | Every hook line has an event | step HookCoverage | `gate/hooks.jsonl`, chain | counts equal (phase 2 on) |
| D7 | Every block, switch, compaction has a closed row | step KnownBlocks | `known-blocks.csv` | no missing row, no empty outcome |
| D8 | Intent hash matches | step Intent | `CLAUDE.md`, signed tag `intent-v1` | equal |
| D9 | Only allowed paths changed | step Paths | `git status --porcelain`, lane file lists | no path outside the phase's lanes |
| D10 | Generated files are generated | `Invoke-Build Regenerate` then `git diff --exit-code docs/` | `docs/**` | no diff |
| D11 | Gate report present | step Report | `gate/phase-N-report.md` | exists, has all five headings |
| D12 | Gate bundle verifies | `Invoke-Build Bundle` | `gate/phase-N.zip`, manifest | every listed hash matches |

## Version 1

| Id | Check | Command | Expected |
|---|---|---|---|
| V1 | Phases 1 to 7 done | read each `gate/phase-N.DONE.json` | all true |
| V2 | End to end | `Invoke-Build EndToEnd` (TV.2) | pass |
| V3 | Both platforms | V2 on Windows and on Linux | pass on both |
| V4 | Trap suite | `Invoke-Build Traps` | every trap refused and the refusal in the chain |
| V5 | Reader equals chain | T7.2 | counts equal by type |
| V6 | Bundle reproducible | `Invoke-Build Bundle` twice | same hash |
| V7 | Every sub-component accounted for | step Coverage against KICK-02 | built, deferred with reason, or out of scope |
| V8 | No open block rows | step KnownBlocks | none |
| V9 | Second grade on file per phase | `gate/phase-N-review.md` | exists; each disagreement has a disposition |
| V10 | Signed tag and push per phase | `git tag -v phase-N`; push record in chain | valid |

The agent can make V1 to V8 true. When they are, it writes `gate/READY-FOR-OWNER.md` and stops. V9 and V10 are the second grader's and the owner's.

## Not done

A test never seen to fail. A check edited to pass. A skipped test not marked deferred. A statement with no gate output.
