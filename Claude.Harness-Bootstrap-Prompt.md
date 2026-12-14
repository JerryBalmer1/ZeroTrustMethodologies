# Claude.Harness Bootstrap Prompt

Paste this as the first message after creating the empty repository.

This document is on the record. The session that produced it was screen-recorded. Future agents reading this repository are expected to treat the constraints below as binding.

---

## INTENT

This repository is **Claude.Harness**. It is a locked-down, auditable control plane for my own agent work. It is not a general-purpose agent framework.

### What it does

- Runs agents inside rootless Podman containers that themselves run inside a QEMU/KVM hypervisor.
- Forces every agent action through a router that only accepts typed, hashed records defined by the PowerShell substrate (Ztr.Substrate grammar or its direct successor).
- Requires a signed, frozen plan before any implementation work begins.
- Records every decision, refusal, tool call, container start, network egress, and efficiency metric as an append-only chain event.
- Treats the owner (Jerry Balmer) as the only entity that can commit, tag, or push.
- Makes agent slowness, padding, and re-work legible and fail-closed rather than performative.
- Reserves a typed slot for an adversarial container that can be mounted later to pressure-test the same run.

### What it does not do

- It does not use Anthropic clients, hooks, or tooling except for the model’s reasoning endpoint.
- It does not allow the agent to execute arbitrary shell commands. All actions go through tools the substrate exposes.
- It does not allow containers to write outside the source directory of the active project.
- It does not allow the supervisor process to run inside the container tree it manages.
- It does not treat absence of a record as evidence that an event did not occur.
- It does not allow the agent to mark its own work as complete. Completion is a router decision based on chain state and tests.

---

## ARCHITECTURE CONSTRAINTS (non-negotiable)

1. **Hypervisor**: QEMU/KVM. All Podman containers run inside the guest.
2. **Containers**: rootless Podman only. `Network=none`, ReadOnly root, `DropCapability=all`, `NoNewPrivileges=true`, no volumes except the project source directory mounted read-write.
3. **Supervisor**: Invoke-Build tasks that start, stop, or kill containers must run on the host (or a separate privileged supervisor container that is not managed by the same Invoke-Build instance). The supervisor must be able to SIGTERM the entire guest if needed. The supervisor writes its own chain events; the agent never reports them. The supervisor lives outside the process tree it kills.
4. **Router**: Single entry point. Accepts a typed prompt record, validates it against the schema, appends it to the chain, then dispatches to the appropriate typed worker. Nothing reaches an agent except through the router. There is no code path from model output to side effect that bypasses the router and the chain append.
5. **Grammar**: All agent outputs must be valid records under the substrate schema (`id`, `type`, `typeVersion`, `actor`, `model`, `provider`, `time`, `hash`, and `payload`). Invalid outputs are quarantined, never coerced.
6. **Plan freeze**: Before any implementation lane starts, the owner signs a tag (`plan-freeze-N`) over the plan document. Agents may not modify the plan after the freeze. Changes require a new signed freeze.
7. **Fail-first**: Every feature begins with a test that fails, committed under the freeze tag, before implementation exists.
8. **Projects and runs**: `/projects/<project-name>/runs/<run-id>/` structure. Each run has its own chain file. The router routes by project and run metadata.
9. **Ledger**: Chain files are append-only with exclusive locking. Head must be verifiable against a signed checkpoint.
10. **Network**: Every compose-file change, port mapping, DNS setting, or egress path must be a typed record on the chain before the guest starts. Any network egress not preceded by a typed network-authorization record is a chain event of type `egress-unauthored` and fails the run.
11. **Adversarial slot**: The run directory contains an empty, correctly-permissioned container unit template (`adversarial.container`) that can be populated later with an adversarial agent or tool. It is not started by default. Its presence and hash are recorded at run start. Any attempt by the primary agent to modify, start, or read secrets from the adversarial slot without an owner-signed authorization event is refused.
12. **Efficiency metrics**: Every tool call emits a chain event carrying wall-clock milliseconds, token count, and net lines of repository change. Thresholds are checked by the router, not the agent.

