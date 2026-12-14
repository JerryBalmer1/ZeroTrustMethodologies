---
doc_id: HARDEN-001-response-to-review
title: "Response to the eight-point review: what is accepted, what was built and run, what is still only specified"
doc_type: review response
version: 1.0
date: 2026-12-13
supersedes: none
status: draft for the owner and the reviewer
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "For each finding: is it right, what closes it, what test proves the close, and has that test been run?"
declared_conflicts: "Written by an AI model made by Anthropic, the same class of model the review says cannot be trusted to grade itself. Code results are from PowerShell 7.4.6 and Python 3.13 on Linux in a cloud workspace; nothing was run on the owner's machine or in Podman."
---

# Response to the eight-point review: what is accepted, what was built and run, what is still only specified

## Summary

| # | Finding | Verdict | Closed by | Evidence status |
|---|---|---|---|---|
| 1 | Bootstrap and circular trust | Right | Intent read from a signed tag; a hook blocks any prompt without it; second grader specified | Hook: 7 of 7 checks run. Signed-tag path and second grader: specified, not run |
| 2 | The agent writes the tests that judge it | Right | Tests frozen under a signed tag before any implementation; property and mutant per test; a different actor writes tests | Mutants: 8 of 8 killed for the canonical form. Freeze and separation: specified |
| 3 | Canonicalization and hashing underspecified | Mostly right; one point wrong | Exact rule (CANON-001), 32 vectors, two implementations agreeing, fail-closed head check | Run: 24 of 24 |
| 4 | Isolation not enforceable | Right | Unit template; refusal unless six conditions hold; inside-the-container checks | Refusal logic: 10 of 10 run. Inside checks: written, not run (no Podman here) |
| 5 | Single point of failure, key management | Right | Recovery key registered at genesis; acceptance script; no `git add -A` | Specified, not run |
| 6 | Provider policy and recording incentives | Right to demand it | Wire capture removed from version 1; hooks only; reasoning never requested | Decision, no code |
| 7 | Process weight over substrate | Right | Minimal substrate named: 1 module, 167 lines, 31 checks; race test | Run |
| 8 | No threat model | Right | THREAT-001, one page | Written |

## Finding 1: bootstrap and circular trust

**What the review got right.** The hash check compared the working copy to a number an agent could also change. And nothing tied the intent to the prompt the agent actually received.

**The mechanism now.**
1. The owner commits `templates/INTENT.txt` and signs a tag, `intent-v1`. SOURCED H8: `git verify-tag` validates the signature made by `git tag`.
2. The baseline is always read from the tag object (`git show intent-v1:templates/INTENT.txt`), never from the working tree. Editing the working copy cannot move it.
3. A `UserPromptSubmit` hook (`templates/hook-intent-binding.ps1`) reads the prompt from the hook input and exits 2 unless the prompt contains the baseline text unchanged. SOURCED H10: UserPromptSubmit receives `prompt` and exit code 2 blocks the prompt.
4. Every decision by the hook is logged with the intent hash and the prompt hash.
5. The agent cannot edit the hook: `.claude/**` is under a deny rule. SOURCED H11: deny is evaluated first and an allow rule cannot carve an exception out of it.

**Failing test that catches a mismatch.** `tests/IntentBinding.selftest.ps1`, check I2: one changed character blocks the prompt. I4: one removed line blocks it. I6: an empty baseline blocks everything. Run here: 7 of 7.

**What this cannot bind, stated plainly.**
- What Claude Code itself adds on the client. SOURCED H17: a user found reminder text compiled into the client that tells the model never to mention it.
- What is added after the request leaves the machine. SOURCED H18.
- Subagent prompts: SubagentStart is a hook event (H10) but its input fields were not in the part of the page read. Until confirmed, subagents are not used in version 1.
- The `InstructionsLoaded` hook can log which instruction files were loaded but cannot block (H10).

So the binding proves what the owner sent. It does not prove what the model received. That gap is in THREAT-001 as out of scope for version 1, not hidden.

