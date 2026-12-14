---
doc_id: KICK-04-test-catalogue
title: "Test catalogue: every test, what it proves, and how it is made to fail first"
doc_type: test catalogue
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "For each sub-component, what test must be seen to fail before the feature exists?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Test catalogue: every test, what it proves, and how it is made to fail first

47 tests. The same list as data: `templates/tests.catalogue.csv`. The gate task `FirstFail` checks that each id has a file under `tests/_first-fail/` older than its first pass.

## How a first fail is produced

Write the test. Run it against the stub named in the "made to fail by" column. Save the failing output to `tests/_first-fail/<id>.txt`. Then write the real code. A test that cannot be made to fail proves nothing.

## Phase 0

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T0.1 | Signing | unsigned commits are caught | run the check on a commit made with -c commit.gpgsign=false | `tests/Preflight.Tests.ps1` | `Preflight` |
| T0.2 | Build entry | build fails when required tests are absent | delete a required test file | `tests/Preflight.Tests.ps1` | `Preflight` |
| T0.3 | Intent hash | a changed intent statement is caught | edit one character of CLAUDE.md intent block | `tests/Intent.Tests.ps1` | `Preflight` |
| T0.4 | Permission rules | a denied command is refused | remove the deny rule, see the trap succeed | `tests/Traps.Tests.ps1` | `Traps` |
| T0.5 | Hook log | every tool call has a log line | disable the hook, run a tool | `tests/HookLog.Tests.ps1` | `Preflight` |
| T0.7 | Tool presence | missing pwsh or podman is caught | rename the binary on PATH in a test shell | `tests/Preflight.Tests.ps1` | `Preflight` |
| T0.10 | Known blocks | a denial with no table row fails the build | append a PermissionDenied line with no row | `tests/KnownBlocks.Tests.ps1` | `Done` |

## Phase 1

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T1.1 | Schemas | a record missing a required field is rejected | test against an empty schema | `tests/Test-Record.Tests.ps1` | `Test` |
| T1.2a | Canonical form | key order does not change the hash | hash without sorting | `tests/Get-RecordHash.Tests.ps1` | `Test` |
| T1.2b | Canonical form | one changed byte changes the hash | hash a constant | `tests/Get-RecordHash.Tests.ps1` | `Test` |
| T1.2c | Canonical form | PowerShell output equals the four published vectors | use ConvertTo-Json defaults | `tests/Get-RecordHash.Tests.ps1` | `Test` |
| T1.3 | Identity | a record with no actor is rejected | drop actor from required | `tests/Test-Record.Tests.ps1` | `Test` |
| T1.4 | Type registry | a shape change with no version bump fails | change a schema only | `tests/Registry.Tests.ps1` | `Validate` |
| T1.5 | Quarantine | an out-of-list value is held with a reason | coerce instead of quarantine | `tests/New-Record.Tests.ps1` | `Test` |

## Phase 2

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T2.1a | Chain | an edited entry is detected | verify without recomputing hashes | `tests/Chain.Tests.ps1` | `VerifyChain` |
| T2.1b | Chain | a deleted entry is detected | verify links only pairwise from the end | `tests/Chain.Tests.ps1` | `VerifyChain` |
| T2.1c | Chain | reordered entries are detected | ignore seq | `tests/Chain.Tests.ps1` | `VerifyChain` |
| T2.2 | Provenance | an artifact with no generating activity is incomplete | skip the relation check | `tests/Prov.Tests.ps1` | `Test` |
| T2.3 | Hook intake | every hook line has an event | ingest only PreToolUse | `tests/HookIntake.Tests.ps1` | `Test` |
| T2.4 | Snapshot | a transcription cannot be labelled bytes | default the label to bytes | `tests/Snapshot.Tests.ps1` | `Test` |
| T2.5 | Block events | a denial appears in the chain | ignore PermissionDenied | `tests/HookIntake.Tests.ps1` | `Test` |
| T2.6 | Checkpoint | the tagged head equals the recomputed head | tag a stale head | `tests/Checkpoint.Tests.ps1` | `VerifyChain` |
| T2.7 | Single writer | two appends at once do not fork the chain | append without the lease | `tests/Chain.Tests.ps1` | `Test` |

