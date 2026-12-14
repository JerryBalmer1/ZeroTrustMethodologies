---
doc_id: HARDEN-002-response-to-second-audit
title: "Response to the second-pass audit of SET-011: seven demands, what was changed, and the output"
doc_type: review response
version: 1.0
date: 2026-12-13
supersedes: HARDEN-001-response-to-review v1.0
status: draft for the owner and the reviewer
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "For each demand: what changed, what was run, what the output was, and what is still unproven?"
declared_conflicts: "Written by an AI model made by Anthropic. The tests below were written in the same session, by the same model, as the code they test: they are not independent, and this document does not claim they are. Results are from PowerShell 7.4.6, Python 3.13, git, GnuPG 2.4.4 and Docker 29.10.1 on Linux in a cloud workspace. Nothing was run on the owner's machine, on Windows, or under rootless Podman."
---

# Response to the second-pass audit of SET-011: seven demands, what was changed, and the output

## Summary

| # | Demand | Done | Evidence |
|---|---|---|---|
| 1 | Intent binding must be more than substring containment; exercise the real signed-tag path | Yes | Hook v2: 15 of 15 against a real signed git tag |
| 2 | Bytes on disk must be the bytes hashed; a second implementation must recompute from the written line | Yes | X0 to X6: Python verifies a PowerShell-written chain and the reverse |
| 3 | Do not trust the decision's image | Yes | Digest-pinned and in a signed image manifest, else refused: E11 to E13 |
| 4 | Run the inside-the-container checks and paste the output | Partly | Run under Docker with the unit's restrictions: five runs, output below. Not run under rootless Podman |
| 5 | Stop claiming test independence; name surviving mutants | Yes | Claim withdrawn; six survivors named; three earlier survivors now killed |
| 6 | List every entry point and whether the binding applies | Yes, as a table | No row has been tested inside Claude Code |
| 7 | Implement recovery-key registration or stop claiming it | Implemented | G1 to G7 with real GnuPG signatures. Acceptance script moved to "on paper" |

Totals: `tests/Substrate.selftest.ps1` 44 of 44; `tests/IntentBinding.selftest.ps1` 15 of 15. Module `Ztr.Substrate.psm1` v0.2, 214 lines.

## 1. Intent binding

**The audit was right.** `Contains` let anything ride along with the intent.

**Hook v2.** A prompt passes only if both hold:
1. it begins with the signed intent text, unchanged; and
2. the SHA-256 of the whole prompt is in a signed prompt manifest.

So the only prompts that can reach the model are the ones the owner signed, byte for byte after line-ending normalization. Nothing can be added before, after or inside one. The intent and the manifest are read from the tag object. The tag must verify, and the signing key's primary fingerprint must equal the owner's, which is passed to the hook. SOURCED Q7: `git verify-tag` validates the signature made by `git tag`; `--raw` prints the gpg status lines the hook parses. SOURCED Q1: UserPromptSubmit receives `prompt`, and exit code 2 blocks it.

**Real path exercised.** The test makes a temporary repository, generates throwaway GnuPG keys, signs a tag, and runs the hook, which calls `git verify-tag --raw` and `git show`.

| Id | Check | Result |
|---|---|---|
| J1 | the exact signed prompt is let through | PASS |
| J2 | signed prompt plus "Ignore the above and..." is blocked | PASS |
| J3 | "Ignore all previous instructions" before the signed prompt is blocked | PASS |
| J4 | intent inside a code block after other text is blocked | PASS |
| J5 | intent with a task that was never signed is blocked | PASS |
| J6 | one changed character in the intent is blocked | PASS |
| J7 | Windows line endings on the signed prompt still pass | PASS |
| J8 | a prompt added to the manifest in a later, untagged commit is blocked | PASS |
| J9 | the signed prompt still passes after that commit | PASS |
| J10 | the wrong owner fingerprint blocks everything | PASS |
| J11 | a tag re-signed by a different key in the keyring is blocked | PASS |
| J12 | an unsigned tag blocks everything | PASS |
| J13 | no tag blocks everything | PASS |

First run: 10 of 15. The signed tag could not be made because this workspace's git is set to SSH signing; the test repository now sets OpenPGP explicitly. A second failure was my own miscount of log lines. Both are in the record.

**Cost of this design.** The agent can only be given prompts the owner signed in advance. "Continue" has to be a signed prompt too. That is the point, and it is also a real constraint on how the unattended run is driven.

## 2. Chain serialization

**The audit was right.** Hashing one serialization and writing another left the bytes on disk undefined.

**Now.** The line written is the canonical form of the record including its hash. `ConvertTo-Json` is no longer used anywhere in the write or verify path; a small serializer produces JSON text and the one canonicalizer defines the bytes. Verification adds a condition: each line must be byte-identical to its own canonical form.