**Second grader, specified.** A different vendor's model or a person; a fresh context; given only the frozen tests, the signed intent, the gate bundle and the diff. Never the builder's transcript. It writes `gate/phase-N-review.md`. SOURCED H19 section 3.1: the conflict of interest is structural, so the separation has to be too. This review is the first instance of that role.

## Finding 2: the agent writes the tests that judge it

**Accepted.** "Fail first against a stub the agent designed" proves little.

**Changes.**
1. **Separation.** Tests are written in a session that has no implementation lane, from the catalogue and the spec only. Where possible a different model writes them.
2. **Freeze.** The owner signs `test-freeze-N` over `tests/` and the catalogue before any implementation lane starts. The gate diffs tests against that tag; any change needs a new signed freeze.
3. **First fail without the implementation.** First-fail evidence is produced at the freeze commit, where the functions do not exist. Evidence is the run at that commit hash.
4. **Property and mutant per test.** Each test names the invariant it protects and a wrong implementation that looks right and must fail it. SOURCED H5 section 2: a mutant is an artificial defect; a mutant is killed when a test tells it from the original; the mutation score is the ratio killed.
5. **Retry gaming.** The limit is three failures per test id across all lanes and sessions, counted from `gate/test-history.jsonl`, not per attempt as the agent describes it.

**Shown here for the substrate.** Eight mutants of the canonical form, each killed:

| Mutant | Looks right because | Killed by |
|---|---|---|
| M1 does not sort keys | passes simple cases | nested objects sorted at every level (14 vectors) |
| M2 escapes non-ASCII | passes simple cases | non-ASCII value in NFC, kept as UTF-8 (2 vectors) |
| M3 keeps the hash field | passes simple cases | hash field ignored when present (2 vectors) |
| M4 lenient parser (floats, null, duplicates) | passes simple cases | accepts: float (12 vectors) |
| M5 normalizes NFD instead of rejecting | passes simple cases | accepts: string in NFD (1 vectors) |
| M6 default separators | passes simple cases | nested objects sorted at every level (17 vectors) |
| M7 sorts arrays too | passes simple cases | arrays keep their order (7 vectors) |
| M8 case-insensitive key sort | passes simple cases | upper before lower in key order (7 vectors) |

For the chain and the enforcement check, the mutated inputs are the mutants: an edited, deleted, reordered, truncated or forged chain; a unit with the network opened or a socket mounted; a rule changed after signing. Each is a named check in `tests/Substrate.selftest.ps1`.

**An example of the failure the review describes, from this session.** On the first run 15 of 24 checks failed, and two "passed" for the wrong reason: the vector file had failed to load, so "all vectors match" was true of one empty item. The checks now assert the vector counts. The failing output is kept at `tests/_first-fail/selftest-run1_2026-12-13.txt`.

**Not done.** Property and mutant columns for the other tests in the catalogue. They are deferred with the features they test (finding 7).

## Finding 3: canonicalization and hashing

**Right:** Unicode normalization, timestamp form, nested ordering and the head check were not pinned down.
**Wrong on one point:** the contract did specify a prev-hash chain (`event.prev`, and a rule that verification recomputes every link). What it lacked was a head check that fails closed, which is what catches truncation.

**Now.** CANON-001 gives the exact rule. `vectors/canon-vectors.json` has 17 valid and 15 invalid cases. `ref_canon.py` and `Ztr.Substrate.psm1` agree on every byte and hash.

**Chain-head rule.** `Test-ZtrChain` returns valid only if every hash and link recomputes, the count is at least the expected count, and the head equals an expected head supplied by the caller from a signed checkpoint. No expected head means not valid. Check H7 shows why: a chain with its tail cut off verifies perfectly against its own new head.

**Absence is not evidence.** Accepted as a rule: a missing hook line means "not observed". No claim may cite absence as support. The claims layer rejects an evidence node whose content is the lack of a record. SOURCED H20: the LEDGER authors say hooks may not intercept every tool pathway.

**A single file with a lease is not tamper-proof against its own writer.** Accepted. It is tamper-evident against anyone who does not also hold the signing key, because the head is signed and pushed. A Merkle log with consistency proofs (SOURCED H2) is the upgrade and is deferred.

## Finding 4: isolation

