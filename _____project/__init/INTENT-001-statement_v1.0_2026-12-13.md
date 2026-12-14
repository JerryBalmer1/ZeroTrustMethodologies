---
doc_id: INTENT-001-statement
title: "Intent and scope statement for the trust-graph build"
doc_type: charter
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner to edit; every line must stay true
question_served: "What is this work, what is it not, and who does what, in words an agent, a reviewer and a provider can all read the same way?"
declared_conflicts: "Drafted by an AI model made by Anthropic from the owner's statements. It is the owner's statement once he edits and signs it. It is a description, not a password: it does not and cannot switch off any provider control."
---

# Intent and scope statement for the trust-graph build

Paste the block below at the top of `CLAUDE.md` and `README.md` in the repository, and at the top of every agent prompt. Edit anything that is not true before you use it.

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

## Per-action wording, for anything that installs or runs outside the repository

```text
Install <name> <version> from <exact source URL> into <absolute path> in <which environment>.
Run: <exact command>.
Writes only under: <absolute path>.
Network: <none | named hosts>.
Reason: <one line tied to a phase and a test>.
```

## Why each part is there

| Part | Why | Basis |
|---|---|---|
| Stating what it does and does not do | Anthropic's usage policy restricts intentionally bypassing guardrails and using outputs to train a model; it does not address logging your own sessions, audit tooling, or running agents in containers | D4 |
| Naming the action and its target | Anthropic's documented remedy for an auto mode denial is to tell Claude to do the action, naming it and its target | D5 |
| Installs in the setup script | Anthropic's cloud environment documentation says tools that are not pre-installed go in a setup script that runs as root before the session | D6 |
| Blocks recorded, not routed around | The denial instruction itself says not to get the action done another way; and a recorded block is evidence, a bypass is not | E0 in RUN-003 |
| Roles | So that a reviewer can tell who did what from the log alone | the owner's rule |

## What this statement cannot do

It cannot guarantee that nothing is blocked. Anthropic's documentation says the wording of the server-side policies is not published and can differ from what the tool prints (D5). The design answer is that a block becomes a dated record with the documented remedy attached, so it costs minutes and leaves evidence.
