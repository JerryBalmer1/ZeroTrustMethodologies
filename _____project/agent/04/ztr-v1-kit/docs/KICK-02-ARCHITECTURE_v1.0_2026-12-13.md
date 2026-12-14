---
doc_id: KICK-02-architecture
title: "Architecture: seven layers, every sub-component, technology chosen and one alternative"
doc_type: architecture
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What are the parts, what does each do, what does each depend on, and what technology implements it?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Architecture: seven layers, every sub-component, technology chosen and one alternative

## Layers

![Layers](diagrams/layers.svg)

## Data flow

![Data flow](diagrams/data-flow.svg)

## Order of operations

![Order](diagrams/order-of-operations.svg)

## Layer 0: Reference monitor

Name source: S1.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Reference validation mechanism | every action passes one check | always invoked, tamper proof, small | no | enforces L5 | PowerShell actor calling podman | systemd path units watching a decisions folder |
| Policy enforcement point | opens or closes the path | act, never decide | no | acts on L5, reports to L3 | same actor | OPA sidecar |
| Rootless sandbox | the box work runs in | no network, read-only, no capabilities | unit text only | started from L5 decision | Podman Quadlet | docker rootless |
| Capability | an unforgeable right to do one thing | child gets a subset of parent | checked, not enforced | L5 parent rule | container flags and mounts | seccomp profiles |
| Egress proxy | the only way out | allowlist, log every request | no | feeds L3 | deferred | squid or mitmproxy |

## Layer 1: Identity and attestation

Name source: S13.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Content addressing | name by hash of bytes | same bytes, same name | yes | all layers | SHA-256 over RFC 8785 form | BLAKE3 |
| Digital signature | prove who fixed it | sign tags and checkpoints | yes | L3 | GPG | Sigstore |
| Trusted timestamp | prove when to an outsider | record in a log you do not control | part | L3, L6 | git push record | RFC 3161 authority |
| Agent identifier | which agent acted | stamp every record | no | L3, L5 | actor, model, provider fields | agent ID containers (S14) |
| Attestation | signed statement of how a thing was made | bind artifact to process | no | L3 | deferred | in-toto, SLSA provenance |

## Layer 2: Ontology

Name source: S15.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Schema | the shape a record must have | reject what does not fit | yes | L3 intake | JSON Schema 2020-12 | CUE |
| Event envelope | fields every event carries | id, source, specversion, type | yes | L3 | CloudEvents 1.0 | custom |
| Type registry | types and versions | bump version on shape change | no | L3 to L5 | one JSON file | schema registry service |
| Quarantine | where bad records go | hold with reasons, never coerce | yes | L5 flag | folder plus chain event | dead-letter queue |

## Layer 3: Provenance

Name source: S3.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Append-only log | state is what the log says | record, never update | three logs | L1, L4 | JSON lines file, one event per line | SQLite append table |
| Hash chain | each entry carries the last hash | make edits detectable | yes | L1 | prev field | Merkle tree (S6) |
| Provenance graph | entity, activity, agent | typed relations | no | L4 | edge kinds from PROV | full PROV-O |
| Hook intake | client events become records | every tool call has a node | no | L5 | Claude Code hooks | OpenTelemetry (S11) |
| Snapshot | fixed copy of a source | bytes or labelled transcription | part | L4 | file plus node | WARC |

## Layer 4: Claims and evidence

Name source: S16.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Claim | an assertion that can fail | tag and kill condition | in the method | L3 | claim node | — |
| Evidence | what a claim rests on | inspectable | part | L3 | evidence node to snapshot | — |
| Evidential relation | supports, contradicts, invalidates | link claim to evidence | part | L3 | edge kinds | — |
| Preregistration | fix the test before looking | commit hash precedes evidence | yes | L1 | gate 3 node | — |
| Second grade | another grader | keep disagreement | no | L6 | grade nodes by a second actor | — |

## Layer 5: Oversight

Name source: S14.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Policy decision point | decides grant, deny, revoke | published rules, deny by default | yes | L0 enforces | rules as data plus Ztr.Spawn | OPA (S17) |
| Reviewer | second party on a red flag | read-only, leased | decided, not run | L0 | reviewer container | — |
| Supervisor | children on demand, capped | refuse past cap | yes | L0 | cap in policy | systemd slices |
| Lease | lock that expires | one worker per subject | yes | L3 | lease event | file lock |
| Trap suite | forbidden things are refused | prove denies hold | no | L0 | Pester | — |

