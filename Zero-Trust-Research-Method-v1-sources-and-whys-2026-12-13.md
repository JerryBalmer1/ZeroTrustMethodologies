# Zero-Trust Research Method v1: sources and whys

Built 2026-12-13. Companion files: `Zero-Trust-Research-Method-v1-prompt-2026-12-13.md` (the prompt) and `Zero-Trust-Research-Method-v1-map-2026-12-13.html` (diagrams).

Tags: SOURCED (source number, pinpoint), INFERENCE, UNSOURCED. EXCERPT ONLY means the full document was not opened.

Stake to weigh: the author is an AI model made by Anthropic. Source M12 is a paper with Anthropic-affiliated authors about AI assistants (affiliation is from recall, UNSOURCED). The method grades the author too.

## The name

**Zero-Trust Research Method.** The words behind it:

- **Zero trust**: borrowed from network security. Nothing is trusted because of where it sits or who says it; every claim is verified each time.
- **Provenance** and **chain of custody**: where a document came from and whether it has been altered since.
- **Admission against interest**: a statement that hurts the party who made it.
- **Falsification** and **pre-registration**: saying in advance what would prove you wrong.

"Air-gapped" was close. An air gap keeps untrusted input out of a system. Here the untrusted inputs are the model's memory, the user's wishes and a source's description of itself, and the only bridge across the gap is a document a third person can open.

## What each gate is built from

| Gate | What it does | Built from | Pinpoint |
|---|---|---|---|
| 1. Question | One answerable question, terms defined | Clear-argument standard: lead with the main message | [M3] §D.6.e(6) |
| 2. Rivals | At least three hypotheses, including the ordinary one | Strong inference step 1; analysis of alternatives; multiple working hypotheses | [M1] p. 347; [M3] §D.6.e(4); [M8] paras 27, 30; [M2] pp. 96-97 |
| 3. Commit | Kill conditions and search plan fixed before searching | Prediction versus postdiction; Platt's question "what could disprove it"; falsifiability | [M7] pp. 2600-2606; [M1] p. 352; [M9] §§2-4; [M10] Part II-C |
| 4. Collect | Original document, opened in full, both sides | Requirement of the original; "based on all available sources"; varied queries because results depend on the searcher | [M6]; [M3] §D.6.d; [M8] para 27 |
| 5. Grade | Origin and interest graded separately | Statement against interest; opposing party's statement; describe source quality, access and bias | [M4] 804(b)(3)(A); [M5] 801(d)(2); [M3] §D.6.e(1) |
| 6. Test | Evidence against hypotheses; drop what decides nothing; attack the favourite | Analysis of competing hypotheses, steps 3 to 6; diagnosticity | [M2] pp. 100-106, esp. 102, 104 |
| 7. Verdict | Killed, survived or untested; no rescue | Report all hypotheses; likelihood and confidence kept apart; rule against ad hoc rescue | [M2] pp. 106-107; [M3] §D.6.e(2); [M9] §§2, 12 |
| 8. Ledger | Dated record, tripwires, changes explained | Change or consistency with earlier analysis; milestones to watch; indicators that would change judgments | [M3] §D.6.e(7), (3); [M2] p. 107 |
| Self-audit | Re-open citations; no invented links; state stake | Court sanction for fabricated citations; measured rate of unsupported citations; sycophancy; verification pass | [M13] pp. 15, 29-34; [M14]; [M12]; [M15] |

All rows SOURCED to the pinpoints shown. The assembly of these pieces into eight gates is the author's. INFERENCE.

## Why each piece is there