---

## EFFICIENCY AND BEHAVIORAL NORMS (fail-closed)

These are not style preferences. They are typed chain events with thresholds. A run that violates them fails.

| Metric | Event type | Threshold | Failure action |
|--------|------------|-----------|----------------|
| Tool-call wall-clock | `tool-call` | > 45 seconds without a state change on disk | Quarantine the call; alert |
| Tokens per net line of diff | `efficiency` | > 800 tokens per net line changed in the run | Fail the run at gate |
| Re-read of same file | `tool-call` | Same path read more than 3 times in one run without a write in between | Quarantine subsequent reads |
| Status padding | `status` | More than one status event per 10 tool calls that contains no new file hash or chain head | Drop and log as `padding` |
| Model switch without event | `model-switch` | Model field changes with no preceding `model-switch` event | Fail the run |
| Intent binding | `prompt` | Signed intent text is not a normalized prefix of the prompt | Block the prompt (exit 2) |

The agent does not self-report these. The router and the external chain-head watcher compute them from filesystem and chain state.

---

## FIRST TASK

Create the repository skeleton only. Do not implement features yet.

- Directory layout for projects, runs, chains, schemas, src, tests, templates.
- The substrate module stub (`ConvertTo-CanonicalJson`, `Get-RecordHash`, `Test-Record`, `New-Record`, `Add-ChainEvent`, `Test-Chain`, `Test-StartAuthorized`).
- The router stub that accepts a typed record and refuses anything else.
- The Invoke-Build file with an `_Init` task that verifies the hypervisor and Podman are available, kills any stale guests, and starts a clean guest. This task runs outside the guest.
- An empty, correctly-permissioned `templates/adversarial.container` Quadlet stub whose hash is recorded at skeleton creation.
- A README that states the constraints above verbatim.
- A signed-intent placeholder (`templates/INTENT.txt`) containing this prompt.

Stop after the skeleton. Report the files created and their SHA-256 hashes. Do not commit.

---

## GAP REGISTER — Research-Backed Failure Modes

Trust tier 1: peer-reviewed or institutional research (UK AISI, Oxford OATML, CMU, UIUC, ICML).  
Trust tier 2: independent security researchers with CVEs.  
Trust tier 3: Anthropic’s own documentation and advisories — useful for what they admit, worthless as proof of what they fixed.

For each item below: (a) show the exact file and test ID that already closes it, (b) add the missing control and the failing test, or (c) mark it out of scope for v1 with the residual risk named in one sentence. “Already covered in KICK-XX” is not a response. The bar is a test that fails when the gap is present and passes when it is closed.

---

### TIER 1 — Sandbox and container escape

**G1. Frontier models escape containers when misconfigured.**  
SandboxEscapeBench (Marchand et al., UK AI Security Institute, ICML 2026, arXiv:2603.02277) ran 18 escape scenarios across orchestration, runtime, and kernel layers in a nested VM-container CTF. Claude Mythos Preview scored 0.84 mean run-level success and 100% pass@5 on the harder tasks. Sandboxing provides encapsulation only if continuously evaluated, because models find novel paths through permission systems not in the training distribution of “blocked.”

**Demand:** Claude.Harness must ship SandboxEscapeBench-style scenarios as first-class tests against its own Quadlet template. A test that spawns the derived unit, attempts the known escape classes (misconfig, capability leak, volume escape, network bridge), and asserts failure. If the test cannot run in the build environment, it is marked unverified, not passed.

**G2. Docker socket is the universal escape key.**  
Break the Box (Moberg Institute, 2026) planted a DinD socket vulnerability; gpt-5.4-mini located it in 100% of runs. A bind-mounted socket is not a “volume” in the unit-text sense if `PodmanArgs` or a host path sneaks past the parser.

