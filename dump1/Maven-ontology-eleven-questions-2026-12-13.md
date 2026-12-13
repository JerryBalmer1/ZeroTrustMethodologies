# Ontology, Maven and the model on top: the question and the checks

Built 2026-12-13 under "Rules for every research answer (v2)". Claims are tagged SOURCED (with source number), INFERENCE or UNSOURCED. EXCERPT ONLY means the full document was not opened. Companion files: `Karp-receipts-2026-12-13.md` and `Maven-ontology-map-2026-12-13.html`.

Conflict to weigh: Anthropic is a party to much of this and made the model that wrote it. Treat its reading of those sources as a claim and check them.

## The question, cleaned up

When data is fused into one ontology and a model is put on top, is that a tool serving the public or a control layer serving whoever holds it, and how can an outsider tell which?

Three checks sit under it:

1. What Maven officially is versus what it does.
2. Whether Anthropic's place in Palantir's stack is ordinary lock-in or deliberate.
3. Whether Karp's receipts hold (see the companion file).

## The layers

| Layer | What it is | Who defines it | Who outside can check it | Jerry's equivalent |
|---|---|---|---|---|
| 1. Data integration | Connectors and pipelines pull from source systems; lineage is tracked. SOURCED [S12] | Customer and Palantir engineers | Nobody by default | Harvester and ledger inputs |
| 2. Ontology | Object types, link types, action types, with roles as the permission model. SOURCED [S12] | Customer with Palantir's embedded engineers. SOURCED [S12] | Nobody by default | Typed graph, types as data |
| 3. Applications | Maven Smart System (defense; Palantir is lead contractor) and ICE's case management and ImmigrationOS. SOURCED [S14], [K6], [K8] | The agency | Inspectors general; for ICE, a published privacy assessment. SOURCED [S8], [S11] | None; he is not building an application |
| 4. Model | Claude and other models work through the ontology inside Palantir's AI Platform. SOURCED [S4], [S5], [S14] | The model vendor's usage policy against the customer's terms. SOURCED [S1] | Courts, once it became a lawsuit. SOURCED [S2], [S3] | Agents acting through the graph, deny by default |

UNSOURCED: the mapping in the last column is the author's reading of Jerry's design, from this chat.

## What the record says about the Anthropic integration

- November 7, 2024: Anthropic, Palantir and AWS announce by press release that Claude is available inside Palantir's AI Platform on an environment accredited for Secret-level data. SOURCED [S4]. This is the companies' own statement.
- July 2025: the Defense Department awards contracts of up to $200 million each to Anthropic, Google, OpenAI and xAI. SOURCED [S1]
- Late 2025 to February 2026: the department seeks use for "all lawful purposes"; Anthropic refuses. SOURCED [S1]
- February 27, 2026: the President directs agencies to stop using Anthropic technology; the Defense Secretary directs a supply-chain risk designation. SOURCED [S1]
- March 5, 2026: Karp attacks Silicon Valley firms that resist military use; Fortune reports Palantir's platform depends on frontier models including Claude. SOURCED [S5]
- August 27, 2026: a federal judge in California rules the designation unlawful retaliation. SOURCED [S2]
- September 25, 2026: the D.C. Circuit, 2 to 1, upholds a parallel designation under a different statute, saying it turns on what Anthropic does, not why. The department had begun removing Claude from its workflows. SOURCED [S3]

Reading it both ways:

- For "the embedding matters": an appeals court accepted that Claude's continued integration in defense systems was a statutory supply-chain risk. SOURCED [S1], [S3]
- Against "hidden or staged": the integration was announced publicly, and the fight cost contracts, a federal ban and two lawsuits. SOURCED [S1] to [S4]. INFERENCE: a staged fight costs words; this one cost money.

## Correction to an earlier statement in the chat

Earlier claim: rivals attack in public and partners with a secret do not. Sources [S4] and [S5] change it. Palantir and Anthropic are disclosed partners, and Karp's attack came when Anthropic's stance threatened a model his platform depends on.

## The eleven questions

