---
doc_id: BUILD-001-what-jerry-is-building
title: "What Jerry is building: the trust layer and the app"
doc_type: summary
version: 1.0
date: 2026-12-13
supersedes: none
status: current
question_served: "What am I trying to build with $this, and what is the app: the providers, why I use them, the first milestone and the ultimate goal?"
declared_conflicts: "Written by an AI model from what the user has said in this and earlier conversations. Lines marked INFERENCE are the author's reading, not the user's words."
---

# What Jerry is building: the trust layer and the app

## What "$this" is

In the module, `$this` is the object looking at itself: every record carries its own type, computes its own hash, and answers for itself. In general form: **a system where every claim, by a person, company, agency or AI, is a typed record that can fail, is hashed and dated when made, and is graded only by its record.** (INFERENCE: tying `$this` to the whole design is the author's reading of how the module is written.)

| Piece | What it does |
|---|---|
| The method (ZTRM) | The rules for how a claim gets made and tested |
| Ztr.Core | Typed intake: nothing enters unclassified; bad records are quarantined, not guessed at |
| Ledger and hashes | Nobody can rewrite the record afterwards |
| Voice, text, diff | The same question run twice so the tool's own drift is on record |

This is the trust layer, ranked ahead of everything else: accountability before capability. The audit tool (scoring a model against its own stated rules) is the same shape pointed at AI companies.

## The app

`__agent.harness`: a Terraform controller that stands up a locked-down place for agents to work, where everything they do is declared, checkable and rebuildable.

| Provider | Why |
|---|---|
| Docker (with Podman, rootless) | The box the agent runs in. Least privilege; works on locked-down machines |
| GNS3 | The network around the box: air-gapped lab topologies for testing |
| Ansible | Configuration and the credential vault; the controller's main instance drives the others. A stopgap until his own version |
| Claude | The agent as declared state: settings, hooks, skills pulled from repos by version, MCP servers |

Terraform is the front door because it gives declared state, plan before apply, and a diff between applies. The controller doubles as inventory. The public providers are both the bottom layer he needs and the track record under his name.

## First milestone

1. Proof that an agent setup works on Podman through the Docker provider.
2. Then the `terraform` directory in `__agent.harness` that glues the four providers together, run by Invoke-Build, tested in Pester.

## Ultimate goal

- **Technical:** the foundation under AI, not on top of it. A graph-node-first system where containers, agents, events, documents and permissions are nodes an AI can query, with a few tightly guarded entry points, going down eventually to his own minimal kernel on a hypervisor.
- **Rule:** a child cannot have more power than its parent.
- **Business:** an open-core company where the commons creates the value and the company sells the accountability, run lean, that his daughter can take over.

## How he got here

About 60 repos over four generations, then the point where the structure lined up with Terraform's init, validate, plan, apply. Scoped to what he knows (PowerShell for the dynamic side, generated Go for the static side), with the bottom layer published first.
