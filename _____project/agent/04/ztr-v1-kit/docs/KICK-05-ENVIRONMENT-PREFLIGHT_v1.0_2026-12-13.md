---
doc_id: KICK-05-environment-preflight
title: "Environment preflight: what must be true before feature work, with the public document each route rests on"
doc_type: preflight
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "What does the owner set up once, by which documented route, so the agent never needs an install or an approval?"
declared_conflicts: "Written by an AI model made by Anthropic. Not run on the owner's machine. Anthropic documents cited are that company's statements about itself. Quoted lines are short phrases as returned by the fetch tool. 'A user reads' is the author's judgement."
---

# Environment preflight: what must be true before feature work, with the public document each route rests on

## Checklist (owner runs this once)

| # | Item | Exact setting or command | Check |
|---|---|---|---|
| P1 | PowerShell 7.4 or later | `pwsh -v` | T0.7 |
| P2 | Pester 6.2 or later, InvokeBuild | `Install-Module Pester, InvokeBuild -Scope CurrentUser` | T0.2 |
| P3 | Rootless Podman | `podman info --format '{{.Host.Security.Rootless}}'` returns true | T0.7 |
| P4 | Signing | `git config commit.gpgsign true; git config tag.gpgSign true` | T0.1 |
| P5 | Intent statement | copy `templates/INTENT.txt` into `CLAUDE.md` and `README.md`; sign its hash in a tag | T0.3 |
| P6 | Permission rules | `.claude/settings.json`: allow the build tasks and file edits in the repo; deny network tools, package installs, git commit, git push, edits to `.claude/**` | T0.4 |
| P7 | Hook log | hooks for PreToolUse, PostToolUse, PermissionDenied, PreCompact, PreModelSwitch, Stop, each appending the input JSON to `gate/hooks.jsonl` | T0.5 |
| P8 | Auto mode | either run in manual mode for phase 0, or add `autoMode.environment` and `autoMode.allow` entries and run `claude auto-mode critique` | known-blocks row |
| P9 | Model switch | choose on or off under Settings, Capabilities; record the choice in `gate/STATE.json` notes | T0.10 |
| P10 | Cloud sessions only | setup script installs PowerShell before the session starts | T0.7 |
| P11 | Known-blocks table | copy `templates/known-blocks.csv` to the repo root | T0.10 |

## The documented route for each, and what the wording commits to

| Item | Anthropic document | Line relied on | A user reads | The wording commits to | Outside source on the same point |
|---|---|---|---|---|---|
| P6 | A1 | "Rules are evaluated in order: deny, then ask, then allow." | My deny rules always hold | Rule order; says nothing about the separate classifier in auto mode | S24: an outside test found the classifier never saw in-project file edits |
| P7 | A2 | PreToolUse "Blocks the tool call" on exit 2; events listed include PermissionDenied and PreModelSwitch | I can log everything | Client-side events only; the part read does not call hooks an audit feature | S25: text added after the request leaves the machine is not in client records |
| P8 | A5 | "The policy name is only a category" | A named category is a published rule | The wording is unpublished and server rules can differ | S24: 22 of 69 graded safe actions blocked in one test |
| P9 | A7 | the safeguards "may sometimes block legitimate work" | Rare | No rate given | none found for the fallback rate |
| P10 | A6 | scripts "run as root on Ubuntu 24.04, so `apt install`" works (paraphrase of the page) | I can install what I need | Applies to the setup script, before the session | none found |
| Scope | A4 | "Intentionally bypass or interfere with capabilities, restrictions, or guardrails" (restricted) | Auditing my own sessions is fine | The policy does not address logging, audit tooling or containers either way | S23: acceptable use policies often block users from probing systems |
| Wire record | A3 | "Audit logging: log every model request for compliance" | A logging proxy is supported | For gateways an organization runs; third-party products not endorsed | S25: a user ran a local logging forwarder through this variable |

## What preflight cannot settle

- Whether a given action will be blocked. SOURCED A5: the policy wording is not listed.
- What is added to a request after it leaves the machine. SOURCED S25.
- Reasoning content. SOURCED A8: reasoning is summarized and extraction attempts are blocked.

The plan does not depend on any of the three. Each is recorded when it shows up.

## Sources

| No. | Title | Link | Date or version | Rank or kind |
|---|---|---|---|---|
| A1 | Anthropic, Claude Code: Configure permissions | https://code.claude.com/docs/en/permissions | no date | P2 SELF |
| A2 | Anthropic, Claude Code: Hooks reference | https://code.claude.com/docs/en/hooks | no date | P2 SELF |
| A3 | Anthropic, Claude Code: Other LLM gateways | https://code.claude.com/docs/en/llm-gateway | no date | P2 SELF |
| A4 | Anthropic Usage Policy | https://www.anthropic.com/aup | effective 2026-12-08 | P2 SELF |
| A5 | Anthropic, Claude Code: Configure auto mode | https://code.claude.com/docs/en/auto-mode | no date | P2 SELF, AGAINST in part |
| A6 | Anthropic, Claude Code: Configure cloud environments | https://code.claude.com/docs/en/cloud-environments | no date | P2 SELF |
| A7 | Anthropic, Why Claude switched models | https://support.claude.com/en/articles/15363606-why-claude-switched-models-in-your-conversation-with-fable-models | 2026-12 | P2 SELF, AGAINST in part |
| A8 | Anthropic, distillation defenses | https://anthropic.com/research/distillation-defenses | 2026-10-12 | P2 SELF |
| S23 | Longpre and others, In-House Evaluation Is Not Enough | https://arxiv.org/html/2503.16861v2 | 2025-03-25 | P3 |
| S24 | Ji and others, auto mode stress test | https://arxiv.org/pdf/2604.04978v2 | 2026-04-28 | P3 |
| S25 | GitHub issue 95941, server-side reminder | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 | P2 first-hand |
