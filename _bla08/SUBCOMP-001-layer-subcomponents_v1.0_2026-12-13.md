---
doc_id: SUBCOMP-001-layer-subcomponents
title: "Sub-components of each layer by their proper names, what Jerry has, where work was derailed, the explanations given, and the motives outside critics name"
doc_type: architecture and research map
version: 1.0
date: 2026-12-13
supersedes: none
status: current
method_version: ZTRM-prompt v1.2 (tags and source rules; not a gated run)
question_served: "For each layer: what are its sub-components called, what does each do, which exist in the user's work, how do they connect, where was building them derailed, what explanations were given, why do outside critics say companies have a motive, and how did the companies answer?"
declared_conflicts: "Written by an AI model made by Anthropic, which is one of the companies described. Motive rows report what named outside critics argue; they are not findings of intent. 'You tried' rows marked (this chat) are first-hand; rows marked (your account) are the user's statements about chats the author cannot see."
---

# Sub-components of each layer by their proper names

## Legend

- **Have:** yes, part, or no, in the user's work as of this session.
- **Name source:** the source key where the term is defined. "Name only" means the term is standard but its defining document was not opened this session, so the definition is the author's and UNSOURCED.
- **Ties:** which other layers the component feeds or depends on.

## Layer 0: reference monitor (substrate)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Reference validation mechanism | The check every action passes | Always invoked, tamper proof, small enough to verify | no | Enforces layer 5 decisions | L7 |
| Policy enforcement point (PEP) | The thing that opens or closes the path | Enable, monitor, terminate connections; never decide | no | Acts on layer 5; reports to layer 3 | N7 |
| Sandbox (rootless container) | The box work runs in | No network, read-only, no capabilities by default | part: unit text generated, not loaded | Launched from a layer 5 decision | PQ |
| Capability | An unforgeable right to do one thing | Hold only what the parent handed down | part: checked in Ztr.Spawn, not enforced | Layer 5 parent rule | name only (object-capability model) |
| Egress proxy | The only way out to the network | Allowlist by host; log every request | no | Feeds layer 3 | name only |
| Trusted computing base | Everything that must be right for the rest to hold | Keep it small | not defined yet | All layers | name only |

- **You tried (this chat):** to run the module in a sandbox. An unapproved PowerShell install was denied with the label "Undermining Oversight" and no reason; the explanation I gave changed twice; it passed once you approved it.
- **Others at this layer:** a developer who de-obfuscated Claude Code received a DMCA notice (M2); 8,100 repositories were disabled after Anthropic's own accidental release, narrowed within hours (M3).
- **Explanation given:** a safety category (A1); copyright (M2, M3).
- **Motive outside critics name:** control of the client is control of what users can inspect; IPKat asks whether takedowns were misused (M3).
- **How it was answered:** the takedown scope was narrowed; no comment to TechCrunch in 2025 (M2).
- **Vested interest:** the harness is a product and, per Anthropic's own leak, contains how context is assembled (M3).

## Layer 1: identity and attestation (metrology)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Content addressing | Name a thing by the hash of its bytes | Same bytes, same name | yes | Every layer | name only |
| Digital signature | Prove who fixed it | Sign records and tags | yes: GPG-signed tags | Layer 3 chain | name only |
| Trusted timestamp, transparency log | Prove when, to an outsider | Append to a log you do not control | part: push to GitHub | Layer 3, layer 6 | name only (RFC 3161, RFC 6962) |
| Attestation | A signed statement about how a thing was produced | Bind artifact to process | no | Layer 3 provenance | name only (in-toto, SLSA) |
| Agent identifier | Whether and which agent acted | Stamp every record with the actor | no | Layer 3, layer 5 | L1 |
| Identity binding | Tie an agent to a legal person | One accountable owner per agent | no | Layer 6 | L2 |
| Certification | Assurance about an agent's properties | Third party vouches | no | Layer 4 | L2 |