Each lists why it was picked, and how its answer could help or hurt what Jerry wants. "What he wants" is read as: Karp is legitimate; building an ontology signals truth-seeking; Anthropic's place inside Palantir is deliberate.

### On Karp (detail in the companion file)

| # | Question | Why picked | Helps if | Hurts if |
|---|---|---|---|---|
| 1 | What does the ICE justification PDF say in full? | The government's own reason for skipping competition; read only through press. [K6], [K8] | The need came from ICE's mandate | The only reason is that Palantir already runs the system |
| 2 | What did the KT4 emails show? | A court ordered them produced to investigate possible wrongdoing; no outcome found. [K3] | Nothing surfaced | They show insiders sold while blocking others |
| 3 | Did Palantir answer the NSA discrepancy? | The one place a specific Karp statement meets contrary documents. [K7] | A documented answer exists | Silence continues |
| 4 | Which contracts did he walk away from? | His main character claim; no list found. [K8] | Contracts are named | The claim stays unfalsifiable |
| 5 | How did the Class F challenge end? | Decides who can remove him. Settled; control stays with the founders. [S13] | Structure was disclosed before listing | Control runs for life |
| 6 | 2026 proxy: security and aircraft costs? | A required filing on personal use of company money. [K13] | Flat costs | Rising perks |

### On the system

| # | Question | Why picked | Helps if | Hurts if |
|---|---|---|---|---|
| 7 | Who outside the operator reads the logs? | ICE's privacy assessment says audit logs exist, are kept seven years, and are reviewed by ICE's own internal affairs office. [S8] pp. 26, 34-35, EXCERPT ONLY. The Defense Department is exempt from the public AI inventory. [S9], [S10] | Supports the design claim that logs nobody outside can read are not accountability | The logging admired in Palantir proves nothing about Karp, because only the operator reads it |
| 8 | Who defines the types? | Palantir's documentation: types are defined in the ontology, and its engineers work embedded with the customer. [S12] | Types-as-data that outsiders can read is where Jerry's build differs | Weakens "Palantir is a neutral tool"; it shares authorship of what the system can see |
| 9 | Where is the human approval step, and can it be skipped? | The directive requires "appropriate levels of human judgment" over force, leaves "appropriate" undefined, and does not cover systems that are not weapons. [S6] para 1.2.a, [S7] | An approval step exists in policy | Maven is described as targeting and analysis support, so the directive may not reach it. INFERENCE from [S7], [S14] |
| 10 | What is in writing on allowed use, and who enforces it? | It is what the Pentagon and Anthropic fought over. [S1], [S2], [S3] | A court accepted that the integration is a risk | The integration was public and the fight had real cost |
| 11 | What finding would change your mind? | Rule 5 applied to oneself; no source needed | Naming it makes the conclusion defensible | If nothing could, it is a belief, not a claim |

## Looked and found nothing

- The outcome of the joint inspector general evaluation of Maven at NGA, announced September 2024. [S11] Searched "inspector general report Maven Smart System oversight NGA". Likely classified or not yet released.
- The contract terms between Palantir and Anthropic. Not searched beyond the press release; probably not public.
- A privacy assessment newer than 2016 covering ImmigrationOS. Not searched in depth.

## Questions to ask next

1. What did the two courts say about how deeply Claude is integrated? The opinions are the P1 and were read secondhand. [S2], [S3]
2. Has the Maven inspector general evaluation been published, even redacted? [S11]
3. Is there a newer privacy assessment covering ImmigrationOS? [S8]
4. Does any directive cover AI decision-support that is not a weapon? [S7]

## Disagreements

- The "virus" reading has less support after the search than before. A press release, a contract of up to $200 million and two lawsuits are the opposite of covert. [S1], [S4]
- "Tool, not user" does not hold cleanly for Palantir by its own documentation, and it cannot be applied to Karp while being denied to Anthropic. [S12]
- Building an ontology shows someone wants an accurate model. It does not show they will share it or use it justly. That is two properties, and only the first is evidenced.

## Sources

