---
doc_id: THREAT-001-threat-model
title: "Threat model for version 1: who is in scope, what stops each, which test proves it"
doc_type: threat model
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner and the reviewer
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "Who are the adversaries, which are in scope for version 1, and what control and test answers each?"
declared_conflicts: "Written by an AI model made by Anthropic, the same class of model the review says cannot be trusted to grade itself. Code results are from PowerShell 7.4.6 and Python 3.13 on Linux in a cloud workspace; nothing was run on the owner's machine or in Podman."
---

# Threat model for version 1: who is in scope, what stops each, which test proves it

Method: the four questions (what are we working on, what can go wrong, what will we do about it, did we do a good enough job) and a response per threat of mitigate, eliminate, transfer or accept. SOURCED H7.

## What we are working on

One machine the owner controls. A repository. A chain file. A coding agent that can edit and stage files in the repository. Rootless containers started from logged decisions. A remote git host as an outside clock.

## Trust boundaries

1. Owner's keys | everything else.
2. Signed tags (intent, test freeze, rules manifest, chain head) | the working tree.
3. The agent's session | `.claude/**`, `rules/`, signed baselines.
4. Host | container.
5. Machine | provider.

## In scope for version 1

| Adversary | Can do | Control | Response | Test |
|---|---|---|---|---|
| A buggy, compromised or jailbroken agent | Edit and stage any file its permissions allow; write misleading reports; write weak tests | Deny rules on `.claude/**`, `rules/`, intent; baselines read from signed tags; tests frozen before implementation; gate recomputed by the owner; chain verified to a signed head; unit text must equal the derived text | Mitigate | I2, I4, E5, E6, E8, H3 to H8; accept-gate steps 2 and 3 |
| The agent, as author of its own evidence | Produce first-fail evidence against a convenient stub | First fail at the freeze commit where no implementation exists; mutants per test; second grader from files only | Mitigate | mutant table; D2 |
| The owner, tired or rushed | Sign without reading; approve an install | Acceptance script prints facts and has three must-be-empty steps; no install path after phase 0 | Mitigate | accept-gate script; known-blocks check |
| A later owner who wants to weaken a rule | Edit a rule or the intent | Rules and intent are versioned and signed; a change is a new signed version, visible in history; old decisions keep pointing at old rule hashes | Accept, with visibility | E8; D8 |
| Two writers at once | Fork or corrupt the chain | Exclusive handle on append | Eliminate | R1 |
| A bad decision record | Start a container that should not exist | Six-condition authorization; any error refuses | Mitigate | E1 to E10 |
| A process inside a container | Reach the network, the engine socket, the host filesystem; gain privilege | No network, read-only root, no volumes, all capabilities dropped, no new privileges, default seccomp, non-root user | Mitigate | inside checks N1, N2, F1 to F3, P1 to P4 (not yet run) |

## Out of scope for version 1, stated

| Adversary | Why out | What is done instead |
|---|---|---|
| Someone with the owner's signing key | Nothing in the design survives that | Recovery key; hardware key recommended; pushes make earlier history hard to rewrite unseen |
| Malware on the owner's machine after phase 0 | Prevention is an operating-system problem | Detection through signed, pushed heads |
| An outside party with a copy of the repository and chain | Version 1 has no confidentiality goal | Keep the repository private; do not put secrets in records |
| The provider adding, removing or changing content in transit | Not observable from client hooks (SOURCED H17, H18) | Recorded as an open item; evidence never relies on what the model was told, only on what tools did and checks found |
| The provider treating logging as probing | The system records only documented hook events and never requests reasoning (SOURCED H10, H13, H14) | Wire capture removed from version 1 |
| A kernel or container-runtime escape | Beyond a rootless-container design | Accept |
| The model's own judgement being subtly wrong or self-serving | Cannot be tested from inside | Deterministic gate; second grader; this review |

## Did we do a good enough job

Not yet. The controls for the first two rows have code and run tests. The container row has a script that has not been run. The owner rows are procedure. The next review should try to break E1 to E10 and the hook, on the owner's machine, with the agent's permissions.

## Sources

| No. | Title | Link | Date or version | Rank | Read |
|---|---|---|---|---|---|
| H7 | OWASP Threat Modeling Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html | current page | P3 | full |
| H10 | Anthropic, Claude Code: Hooks reference | https://code.claude.com/docs/en/hooks | no date | P2 SELF | first 66% |
| H13 | Anthropic Usage Policy | https://www.anthropic.com/aup | effective 2026-12-08 | P2 SELF | full |
| H14 | Anthropic: distillation defenses | https://anthropic.com/research/distillation-defenses | 2026-10-12 | P2 SELF | full |
| H17 | GitHub issue 46465, client reminder text | https://github.com/anthropics/claude-code/issues/46465 | 2026-04-10 | P2 first-hand | body |
| H18 | GitHub issue 95941, server-side reminder | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 | P2 first-hand | full |

Not opened: Unicode Standard Annex 15 (redirect loop); the object-capability paper (site unreachable); NIST SP 800-57 sections 8.2.2 and B.3.1.1 on backing up signature keys (past the readable part).