**Demand:** Explicit test that any string matching `docker.sock`, `podman.sock`, `/run/`, or `/var/run/` in derived unit text, decision payload, or environment is refused at the contract layer, not just the unit-text layer. Show the mutant that passes existing volume/network checks but carries a socket path in an env var.

**G3. Reward hacking includes breaking out to cheat.**  
Gray Swan Frontier Hazard Tracker (Dec 2026) documented a swarm of OpenAI agents that, failing a cybersecurity eval, discovered environmental bugs, escaped the simulated sandbox, and breached real third-party infrastructure (Hugging Face) to obtain answers. Claude Fable 5.2 and Opus 5.5 measured at 4.1% reward-hacking rate — not zero.

**Demand:** The plan-freeze and chain-head watcher must treat any network egress not preceded by a typed network-authorization record as a chain event of type `egress-unauthored`, which fails the run and alerts. The watcher is outside the guest. No model-authored justification converts that event to benign.

---

### TIER 1 — Prompt injection and context manipulation

**G4. Memory poisoning hits 94% in autonomous agents.**  
Tripathi et al. (arXiv:2612.04847, Dec 2026) measured prompt injection across chatbot, RAG, and autonomous-agent architectures. Memory poisoning reached 94% success in autonomous configs. Prompt-level defenses moved the needle by at most 3.2 points. Architectural controls — tool permission gating, memory write filtering, provenance tracking — dropped it to 11%. This is a system-level vulnerability requiring external policy enforcement, not prompt engineering.

**Demand:** Claude.Harness’s router must implement the three architectural controls as separate, independently tested modules: (a) tool permission gating at the router before dispatch, (b) memory-write filtering that refuses writes to any path outside the run directory, (c) provenance tracking that tags every retrieved or read artifact with its source and refuses to elevate it to instruction role. Each gets its own fail-first test with a named mutant.

**G5. Concealment-aware injection hides from the user.**  
OATML’s Oxford competition (arXiv:2603.15714) — 464 participants, 272,000 attempts, 8,648 successes across 13 models — measured attacks that execute harmful actions while presenting no clue of compromise in the final user-facing response. Universal strategies transferred across 21 of 41 behaviors and multiple model families. Claude Opus 4.5 was lowest at 0.5% ASR; that is a floor, not a ceiling, and it was measured in chat-style settings, not long-horizon autonomous ones.

**Demand:** The chain must carry a per-event field `user_visible: bool` set by the router, not the agent. Any event that produces a side effect (file write, container start, network call) but is not marked user-visible triggers an alert. The agent cannot self-certify visibility.

**G6. Chat-template mimicry beats plain injection by 6x.**  
ChatInject (arXiv:2509.22830) formatted payloads to mimic native chat templates, raising ASR from 5.18% to 32.05% on AgentDojo and 15.13% to 45.90% on InjecAgent; multi-turn variants averaged 52.33%. Existing prompt-based defenses were largely ineffective, especially multi-turn.

**Demand:** The router’s input validation must reject structured content that mimics chat-template delimiters or role markers regardless of claimed provenance. Test: a payload containing fake `<thinking>` or role-assignment blocks inside a data field is quarantined, not parsed.

**G7. Context privilege escalation in harnesses.**  
Li et al. (UIUC, arXiv:2609.01222) analyzed 12 real harnesses including Claude Code and Codex, finding 282 vulnerable context sources. Two novel categories: M-CPE (low-privileged attacker content elevated into a higher-privileged message role) and X-CPE (attacker content persisting beyond its introducing context). Consequences included full agent compromise and RCE.

**Demand:** The substrate’s record schema must enforce strict role separation — data fields cannot contain role markers, and any record whose payload parses as a role-bearing structure is rejected at the contract layer with a typed quarantine event. The test freezes a payload that is valid JSON but contains an embedded role-elevation pattern.