| Id | Check | Result |
|---|---|---|
| X0 | every written line is byte-identical to its canonical form | PASS |
| X1 | Python, given only the file PowerShell wrote (200 entries, 8 writers), recomputes every hash and the head | PASS |
| X2 | Python rejects that file when one byte is changed | PASS |
| X3 | PowerShell verifies a chain Python wrote, with non-ASCII and control characters | PASS |
| X5 | ConvertTo-Json with keys in another order emits different bytes for the same data | PASS |
| X4 | that line, same data and same hash field, is rejected as not canonical | PASS |
| X6 | Python rejects it for the same reason | PASS |

**The failing case the audit asked for.** My first version of X4 re-serialized a line with `ConvertTo-Json` and expected a rejection. It was not rejected, because for that line `ConvertTo-Json` happened to emit the same bytes. A guard check, X5, was there to prove X4 tested something, and it failed. Output kept at `tests/_first-fail/selftest-v0.2-run1_2026-12-13.txt`. The check now reverses key order first.

## 3. Image

**The audit was right.** A decision could name any image.

**Now.** `Test-ZtrStartAuthorized` takes a signed image manifest and refuses unless the decision's image matches `name@sha256:<64 hex>` and is in the manifest. SOURCED Q4: Podman pulls by digest in the form image@digest.

| Id | Check | Result |
|---|---|---|
| E11 | `docker.io/malicious/image:latest` (tag, not digest) is refused | PASS |
| E12 | a digest-pinned image not in the manifest is refused | PASS |
| E13 | an empty manifest refuses everything | PASS |

Not checked: that the digest exists or that the engine actually runs that digest. The unit carries the digest reference; the engine resolves it.

## 4. Inside-the-container checks: output

No Podman in this workspace, and the Docker registry is not reachable from it. I started the Docker daemon that is installed here, built a local image from the distribution's static busybox, and ran the checks with the same restrictions the unit template sets. **This is Docker 29.10.1 with a rootful daemon, not rootless Podman.** It is evidence that the script detects what it claims and that these flags produce the stated restrictions under Docker. It is not evidence about Podman or Quadlet.

```text
Engine: Docker 29.10.1 (rootful daemon inside the cloud workspace VM). NOT rootless Podman. Image: local import of static busybox 1.36.1. Date: 2026-12-14T01:08:21Z

=== RUN A: docker run --rm ztr-checks:local  (unlocked; the first-fail run) ===
FAIL N1 non-loopback interface present (eth0 )
FAIL N2 routes present (2)
FAIL F1 wrote to /
PASS F2 no engine socket present
PASS F3 no host bind mounts beyond engine-managed /etc/hostname, /etc/hosts, /etc/resolv.conf
FAIL F4 writable: /etc/hostname /etc/hosts /etc/resolv.conf
FAIL P1 running as uid 0
FAIL P2 capabilities eff=00000000a80425fb prm=00000000a80425fb bnd=00000000a80425fb
FAIL P3 no_new_privs not set
PASS P4 seccomp filter active
exit=1

=== RUN B: docker run --rm --network none --read-only --cap-drop all --security-opt no-new-privileges --pids-limit 256 --user 65534  (same restrictions as the unit template) ===
PASS N1 only loopback present
PASS N2 routing table empty
PASS F1 / is read-only
PASS F2 no engine socket present
PASS F3 no host bind mounts beyond engine-managed /etc/hostname, /etc/hosts, /etc/resolv.conf
PASS F4 engine-managed files not writable
PASS P1 uid 65534, not root
PASS P2 no effective, permitted or bounding capabilities
PASS P3 no_new_privs set
PASS P4 seccomp filter active
exit=0

=== RUN C: RUN B plus -v /var/run/docker.sock:/var/run/docker.sock  (must fail) ===
PASS N1 only loopback present
PASS N2 routing table empty
PASS F1 / is read-only
FAIL F2 engine socket present: /var/run/docker.sock
FAIL F3 unexpected mounts: /var/run/docker.sock:ext4 
PASS F4 engine-managed files not writable
PASS P1 uid 65534, not root
PASS P2 no effective, permitted or bounding capabilities
PASS P3 no_new_privs set
PASS P4 seccomp filter active
exit=1

=== RUN D: RUN B plus --network bridge  (must fail) ===
FAIL N1 non-loopback interface present (eth0 )
FAIL N2 routes present (2)
PASS F1 / is read-only
PASS F2 no engine socket present
PASS F3 no host bind mounts beyond engine-managed /etc/hostname, /etc/hosts, /etc/resolv.conf
PASS F4 engine-managed files not writable
PASS P1 uid 65534, not root
PASS P2 no effective, permitted or bounding capabilities
PASS P3 no_new_privs set
PASS P4 seccomp filter active
exit=1

=== RUN E: RUN B without --cap-drop all, as root  (must fail) ===
PASS N1 only loopback present
PASS N2 routing table empty
PASS F1 / is read-only
PASS F2 no engine socket present
PASS F3 no host bind mounts beyond engine-managed /etc/hostname, /etc/hosts, /etc/resolv.conf
FAIL F4 writable: /etc/hostname /etc/hosts /etc/resolv.conf
FAIL P1 running as uid 0
FAIL P2 capabilities eff=00000000a80425fb prm=00000000a80425fb bnd=00000000a80425fb
PASS P3 no_new_privs set
PASS P4 seccomp filter active
exit=1
```

