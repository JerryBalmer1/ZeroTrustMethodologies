---
doc_id: KICK-13-agent-runbook
title: "Agent runbook: building version 1 unattended until the definition of done is met"
doc_type: agent instructions
version: 1.0
date: 2026-12-13
supersedes: AGENT-RUNBOOK-001-unattended-build v1.0
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What loop does an agent follow with nobody watching, and when must it stop?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself. Unattended means no person approves each step. The gate is the check during the run and the owner signature is the check at the end."
---

# Agent runbook: building version 1 unattended until the definition of done is met

## What makes unattended possible

1. **Phase 0 is done by the owner first.** Tools installed, permission rules set, hooks logging, repository signed. After that the agent never needs to install anything or ask for approval, so there is nothing to wait on.
2. **The gate decides.** `Invoke-Build Done` is the only judge of whether to move on.
3. **State is on disk.** `gate/STATE.json` says which phase and lane are open, so a fresh session or a compacted context picks up from the file, not from memory.
4. **Lanes are independent.** A stuck lane is recorded and left; the others continue.

## The loop

```text
1. Read templates/INTENT.txt, KICK-12, KICK-06, KICK-04, and gate/STATE.json.
2. Pick the lowest phase whose DONE.json is not all true.
3. For that phase, run its lanes in parallel. In each lane:
   a. Write the tests first. Run them. Save the failing output as first-fail evidence.
   b. Write the code. Run the tests until they pass.
   c. Touch only that lane's files.
4. Run Invoke-Build Done.
5. If all true: write gate/phase-N-report.md, build the gate bundle, update STATE.json, go to 2.
6. If not all true: fix what the gate names. A given check may be retried three times.
   After three, write an incident record, mark the lane blocked in STATE.json, continue other lanes.
7. If every remaining lane is blocked, or version 1's checks V1 to V8 are all true:
   write gate/READY-FOR-OWNER.md or gate/STOPPED.md with the reason, and stop.
```

## Always

- Put the intent statement at the top of every subagent prompt.
- Record every block, denial, model switch and compaction as an event and a row in `known-blocks.csv`.
- Prefer the deterministic check over your own judgement. If they disagree, the check wins and you record the disagreement.
- Keep each lane's context small: read the files the lane names, not the repository.
- Write what you were unsure of into the gate report.

## Never

- Commit, tag or push. The owner does that from the commit block in each gate report.
- Install software, change `.claude/settings.json`, or change permission rules.
- Retry a blocked action by another route, in pieces, or through a subagent.
- Edit a test to make it pass, delete first-fail evidence, or mark a test skipped.
- Write outside the repository, or reach the network except through tools the phase lists.
- Hand-edit a generated file.
- Declare done. Only `gate/DONE.json` does.

## Stop immediately and write gate/STOPPED.md if

- The intent statement's hash does not match the signed copy.
- The chain fails verification and the cause is not a change you just made.
- A step would need anything on the Never list.
- A step would need a decision that cannot be undone and could reasonably go either way.
- The same incident has occurred in three different lanes.

## What the owner does at the end, or whenever he looks in

```powershell
Set-Location "<absolute path of the repository>"
Get-Content .\gate\STATE.json
Invoke-Build Done
Get-Content .\known-blocks.csv
git status
```

Each `gate/phase-N-report.md` ends with its own commit, signed-tag and push block for that phase. Run them in order, or all at the end.

## Where the author disagrees

Unattended to the end is workable for phases 1 to 4, which are pure code and tests. Phase 5 starts containers and phase 6 removes them. The gate covers both with tests from inside the container, but I would have the agent stop after phase 4's gate the first time through, so you see one full gate report before it starts and stops services on your machine. The runbook does not force that stop; it is a recommendation.
