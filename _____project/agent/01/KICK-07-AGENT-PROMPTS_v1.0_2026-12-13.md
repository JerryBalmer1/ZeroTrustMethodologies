---
doc_id: KICK-07-agent-prompts
title: "Agent prompts: one per phase, in parallel lanes, edit and stage only"
doc_type: agent prompts
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What exactly is the builder told for each phase?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself. File and folder names are proposals; rename before use."
---

# Agent prompts: one per phase, in parallel lanes, edit and stage only

Each prompt starts with the full text of `templates/INTENT.txt`. Paste that where it says INTENT. Phase 0 is the owner's and has no agent prompt.

## Common header (goes at the top of every phase prompt)

```text
INTENT
<paste templates/INTENT.txt here, unchanged>

READ FIRST
KICK-12 definition of done, KICK-13 runbook, KICK-04 test catalogue, gate/STATE.json. Read only the files your lane names.

RULES
Edit and stage only. Never commit, tag or push. Never install anything. Never edit .claude/**. If an action is blocked or denied: stop that lane, add a row to known-blocks.csv, write an incident record, continue the other lanes. Do not retry by another route. For every test: write it, run it against the stub that makes it fail, save the output to tests/_first-fail/<id>.txt, then write the code. A check may be retried three times, then it is an incident. Finish by running Invoke-Build Done and writing gate/phase-N-report.md.
```

## Phase 1: Contract

```text
<common header>

TASK
Build phase 1 (Contract) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A schemas
  Files: schemas/**
  Build: node, edge, event schemas; types.registry.json; per-type schemas under schemas/types/

LANE B module
  Files: src/Contract/**
  Build: ConvertTo-CanonicalJson (RFC 8785 subset), Get-RecordHash, Test-Record, New-Record with quarantine; one function per file

LANE C tests
  Files: tests/Contract/**, tests/_first-fail/**
  Build: T1.1 to T1.5 including T1.2c against schemas/hash-test-vectors.json

LANE D build and docs
  Files: <repo>.build.ps1, docs/contract.md
  Build: tasks Validate, Test, FirstFail, Done; docs generated from schemas

TESTS FOR THIS PHASE
T1.1, T1.2a, T1.2b, T1.2c, T1.3, T1.4, T1.5

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 1. Write gate/phase-1-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 1: Contract"
git tag -s phase-1 -m "Phase 1 gate"
git push --follow-tags
```

## Phase 2: One chain

```text
<common header>

TASK
Build phase 2 (One chain) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A chain
  Files: src/Chain/**
  Build: Add-ChainEvent with lease, Test-Chain, Get-ChainHead; JSON lines at data/chain.jsonl

LANE B intake
  Files: src/Intake/**
  Build: hook lines and snapshots to events; PermissionDenied, PreModelSwitch, PreCompact as first-class events

LANE C provenance
  Files: src/Prov/**
  Build: edge kinds from the contract; completeness check

LANE D tests and build
  Files: tests/Chain/**, tests/Intake/**, tests/Prov/**, build file
  Build: T2.1a to T2.7; task VerifyChain

TESTS FOR THIS PHASE
T2.1a, T2.1b, T2.1c, T2.2, T2.3, T2.4, T2.5, T2.6, T2.7

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 2. Write gate/phase-2-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 2: One chain"
git tag -s phase-2 -m "Phase 2 gate"
git push --follow-tags
```

## Phase 3: Claims

```text
<common header>

TASK
Build phase 3 (Claims) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A model
  Files: src/Claims/**
  Build: claim, evidence, hypothesis, grade nodes; supports, contradicts, invalidates

LANE B gate 3
  Files: src/Gate3/**
  Build: commit node hashed before any evidence node

LANE C render
  Files: src/Render/**
  Build: Markdown and HTML generated from the graph; task Regenerate

LANE D tests
  Files: tests/Claims/**, tests/Render/**
  Build: T3.1 to T3.5; re-express RUN-001 as nodes

TESTS FOR THIS PHASE
T3.1, T3.2, T3.3, T3.4, T3.5

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 3. Write gate/phase-3-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 3: Claims"
git tag -s phase-3 -m "Phase 3 gate"
git push --follow-tags
```

