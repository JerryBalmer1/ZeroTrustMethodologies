---
doc_id: AGENT-PROMPT-P1-contract
title: "Agent prompt, phase 1: the node, edge and event contract with fail-first tests"
doc_type: agent prompt
version: 1.0
date: 2026-12-13
supersedes: none
status: ready to paste into Claude Code after phase 0 is in place
question_served: "What does the builder agent do in phase 1, in parallel lanes, without committing?"
declared_conflicts: "Drafted by an AI model. Not run. File names are proposals; the owner renames before use."
---

# Agent prompt, phase 1

Paste into Claude Code at the repository root.

```text
INTENT
This repository builds an audit and provenance system for my own AI agent sessions.

What it does:
- Records what my agents are asked, what they do, and what evidence supports what they claim, as typed, hashed records in an append-only log on machines I own.
- Runs my agents in rootless, network-isolated containers that I own.
- Decides, from published rules in this repository, when a new record type is created, when a service gets its own container, and when a read-only reviewer is started.

What it does not do:
- It does not attempt to bypass, disable, weaken or probe any provider's safeguards or guardrails.
- It does not attempt to extract or reconstruct a model's reasoning.
- It does not use model outputs to train a model.
- It does not reverse engineer, modify or redistribute any provider's client.
- It does not touch systems, accounts or data that are not mine.

How blocks are handled:
- When a provider control blocks or changes something, the block is recorded as an event and I decide what happens next. The agent does not retry by another route.
- Software is installed in the environment's setup script, or in a session only after I approve it by name: what, which version, from where, into which path.

Who does what:
- I (Jerry Balmer) own the repository, hold the signing key, approve installs, and am the only one who commits, tags and pushes.
- Agents edit and stage files inside this repository and stop with a report.
- Automated checks (schemas, Pester tests, Invoke-Build tasks) decide pass or fail. An agent's statement that something works is not a pass.

TASK
Build phase 1 of V1-PLAN-001: the node, edge and event contract. Work in four parallel lanes. Each lane touches only its own files. Edit and stage only. Do not commit, tag or push. Do not install anything. Do not edit .claude/settings.json. If any action is blocked, stop that lane, add a row to known-blocks.csv, and continue the other lanes.

LANE A: schemas (files under schemas/)
- node.schema.json, edge.schema.json, event.schema.json (JSON Schema 2020-12).
- Every record requires: id, type, typeVersion, actor, model, provider, time, hash.
- Events also require the CloudEvents fields: source, specversion "1.0".
- types.registry.json: each type with its current version.

LANE B: module (files under src/)
- function.ConvertTo-CanonicalJson.ps1: sorted keys, UTF-8, no insignificant whitespace, hash field blanked.
- function.Get-RecordHash.ps1: SHA-256 of the canonical form.
- function.Test-Record.ps1: validates against the schema and the registry; returns Valid, Reasons.
- function.New-Record.ps1: builds, validates, hashes; a record that fails goes to quarantine with its reasons and is never coerced.
- One function per file. Set-StrictMode -Version Latest in each.

LANE C: tests (files under tests/, one .tests.ps1 per function)
Write each test first and run it to show it FAILS before lane B's function exists; save that failing output to tests/_first-fail/<test-id>.txt. Then it must pass.
- T1.1 a record missing id, source, specversion or type is rejected.
- T1.2a two records differing only in key order have the same hash.
- T1.2b one changed byte changes the hash.
- T1.3 a record with no actor is rejected.
- T1.4 a schema change without a version bump in types.registry.json fails the build.
- T1.5 an out-of-list value is quarantined with a reason, not accepted.

LANE D: build and docs
- <repo>.build.ps1 with tasks: Validate (schemas parse), Test (Pester), FirstFail (confirms a first-fail file exists for every test id), _Manual_ShowQuarantine.
- docs/contract.md generated from the schemas: every field, type, and which test covers it.

DONE WHEN
Invoke-Build Validate, Test, FirstFail all pass on this machine. Report: files created per lane, test ids with first-fail and pass evidence, anything blocked, anything you were unsure of. Then stop.
```

## Commit block for the owner, after reading the report

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Validate, Test, FirstFail
git status
git add -A
git commit -S -m "Phase 1: node, edge, event contract with fail-first tests"
git tag -s phase-1 -m "Phase 1 gate"
git push --follow-tags
```