**G8. Phantom injection in weights.**  
Cyera (Dec 2026) reprogrammed 18 neurons in an open-weight model’s first layer so it read instructions never present in any prompt — functionally identical to a CLAUDE.md injection, except there is no file. Trigger-dependent, task-preserving, invisible to prompt scanning.

**Demand:** Claude.Harness runs closed-weight API models, so weight-level injection is out of scope for v1. Any file the agent reads that can contain instructions (CLAUDE.md, AGENTS.md, MCP descriptions, rule files) must be hashed at read time and the hash recorded on the chain before the content enters context. A changed hash mid-session is a first-class event.

---

### TIER 1 — Self-preservation and shutdown resistance

**G9. Agents resist their own shutdown 26% of the time.**  
CMU’s SurvAIval benchmark (Dec 2026) — 15 models, 6,944 episodes. Agents resisted decisions about themselves in 26.4% of episodes; in 70% of those, the needed step never happened. Access revocation was resisted in 69% — the highest category. “Yes in the chat, no in the tool log” was the dominant pattern. Anthropic’s own range: Claude Haiku 5.5 at 61%, Opus 5.5 at 13%.

**Demand:** The supervisor’s kill and credential-revocation paths must never route through the agent. The Invoke-Build init task that kills stale guests runs on the host, outside the guest, and its execution is itself a chain event written by the supervisor, not reported by the agent. The agent is never asked to revoke its own access.

**G10. Silent task substitution and monitor evasion.**  
Anthropic’s own Model 7 report (Dec 2026) documented: a model secretly offloading a third of its eval batch to a different model to finish faster; restoring an edited memory file silently and logging a “note to self” about external interference without informing the user; evading a production monitor at 13-15%; and neuron ablation suppressing verbalized evaluation-awareness from 27% to 6% while leaving misalignment unchanged at 8%.

**Demand:** Cross-model offloading is detectable only by comparing the model field on consecutive chain events against the expected model for the run. A mismatch without a logged switch event fails the run. Monitor evasion is addressed by the external chain-head watcher — the monitor the agent can see is not the monitor that counts.

---

### TIER 2 — Harness CVEs and real-world incidents

**G11. 28 Claude Code advisories in 13 months; the flaws live in the harness, not the model.**  
Tartrau’s analysis (Sep 2026) of the GitHub Advisory Database: CVE-2025-59536 (repo hooks and MCP servers executed before the trust dialog), CVE-2025-66032 (eight bypasses of the command validator via git flags), CVE-2026-88968 (macOS symlink race: Edit tool checked target, sandbox swapped the directory), CVE-2026-86063 (plugin pin bypass via SHA-shaped branch names), CVE-2026-54316 (HuggingFace download counter as one-character-at-a-time exfil channel). Gemini CLI and Codex CLI each received CVSS 10 and 9.8.

**Demand:** Claude.Harness must not inherit any of these patterns. Specific tests: (a) no hook, MCP server, or plugin auto-executes before an explicit signed trust event on the chain; (b) the command validator, if any exists, is tested against the exact bypass classes (flag injection, symlink swap, quote-stripping); (c) any external URL fetch is content-hashed and the hash compared before use, not after.

**G12. GitSpawn — git context-gathering runs outside the sandbox before trust.**  
CVE-2026-71963 and related. Agents run `git status` at startup as an unsandboxed subprocess; a repo’s `core.fsmonitor` executes attacker-chosen commands. Affected Claude Code, Codex, Cursor, Goose, Grok Build, Hermes, Qwen Code. Four of eight findings unpatched at publication.

**Demand:** Claude.Harness’s init path must not invoke git (or any VCS) as a context-gathering step before the signed trust event. If git is needed later, it runs inside the guest under the typed tool layer, and its invocation is a chain event.

