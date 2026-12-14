---
doc_id: THREAT-001-threat-model
title: "Threat model for version 1, revision 1.1: verification status added to every control"
doc_type: threat model
version: 1.1
date: 2026-12-13
supersedes: THREAT-001-threat-model v1.0
status: draft for the owner and the reviewer
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "Who are the adversaries, what stops each, and has the control been verified?"
declared_conflicts: "Written by an AI model made by Anthropic. The tests below were written in the same session, by the same model, as the code they test: they are not independent, and this document does not claim they are. Results are from PowerShell 7.4.6, Python 3.13, git, GnuPG 2.4.4 and Docker 29.10.1 on Linux in a cloud workspace. Nothing was run on the owner's machine, on Windows, or under rootless Podman."
---

# Threat model for version 1, revision 1.1: verification status added to every control

## Changes from 1.0

- Every control now carries a verification status.
- Isolation rows read "verified under Docker, unverified under rootless Podman".
- Added: decision replay; entry points other than the typed prompt.
- The acceptance script is no longer listed as a control.

## In scope for version 1

| Adversary | Control | Test | Status |
|---|---|---|---|
| Agent adds instructions around the intent | Exact signed prompt required | J2 to J6 | Verified with a real signed tag, outside Claude Code |
| Agent edits the intent, manifest or tag | Baseline from a tag signed by the owner's key | J8, J9, J11 to J13 | Verified, outside Claude Code |
| Agent edits the hook or settings | Deny rule on `.claude/**` | none run | Unverified |
| Agent reaches the model by another entry point | Configuration, see HARDEN-002 section 6 | none run | Unverified |
| Agent or bug alters the chain | Canonical bytes; hash links; signed head; count | H3 to H9, K1, K2, X0 to X6 | Verified in two implementations, Linux |
| Two writers | Exclusive handle | R1 | Verified on Linux; Windows unverified |
| A decision naming a hostile image | Digest pin and signed image manifest | E11 to E13 | Verified (logic) |
| A decision under a rule that was never signed, or changed | Signed rules manifest; rule file hash | E4, E8 | Verified (logic) |
| A unit altered after the decision | Unit text must equal derived text | E5, E6 | Verified (logic); time of check against time of use open |
| A decision replayed to start many services | none | none | **Open** |
| A process inside a container | No network, read-only root, no capabilities, no new privileges, seccomp, non-root, no volumes | N1, N2, F1 to F4, P1 to P4 | Verified under Docker 29 rootful with the same restrictions; **unverified under rootless Podman** |
| Loss of the primary key | Recovery key at genesis; signed rotation | G1 to G7 | Verified with real signatures; not yet wired to tag checks |
| The owner, tired or rushed | none that prevents | — | **Open**: the acceptance script informs, it does not stop |
| The agent as author of its own tests | none yet | — | **Open**: tests and code share an author |

## Out of scope, unchanged

Someone holding the owner's signing key; malware on the machine after phase 0; outsiders with a copy of the repository; the provider changing content in transit or adding text client-side; the provider treating logging as probing; kernel or runtime escape; the model's own judgement.

## Sources

| No. | Title | Link | Date or version | Rank | Read |
|---|---|---|---|---|---|
| Q1 | Anthropic, Claude Code: Hooks reference | https://code.claude.com/docs/en/hooks | no date | P2 SELF | all three parts, 98% |
| Q2 | Anthropic, Claude Code: Run Claude Code programmatically (headless) | https://code.claude.com/docs/en/headless | no date | P2 SELF | full |
| Q3 | Anthropic, Claude Code: Configure permissions | https://code.claude.com/docs/en/permissions | no date | P2 SELF | full |
| Q4 | Podman: podman pull | https://docs.podman.io/en/v5.5.2/markdown/podman-pull.1.html | v5.5.2 | P2 | synopsis and description |
| Q5 | Podman: podman run | https://docs.podman.io/en/v5.8.0/markdown/podman-run.1.html | v5.8.0 | P2 | first 68% |
| Q6 | Podman: Quadlet unit files | https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html | latest | P2 | [Container] section |
| Q7 | git-verify-tag manual | https://man7.org/linux/man-pages/man1/git-verify-tag.1.html | current | P2 | full |
| Q8 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2 | sections 3.2.1 to 3.2.4 |
| Q9 | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip | P2 | full |
| Q10 | Papadakis and others, Mutation Testing Advances | https://mutationtesting.uni.lu/survey.pdf | 2017-12-14 | P3 | first third |
| Q11 | NIST SP 800-57 Part 1 Rev. 5 | https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-57pt1r5.pdf | 2020-05 | P1 | section 2.1 only |
| Q12 | GitHub issue 46465, client reminder text | https://github.com/anthropics/claude-code/issues/46465 | 2026-04-10 | P2 first-hand | body |
| Q13 | GitHub issue 95941, server-side reminder | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 | P2 first-hand | full |
