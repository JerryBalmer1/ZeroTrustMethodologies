---
doc_id: KICK-10-glossary
title: "Glossary: proper names, one-line definitions and the source that defines each"
doc_type: glossary
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What does each term mean and where is it defined?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Glossary: proper names, one-line definitions and the source that defines each

| Term | Definition | Defining source |
|---|---|---|
| Activity log | A record of certain inputs and outputs kept for attribution and forensics | S13 |
| Agent identifier | Indicates whether and which AI agent is involved in an interaction | S13 |
| Append-only log | A log that only grows; RFC 6962 defines one as a single, ever-growing Merkle tree | S6 |
| Attestation | A verifiable claim about how a piece of software was produced | S10 (purpose only; format not on the page read) |
| Canonical form | A single byte sequence for a JSON value: sorted properties, no whitespace, UTF-8 | S5 |
| Capability | An unforgeable reference that both names a thing and carries the right to use it | not opened: the defining paper could not be fetched |
| Claim-to-evidence graph | Layered graph letting a reviewer walk from a claim to its supporting records | S16 |
| CloudEvents | A specification for event envelopes; id, source, specversion and type are required | S4 |
| Compensating transaction | A step that reverses the effect of an earlier completed step | S12 |
| Consistency proof | Nodes showing an earlier tree is a prefix of a later one | S6 |
| Entity, activity, agent | A thing with fixed aspects; something that occurs over time; something that bears responsibility | S3 |
| Identity binding | Linking an agent or its actions to a legal identity | S14 |
| Incident reporting | Collecting and responding to events that could cause harm | S14 |
| JSON Schema | A JSON-based format for describing the structure of JSON data | S8 |
| Lease | A lock that expires | not opened this session |
| Oversight layer | Lets an actor intervene in an agent's actions | S14 |
| Policy decision point (policy engine) | Makes the decision to grant, deny or revoke access | S2 section 3 |
| Policy enforcement point | Enables, monitors and terminates connections | S2 section 3 |
| Provenance (SLSA) | Information about where, when and how something was produced | S9 |
| Quadlet | Podman's systemd generator for .container and related unit files | S20 |
| Reference monitor | All references by any program are checked against authorised types of reference; tamper proof, always invoked, small enough to verify | S1 pp. 9 to 10 |
| Rollback | Voiding or undoing an agent's actions | S14 |
| Saga | A coordinated sequence of local transactions that completes or is undone step by step | S12 |
| Signed tree head | A log's signed hash and size with a timestamp | S6 |
| Span, trace | A unit of work; the path of a request made of linked spans | S11 |
| Supervisor (dynamic) | Starts children on demand and can cap them | S18 |
| Time-stamp token | A signed proof that a datum existed at an instant | S7 section 1 |
| Typed provenance relation | Support, depend-on, contradict, invalidate, trigger, update | S15 |
| Unified trace schema | One schema across tools; called a central open problem | S15 |
| Zero trust tenets | Access per session with least privilege; trust continually evaluated | S2 section 2.1 |

Two terms are marked not opened. Their definitions are the author's and UNSOURCED.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| S1 | Anderson, Computer Security Technology Planning Study | https://apps.dtic.mil/sti/pdfs/AD0758206.pdf | 1972-10 | P1 |
| S2 | NIST SP 800-207, Zero Trust Architecture | https://nvlpubs.nist.gov/nistpubs/specialpublications/NIST.SP.800-207.pdf | 2020-08 | P1 |
| S3 | W3C PROV-DM | https://www.w3.org/TR/prov-dm/ | 2013-04-30 | P2 standard |
| S4 | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip | P2 standard |
| S5 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2, informational RFC |
| S6 | RFC 6962, Certificate Transparency | https://www.rfc-editor.org/rfc/rfc6962 | 2013-06 | P2, experimental RFC, obsoleted by RFC 9162 |
| S7 | RFC 3161, Time-Stamp Protocol | https://www.rfc-editor.org/rfc/rfc3161 | 2001-08 | P2, standards track |
| S8 | JSON Schema core, draft 2020-12 | https://json-schema.org/draft/2020-12/json-schema-core | 2022-06-16 | P2 |
| S9 | SLSA provenance v1.0 | https://slsa.dev/spec/v1.0/provenance | v1.0 (retired; v1.2 current) | P2 |
| S10 | in-toto attestation framework | https://github.com/in-toto/attestation | repository page | P2; format detail not on the page read |
| S11 | OpenTelemetry, traces | https://opentelemetry.io/docs/concepts/signals/traces/ | current page | P2 |
| S12 | Richardson, Saga pattern | https://microservices.io/patterns/data/saga.html | current page | P3 |
| S13 | Chan and others, Visibility into AI Agents | https://arxiv.org/html/2401.13138v6 | 2024-05-17 | P3 |
| S14 | Chan and others, Infrastructure for AI Agents | https://arxiv.org/html/2501.10114v2 | 2025 | P3 |
| S15 | Wang and others, From Agent Traces to Trust | https://arxiv.org/html/2606.04990v4 | 2026-06-28 | P3 |
| S16 | Kim, Miao, Liu, LEDGER | https://arxiv.org/pdf/2608.18398 | 2026 | P3 |
| S18 | Elixir DynamicSupervisor | https://elixir.hexdocs.pm/DynamicSupervisor.html | v1.20.5 | P2 |
| S20 | Podman Quadlet | https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html | latest | P2 |