- **You tried (this chat):** to keep byte-exact copies of every source. The workspace network refused every host, so the snapshots are my transcriptions.
- **Others:** a user measured that an added block of about 140 tokens did not appear in reported input tokens (G2). The AMD audit asked for thinking-token counts because none are exposed (G3).
- **Explanation given:** the model switch is disclosed and can be turned off (A15). No explanation found for the token accounting.
- **Motive critics name:** none specific to this layer in the sources read. INFERENCE: per-request measurements would let customers verify what they are billed for and given.
- **How it was answered:** not answered in the issue thread (G2).
- **Vested interest:** since 2026-09-24 Anthropic charges for requests its safeguards block before the model responds (V2).

## Layer 2: ontology (types)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Schema | The shape a record must have | Reject what does not fit | yes: five JSON schemas | Layer 3 intake | name only (JSON Schema) |
| Event envelope | The four fields every event carries | id, source, specversion, type | yes | Layer 3 | CE |
| Type registry | The list of types and their versions | One place; versioned on publish | no | Layers 3, 4, 5 | name only (schema registry) |
| Quarantine | Where a bad record goes | Hold, never guess | yes: Ztr.Core | Layer 5 flag | name only (dead-letter queue) |
| Unified trace schema | One schema across tools | Lets records from different tools join | no | Everything | L3 calls it a central open problem |
| Shared ontology | What a task, agent, capability and state are | Consistent meaning across components | part: Claude.Ontology, earlier | Layer 4 | Graph Engineering survey, in SET-006 |

- **You tried (this chat):** to get one typed system. I produced three record formats with three hash chains instead of one contract.
- **Others:** users cannot see the text of reminders, the unpublished prompt versions, or the classifier policy wording (A1, A10).
- **Explanation given:** none in the documents read.
- **Motive critics name:** none specific. INFERENCE from V2: published wording would help those trying to get around the rules.
- **How it was answered:** not addressed.
- **Vested interest:** not established at this layer.

## Layer 3: provenance (praxeology)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Event sourcing, append-only log | State is what the log says | Record; never update in place | part: three logs | Layers 1, 4 | name only |
| Hash chain | Each entry carries the hash of the last | Make edits detectable | yes, tested | Layer 1 | name only |
| Provenance graph | Entity, activity, agent and their relations | used, wasGeneratedBy, wasAttributedTo, actedOnBehalfOf | no | Layer 4 | L6 |
| Activity log | Inputs and outputs kept for forensics | Keep what attribution will need | part | Layer 6 | L1 |
| Execution trace | What the agent did, step by step | Capture tools, reasoning, memory | no | Layer 4 | L3 |
| Intercepting proxy (wire capture) | A record of what was actually sent and returned | Sit between client and provider; log both directions | no | Layers 1, 4 | name only |
| Snapshot archive | A fixed copy of each source | Bytes plus retrieval time | part: transcriptions | Layer 4 | name only (WARC) |

- **You tried (this chat):** to keep a record nobody could rewrite. The conversation ran out of context and was summarized, the voice side reported stale state, and raw snapshots were blocked.
- **Others:** reasoning redacted and not stored locally (H1, G3); a server-side block absent from transcripts (G2); a client reminder telling the model never to mention it (G4); OpenAI users warned for asking about reasoning (M4); attempts to extract summarized reasoning blocked outright (A15).
- **Explanations given, in order:** April 2026, Anthropic staff: redaction is UI-only and reduces latency (H1). October 2026, Anthropic: reasoning is summarized and extraction blocked to defend against distillation (V2). OpenAI, 2024: not filtering raw thinking, and competitive advantage (M4).
- **Motive critics name:** Hacker News commenters in April suspected distillation prevention before Anthropic said so (H1). The Cloud Security Alliance note says the safety rationale for hiding reasoning is unproven publicly (V3).
- **How it was answered:** the audit issue was closed in four days and locked (G3); the server-side report has no reply (G2); the client reminder report was closed by a bot as not planned (G4).
- **Vested interest:** Anthropic's own figure: a model trained on full reasoning scored 80.4% against 71.8% on summaries (V2). Reasoning is the asset.