## Layer 6: Response

Name source: S14.

| Sub-component | Synopsis | Responsibility | In attached code | Depends on / feeds | Chosen | One alternative |
|---|---|---|---|---|---|---|
| Incident record | typed record of a failure | every block and fault recorded | no | L3 | incident node | — |
| Rollback | undo an agent action | compensating event | no | L3, L5 | voids edge | saga (S12) |
| Disclosure bundle | reproducible export | zip, manifest, chain head | part | L1 | build task | — |
| Third-party review | someone else grades | from files alone | no | L4 | second grader | assurance levels (S22) |

## Inputs and outputs, layer to layer

| From | To | What crosses | Form |
|---|---|---|---|
| Hooks, tools, snapshots | Layer 2 | raw record | JSON |
| Layer 2 | Layer 3 | validated record, or quarantine reason | node or edge inside an event |
| Layer 3 | Layer 4 | evidence and activities | graph read |
| Layer 3 | Layer 5 | events to evaluate | graph read |
| Layer 5 | Layer 3 | decision | event |
| Layer 5 | Layer 0 | decision hash | reference, never the rule text |
| Layer 0 | Layer 3 | what was started, refused or stopped | event |
| Layers 3 to 5 | Layer 6 | incidents, voids, bundle | events and files |

## Choices that need a reason

- **RFC 8785 for the canonical form.** SOURCED S5: properties sorted, no whitespace, UTF-8. Version 1 allows only integers and strings and ASCII property names, so number formatting and sort order cannot differ between PowerShell and any later language. INFERENCE: this restriction is the author's.
- **A file of JSON lines for the chain.** INFERENCE from S21: keep it in one piece until boundaries are known. A Merkle tree (S6) is the upgrade when proofs to outsiders are needed.
- **Hooks before a gateway.** SOURCED A2: hook events exist for tool use, denials, model switches and compaction. SOURCED A3: a gateway is infrastructure you operate and is not endorsed by Anthropic.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| S1 | Anderson, Computer Security Technology Planning Study | https://apps.dtic.mil/sti/pdfs/AD0758206.pdf | 1972-10 | P1 |
| S2 | NIST SP 800-207, Zero Trust Architecture | https://nvlpubs.nist.gov/nistpubs/specialpublications/NIST.SP.800-207.pdf | 2020-08 | P1 |
| S3 | W3C PROV-DM | https://www.w3.org/TR/prov-dm/ | 2013-04-30 | P2 standard |
| S4 | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip | P2 standard |
| S5 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2, informational RFC |
| S6 | RFC 6962, Certificate Transparency | https://www.rfc-editor.org/rfc/rfc6962 | 2013-06 | P2, experimental RFC, obsoleted by RFC 9162 |
| S11 | OpenTelemetry, traces | https://opentelemetry.io/docs/concepts/signals/traces/ | current page | P2 |
| S12 | Richardson, Saga pattern | https://microservices.io/patterns/data/saga.html | current page | P3 |
| S13 | Chan and others, Visibility into AI Agents | https://arxiv.org/html/2401.13138v6 | 2024-05-17 | P3 |
| S14 | Chan and others, Infrastructure for AI Agents | https://arxiv.org/html/2501.10114v2 | 2025 | P3 |
| S15 | Wang and others, From Agent Traces to Trust | https://arxiv.org/html/2606.04990v4 | 2026-06-28 | P3 |
| S16 | Kim, Miao, Liu, LEDGER | https://arxiv.org/pdf/2608.18398 | 2026 | P3 |
| S17 | Open Policy Agent, Philosophy | https://openpolicyagent.org/docs/philosophy | current page | P2 |
| S21 | Fowler, MonolithFirst | https://www.martinfowler.com/bliki/MonolithFirst.html | 2015-06-03 | P4 |
| S22 | Brundage and others, Frontier AI Auditing | https://arxiv.org/html/2601.11699v1 | 2026-01-16 | P3 |
| A2 | Anthropic, Claude Code: Hooks reference | https://code.claude.com/docs/en/hooks | no date | P2 SELF |
| A3 | Anthropic, Claude Code: Other LLM gateways | https://code.claude.com/docs/en/llm-gateway | no date | P2 SELF |