1. **Rivals before evidence.** Platt's steps start with devising alternative hypotheses, then a test whose outcomes each exclude one. SOURCED [M1] p. 347. The intelligence directive requires assessing plausible alternatives. SOURCED [M3] §D.6.e(4). The UN protocol tells investigators to hold several working hypotheses to reduce biased selection. SOURCED [M8] paras 27, 30.
2. **Commit before searching.** Nosek and co-authors separate prediction (testing an idea on new observations) from postdiction (fitting an idea to data already seen), and argue that confusing them inflates confidence. SOURCED [M7]. Platt's test for any hypothesis is to ask what could disprove it. SOURCED [M1] p. 352.
3. **Against-interest statements carry extra weight.** The federal rule admits a statement that a reasonable person would have made only if they believed it true, because it was so contrary to their own interest. The committee's reason is that people do not make statements damaging to themselves without good reason to think them true. SOURCED [M4]. This is the legal form of "from their own mouth".
4. **But an admission is not automatically true.** An opposing party's own statement is admitted because of the adversary system, with no guarantee of trustworthiness required. SOURCED [M5]. So an against-interest statement is strong, not final, and in criminal use the rule demands corroboration. SOURCED [M4] 804(b)(3)(B).
5. **The original, not a description of it.** To prove what a writing says, produce the writing. SOURCED [M6]. This is why press is used only to locate the document.
6. **Evidence that fits everything decides nothing.** Heuer: evidence is diagnostic only when it shifts which hypothesis is more likely; a fever shows illness but not which one. The most likely hypothesis is the one with the fewest inconsistencies, not the most support. SOURCED [M2] pp. 102, 104.
7. **No rescue.** Popper's objection to theories saved by assumptions added only to avoid refutation. SOURCED [M9] §§2, 12.
8. **Say what changed and why.** The directive requires stating whether a judgment differs from earlier analysis and what caused the change. SOURCED [M3] §D.6.e(7).
9. **The AI checks itself.** A federal court found six cited opinions were generated by a chatbot and did not exist, and sanctioned the lawyers. SOURCED [M13] para 36 p. 15, p. 34. A study of seven models on medical questions found 50% to 90% of responses not fully supported by their own cited sources, and about 30% of individual statements unsupported even for a model with web search. SOURCED [M14]. Assistants trained on human feedback tend to match answers to the user's beliefs. SOURCED [M12]. A draft-then-verify pass reduced hallucinations in one preprint. SOURCED [M15].

## The case against the method, to the same standard

1. **The centrepiece technique failed its one controlled test here.** In a randomised study of 50 UK intelligence analysts, those trained in and required to use analysis of competing hypotheses were not more accurate than controls (mean error 0.26 against 0.21, not significant, direction favouring controls). Limits: small sample, artificial task. SOURCED [M11]
2. **Pre-registration's benefit is mostly correlational so far**, by its own advocates' account. SOURCED [M7]
3. **A failed prediction does not say which assumption failed.** A hypothesis can be wrongly "killed" when a background assumption was the false part, and Popper himself conceded that adjusting such assumptions is normal practice. SOURCED [M9] §12
4. **Courts treat testability as one flexible factor, not a checklist.** SOURCED [M10] Part II-C
5. **Compelled documents are drafted by lawyers and can be wrong or incomplete.** P1 ranks where a document came from, not whether it is true. INFERENCE from [M5] (admitted without a trustworthiness guarantee).
6. **A prompt cannot force a model to comply.** The measured error rates in [M14] were for models already citing sources. INFERENCE from [M14]; its domain is medicine and its models date from early 2024.
7. **"Proven" overstates it.** The legal rules, the directive and the UN protocol are institutionally adopted. Adoption is not proof that they produce true conclusions. No study was found that tests this combined method. Looked for: nothing; it is new as of this file.

## Where both hold

- The pieces that survive the criticism are the cheap, checkable ones: open the original, say in advance what would kill the claim, grade who benefits from a statement, re-open every citation. None depends on the disputed accuracy of the matrix step.
- The matrix (Gate 6) stays as a way to lay out the evidence so a reader can check it, not as a device that makes the answer more accurate. [M11] is the reason for that wording.
- By its own standing rule, this method has no record yet and has earned no trust. It earns some each time a run is audited.

## Tripwires for the method itself

Drop or rewrite the method if any of these happens:

- An audit of 20 citations from one FULL answer finds more than 2 that do not support their claim.
- Three runs in a row end with H1 surviving and no kill condition having been reachable.
- A Gate 3 commitment is found edited after the search began.

## Worked baseline, taken through Gate 3 only (not yet run)

