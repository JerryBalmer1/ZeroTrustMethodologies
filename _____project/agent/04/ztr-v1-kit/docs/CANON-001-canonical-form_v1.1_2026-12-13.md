---
doc_id: CANON-001-canonical-form
title: "Canonical form and hash rule, version 1.1: a frozen subset of RFC 8785 with every deviation listed"
doc_type: specification
version: 1.1
date: 2026-12-13
supersedes: CANON-001-canonical-form v1.0
status: draft for the owner and the reviewer
method_version: ZTRM-prompt v1.2 (tags and source rules)
question_served: "Exactly which bytes are hashed, and what input is refused?"
declared_conflicts: "Written by an AI model made by Anthropic, the same class of model the review says cannot be trusted to grade itself. Code results are from PowerShell 7.4.6 and Python 3.13 on Linux in a cloud workspace; nothing was run on the owner's machine or in Podman."
---

# Canonical form and hash rule, version 1.1: a frozen subset of RFC 8785 with every deviation listed

## Rule

1. Parse the JSON text strictly. Refuse on any parse error, comment or trailing comma.
2. The top level must be an object. Remove its `hash` property if present. A `hash` property at any deeper level is kept.
3. Refuse the whole record if any of these appear anywhere: null; a number that is not an integer matching `-?(0|[1-9][0-9]*)`; `-0`; an integer whose absolute value exceeds 9007199254740991; a property name not matching `[A-Za-z][A-Za-z0-9]*`; a duplicate property name in one object; a string that is not in Unicode Normalization Form C; a lone surrogate.
4. Serialize: objects with properties sorted by ordinal code unit, at every depth; arrays in their given order; no whitespace; strings escaped as RFC 8785 section 3.2.2.2 (backslash, double quote, and control characters, with `\b \t \n \f \r` short forms and lowercase `\u00xx` otherwise; everything else literal); `true` and `false` as literals.
5. Encode as UTF-8 with no byte order mark.
6. Hash: SHA-256 of those bytes, lowercase hexadecimal.

## Timestamps

The `time` field is a string matching `YYYY-MM-DDTHH:MM:SSZ`: UTC, whole seconds, literal Z. Anything else is refused at append (check H10). It is a string to the canonicalizer; PowerShell's date guessing is bypassed by reading with `System.Text.Json`.

## Deviations from RFC 8785

| RFC 8785 | Here | Why |
|---|---|---|
| Any JSON number, serialized per ECMAScript (3.2.2.3) | Integers only | Removes the number-formatting edge cases |
| Any property name, sorted by UTF-16 code units (3.2.3) | ASCII letters and digits only | Makes every sort order agree |
| null allowed | Refused | A missing fact is a missing field, not null |
| No normalization requirement | NFC required, else refused | Two strings that look the same must not hash differently; refuse rather than silently change input |
| Whole value | Top-level `hash` removed first | The hash cannot include itself |

SOURCED H1 for the left column. The right column is the author's restriction. The Unicode annex defining NFC could not be opened; the check uses each runtime's built-in normalization test.

## Vectors

`vectors/canon-vectors.json`: 17 valid cases with expected canonical text and hash, 15 invalid cases with the reason. Both `ref_canon.py` (Python) and `Ztr.Substrate.psm1` (PowerShell) pass all of them.

| Valid case | SHA-256 (first 16) |
|---|---|
| nested objects sorted at every level | `a2930a6f51db0dd9` |
| same, keys reversed | `a2930a6f51db0dd9` |
| arrays keep their order | `d934227f5a9f29b3` |
| array order differs, so hash differs | `730bc329ebcd24c6` |
| hash field ignored when present | `015abd7f5cc57a2d` |
| hash field absent | `015abd7f5cc57a2d` |
| non-ASCII value in NFC, kept as UTF-8 | `dee08a0414a6b323` |
| control characters escaped | `8a3925747a6f430d` |
| quote and backslash escaped | `0e9a3a3d8cee1c05` |
| largest safe integer | `a9af4cfcb37cc6c5` |
| negative integer | `0c809a3f1cd2add7` |
| booleans | `cf5ce5d22cc0da3c` |
| empty object and array | `aeeba1e56a144077` |
| insignificant whitespace in input | `8baa73198470c7bb` |
| same without whitespace | `8baa73198470c7bb` |
| upper before lower in key order | `07ef08f01b496e1c` |
| astral character | `a4d03c2fe8e6af57` |

| Invalid case | Refused because |
|---|---|
| float | float or non-finite number |
| exponent | float or non-finite number |
| null | null |
| negative zero | negative zero |
| integer past 2^53-1 | integer out of range |
| string in NFD | string not NFC |
| key with underscore | bad key 'a_b' |
| key starting with digit | bad key '1a' |
| non-ASCII key | bad key 'café' |
| duplicate key | duplicate key a |
| lone surrogate | lone surrogate |
| top level array | top level must be an object |
| nested null | null |
| nested float | float or non-finite number |
| not JSON | not JSON: Expecting value: line 1 column 6 (char 5 |

## Known limit

Changed in 1.1: `ConvertTo-Json` is no longer used anywhere in the write or verify path of `Ztr.Substrate.psm1` v0.2. Each line of a chain file on disk is the canonical form of the record including its `hash` field, and a line that is not byte-identical to its own canonical form fails verification (checks X0 to X6 in `tests/Substrate.selftest.ps1`). A third implementation should be tested against the vectors before it is trusted.

## Sources

| No. | Title | Link | Date or version | Rank | Read |
|---|---|---|---|---|---|
| H1 | RFC 8785, JSON Canonicalization Scheme | https://www.rfc-editor.org/rfc/rfc8785 | 2020-06 | P2 | sections 3.2.1 to 3.2.4 |

Not opened: Unicode Standard Annex 15 (redirect loop); the object-capability paper (site unreachable); NIST SP 800-57 sections 8.2.2 and B.3.1.1 on backing up signature keys (past the readable part).
