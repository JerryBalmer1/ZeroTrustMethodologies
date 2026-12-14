---
doc_id: KICK-03-contract-spec
title: "Contract specification: node, edge, event, canonical form, hash rule, identity and type registry"
doc_type: specification
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What exactly is a record, how is it hashed, and how do types change?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself. The schemas were checked with a JSON Schema validator in the cloud workspace; the PowerShell side is untested."
---

# Contract specification: node, edge, event, canonical form, hash rule, identity and type registry

## Files

| File | What |
|---|---|
| `schemas/node.schema.json` | A thing: source, claim, evidence, decision, service, agent, artifact, activity, incident |
| `schemas/edge.schema.json` | A typed relation between two ids |
| `schemas/event.schema.json` | One chain entry; carries a node or edge as payload |
| `schemas/types.registry.json` | Every type and its current version |
| `schemas/hash-test-vectors.json` | Four records with their canonical form and expected SHA-256 |
| `schemas/state.schema.json`, `done.schema.json`, `incident.schema.json` | Gate files |

## Fields on every record

| Field | Rule | Why |
|---|---|---|
| `id` | non-empty string, unique | identity |
| `type` | lowercase dotted name in the registry | SOURCED S4: type is a required attribute |
| `typeVersion` | integer, equals registry version | shape changes are visible |
| `actor` | non-empty | SOURCED S13: agent identifiers say which agent acted |
| `model`, `provider` | string, `none` allowed | the owner's rule: every record carries model identity |
| `time` | RFC 3339 | SOURCED S4 |
| `hash` | 64 lowercase hex | below |

Events add `source`, `specversion` = `1.0`, `seq`, `prev`, `subject`. SOURCED S4: id, source, specversion and type are required, and source plus id must be unique.

## The one hash rule

1. Remove the `hash` field.
2. Serialize per RFC 8785: properties sorted, no whitespace, UTF-8. SOURCED S5 sections 3.2.1, 3.2.3, 3.2.4.
3. SHA-256 of those bytes, lowercase hex.

Restrictions in version 1 so every implementation agrees: integers and strings only (no floats), ASCII property names, no nulls. INFERENCE: these are the author's restrictions to avoid S5's number and sort-order edge cases.

## Chain rule

`event.prev` equals the `hash` of the event with `seq` one lower; empty only at `seq` 1. Verifying means recomputing every hash and every link from the first entry.

## Edge kinds

| Kind | Meaning | From |
|---|---|---|
| used, wasGeneratedBy, wasAttributedTo, wasAssociatedWith, wasDerivedFrom, actedOnBehalfOf | provenance | S3 |
| supports, contradicts, invalidates | evidence to claim | S15, S16 |
| decidedFrom | decision to the events it read | author |
| enforces | started or stopped unit to its decision | author |
| voids | rollback to what it cancels | S12 |

## Type versioning

A change to a type's shape requires a higher `version` in the registry in the same change. Old records keep their `typeVersion` and stay valid against the old shape, which is kept under `schemas/types/<type>/<version>.schema.json`.

## What was checked here

- All six schemas are valid JSON Schema 2020-12.
- A good node validates; a node missing `actor`, with an extra field, a short hash, a fractional version or a badly formed type name is rejected.
- An event without `specversion` is rejected.
- The same record with keys in reverse order gives the same hash; one changed byte gives a different hash.

Not checked: that PowerShell's serializer produces the same bytes as the vectors. That is test T1.2c and it must be made to fail first.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| S3 | W3C PROV-DM | https://www.w3.org/TR/prov-dm/ | 2013-04-30 | P2 standard |
| S4 | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip | P2 standard |
| S5 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2, informational RFC |
| S8 | JSON Schema core, draft 2020-12 | https://json-schema.org/draft/2020-12/json-schema-core | 2022-06-16 | P2 |
| S12 | Richardson, Saga pattern | https://microservices.io/patterns/data/saga.html | current page | P3 |
| S13 | Chan and others, Visibility into AI Agents | https://arxiv.org/html/2401.13138v6 | 2024-05-17 | P3 |
| S15 | Wang and others, From Agent Traces to Trust | https://arxiv.org/html/2606.04990v4 | 2026-06-28 | P3 |
| S16 | Kim, Miao, Liu, LEDGER | https://arxiv.org/pdf/2608.18398 | 2026 | P3 |