**Gate 1. Question.** Are the major AI companies new, or new labels on older networks of people, money and government programs, and what do their own forced disclosures admit about that? "Label" is defined as: an outside party could direct or veto the company in writing.

**Gate 2. Rivals.**
- H1: new labels. Older networks hold written control (board seats, veto rights, contract terms, conditional funding).
- H2: ordinary continuity. The same people and money recur, as in any industry, with no written control from outside.
- H3: new. No meaningful continuity of people, money or programs before founding.

**Gate 3. Commit.**

| Hypothesis | Killed by |
|---|---|
| H1 | Governing documents and funding terms for each company show no outside party with board control, veto or conditional rights, and no government contract predating or shaping the founding |
| H2 | A filed document shows an outside party directing or vetoing a company decision |
| H3 | Filings show founders, funders or contracts carried over from earlier entities (expected to fall quickly) |

Clean record if H1 is false: charters and investor agreements with ordinary protective provisions only; government contracts that begin years after founding and are competitively awarded; no court exhibit showing outside direction.

Documents to pull first. This list is from recall and is UNSOURCED until each is opened at Gate 4:
- SEC Form D filings and any registration statements (EDGAR)
- Certificates of incorporation and amendments (Delaware Division of Corporations)
- Court exhibits and sworn declarations in litigation between founders and companies (federal dockets)
- Bankruptcy schedules listing holdings in AI companies (bankruptcy court dockets)
- Federal Trade Commission staff reports on AI partnerships and investments
- Contract awards and justifications (USAspending, SAM.gov)
- Form 990 returns of nonprofit funders and venture arms (IRS)
- UK Companies House filings for UK-registered labs

Silence rule for this run: a private company's missing investor agreement is "not public", not concealment. A missing Form D where money was raised from US investors would count, because filing is required.

## Looked and found nothing, or not opened

- Army field manual FM 2-22.3, Appendix B (source and information reliability matrix): listed in the table of contents; the appendix text was not reached in three attempts. Any description of its two-scale rating is UNSOURCED here. [M16]
- GAO Government Auditing Standards, 2024 revision, evidence chapter: only front matter opened. Not used.
- Berkeley Protocol chapter on verification (p. 63 on): not reached. Claims from it are limited to paras 27, 30, 32. EXCERPT ONLY. [M8]
- A study testing whether a rules prompt of this kind improves an AI model's research accuracy: not searched beyond [M15].

## Sources