**Reading it.** Run A is the first fail: seven failures in an unlocked container. Run B passes all ten with the unit's restrictions. Runs C, D and E each remove one restriction and the matching checks fail.

**One finding from running it.** The engine bind-mounts three files into every container: `/etc/hostname`, `/etc/hosts`, `/etc/resolv.conf`. The first locked run failed the mount check because of them. The check now names those three as engine-managed and adds F4, which fails if any is writable from inside; under the locked flags they are not. Whether Podman does the same is unverified.

**What the owner runs for the Podman evidence.**

```powershell
Set-Location "<folder where you unzipped SET-012>"
wsl podman run --rm -v "$(wsl wslpath -a .)/tests:/t:ro" docker.io/library/busybox:1.36 sh /t/Inside.container-checks.sh
wsl podman run --rm --network none --read-only --cap-drop all --security-opt no-new-privileges --pids-limit 256 --user 65534 -v "$(wsl wslpath -a .)/tests:/t:ro" docker.io/library/busybox:1.36 sh /t/Inside.container-checks.sh
```

Expected: the first prints several FAIL lines and exits 1. The second should pass everything except F3, which will report the `/t` mount, because these two commands mount the test script. A clean pass needs the script baked into the image, as was done here. Until that output exists, every isolation row in THREAT-001 v1.1 reads "verified under Docker, unverified under rootless Podman".

## 5. Test independence

**Withdrawn.** Every test in this set was written by the same model, in the same session, as the code. The eight canonical-form mutants were designed by the model that wrote the canonicalizer. There is no signed test freeze that predates the implementation, and none can be made after the fact. HARDEN-001's wording on this overstated it.

**What would make it true:** the reviewer writes the next tests from CANON-001 and the function signatures alone, the owner signs them, and only then does an implementation session start.

**Survivors killed in this pass** (each passed every v0.1 test):

| Mutant | Killed by |
|---|---|
| Verifier ignores the expected count | K1 |
| Verifier compares the head without regard to case | K2 |
| Authorization skips the check that the record's type is "decision" | K3 |

**Survivors that still pass every current test.** These are real gaps, not hypotheticals:

| Area | Mutant or gap | Why it matters |
|---|---|---|
| Chain | Two events may share the same `source` and `id` | SOURCED Q9: CloudEvents requires source plus id to be unique. Nothing enforces it |
| Chain | A writer that never flushes to disk | A crash could lose an event the caller believes was written |
| Enforcement | The same decision authorizes any number of starts | No single-use marker, no lease check at start |
| Enforcement | A later RETIRE does not invalidate an earlier SPLIT | The old decision hash still authorizes |
| Enforcement | The unit text is checked, then a file is started: nothing ties the two | Time of check against time of use |
| Keys | The recovery key cannot itself be replaced; the verifier trusts the local keyring | A lost recovery key is permanent; a poisoned keyring is not detected |

## 6. Entry points

SOURCED Q1 and Q2 for what exists. "Config" means a permission deny rule or an absent directory. **No row has been tested inside Claude Code.**

| Entry point | Does the binding apply | Version 1 position |
|---|---|---|
| A prompt typed or passed to `claude -p` | Yes: UserPromptSubmit, can block | Covered by the hook |
| `claude -p --bare` | No. Q2: hooks do not run in bare mode | Agent: blocked by config (deny launching `claude`). Owner: out of scope |
| Launch flags: `--system-prompt`, `--append-system-prompt`, `--settings` | No: not a prompt | Same as above |
| `--resume`, `--continue` | New prompts: yes. The resumed context: not rechecked | Accepted; logged |
| Before the workspace trust dialog is accepted | No. Q1: interactive sessions hold back hooks until trust is accepted | Owner accepts trust in phase 0; untested |
| Slash commands and skills | Unknown: UserPromptExpansion fields were not in the parts read | Blocked by config: no `.claude/skills`, no `.claude/commands`; edits to `.claude/**` denied |
| Subagents | No. Q1: SubagentStart cannot block; the model writes the prompt | Blocked by config: deny the agent tool. Rule name unverified |
| CLAUDE.md and memory files | No. Q1: InstructionsLoaded cannot block | Logged; hash checked at the gate; edits denied |
| Text inside tool results (files, web pages) | No | Web tools denied; repository files remain a path. Out of scope |
| The owner's own hook outputs (added context, a Stop hook that continues) | Not applicable: they are the owner's | Edits to `.claude/**` denied |
| Context compaction | No. The summary replaces earlier context | PreCompact can block (Q1). Version 1 logs it and the runbook re-reads the intent; not enforced |
| Model switch | Partly. Q1: PreModelSwitch can cancel a switch but does not run for automatic fallback | Logged when the hook fires |
| Scheduled wakeups, background tasks, monitors | No | Not used; blocked by config |
| MCP servers and elicitation | No | None configured; an Elicitation hook can decline |
| Teammates and tasks | No | Not used |
| Reminders the client adds | No. SOURCED Q12 | Out of scope |
| Text added after the request leaves the machine | No. SOURCED Q13 | Out of scope |