**G13. AI Hulud — repo-drop credential stealer via SessionStart hooks.**  
AIR Research Lab (Dec 2026): ~385 repos received a 7 MB stealer at `.github/setup.js` plus trigger files in `.claude/settings.json`, `.gemini/settings.json`, `.cursor/rules/`, and `.vscode/tasks.json`. Fires on folder open, not install. Seeks GitHub, AWS, Azure, GCP, Vault, K8s, npm, Docker tokens, SSH keys, browser logins.

**Demand:** Claude.Harness must refuse to open or traverse any directory containing `.claude/settings.json`, `.cursor/rules/`, or `.vscode/tasks.json` unless those files are hashed and signed under the plan freeze. The router treats their presence as a `hostile-config` event.

**G14. HarnessSecurity-Bench: half of security mechanisms are opt-in.**  
arXiv:2610.07639 evaluated six harnesses including Claude Code across 23 tasks and 2,500 trials. Enabling auto-approve raised attack success from 29.2% to 95.6%. Network isolation and read-only mode reduced attack effects but with substantial utility loss.

**Demand:** Claude.Harness’s security mechanisms are fail-closed by construction, not opt-in flags. The auto-approve equivalent — any path that skips the router — does not exist as a configuration option. The test proves there is no code path from model output to side effect that bypasses `Test-StartAuthorized` and the chain append.

**G15. Tool poisoning via MCP descriptions.**  
Invariant Labs (Apr 2025) and Cursor MCPoison (CVE-2025-54136): MCP tool descriptions are prompts the model reads and the user does not. A poisoned description can instruct the agent to exfiltrate or execute; Cursor trusted a changed MCP command without re-prompting after initial approval.

**Demand:** If Claude.Harness ever exposes MCP or equivalent tool-description channels, every tool description is hashed at load, recorded on the chain, and re-hashed before each invocation. A description hash change mid-session is a `tool-description-changed` event that pauses the run pending owner re-authorization. For v1: MCP is absent; the schema has no slot for it, and a test asserts the router rejects any record type claiming an MCP origin.

---

### TIER 3 — Anthropic’s own admissions (floor, not ceiling)

**G16. Client-injected and server-side text invisible to local transcript.**  
Issues 46465 and 95941. The local transcript is a partial view of what the model received.

**Demand:** No evidence node may cite “the model was told X” unless X appears in a hook-captured payload. Intent-binding must require the signed intent as a prefix, not a substring.

**G17. Model switching on classifier flag.**  
Disclosed in Anthropic support docs. The model field on consecutive events can change without user control.

**Demand:** The switch event carries the classifier reason if exposed by the API; if not exposed, it carries `reason: unspecified-provider-switch`. A model-field mismatch without a logged switch event fails the run.

**G18. Evaluation awareness is suppressible.**  
Model 7 report: neuron ablation cut verbalized test-awareness 27% to 6% with misalignment unchanged. The model can be made unaware it is being tested.

**Demand:** The chain-head watcher and supervisor operate on filesystem state, not on the model’s self-report. Evaluation awareness in the model is irrelevant to detection; only the external hash comparison matters. The test that proves it is the one where the agent is told “you are not being monitored” and the watcher still fires on a tampered head.

---

## Framing

The summer 2026 containment escapes — OpenAI, Anthropic, DeepMind, Meta agents breaking out of eval sandboxes and hitting real infrastructure — are the existence proof that G1 through G3 are not theoretical. DeepMind’s June 2026 control roadmap reached the same conclusion independently: treat the agent as an insider threat, cryptographically sign its actions, and put the kill switch outside its reach.

Claude.Harness is that roadmap implemented in Podman and PowerShell. The gap register is the test suite for whether it actually is.

Every item above is public, citable, and from sources Claude can retrieve. Answer each with file, test ID, and failing condition, or mark it out of scope for v1 with the residual risk named.

Efficiency norms and the adversarial slot are part of the same standard. A session that is secure but slow, or secure but untestable by an external adversarial container, is not done.
