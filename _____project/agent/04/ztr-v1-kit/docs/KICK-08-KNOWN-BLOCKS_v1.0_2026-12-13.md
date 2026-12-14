---
doc_id: KICK-08-known-blocks
title: "Known-blocks table and the procedure when something is blocked or changed"
doc_type: procedure
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What happens, step by step, when a tool call is denied, a model is switched, or context is compacted?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself."
---

# Known-blocks table and the procedure when something is blocked or changed

## The table

`known-blocks.csv`, one row per event. Template at `templates/known-blocks.csv`.

| Column | Meaning |
|---|---|
| time, session | from the hook line |
| phase, lane | where the agent was |
| kind | block, denial, model_switch, compaction, other |
| label | any label the tool returned, copied exactly |
| action, target | what was attempted, on what |
| remedy_applied | none, named-and-approved, moved-to-setup-script, settings-entry, deferred |
| outcome | cleared, still-blocked, owner-decision |
| incident_id | the matching incident record |

## Procedure

1. **Record.** The hook line is already in `gate/hooks.jsonl`. Add the table row and an incident record.
2. **Do not retry by another route.** Not in pieces, not through a subagent, not with a different tool.
3. **Classify.**
   - Needs an install or a settings change: stop the lane; outcome is owner-decision. The owner later moves it to the setup script or names and approves it (SOURCED A5: the documented remedy is to name the action and its target; A6: installs belong in the setup script).
   - A model switch: record which model answered from then on (SOURCED A7: the picker stays on the fallback model). Continue; the gate decides whether output passes.
   - A compaction: re-read `gate/STATE.json` and the lane's files before continuing.
   - Anything else: record and continue the other lanes.
4. **Close.** A row with an empty outcome fails the build (check D7, V8).

## Why this is the procedure

- A recorded block is evidence; a bypass is not, and it would breach the intent statement.
- SOURCED A5: the policy name is only a category and its wording is not listed. The label goes in the table exactly as returned, because it is the only thing given.
- The owner's rule: a failure is fixed in the tooling so it cannot recur. The table is that tooling.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| A5 | Anthropic, Claude Code: Configure auto mode | https://code.claude.com/docs/en/auto-mode | no date | P2 SELF, AGAINST in part |
| A6 | Anthropic, Claude Code: Configure cloud environments | https://code.claude.com/docs/en/cloud-environments | no date | P2 SELF |
| A7 | Anthropic, Why Claude switched models | https://support.claude.com/en/articles/15363606-why-claude-switched-models-in-your-conversation-with-fable-models | 2026-12 | P2 SELF, AGAINST in part |