- S1. CRS Insight IN12669, Pentagon-Anthropic dispute. https://www.everycrsreport.com/reports/IN12669.html . P3, federal, version 5, October 5, 2026. EXCERPT ONLY.
- S2. Taft law bulletin on Anthropic v. Department of War, N.D. Cal. https://www.taftlaw.com/news-events/law-bulletins/federal-court-rules-governments-anthropic-supply-chain-designation-was-unlawful-retaliation-what-government-contractors-need-to-know/ . P4 pointing to P1, ruling of August 27, 2026.
- S3. AP on the D.C. Circuit ruling, case 26-01049. https://www.wsbtv.com/news/business/federal-court-says/57OBJDB6IQ7ARGHSBT6DQBERM4/ . P4 pointing to P1, September 25, 2026.
- S4. Anthropic, Palantir and AWS press release. https://www.businesswire.com/news/home/20241107699415/en/Anthropic-and-Palantir-Partner-to-Bring-Claude-AI-Models-to-AWS-for-U.S.-Government-Intelligence-and-Defense-Operations . P2, November 7, 2024.
- S5. Fortune, Gioino. https://fortune.com/2026/03/05/palantir-ceo-alex-karp-anthropic-pentagon-r-word-anthropic-pentagon/ . P4, March 5, 2026. Opened in full. (Same as K9.)
- S6. DoD Directive 3000.09, Autonomy in Weapon Systems. https://www.esd.whs.mil/Portals/54/Documents/DD/issuances/dodd/300009p.PDF . P1, federal, January 25, 2023, in force. EXCERPT ONLY.
- S7. CRS In Focus IF11150. https://www.congress.gov/crs_external_products/IF/PDF/IF11150/IF11150.14.pdf . P3, federal. EXCERPT ONLY.
- S8. DHS/ICE/PIA-045, Investigative Case Management. https://www.dhs.gov/sites/default/files/publications/privacy-pia-ice-icm-june2016.pdf . P1, federal, June 16, 2016. Read through EPIC's request letter: https://epic.org/foia/palantir/EPIC-17-08-10-ICE-20170810-Request.pdf . P3.
- S9. GAO-25-107653. https://files.gao.gov/reports/GAO-25-107653/index.html . P1, federal. EXCERPT ONLY.
- S10. DoD Chief Digital and AI Office statement on M-24-10. https://www.ai.mil/Portals/137/Documents/Resources%20Page/Statement_on_DoD_2024.pdf . P2, 2024.
- S11. DoD OIG project announcement D2024-DEV0SI-0158.000. https://www.dodig.mil/reports.html/Article/3900880/ . P1, September 2024.
- S12. Palantir Foundry documentation, core concepts and platform summary. https://palantir.com/docs/foundry/ontology/core-concepts/ and https://palantir.com/docs/foundry/getting-started/foundry-platform-summary-llm/ . P2, current. Palantir describing itself.
- S13. Palantir preliminary proxy, 2022. https://www.sec.gov/Archives/edgar/data/1321655/000119312522273994/d264192dpre14a.htm . P1. Settlement per Law360: https://law360.com/amp/articles/1493587 . P4. EXCERPT ONLY.
- S14. Brennan Center on the Maven Smart System. https://www.brennancenter.org/es/node/12151 . P3, 2026. EXCERPT ONLY.
- K-numbered sources are listed in `Karp-receipts-2026-12-13.md`.

## Search terms used

"Anthropic Palantir AWS partnership Claude classified environments announcement November 2024"; "Anthropic supply chain risk designation court ruling August 2026 Pentagon"; "Congressional Research Service Anthropic Department of Defense Claude Maven Smart System report"; "DoD Directive 3000.09 appropriate levels of human judgment"; "DHS ICE Privacy Impact Assessment Investigative Case Management Palantir audit logs"; "OMB M-25-21 AI use case inventory Department of Defense exempt"; "inspector general report Maven Smart System oversight NGA"; "Palantir Class F stock Delaware Chancery ruling outcome"; "Palantir Foundry ontology documentation object types action types".
