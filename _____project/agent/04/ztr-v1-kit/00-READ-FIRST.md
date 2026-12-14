# ztr v1 kit, 2026-12-13: read first

Written by an AI model made by Anthropic. Every test here was written by that same model in the same session as the code it tests. Results quoted below are from Linux in a cloud workspace (PowerShell 7.4.6, Python 3.13, git, GnuPG 2.4.4). Nothing in this kit has been run on Windows or on the owner's machine.

## What this folder is

One folder holding the newest version of every file from sets 010, 011 and 012, plus the items listed under "Changed for this kit". It replaces those three zips.

## Verify before doing anything else

```powershell
.\Verify-Kit.ps1
```

It prints the SHA-256 of `MANIFEST.sha256` and then `OK: N of N files present and unchanged, no extra files`. Compare the manifest hash with the one given in the chat reply that delivered this kit. The script changes nothing. It ignores `.git/`, `gate/` and `__pycache__/`.

## Which document wins

The kickoff documents (KICK-01 to KICK-14) were written before two outside reviews. Where they disagree with a later document, the later document wins, in this order:

1. `docs/HARDEN-002-response-to-second-audit_v1.0`
2. `docs/THREAT-001-threat-model_v1.1`
3. `docs/CANON-001-canonical-form_v1.1`
4. KICK-01 to KICK-14

Known disagreements:

| Kickoff document says | Current position |
|---|---|
| KICK-07: paste the intent on top of each phase prompt by hand | Use the files in `prompts/` unchanged. The hook only lets through a prompt whose hash is in `prompts/manifest.json` at the signed tag |
| KICK-05 row P5: sign the intent's hash in a tag | The tag `intent-v1` must be an OpenPGP-signed tag by the owner's key and must contain `templates/INTENT.txt` and `prompts/manifest.json` |
| KICK-05 row P7: hook list | Add UserPromptSubmit running `templates/hook-intent-binding.ps1 -OwnerFingerprint <40 hex>` |
| KICK-04 row T1.2c and `schemas/hash-test-vectors.json` (4 vectors) | The canonical form is defined by CANON-001 v1.1 and `vectors/canon-vectors.json` (17 valid, 15 invalid) |
| KICK-04: the first-fail rule makes the tests trustworthy | Withdrawn. Tests and code share an author. See HARDEN-002 section 5 |
| KICK-09 risk register | Add the six surviving gaps in HARDEN-002 section 5 and the entry-point table in section 6 |

`docs/_superseded/` holds HARDEN-001, THREAT-001 v1.0 and CANON-001 v1.0 for the record only.

## Changed for this kit (not in sets 010 to 012)

| File | Change |
|---|---|
| `prompts/phase-1.txt` to `phase-7.txt`, `continue.txt` | New. Built from KICK-07: intent text, then the common header, then the phase task. No wording changed |
| `prompts/manifest.json` | New. SHA-256 of each prompt, computed the way the hook computes it |
| `tools/New-PromptManifest.ps1` | New. Rebuilds the manifest after a prompt is edited |
| `tests/Prompts.selftest.ps1` | New. Sends every shipped prompt through the real hook against a real signed tag: 25 of 25 |
| `ref_canon.py` | Two lines: vector files are now written with LF line endings on every system, so running it on Windows does not change their hashes |
| `docs/CANON-001-canonical-form_v1.1` | One paragraph: lines on disk are the canonical bytes |
| `docs/diagrams/` | Moved from `diagrams/` so the links in KICK-02 resolve |
| `.gitattributes` | New. `* -text`, so git stores every file byte for byte and hashes survive commit and checkout |
| `Verify-Kit.ps1`, `MANIFEST.sha256` | New |

## Results from this exact folder

| Command | Result here |
|---|---|
| `pwsh -NoProfile -File .\tests\Substrate.selftest.ps1` | 44 of 44 |
| `pwsh -NoProfile -File .\tests\IntentBinding.selftest.ps1` | 15 of 15 |
| `pwsh -NoProfile -File .\tests\Prompts.selftest.ps1` | 25 of 25 |
| `python .\ref_canon.py` | 17 valid, 15 invalid vectors; all 8 mutants killed |

The three PowerShell tests need PowerShell 7.4 or later; the last two also need git and gpg on the path. `Verify-Kit.ps1` runs in Windows PowerShell 5.1 as well.

## Not in this kit

- Anything proven on Windows, under rootless Podman, or inside Claude Code.
- `.claude/settings.json`. KICK-05 describes it; no tested file exists.
- The earlier research sets (RUN-003, SET-004 to SET-009). They are not needed to build.