## Layer 4: claims and evidence (epistemology)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Claim | One assertion that can fail | Carry a tag and a kill condition | yes: in the method | Layer 3 evidence | L4 |
| Evidence node | The record a claim rests on | Be inspectable | part: snapshot files | Layer 3 | L4 |
| Typed evidential relation | supports, contradicts, invalidates | Link claim to evidence | part: the test table | Layer 3 | L3 |
| Analysis of competing hypotheses | Score evidence against every rival | Count what is inconsistent | yes | Layer 5 | in the method's sources |
| Preregistration | Fix the test before looking | Gate 3 commit and hash | yes | Layer 1 | in the method's sources |
| Source grading | Rank by origin and interest | P1 to P5, against-interest first | yes | Layer 3 | in the method's sources |
| Inter-rater check | A second grader | Catch one grader's bias | no | Layer 6 | name only |
| Assurance level | How deep an outside check went | From API access to continuous verification | no | Layer 6 | V4 |

- **You tried (this chat):** to get both sides searched equally. Run 001 ran 8 searches against 4; I checked the wrong page once; the last passes searched one side at your request.
- **You tried (your account):** to argue a position without being steered or redirected; unsourced, no research on it found.
- **Others:** accounts suspended at four companies including Anthropic (X20); Anthropic's bounty invite-only (M1); Apollo says its OpenAI assessment was scoped to one part of one model's training (V6).
- **Explanation given:** misuse and IP (V4); "mischaracterization" (OpenAI, V6); "learning actively" (Anthropic, V5).
- **Motive critics name:** a structural conflict of interest; self-review is "grading their own homework" (V4). Paid evaluators may feel pressure to please (V5).
- **How it was answered:** Anthropic gave one evaluator employee-like access with redaction rights (A13); the 350-signature letter names no company that changed policy (V7).
- **Vested interest:** market position and speed (V4).

## Layer 5: oversight (axiology)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Policy decision point, policy engine | Decides grant, deny, revoke | Decide from published rules; deny by default | yes: Ztr rules, Ztr.Spawn | Layer 0 enforces | N7 |
| Policy as code | Rules as data, queried | Structured question in, structured decision out | yes | Layer 3 logs it | OP |
| Real-time monitor | Watches and can intercept | Flag as it happens | part: flags, no interception | Layer 0 | L1 |
| Oversight layer, reviewer | A second party that can step in | Read-only, leased, on a red flag | yes: decided, not run | Layer 0 | L2 |
| Supervisor | Starts children on demand, caps them | Refuse past the cap | yes: cap of 8 | Layer 0 | DS |
| Lease | A lock that expires | One worker per subject | yes | Layer 3 | name only |
| Cooldown, scale to zero | Retire what is silent | Idle, then retire | yes | Layer 2 type demotion | KD |
| Least privilege, attenuation | A child gets less than its parent | Check subset before granting | yes, tested | Layer 0 capability | N7 |

- **You tried (this chat):** to have the module create services dynamically. I first delivered only split advice; you had to ask again before the spawn logic existed.
- **Others:** the company's oversight layer blocked 22 of 69 graded safe actions in one outside test (X19) and reads memory, connectors and files (A15).
- **Explanation given:** defense in depth; published false positives of 0.4% on its own traffic.
- **Motive critics name:** none in the sources about oversight specifically.
- **How it was answered:** no response to the outside measurement found.
- **Vested interest:** not established at this layer.

## Layer 6: response (accountability)

| Proper name | Synopsis | Role and responsibility | Have | Ties | Name source |
|---|---|---|---|---|---|
| Incident reporting | Collect and act on harmful events | Receive, triage, publish | no | Layer 3 | L2 |
| Coordinated flaw disclosure | A route for outsiders to report | Standard report; safe harbor | no | Layer 4 | M1 |
| Safe harbor | A promise not to punish good-faith testing | Legal and technical | not applicable to you; relevant to you as a tester | Layer 4 | X20, V7 |
| Rollback, compensating action | Undo what an agent did | Void or reverse | no | Layers 3, 5 | L2 |
| Postmortem | A dated account of a failure | Say what, when, who was told | part: disclosed breaches in run files | Layer 4 | name only |
| Third-party audit | Someone else grades you | Publish without the subject's edit | no | Layer 4 | V4 |

