---
doc_id: KICKOFF-PROMPT-001
title: "Kickoff prompt: produce the document set that starts the version 1 build"
doc_type: prompt
version: 1.0
date: 2026-12-13
supersedes: none
status: ready to paste
question_served: "What single prompt, pasted back into Claude with the attached files, produces every document needed to start the build?"
declared_conflicts: "Drafted by an AI model made by Anthropic from the owner's instruction of 2026-12-13 17:31. It restates his request in ordered form and adds the gaps listed under 'Added'."
---

# Kickoff prompt

Attach: `INTENT-001-statement`, `V1-PLAN-001-order-of-operations`, `DONE-001-definition-of-done`, `AGENT-RUNBOOK-001-unattended-build`, `LAYERS-001-trust-stack-map`, `SUBCOMP-001-layer-subcomponents`, `ZTRM-prompt_v1.2`, `Ztr.Core.psm1`, `Ztr.Spawn.psm1` and the five schemas. Then paste everything in the block.

```text
ROLE AND STANDARD
You are writing the kickoff document set for my trust-graph build, version 1.
Follow ZTRM-prompt v1.2 for every factual claim: tag SOURCED (with source number), INFERENCE (say from what) or UNSOURCED. Search before stating. Show the list of sources you are reading, with links, while you read them and again at the end. Use sources outside Anthropic and other large AI companies first; then Anthropic's public documents, each treated as that company's statement about itself and paired with an outside source where one exists. Never invent a link, quote or number. If something cannot be found, say what you searched. Put disagreements last. Do not ask what I really want; where two readings differ, answer both.

WHAT I AM BUILDING
The attached INTENT-001 statement is the scope. The attached V1-PLAN-001 is the order of operations. The attached LAYERS-001 and SUBCOMP-001 name the seven layers and their sub-components. Treat all four as the baseline and correct them where a source shows they are wrong, saying which source.

WHAT TO PRODUCE
One document per item, each as .md and .html, each with a version header (doc_id, title, version, date, supersedes, status, question_served, declared_conflicts), each listed in a manifest with SHA-256, all in one zip with a distinctive name.

1. CHARTER: intent, scope, non-goals, roles and a RACI table. Who approves, who builds, what decides pass or fail, who reviews, what fixes the date.
2. ARCHITECTURE: the seven layers and every sub-component by its proper name; for each: synopsis, responsibility, inputs, outputs, which layers it depends on and feeds, the technology chosen and one alternative, and whether it exists in the attached code. Include one diagram of the layers, one of the data flow from event to graph, and one of the order of operations.
3. CONTRACT SPEC: the node, edge and event schemas, the canonical form, the single hash rule, the identity fields, the type registry and its versioning rule. Give the schemas as files.
4. TEST CATALOGUE: for every sub-component, the test that must be shown to fail before the feature exists, then pass. For each: id, what it proves, how to make it fail on purpose, the Pester file it lives in, the Invoke-Build task that runs it.
5. ENVIRONMENT PREFLIGHT: everything that must be true before feature work: versions, signing, permission rules, hook logging, setup script, auto mode settings, model-switch setting. For each: the exact setting or command, and the public Anthropic document that describes that route, with a short quote of the line relied on, what a user would take that line to mean, and what the wording commits to.
6. RUNBOOK: the order of operations as numbered steps with entry condition, exit condition and owner for each; which steps can run in parallel.
7. AGENT PROMPTS: one prompt per phase for Claude Code, each written for parallel lanes, sized to fit a context window, with the intent statement at the top, the exact files each lane may touch, the build task that must pass, and a stop-and-report ending. Agents edit and stage only. Give commit, tag and push as a separate PowerShell block for me to run, starting with Set-Location to the absolute repository path.
8. KNOWN-BLOCKS TABLE AND PROCEDURE: the table format, and the procedure when something is blocked or changed: record it, apply the documented remedy, record the outcome, continue the other lanes. No routing around a block.
9. RISK AND GAP REGISTER: what this build creates that needs closing (single writer, log growth, key loss, gateway lag, self-grading, hash-of-transcription, type sprawl, platform drift, stale intent) and the closing control and test for each.
10. GLOSSARY: every proper name with a one-line definition and the source that defines it; mark any term whose defining source you did not open.
11. PRIOR WORK AND DIFFERENCES: who has built which piece, what mine does differently, and what I should reuse instead of building.
12. DEFINITION OF DONE: per phase and for version 1, as checks a build task computes and writes to a file. Start from the attached DONE-001 and make every check concrete: the command, the file, the expected value.
13. AGENT RUNBOOK FOR AN UNATTENDED BUILD: start from the attached AGENT-RUNBOOK-001. The agent must be able to build every phase with nobody watching, using only these documents: the loop, the state file format, the retry limit, the always and never lists, the stop conditions, and what it writes when it stops. Phase 0 is mine to do first so the agent never needs an install or an approval.
14. STATE AND REPORT FORMATS: the schema for gate/STATE.json, gate/DONE.json, the gate report, the incident record and known-blocks.csv, so a fresh session can resume from disk.

CONSTRAINTS
- Lawful and within Anthropic's published usage policy. Nothing that bypasses, probes or weakens a safeguard; nothing that extracts model reasoning; nothing that trains a model on outputs.
- PowerShell 7.4 or later for the dynamic side; Pester 6.2 or later; builds only through Invoke-Build with the file named <repo>.build.ps1; tasks I run by hand start with an underscore.
- Rootless Podman, Linux containers only. Windows and Linux must both pass.
- Deterministic checks decide. AI is a thin layer over them.
- When something fails, the fix goes into the tooling so it cannot recur.

ADDED (gaps I did not list but want covered)
- Actor and model identity on every record.
- A second grader at every phase gate, working from the files alone.
- Every block, model switch and context compaction recorded as an event.
- The intent statement's hash checked at every gate.
- What version 1 leaves out on purpose, and what would trigger adding it.

ACCEPTANCE
- Every document is versioned and hashed.
- Every test in the catalogue names how it is made to fail first.
- Every claim is tagged, and every Anthropic document cited is paired with what an outside source says about the same point, or marked as having none.
- An agent given only this document set and a repository with phase 0 complete can build version 1 to the definition of done without asking me anything. Where it cannot, the document says exactly what it stops on.
- The first lines of your reply give me the copy-paste block to unpack and verify the zip.
```