- M1. Platt, "Strong Inference", Science 146(3642):347-353, 16 October 1964. https://people.csail.mit.edu/ythomas/InterestingArticles/Strong_Inference.pdf . P3, NEUTRAL. Opened in full (scan with OCR errors; page numbers are a best reading).
- M2. Heuer, Psychology of Intelligence Analysis, CIA Center for the Study of Intelligence, 1999, ch. 8, pp. 95-107. https://www.cia.gov/resources/csi/static/Pyschology-of-Intelligence-Analysis.pdf . P2, federal, SELF (an agency describing its own method). Chapter 8 opened.
- M3. Intelligence Community Directive 203, Analytic Standards, 2 January 2015, technical amendment 21 January 2022. https://archive.dni.gov/files/documents/ICD/ICD-203.pdf . P1, federal. Served from the ODNI archive site; current status not confirmed. Opened in full.
- M4. Federal Rule of Evidence 804(b)(3). https://www.law.cornell.edu/rules/fre/rule_804 . P1, federal, in force; page shows a 2024 amendment note. Opened.
- M5. Federal Rule of Evidence 801(d)(2). https://law.cornell.edu/rules/fre/rule_801 . P1, federal, in force. Opened.
- M6. Federal Rule of Evidence 1002. https://law.cornell.edu/rules/fre/rule_1002 . P1, federal, in force; last amended 2011 (style only). Opened.
- M7. Nosek, Ebersole, DeHaven, Mellor, "The preregistration revolution", PNAS 115(11):2600-2606, 2018. https://pmc.ncbi.nlm.nih.gov/articles/PMC5856500 . P3, SELF in part (advocates of the practice), with limits stated against their own case. Opened in full.
- M8. Berkeley Protocol on Digital Open Source Investigations, OHCHR and UC Berkeley Human Rights Center, 2020, HR/PUB/20/2 (advance version). https://unipd-centrodirittiumani.it/public/docs/OHCHR_BerkeleyProtocol.pdf . P3, international. EXCERPT ONLY (first third).
- M9. Thornton, "Karl Popper", Stanford Encyclopedia of Philosophy, revised 31 July 2026. https://plato.stanford.edu/ENTRIES/popper/ . P3, NEUTRAL. Opened in full.
- M10. Daubert v. Merrell Dow Pharmaceuticals, 509 U.S. 579, 28 June 1993. https://www.law.cornell.edu/supremecourt/text/509/579 . P1, federal, in force. Opened; U.S. Reports page numbers not shown on that copy.
- M11. "Boosting intelligence analysts' judgment accuracy: what works, what fails?", Judgment and Decision Making 13(6):607-621, November 2018. https://www.cambridge.org/core/product/1530E9DAE8F42B2E8FC2B5FE374DB50F/core-reader . P3, NEUTRAL. Opened in full. The page showed author initials only; the names Mandel, Karvetski and Dhami are from recall, UNSOURCED.
- M12. Sharma and 18 co-authors, "Towards Understanding Sycophancy in Language Models", arXiv:2310.13548, 2023. https://arxiv.org/abs/2310.13548v2 . P3, AGAINST (AI researchers reporting a fault in AI assistants). Abstract only. EXCERPT ONLY.
- M13. Mata v. Avianca, Inc., No. 22-cv-1461 (PKC), S.D.N.Y., Opinion and Order on Sanctions, 22 June 2023. https://law.justia.com/cases/federal/district-courts/new-york/nysdce/1:2022cv01461/575368/54 . P1, federal. Opened in full (pp. 1-34).
- M14. Wu and 9 co-authors, "An automated framework for assessing how well LLMs cite relevant medical references", Nature Communications 16:3615, 2025. https://pmc.ncbi.nlm.nih.gov/articles/PMC12003634/ . P3, NEUTRAL. Opened in full.
- M15. Dhuliawala and 6 co-authors, "Chain-of-Verification Reduces Hallucination in Large Language Models", arXiv:2309.11495, 2023. https://arxiv.org/abs/2309.11495 . P3 (preprint, not peer reviewed as shown), SELF (authors testing their own method). Abstract only. EXCERPT ONLY.
- M16. Army FM 2-22.3, Human Intelligence Collector Operations, 6 September 2006, Appendix B. https://www.marines.mil/Portals/1/Publications/FM%202-22.3%20%20Human%20Intelligence%20Collector%20Operations_1.pdf . P1, federal. Appendix not opened.

## Search terms used

For the method: "Platt Strong Inference Science 1964 alternative hypotheses crucial experiment"; "Heuer Psychology of Intelligence Analysis chapter 8 Analysis of Competing Hypotheses CIA"; "Intelligence Community Directive 203 Analytic Standards ODNI text sourcing uncertainty alternatives"; "Federal Rules of Evidence Rule 804(b)(3) statement against interest text Rule 801(d)(2) opposing party statement"; "Federal Rule of Evidence 1002 requirement of the original best evidence rule text"; "FM 2-22.3 Appendix B source reliability information credibility rating matrix"; "Berkeley Protocol on Digital Open Source Investigations OHCHR verification source analysis"; "Nosek The preregistration revolution PNAS 2018 prediction postdiction"; "Daubert v. Merrell Dow 509 U.S. 579 factors"; "GAO Government Auditing Standards 2024 revision evidence sufficient appropriate".

Against the method: "Analysis of Competing Hypotheses empirical test Dhami Belton Mandel 2019 did not improve judgment accuracy"; "Stanford Encyclopedia of Philosophy Popper falsifiability criticism Duhem-Quine auxiliary hypotheses ad hoc"; "Sharma Towards Understanding Sycophancy in Language Models arXiv findings"; "Mata v. Avianca sanctions opinion June 22 2023"; "study LLM answers citations not fully supported by sources SourceCheckup Nature Communications 2025".
