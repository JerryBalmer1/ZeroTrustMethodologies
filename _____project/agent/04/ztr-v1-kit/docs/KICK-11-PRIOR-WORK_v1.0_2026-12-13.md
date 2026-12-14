---
doc_id: KICK-11-prior-work
title: "Prior work and differences: who built which piece, what this does differently, what to reuse"
doc_type: prior work
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What already exists, where does this build differ, and what should be reused instead of built?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself. One session of searching; several plausible precedents were not searched."
---

# Prior work and differences: who built which piece, what this does differently, what to reuse

| Piece | Who | What to take | Where this build differs | Reuse or build |
|---|---|---|---|---|
| Canonical JSON | RFC 8785 (S5) | The rule itself | Restricted to integers, strings, ASCII names | Reuse the rule; build a small implementation and test against vectors |
| Event envelope | CloudEvents (S4) | Required attributes | Adds actor, model, provider, hash, prev | Reuse |
| Provenance vocabulary | W3C PROV (S3) | Six relations | Adds evidential and decision relations | Reuse the names |
| Append-only log with proofs | RFC 6962 (S6) | Signed head, consistency proof | Version 1 uses a simple hash chain | Reuse later |
| Trusted timestamp | RFC 3161 (S7) | Proof of existence at a time | Version 1 uses a push record | Reuse later |
| Claim-to-evidence graph | LEDGER (S16) | Node and edge types; the reviewer walk | Theirs traces one session for review; this is a standing record with kill conditions | Reuse the vocabulary |
| Trace taxonomy | Agent Traces survey (S15) | Relation types; granularity levels | — | Reuse the vocabulary |
| Agent infrastructure functions | Chan and others (S13, S14) | Identifiers, logs, oversight, rollback | Theirs is the deployer's view; this is the user's own side | Reuse the names |
| Policy decision and enforcement split | NIST SP 800-207 (S2) | The split | — | Reuse |
| Policy as queried data | Open Policy Agent (S17) | Structured query in, decision out | Version 1 keeps rules in PowerShell data | Reuse later |
| Children on demand with a cap | Elixir DynamicSupervisor (S18) | The cap and its error | — | Reuse the idea |
| Idle and retire | KEDA (S19) | Cooldown default of 300 seconds | — | Reuse the default |
| Locked-down units | Podman Quadlet (S20) | Unit keys | — | Reuse |
| Graph-native agent runtime | Named as missing by a 2026 survey (S27) | Its list of needed functions | This build covers logging, permissions, rollback; not scheduling at scale | Build |

Searched once and not found: a system joining typed records, a hash chain, the parent rule and a claims layer. Not searched: Plan 9, Smalltalk images, IBM single-level store, seL4, osquery.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| S2 | NIST SP 800-207, Zero Trust Architecture | https://nvlpubs.nist.gov/nistpubs/specialpublications/NIST.SP.800-207.pdf | 2020-08 | P1 |
| S3 | W3C PROV-DM | https://www.w3.org/TR/prov-dm/ | 2013-04-30 | P2 standard |
| S4 | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip | P2 standard |
| S5 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2, informational RFC |
| S6 | RFC 6962, Certificate Transparency | https://www.rfc-editor.org/rfc/rfc6962 | 2013-06 | P2, experimental RFC, obsoleted by RFC 9162 |
| S7 | RFC 3161, Time-Stamp Protocol | https://www.rfc-editor.org/rfc/rfc3161 | 2001-08 | P2, standards track |
| S13 | Chan and others, Visibility into AI Agents | https://arxiv.org/html/2401.13138v6 | 2024-05-17 | P3 |
| S14 | Chan and others, Infrastructure for AI Agents | https://arxiv.org/html/2501.10114v2 | 2025 | P3 |
| S15 | Wang and others, From Agent Traces to Trust | https://arxiv.org/html/2606.04990v4 | 2026-06-28 | P3 |
| S16 | Kim, Miao, Liu, LEDGER | https://arxiv.org/pdf/2608.18398 | 2026 | P3 |
| S17 | Open Policy Agent, Philosophy | https://openpolicyagent.org/docs/philosophy | current page | P2 |
| S18 | Elixir DynamicSupervisor | https://elixir.hexdocs.pm/DynamicSupervisor.html | v1.20.5 | P2 |
| S19 | KEDA ScaledObject specification | https://keda.sh/docs/2.18/reference/scaledobject-spec | v2.18 | P2 |
| S20 | Podman Quadlet | https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html | latest | P2 |
| S27 | Graph Engineering in the Era of LLM Agents | https://arxiv.org/pdf/2608.21156 | 2026 | P3 |