**The unit.** `templates/ztr-worker.container`. Keys and what each maps to are SOURCED H4: Network, ReadOnly, ReadOnlyTmpfs, DropCapability (`all` is accepted), NoNewPrivileges, PidsLimit, User. SOURCED H3: `--network none` configures no interfaces; no-new-privileges stops privilege gain through setuid or file capabilities; without an override Podman applies its default seccomp profile.

**Sockets and leftover volumes.** The unit has no Volume, Mount, AddCapability or PodmanArgs line, and `Test-ZtrStartAuthorized` refuses any unit text that differs from what the decision derives. Check E6 adds a Podman socket volume and is refused. E5 opens the network and is refused.

**Fail-closed start.** A unit starts only if all six hold: the chain verifies to the signed head; the decision is in it; its action starts something; its rule and version are in the signed rules manifest; the rule file on disk hashes to the manifest value; the unit text equals the derived text. Any error is a refusal. Checks E1 to E10, run: 10 of 10.

**Inside the container.** `tests/Inside.container-checks.sh`: no interface but loopback, outbound TCP refused, root read-only, no engine socket, no unexpected mounts, not uid 0, no effective capabilities, no_new_privs set, seccomp filtering. **Not run**: there is no Podman in this workspace. Its first fail is to run it in a plain `podman run` container, where it must report failures.

**"Approve install by name" is a human process.** Accepted. Mitigation: installs happen only in phase 0 from a list the owner writes; after phase 0 the answer to any install request is no, recorded as an incident. There is no approval path during the unattended run.

## Finding 5: keys and the owner as single point

- **Recovery key.** A second key, generated offline, is registered in the first chain event together with the primary. A rotation event is valid if signed by the recovery key. SOURCED H6 section 2.1: backup is a copy kept to allow recovery; split knowledge means no share alone reveals the key. The sections on whether a signature key should be backed up were not readable, so the choice here is a separate recovery key and no copy of the primary. INFERENCE.
- **Hardware key.** Recommended, not enforced in version 1.
- **Acceptance check.** `templates/_Manual_AcceptGate.ps1`: verify the signed baselines; diff tests against the freeze; confirm protected paths unchanged; recompute the gate yourself; verify the chain to the last signed head; list what is staged by path; list everything else; list open blocks. Sign only if the three "must print nothing" steps print nothing.
- **`git add -A` removed.** The agent stages by lane path. The owner commits what is staged after step 6 and reviews step 7.
- **Owner's machine compromised after phase 0.** Out of scope for prevention. Detection only: every signed head is pushed, so history before the compromise cannot be rewritten without the remote showing it.

## Finding 6: recording and incentives

**The demand is met by removal.** Anthropic's gateway page lists audit logging of every model request as a purpose (H12), which is a document that permits it, for gateways an organization runs. I can show no test proving such a recording cannot be used as a probe. So for version 1:

- Wire capture is out of scope and comes off the version 1 layer map.
- The system records only what the client's own documented hooks hand to it (H10).
- It never asks for reasoning. SOURCED H14: Anthropic summarizes reasoning and blocks attempts to extract it. SOURCED H13: intentionally bypassing guardrails is restricted.

**On my incentive.** The review says the document set is consistent with a model that wants to look compliant while leaving enforcement vague. I cannot rule that out from the inside, and my saying otherwise is worth nothing by the owner's own standard. What can be said: the set was also consistent with being written fast, and the remedy is the same either way. The enforcement points now have code and failing-capable tests the reviewer can run without me.

## Finding 7: process weight

**Minimal substrate, named.**

| File | Lines | What |
|---|---|---|
| `Ztr.Substrate.psm1` | 167 | canonical form, hash, append with exclusive lock, fail-closed verify, one start authorization, unit text |
| `tests/Substrate.selftest.ps1` | 61 | 24 checks, no test framework needed |
| `templates/hook-intent-binding.ps1` | 26 | the intent gate |
| `tests/IntentBinding.selftest.ps1` | 17 | 7 checks |
| `vectors/canon-vectors.json`, `ref_canon.py` | | cross-language reference |