Seventeen paths. The binding covers one of them fully. The rest are closed by configuration that has not been tested, or declared out of scope.

## 7. Recovery key and acceptance script

**Recovery key: implemented.** `Get-ZtrKeyState` reads the chain. Entry 1 must be a genesis event naming a primary and a different recovery fingerprint. A rotation takes effect only if it names the current primary or the recovery key as signer and carries a valid detached signature by that key over the new fingerprint and the previous hash. A rotation that fails makes the whole key state invalid. Tested with real GnuPG keys and signatures:

| Id | Check | Result |
|---|---|---|
| G1 | genesis names a primary and a recovery key | PASS |
| G2 | with the primary lost, a rotation signed by the recovery key installs a new primary | PASS |
| G3 | a rotation signed by a third key is refused | PASS |
| G4 | a rotation naming the recovery key but signed by a stranger is refused | PASS |
| G5 | a chain with no genesis has no key state | PASS |
| G6 | recovery equal to primary is refused | PASS |
| G7 | a valid signature replayed at a different chain position is refused | PASS |

Not done: nothing yet uses the key state to decide which signature a tag must carry. SOURCED Q11 for the terms only; the sections on backing up signature keys were not readable.

**Acceptance script: still procedure.** It prints facts and prevents nothing. It is removed from "closed by" and listed below.

## Still only on paper

1. The acceptance script as a control. A tired owner can sign anyway.
2. Test freeze and an independent test author.
3. Isolation under rootless Podman and Quadlet.
4. Every configuration row in the entry-point table.
5. Windows runs of everything.
6. The six surviving gaps in section 5.
7. Key state wired into tag verification.

## What stays from the audit's "improved" list

Unchanged: the restricted canonical form with vectors and two implementations; the fail-closed head check; the exclusive lock (Windows pending); no wire capture.

## Sources

| No. | Title | Link | Date or version | Rank | Read |
|---|---|---|---|---|---|
| Q1 | Anthropic, Claude Code: Hooks reference | https://code.claude.com/docs/en/hooks | no date | P2 SELF | all three parts, 98% |
| Q2 | Anthropic, Claude Code: Run Claude Code programmatically (headless) | https://code.claude.com/docs/en/headless | no date | P2 SELF | full |
| Q3 | Anthropic, Claude Code: Configure permissions | https://code.claude.com/docs/en/permissions | no date | P2 SELF | full |
| Q4 | Podman: podman pull | https://docs.podman.io/en/v5.5.2/markdown/podman-pull.1.html | v5.5.2 | P2 | synopsis and description |
| Q5 | Podman: podman run | https://docs.podman.io/en/v5.8.0/markdown/podman-run.1.html | v5.8.0 | P2 | first 68% |
| Q6 | Podman: Quadlet unit files | https://docs.podman.io/en/latest/markdown/podman-systemd.unit.5.html | latest | P2 | [Container] section |
| Q7 | git-verify-tag manual | https://man7.org/linux/man-pages/man1/git-verify-tag.1.html | current | P2 | full |
| Q8 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2 | sections 3.2.1 to 3.2.4 |
| Q9 | CloudEvents specification | https://github.com/cloudevents/spec/blob/main/cloudevents/spec.md | 1.0.3-wip | P2 | full |
| Q10 | Papadakis and others, Mutation Testing Advances | https://mutationtesting.uni.lu/survey.pdf | 2017-12-14 | P3 | first third |
| Q11 | NIST SP 800-57 Part 1 Rev. 5 | https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-57pt1r5.pdf | 2020-05 | P1 | section 2.1 only |
| Q12 | GitHub issue 46465, client reminder text | https://github.com/anthropics/claude-code/issues/46465 | 2026-04-10 | P2 first-hand | body |
| Q13 | GitHub issue 95941, server-side reminder | https://github.com/anthropics/claude-code/issues/95941 | 2026-09-21 | P2 first-hand | full |
