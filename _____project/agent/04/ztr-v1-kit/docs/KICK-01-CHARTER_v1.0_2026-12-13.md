---
doc_id: KICK-01-charter
title: "Charter: intent, scope, non-goals and roles"
doc_type: charter
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What is being built, what is out of scope, and who is accountable for what?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Charter: intent, scope, non-goals and roles

## Intent

The text below is the scope. Its SHA-256 is `0102d2288b38448a4d10d980f414e99368414cf2c95b4f9f4425663f9faaecca`. It lives at `templates/INTENT.txt`; copy it to the top of `CLAUDE.md` and `README.md`. The gate compares the hash at every phase.

```text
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
```

## Scope of version 1

- One contract for nodes, edges and events, with one hash rule.
- One append-only chain that everything writes to.
- Claims linked to evidence, with kill conditions.
- Decisions made from rules held as data.
- An enforcement actor that starts or refuses a rootless container from a logged decision.
- Rollback, incident records, a reproducible disclosure bundle.
- A Terraform front door and a graph reader.

## Non-goals for version 1 (and what would trigger adding each)

| Left out | Trigger to add it |
|---|---|
| A graph database or server | The reader takes longer than the gate allows on a real chain |
| A web UI beyond one generated page | A second person needs to use it |
| Go implementation | The contract has been stable through two phases |
| Wire capture through a gateway | Hooks miss something a test needs (SOURCED A3: third-party gateways are not endorsed and can break features) |
| Multi-machine chains | A second machine writes records |
| Custom kernel or hypervisor work | Version 1 is in daily use |

## Roles and RACI

R does the work, A is accountable, C is consulted, I is informed.

| Activity | Owner (Jerry) | Builder agent | Gate (build tasks) | Spec writer (Claude, this project) | Second grader |
|---|---|---|---|---|---|
| Approve scope and intent | A, R | I | checks hash | C | I |
| Phase 0 setup and installs | A, R | I | verifies | C | I |
| Write tests, then code | A | R | I | C | I |
| Decide pass or fail | I | I | A, R | I | I |
| Record blocks and incidents | A | R | verifies | I | I |
| Review at phase gate | A | I | I | I | R |
| Sign, commit, tag, push | A, R | never | I | I | I |
| Change permission rules or settings | A, R | never | I | C | I |
| Write prompts and specs | A | I | I | R | C |

## Why these roles

- The party that builds does not decide whether it passed. SOURCED S22 section 3.1: developers face a structural conflict of interest when they assess themselves.
- Decision and enforcement are separate. SOURCED S2 section 3: a policy engine decides, an enforcement point acts.
- A child holds no more than its parent. INFERENCE from S2 tenet on least privilege and the owner's design rule.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| S2 | NIST SP 800-207, Zero Trust Architecture | https://nvlpubs.nist.gov/nistpubs/specialpublications/NIST.SP.800-207.pdf | 2020-08 | P1 |
| S22 | Brundage and others, Frontier AI Auditing | https://arxiv.org/html/2601.11699v1 | 2026-01-16 | P3 |
| A3 | Anthropic, Claude Code: Other LLM gateways | https://code.claude.com/docs/en/llm-gateway | no date | P2 SELF |