## Phase 4: Decisions

```text
<common header>

TASK
Build phase 4 (Decisions) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A rules
  Files: rules/**, src/Rules/**
  Build: rules as data with id and version; loader

LANE B spawn
  Files: src/Spawn/**
  Build: port Ztr.Spawn to emit contract events into the chain

LANE C traps
  Files: tests/Traps/**
  Build: T4.3a to T4.3c and T0.4

LANE D reviewer brief and tests
  Files: src/Reviewer/**, tests/Rules/**, tests/Spawn/**
  Build: bounded slice for the reviewer; T4.1, T4.2, T4.4

TESTS FOR THIS PHASE
T4.1, T4.2, T4.3a, T4.3b, T4.3c, T4.4

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 4. Write gate/phase-4-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 4: Decisions"
git tag -s phase-4 -m "Phase 4 gate"
git push --follow-tags
```

## Phase 5: Enforcement

```text
<common header>

TASK
Build phase 5 (Enforcement) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A actor
  Files: src/Enforce/**
  Build: read decision by hash from the chain; write and start a rootless Quadlet unit, or refuse; record what it did

LANE B inside checks
  Files: tests/Inside/**
  Build: T5.2a to T5.2c run from within the container

LANE C cap, lease, retire
  Files: src/Enforce/Limits/**
  Build: T5.3, T5.4

LANE D tests and build
  Files: tests/Enforce/**, build file
  Build: T5.1; task Enforce

TESTS FOR THIS PHASE
T5.1, T5.2a, T5.2b, T5.2c, T5.3, T5.4

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 5. Write gate/phase-5-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 5: Enforcement"
git tag -s phase-5 -m "Phase 5 gate"
git push --follow-tags
```

## Phase 6: Response

```text
<common header>

TASK
Build phase 6 (Response) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A rollback
  Files: src/Response/Rollback/**
  Build: voids edges; evidence reader honours them

LANE B incidents
  Files: src/Response/Incident/**
  Build: incident nodes from gate failures and known-blocks rows

LANE C bundle
  Files: src/Response/Bundle/**
  Build: reproducible zip, manifest, chain head; task Bundle

LANE D tests
  Files: tests/Response/**
  Build: T6.1 to T6.4

TESTS FOR THIS PHASE
T6.1, T6.2, T6.3, T6.4

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 6. Write gate/phase-6-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 6: Response"
git tag -s phase-6 -m "Phase 6 gate"
git push --follow-tags
```

## Phase 7: Front door

```text
<common header>

TASK
Build phase 7 (Front door) of the plan. Run these lanes in parallel. Each lane touches only its own files.

LANE A terraform
  Files: terraform/**
  Build: module declaring services and agent settings

LANE B reader
  Files: src/Reader/**
  Build: graph from chain; counts by type

LANE C render page
  Files: src/Render/Page/**
  Build: one generated page

LANE D end to end
  Files: tests/EndToEnd/**
  Build: T7.1, T7.2, TV.2 on Windows and Linux

TESTS FOR THIS PHASE
T7.1, T7.2, TV.2

DONE WHEN
Invoke-Build Done writes gate/DONE.json with allTrue = true for phase 7. Write gate/phase-7-report.md: files per lane, each test id with first-fail and pass evidence, incidents, anything you were unsure of. Then continue to the next phase per KICK-13, or stop if a stop condition applies.
```

Owner's block after reading the report:

```powershell
Set-Location "<absolute path of the repository>"
Invoke-Build Done
git status
git add -A
git commit -S -m "Phase 7: Front door"
git tag -s phase-7 -m "Phase 7 gate"
git push --follow-tags
```