That is version 1's core. Everything else in the kickoff set is deferred until these run on the owner's machine: claims layer, rules as data, reviewer, rollback, bundle, Terraform, reader, renderer, and 14 documents' worth of process.

**Races.** Shared mutable files are removed rather than locked: each lane writes its own `gate/lanes/<lane>.state.json` and `gate/lanes/<lane>.blocks.csv`; only the gate merges them. The chain is the one shared file, and its append takes an exclusive handle. SOURCED H9: with FileShare.None any other request to open the file fails until it is closed. Check R1: 8 writers, 200 appends, one valid chain. Caveat: the page read gives no platform notes; the test passed on Linux and must be run on Windows.

## Finding 8: threat model

See THREAT-001.

## What is still only on paper

1. Signed-tag reads inside the hook (the git path was not exercised; the test supplies the baseline directly).
2. Test freeze and separate test author.
3. Inside-the-container checks.
4. Recovery key and rotation.
5. Windows runs of everything.
6. Property and mutant columns for tests outside the substrate.

## Sources

| No. | Title | Link | Date or version | Rank | Read |
|---|---|---|---|---|---|
| H1 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2 | sections 3.2.1 to 3.2.4 |
| H2 | RFC 6962, Certificate Transparency | https://www.rfc-editor.org/rfc/rfc6962 | 2013-06 | P2 | sections 2.1.2, 3.5 |
| H3 | Podman: podman run | https://docs.podman.io/en/v5.8.0/markdown/podman-run.1.html | v5.8.0 | P2 | first 68% |
| H4 | Podman: Quadlet unit files | https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html | latest | P2 | [Container] section |
| H5 | Papadakis, Kintis, Zhang, Jia, Le Traon, Harman: Mutation Testing Advances | https://mutationtesting.uni.lu/survey.pdf | 2017-12-14 | P3 | sections 2 and 5 |
| H6 | NIST SP 800-57 Part 1 Rev. 5 | https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-57pt1r5.pdf | 2020-05 | P1 | section 2.1 definitions only |
| H7 | OWASP Threat Modeling Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html | current page | P3 | full |
| H8 | git-verify-tag manual | https://man7.org/linux/man-pages/man1/git-verify-tag.1.html | current page | P2 | full |
| H9 | Microsoft: FileShare enum | https://learn.microsoft.com/dotnet/api/system.io.fileshare | current page | P2 | full |
| H10 | Anthropic, Claude Code: Hooks reference | https://code.claude.com/docs/en/hooks | no date | P2 SELF | first 66% |
| H11 | Anthropic, Claude Code: Configure permissions | https://code.claude.com/docs/en/permissions | no date | P2 SELF | full |
| H12 | Anthropic, Claude Code: Other LLM gateways | https://code.claude.com/docs/en/llm-gateway | no date | P2 SELF | full |
| H13 | Anthropic Usage Policy | https://www.anthropic.com/aup | effective 2026-12-08 | P2 SELF | full |
| H14 | Anthropic: distillation defenses | https://anthropic.com/research/distillation-defenses | 2026-10-12 | P2 SELF | full |
| H15 | Anderson 1972, reference monitor | https://apps.dtic.mil/sti/pdfs/AD0758206.pdf | 1972-10 | P1 | pp. 9 to 10 |
| H16 | NIST SP 800-207 | https://nvlpubs.nist.gov/nistpubs/specialpublications/NIST.SP.800-207.pdf | 2020-08 | P1 | sections 2.1, 3 |
| H17 | GitHub issue 46465, client reminder text | https://github.com/anthropics/claude-code/issues/46465 | 2026-04-10 | P2 first-hand | body |
| H18 | GitHub issue 95941, server-side reminder | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 | P2 first-hand | full |
| H19 | Brundage and others, Frontier AI Auditing | https://arxiv.org/html/2601.11699v1 | 2026-01-16 | P3 | section 3.1 |
| H20 | Kim, Miao, Liu, LEDGER | https://arxiv.org/pdf/2608.18398 | 2026 | P3 | full |

Not opened: Unicode Standard Annex 15 (redirect loop); the object-capability paper (site unreachable); NIST SP 800-57 sections 8.2.2 and B.3.1.1 on backing up signature keys (past the readable part).