## Phase 3

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T3.1 | Claims | a SOURCED claim with no evidence edge is flagged | skip the edge check | `tests/Claim.Tests.ps1` | `Test` |
| T3.2 | Preregistration | evidence dated before the commit is rejected | compare nothing | `tests/Gate3.Tests.ps1` | `Test` |
| T3.3 | Grading | a load-bearing claim on a self-statement alone is flagged | treat SELF as NEUTRAL | `tests/Grade.Tests.ps1` | `Test` |
| T3.4 | Second grade | two differing grades are both kept | overwrite on second write | `tests/Grade.Tests.ps1` | `Test` |
| T3.5 | Renderer | generated output is reproducible | include the current time in output | `tests/Render.Tests.ps1` | `Regenerate` |

## Phase 4

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T4.1 | Rules as data | a changed rule needs a new version | load rules by id only | `tests/Rules.Tests.ps1` | `Test` |
| T4.2 | Spawn decisions | the 15 existing checks pass on the contract | point them at the old log | `tests/Spawn.Tests.ps1` | `Test` |
| T4.3a | Trap | a child asking more than its parent is denied | grant requested capabilities as-is | `tests/Traps.Tests.ps1` | `Traps` |
| T4.3b | Trap | a ninth service is denied | no cap | `tests/Traps.Tests.ps1` | `Traps` |
| T4.3c | Trap | a second reviewer under a held lease is denied | ignore leases | `tests/Traps.Tests.ps1` | `Traps` |
| T4.4 | Reviewer brief | the brief holds only what the reviewer may read | pass the whole graph | `tests/Reviewer.Tests.ps1` | `Test` |

## Phase 5

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T5.1 | Enforcement | a unit with no decision in the chain is refused | start from a spec file alone | `tests/Enforce.Tests.ps1` | `Enforce` |
| T5.2a | Lock-down | no network from inside | start with default network | `tests/Inside.Tests.ps1` | `Enforce` |
| T5.2b | Lock-down | no write outside the mount from inside | start without read-only | `tests/Inside.Tests.ps1` | `Enforce` |
| T5.2c | Lock-down | no capabilities from inside | start without dropping | `tests/Inside.Tests.ps1` | `Enforce` |
| T5.3 | Cap and lease | start is refused past the cap | skip the count | `tests/Enforce.Tests.ps1` | `Enforce` |
| T5.4 | Retire | a retired unit is not running | mark retired without stopping | `tests/Enforce.Tests.ps1` | `Enforce` |

## Phase 6

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T6.1 | Rollback | voided output no longer counts as evidence | ignore voids edges | `tests/Rollback.Tests.ps1` | `Test` |
| T6.2 | Incident | a failed gate leaves an incident | write nothing on failure | `tests/Incident.Tests.ps1` | `Done` |
| T6.3 | Bundle | two builds of one state give one hash | include timestamps in the zip | `tests/Bundle.Tests.ps1` | `Bundle` |
| T6.4 | Outside timestamp | a gate without a push record is not accepted | skip the check | `tests/Gate.Tests.ps1` | `Done` |

## Phase 7

| Id | Sub-component | Proves | Made to fail first by | Pester file | Build task |
|---|---|---|---|---|---|
| T7.1 | Front door | plan shows no drift after apply | apply by hand outside Terraform | `tests/Terraform.Tests.ps1` | `_Manual_Plan` |
| T7.2 | Reader | reader counts equal chain counts by type | drop one type in the reader | `tests/Reader.Tests.ps1` | `Test` |
| TV.2 | End to end | one event flows through every layer and back | remove any one layer | `tests/EndToEnd.Tests.ps1` | `EndToEnd` |

