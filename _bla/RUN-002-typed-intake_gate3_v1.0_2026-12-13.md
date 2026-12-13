---
doc_id: RUN-002-typed-intake-gate3
title: "Run 002, Gates 1 to 3: does typing inputs before they enter make the system more checkable?"
version: 1.0
date: 2026-12-13
supersedes: none
status: committed; no search has been run
method: ZTRM-prompt v1.2
---

# Run 002, Gates 1 to 3

Stake: the author is an AI made by Anthropic. One hypothesis (H1) is about replacing agent work with code, which is against the author's own use.

Disclosure: before writing this, the author had already read the Run 001 data file and expects two of its records to fail typed intake. That expectation is recorded under "Prediction" so it can fail, but it is postdiction, not a blind test.

## Gate 1. Question

Does checking every record against a schema before it enters (typed intake), enforcing one core rule set at every boundary, and raising flags from code catch defects that typed outputs alone miss, and does it reduce what the agent has to do?

Terms. Typed intake: a record that does not fit its schema is quarantined with reasons and never enters. Core rule: a rule applied to every type at input, compute and output. Flag: a rule result computed by code from typed fields, with no agent call. Lead: a hunch about motive or state (money pressure, a swing in posture).

## Gate 2. Rivals

- H1 (your case): typed intake plus core rules plus code-raised flags catches defects earlier than typed outputs and removes agent work. Motive and state can be carried as typed data.
- H2 (ordinary): typed outputs already catch the same defects. Intake typing adds fields and UNKNOWN cells without catching more.
- H3 (opposite): intake typing does harm. It forces classification before the evidence is understood, quarantines true but odd records, and hides the judgement inside the classifier.
- H1b (split out because the evidence could divide it): motive or state read from pendulum-style patterns is usable as a grade.

## Gate 3. Commit

Kill conditions:
- H1 is killed if Run 001's data passes typed intake with zero quarantines and zero new flags, or if every flag still needs an agent to raise it.
- H2 is killed if typed intake catches at least one defect in Run 001's data that the v1.1 generator passed.
- H3 is killed if every quarantined record in the test is malformed on inspection (none true but odd) and each classification carries its reason in the record.
- H1b is killed if no observation can be named that would show a motive or state reading to be wrong, or if two graders cannot assign it the same way.

Clean record if H1 is false: `Import-ZtrRun` on RUN-001-ai-lineage_v1.1_2026-12-13.json returns Quarantined = 0 and Flags = 0.

Prediction (can fail): Quarantined = 2 (source R2, whose interest field is a sentence; hypothesis H1, whose verdict is "UNTESTED in part"). Flags = 7 (C1 and C2, two each, because R2 never entered; C9, C14 and C15 for resting on SELF statements alone).

Documents that must exist, and where:
- PowerShell documentation for Update-TypeData and about_Types.ps1xml (learn.microsoft.com)
- NIST SP 800-53 Rev. 5, control SI-10, Information Input Validation (csrc.nist.gov)
- NIST SP 800-207, Zero Trust Architecture (csrc.nist.gov)
- OWASP Input Validation Cheat Sheet (cheatsheetseries.owasp.org)
- RFC 9413, Maintaining Robust Protocols (rfc-editor.org)
- JSON Schema specification (json-schema.org)
- Against: published work on schema-on-read and on the cost of early formalisation; any study where strict intake rejected valid data

Search terms, four per side:
- For H1: "NIST SP 800-53 SI-10 information input validation"; "RFC 9413 maintaining robust protocols Postel"; "parse don't validate type-driven design"; "PowerShell Update-TypeData ScriptProperty extended type system"
- For H2 and H3: "schema-on-read versus schema-on-write trade-offs"; "premature formalization knowledge representation cost"; "strict input validation false rejection valid data study"; "Goodhart's law classification metrics gaming"
- For H1b: "inferring organizational intent from disclosures validity"; "behavioral indicators insider threat false positive rate"

Silence rule: a missing record counts only where a record of that kind is regularly kept or legally required and was searched where it lives. Concealment needs evidence of deliberate destruction or withholding.

Stop. Gates 4 to 9 start in the next turn, after this text is pasted back unedited.