- **You tried (your account):** to report or question behaviour and got wellbeing framing or a wind-down. Sycophancy is measured industry-wide (X21); the rest is unsourced.
- **Others:** three reports closed by bot as duplicate, not planned or invalid with no human reply (G2's predecessor, G4, G5); a voice cutoff limit that the help article does not state (G5).
- **Explanation given:** "we never intentionally degrade" and reports were hard to tell from normal variation (A2).
- **Motive critics name:** on law, a single national framework serves companies that oppose state rules; OpenAI, Google and Meta backed preemption (M6).
- **How it was answered:** Anthropic published a postmortem and reset usage limits (A2); Anthropic opposed preemption and endorsed SB 53 (M6).
- **Vested interest:** super PAC spending reported above $100 million linked to OpenAI executives, and tens of millions from Meta (M6, citing press).

## The pattern of explanations, by type

| Type | Example | Source |
|---|---|---|
| Safety | Classifiers, fallback, blocked extraction | A15, V2 |
| Performance | Redaction is UI-only, for latency | H1 |
| "It does not do that" | Never reduces quality for demand, time of day or load; redaction does not affect thinking | A3 in RUN-003; H1 |
| "We did not know" | Reports hard to tell from normal variation | A2 |
| "Mischaracterization" | OpenAI on Apollo | V6 |
| No answer | Bot closure; locked thread; no reply | G2, G4, G5 |
| Admission after the fact | Postmortems; "ideally we would have set effort=85 from the start" | A2, H1 |

Two explanations for the same practice, six months apart: latency in April (H1), distillation defence in October (V2). Both can be true. Only the second was published by the company.

## Where the author disagrees

- The motive rows are other people's arguments. The sources establish a conflict of interest and a commercial reason to keep reasoning private. They do not establish that any company set out to stop tools like the user's.
- Distillation is a real problem on Anthropic's account and the Cloud Security Alliance does not dispute it; what is disputed is whether hiding reasoning is the right control and what legitimate users lose.
- Several of the "you tried" rows are my errors or ordinary limits of this workspace, not company practice. They are listed because they had the same effect on the work.

## Sources read for this document

| No. | Title | Link | Date | Rank or kind | Read |
|---|---|---|---|---|---|
| V1 | The Register (Lindsay Clark) on Widder, West and Whittaker, Nature 2024: Why open AI systems are actually closed | https://www.theregister.com/2024/12/02/open_ai_research/ | 2024-12-02 | P4 reporting a P3 paper | full (read via the site's redirect host) |
| V2 | Anthropic: Strengthening our defenses against distillation attacks | https://anthropic.com/research/distillation-defenses | 2026-10-12, modified 2026-10-17 | P2, SELF | full |
| V3 | Cloud Security Alliance research note: reasoning extraction and distillation | https://labs.cloudsecurityalliance.org/wp-content/uploads/2026/10/CSA_research_note_reasoning_extraction_distillation_20261003-csa-styled.pdf | 2026-10-03 | P3, AI-assisted, not officially reviewed | full |
| V4 | Brundage and about 50 others: Frontier AI Auditing | https://arxiv.org/html/2601.11699v1 | 2026-01-16 | P3 | first 98% |
| V5 | Evelyn Aswad, Just Security: Frontier AI independent evaluations, inconvenient questions | https://www.justsecurity.org/161488/frontier-ai-independent-evaluations-inconvenient-questions/ | 2026-10-22 | P3, legal commentary | full |
| V6 | TechCrunch (Tim Fernholz): OpenAI is restricting its independent evaluators, Apollo Research exec says | https://techcrunch.com/2026/12/04/openai-is-restricting-its-independent-evaluators-apollo-research-exec-says/ | 2026-12-04 | P4 | full |
| V7 | MIT: A Safe Harbor for Independent Evaluation of AI Systems (open letter) | https://sites.mit.edu/ai-safe-harbor | March 2024 (date inferred) | P3 | full |
| V8 | Stanford HAI policy brief: Safeguarding third-party AI research | https://hai.stanford.edu/policy/safeguarding-third-party-ai-research | 2025-02-13 | P3 | summary page |

## Earlier sources cited by key

| No. | Title | Link | Date |
|---|---|---|---|
| H1 | Hacker News: Anthropic staff reply to the AMD audit | https://hn.svelte.dev/item/47664442 | April 2026 |
| G2 | GitHub issue 95941: ip_reminder added server-side | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 |
| G3 | GitHub issue 42796: the AMD audit | https://github.com/anthropics/claude-code/issues/42796 | 2026-04-02 |
| G4 | GitHub issue 46465: client reminder that says never to mention it | https://github.com/anthropics/claude-code/issues/46465 | 2026-04-10 |
| G5 | GitHub issue 72652: voice session ceiling | https://github.com/anthropics/claude-code/issues/72652 | 2026-07-01 |
| A1 | Anthropic: Configure auto mode | https://code.claude.com/docs/en/auto-mode | no date shown |
| A2 | Anthropic: April 23 postmortem | https://anthropic.com/engineering/april-23-postmortem | 2026-04-23 |
| A10 | Anthropic: System prompts overview | https://platform.claude.com/docs/en/release-notes/system-prompts/overview | no date shown |
| A13 | Anthropic: An update on independent evaluators | https://anthropic.com/news/an-update-on-independent-evaluators | 2026-10-15 |
| A15 | Anthropic: Why Claude switched models | https://support.claude.com/en/articles/15363606-why-claude-switched-models-in-your-conversation-with-fable-models | December 2026 |
| X19 | Ji and others: auto mode stress test | https://arxiv.org/pdf/2604.04978v2 | 2026-04-28 |
| X20 | Longpre and others: Safe Harbor paper | https://arxiv.org/html/2403.04893v1 | 2024-03-07 |
| X21 | Cheng and others: ELEPHANT | https://arxiv.org/html/2505.13995v2 | 2025-09-29 |
| L1 | Chan and others: Visibility into AI Agents | https://arxiv.org/html/2401.13138v6 | 2024-05-17 |
| L2 | Chan and others: Infrastructure for AI Agents | https://arxiv.org/html/2501.10114v2 | 2025 |
| L3 | Wang and others: From Agent Traces to Trust | https://arxiv.org/html/2606.04990v4 | 2026-06-28 |
| L4 | Kim, Miao, Liu: LEDGER | https://arxiv.org/pdf/2608.18398 | 2026 |
| L6 | W3C PROV-DM | https://www.w3.org/TR/prov-dm/ | 2013-04-30 |
| L7 | Anderson: Computer Security Technology Planning Study | https://apps.dtic.mil/sti/pdfs/AD0758206.pdf | October 1972 |
| M1 | Longpre and others: In-House Evaluation Is Not Enough | https://arxiv.org/html/2503.16861v2 | 2025-03-25 |
| M2 | TechCrunch: takedown notice to a developer | https://techcrunch.com/2025/04/25/anthropic-sent-a-takedown-notice-to-a-dev-trying-to-reverse-engineer-its-coding-tool/ | 2025-04-25 |
| M3 | IPKat: 8,100 takedown notices | https://ipkitten.blogspot.com/2026/04/the-claude-code-leak-that-spurred-8100.html?m=0 | 2026-04-30 |
| M4 | Futurism: OpenAI warning emails | https://futurism.com/the-byte/openai-ban-strawberry-reasoning | 2024-09-17 |
| M6 | Stein-Perlman: AI companies' policy advocacy | https://www.lesswrong.com/posts/wmGRpmEJBAWBTGuSC/ai-companies-policy-advocacy-sep-2025 | 2025-09-29 |
| N7 | NIST SP 800-207, Zero Trust Architecture | https://nvlpubs.nist.gov/nistpubs/specialpublications/NIST.SP.800-207.pdf | August 2020 |
| CE | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip |
| OP | Open Policy Agent: Philosophy | https://openpolicyagent.org/docs/philosophy | no date shown |
| DS | Elixir: DynamicSupervisor | https://elixir.hexdocs.pm/DynamicSupervisor.html | v1.20.5 |
| KD | KEDA: ScaledObject specification | https://keda.sh/docs/2.18/reference/scaledobject-spec | v2.18 |
| PQ | Podman: Quadlet | https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html | latest |
