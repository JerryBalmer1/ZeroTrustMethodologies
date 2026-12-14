---
doc_id: KICK-09-risk-gap-register
title: "Risk and gap register: what this build creates that needs closing"
doc_type: risk register
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What new problems does the build introduce, what closes each, and which test proves it closed?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Risk and gap register: what this build creates that needs closing

| # | Gap or risk | Closing control | Test | Phase |
|---|---|---|---|---|
| R1 | One chain, one writer | Lease on the chain head | T2.7 | 2 |
| R2 | The log grows without bound | Segment files; each starts with a checkpoint carrying the previous head | T2.6 | 2 |
| R3 | Signing key lost or stolen | Rotation event signed by old and new key; offline backup | add T2.8 when rotation is built | 2 |
| R4 | A gateway lags the client | Hooks are the baseline; gateway deferred | — | 0 |
| R5 | The builder grades itself | Gate decides; second grader reviews | T3.4, V9 | 3 |
| R6 | A hash fixes the file, not the source | Label every transcription; byte snapshots where the network allows | T2.4 | 2 |
| R7 | Types multiply | Promotion threshold; retire on silence | T4.2 | 4 |
| R8 | Windows and Linux differ | Every gate on both; canonical vectors | T1.2c, V3 | 1, 7 |
| R9 | The intent statement goes stale or is edited | Hash checked at every gate | T0.3, D8 | 0 |
| R10 | A block stops everything | Independent lanes; known-blocks procedure | T0.10 | 0 |
| R11 | Context compaction loses the plan | State on disk; re-read on PreCompact | D11 | 0 |
| R12 | Tests edited to pass | First-fail evidence; test files hashed into the gate bundle; a changed test needs a new first fail | D2 | all |
| R13 | The model that answered is not the model chosen | Model switch recorded; `model` on every record | T2.5 | 2 |
| R14 | Text added server-side is invisible to hooks | Cannot be closed from the client in version 1; recorded as an open item; a gateway is the later control (SOURCED S25) | — | later |
| R15 | Reasoning is not available as evidence | Evidence is tool calls, outputs and checks, never reasoning (SOURCED A8, S26) | T3.1 | 3 |
| R16 | An unattended agent starts or stops services | Phase 5 tests run from inside the container; recommended owner look after phase 4 | T5.x | 5 |

## Open items version 1 does not close

R14 and R15. Both are limits set by the provider. The design routes around neither; it avoids depending on either.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| S25 | GitHub issue 95941, server-side reminder | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 | P2 first-hand |
| S26 | GitHub issue 42796, AMD audit | https://github.com/anthropics/claude-code/issues/42796 | 2026-04-02 | P2 first-hand |
| A8 | Anthropic, distillation defenses | https://anthropic.com/research/distillation-defenses | 2026-10-12 | P2 SELF |
