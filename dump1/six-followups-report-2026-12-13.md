# Six follow-up questions: designation, updates, sharing, notice, NIEM, funding

Report dated 2026-12-13. Written under "Rules for every research answer (v2)", FULL mode.
Companion file: `six-followups-diagrams-2026-12-13.html` (same source numbers).
This follows `six-questions-report-2026-12-13.md`. Sources here are numbered F1 to F32 so
they cannot be confused with that report's S numbers.

## What you're asking

Close the six open questions the first report ended on.

Readings taken: "your harvester" is your Terraform-schema ontology harvester.
"Each group cited" is every outside organization whose work the first report leaned on.

## The answer in short

1. **Maven.** No public document designates it a national security system, and none has to.
   The label is decided inside the agency and never published. On public facts Maven meets
   at least two of the six test questions. [F1][F2][F3][F5]
2. **FALCON updates.** The later versions add a mobile app, call records, commercial and
   foreign-government data, sharing with foreign police, and retention of up to 30 years.
   The 2021 "update" is one paragraph. No version names the vendor. [F10][F11]
3. **Sharing outside government.** Yes. Five of the fifteen routine uses reach contractors,
   foreign governments, private organizations, individuals, and the news media. [F12]
4. **"Actual notice" in *Gilmore*.** An airline clerk's request, the choice of a search
   instead, and a sign at a ticket counter. The court never addressed the publication
   rule. That corrects the first report. [F14]
5. **NIEM.** Yes, it can be loaded. It is published as XSD, CSV and JSON-LD under open
   licences, and it has what Terraform schemas lack: relationships as first-class types.
   It has no verbs. [F16][F17][F20]
6. **Funding.** Found for all eight groups. The one that matters most: the think tank
   behind the Maven analysis lists Lockheed Martin, Northrop Grumman, General Dynamics and
   General Atomics in its top donor tier. Palantir and Anthropic are not on that list.
   [F23]

## Corrections to the first report (rule 17)

| What I said | What the source says | Source causing the change |
|---|---|---|
| *Gilmore* "breaks" the publication rule | The opinion does not discuss the publication rule, the Federal Register or 5 U.S.C. 552 at all. It decided a vagueness claim. | F14, full read |
| The FALCON original is dated February 1, 2012 | The PDF cover says 2012. The DHS page and the 2016 update both say it was published February 2011. Unresolved. | F10 p. 3, F11 |
| There are 2014, 2016 and 2021 "updates" | 2014 and 2016 are full documents. 2021 is a dated note on page 1 of the 2016 file. | F10 p. 1, F11 |

## How to read the tags

SOURCED [Fn] with a page; INFERENCE (mine, with what it rests on); UNSOURCED; EXCERPT ONLY
(search excerpt, document not opened); FETCHED (retrieved in full through a fetch tool that
returns an extract with page numbers, not the raw pages).

---

## Q1. Is Maven formally designated a national security system, and by which document?

**What would prove my case wrong:** a published designation; or facts showing Maven fails
every test question.

### Your case (the carve-out applies, and the paper is hidden)

- SOURCED [F1]: The statute defines a national security system by what it does. Five
  prongs: intelligence activities, cryptology, command and control of military forces,
  equipment integral to a weapon, or critical to a military or intelligence mission.
  40 U.S.C. 11103(a).
- SOURCED [F2]: The official test adds a sixth question: does it store or process
  classified information. A yes to any one makes it a national security system
  (sec. 3.2, p. 6; app. A, p. 7).
- SOURCED [F2]: The agency head names an internal security official who makes the call. No
  outside body approves or records it. The checklist is a signed internal form. Nothing
  requires publication (sec. 3.1, p. 5; app. A.3, p. 10).
- SOURCED [F3], EXCERPT ONLY: The Marine Corps' own press release calls Maven Smart System
  a command and control platform. That is prong three in the government's words.
- SOURCED [F5]: Maven's language-model functions run on classified networks. That is
  question six.
- INFERENCE: Maven meets the test twice over on public facts, and the record of the
  decision is an unpublished internal form. Rests on [F1][F2][F3][F5].

### The opposing case

- LOOKED AND FOUND NOTHING: any document stating "Maven Smart System is a national
  security system".
- SOURCED [F4], EXCERPT ONLY: The designation that was reported is a different one. A
  March 9, 2026 memo makes Maven a "program of record". That is a budget and acquisition
  status. The memo was obtained by a trade outlet, not published. Treat as unverified.
- SOURCED [F2]: Disputes over the label do have a route: the Committee on National
  Security Systems and OMB (sec. 3.3, p. 6). So the label is not unreviewable.
- UNSOURCED: whether every Maven deployment is classified. An unclassified deployment
  could fall outside question six but would still meet prong three.

### Where both hold

The first report called this an inference. It can now be stated more firmly: the label
attaches by function, Maven's own operators describe the function, and the law puts the
decision in a form the public never sees. What is still missing is the form itself.
The label matters because it is what switches off the privacy assessment [F7] and the AI
inventory [F8].

---

## Q2. What do the later FALCON updates add or remove?

**What would prove my case wrong:** a later version that names the vendor, or narrows
collection.

### What was added

- SOURCED [F11]: **2014 version, PIA-032(a).** Republished in full for an expanded tool
  set and data storage, with new data and a mobile application in the appendix.
- SOURCED [F10]: **2016 version, PIA-032(b), October 11, 2016.** Users choose among search
  and analysis toolsets, and the choice changes how data is stored, shared and kept
  (pp. 2-3, 5).
- SOURCED [F10]: Routine loads now include telecommunications information such as call
  records and subscriber details (pp. 32-33), public tips, and a Treasury sanctions list
  with financial data (pp. 34-35).
- SOURCED [F10]: Nine kinds of user-uploaded data, including commercially available data,
  open-source data, border-crossing data kept up to 15 years, and foreign government
  information (pp. 35-36).
- SOURCED [F10]: A mobile app for agents in the field. Its interview card records Social
  Security number, alien number, photographs and tattoo descriptions (pp. 37-40).
- SOURCED [F10]: Sharing may go to federal, state, tribal, local and foreign law
  enforcement, fusion centers, joint terrorism task forces and INTERPOL (pp. 23-24).
- SOURCED [F10]: Retention. Uploaded data with no case number is kept 20 years. Analysis
  results with no case number may be kept up to 30 years. No archives-approved schedule
  existed (pp. 10, 22-23).

### What was removed or narrowed

- SOURCED [F10][F11]: **January 22, 2021 note.** Users are limited to Homeland Security
  Investigations personnel, and a new records notice, DHS/ICE-018 Analytical Records, is
  announced (p. 1). The note says privacy impact is unchanged.

### What never appears

- SOURCED [F10]: No vendor or product name in the 2016 version either. The app is called
  only a commercial off-the-shelf product (p. 37).
- LOOKED AND FOUND NOTHING: any text dated March 2021. The file name says March 2021 and
  DHS lists the file as posted March 10, 2021 [F11], but the only 2021 content is the
  January note.

### The opposing case

- SOURCED [F10]: The 2016 version discloses more than the 2012 one did, in more detail:
  the nine upload categories, the mobile data fields, the retention numbers.
- SOURCED [F10]: The system does not query commercial sources directly; a user must enter
  that data by hand (pp. 13-14).
- INFERENCE: growth in what is disclosed tracks growth in what is collected. The documents
  got longer because the system got bigger.

---

## Q3. Does the FALCON records notice list routine uses that reach outside the government?

**What would prove my case wrong:** a notice whose routine uses all stay inside federal
agencies.

### Your case

SOURCED [F12], 82 FR 20908. Fifteen routine uses, A to O. Those reaching outside the
federal government:

| Letter | Recipient | Kind |
|---|---|---|
| F | Contractors, grantees, experts, consultants doing DHS work | Private sector |
| G, H, I, K | Law enforcement, licensing, deconfliction and intelligence bodies, including foreign and international | State, local, tribal, foreign |
| J | International, foreign and multinational agencies | Foreign |
| L | Public or private organizations or individuals who may be terrorism targets | Private sector, individuals |
| M | Third parties, to get information during an investigation | Individuals, private sector |
| O | News media and the public, with Chief Privacy Officer approval | Media, public |
| E | "Appropriate agencies, entities, and persons" after a breach | Unspecified |

- SOURCED [F13]: The individual cannot see the list of who received his record. The 2019
  rule exempts the accounting of disclosures (pp. 45643-45644).
- SOURCED [F12]: Records covered include social media, commercial data, call records and
  Bank Secrecy Act reports (82 FR 20907-20908). Covered people include witnesses,
  associates and tipsters, not only suspects.

### The opposing case

- SOURCED [F13]: DHS answered objections to H, J and O in print. J depends on agreements
  limiting use to the original purpose. O needs sign-off and a legitimate public interest.
  All routine-use disclosures are discretionary and must be documented (pp. 45642-45643).
- SOURCED [F12]: A, B, C, D and N stay inside the federal government or go to Congress at
  the individual's own request.
- INFERENCE: routine uses of this kind are standard wording across law-enforcement notices.
  I did not compare against other notices, so that is not checked.

### Where both hold

The sharing is disclosed and has stated limits. The limits are enforced by the agency
itself, and the one record that would let an outsider check them is exempt.

---

## Q4. What did the court in *Gilmore* accept as "actual notice"?

**What would prove my case wrong:** a holding that he was entitled to the text.

### What the court relied on

SOURCED [F14], slip opinion p. 1153:

- Airline staff asked for his identification.
- They told him he could show it or accept a more intensive "selectee" search.
- A sign at a United counter said passengers must present identification at check-in.
- He was never given the text, because it was sensitive security information.

The court held notice adequate because he was informed of the policy and how to comply.

### Why that was enough, in the court's reasoning

- SOURCED [F14]: No criminal penalty. The policy only stops you boarding, so the strict
  vagueness cases for criminal laws did not apply (pp. 1152-1153).
- SOURCED [F14]: The directive gives airline staff clear instructions and applies to every
  passenger, so no arbitrary discretion (pp. 1153-1154).
- SOURCED [F14]: The agency may issue security directives without notice or comment under
  49 U.S.C. 114(l)(2)(A) (footnotes 4-5, pp. 1144, 1146).

### What the court did not decide

- SOURCED [F14]: The opinion does not address publication, the Federal Register,
  5 U.S.C. 552 or "secret law". The withholding is handled in footnotes as a consequence
  of the sensitive-information statute (footnotes 3 and 8, pp. 1144, 1149).

### The opposing case

- SOURCED [F15], EXCERPT ONLY: EPIC argued to the Supreme Court that he had no actual
  notice of the directive and that unpublished law undermines self-government.
- INFERENCE: the notice came from private airline employees and a sign, not from the
  government. One clerk guessed at the source of the rule. Rests on [F14] and the first
  report's S27.
- Scope: one circuit, a civil rule, review declined.

### What this does to the restated rule

INFERENCE, replacing the first report's wording:

> The publication rule was never tested in *Gilmore*. A separate statute let the agency
> keep the text closed, and the only question left was whether he knew what was being
> asked of him. For a non-criminal demand, a clerk and a sign were enough.

So the path around publication is a specific statute plus a low notice threshold, and it
has only been approved for non-criminal rules.

---

## Q5. Can NIEM's person, organization and event types be loaded the way Terraform schemas are?

**What would prove my case wrong:** NIEM being closed, paywalled, or published only as
documents.

### Your case

- SOURCED [F16]: NIEM 6.0 is an OASIS standard dated November 28, 2025. Text is under
  CC BY 4.0 and code under Apache 2.0.
- SOURCED [F16]: Machine-readable files are published at stable addresses: XSD for the
  core, domains, codes and adapters; CSV; JSON-LD.
- SOURCED [F17][F18][F19], EXCERPT ONLY: Version 6 adds a Common Model Format, a
  technology-neutral way to express the model, and separates object properties from data
  properties.
- SOURCED [F16]: Relationships are types of their own. The base is
  `structures:AssociationType`.
- SOURCED [F20], EXCERPT ONLY: Earlier releases show the pattern: a
  person-to-organization association type whose members are a Person and an Organization.
- SOURCED [F16]: Domains include Justice (FBI participant), Biometrics, Military
  Operations (Joint Staff) and Emergency Management.
- SOURCED [F21], EXCERPT ONLY: More than 20,000 harmonized data elements.

### How it maps to your model

INFERENCE, resting on [F16][F20][F22] and your stated design (types first, containment and
other relationships as edge kinds, four rungs: schema, discovery, state, action):

| Your model | Terraform schema [F22] | NIEM [F16] |
|---|---|---|
| Node type | Resource type | Type (for example a person type) |
| Attribute | Attribute with type | Data property |
| Edge kind | Not in the schema | Association type, object property |
| Enumerations | Rare | Code lists, including FBI codes |
| Namespace or layer | Provider | Core and domains |
| Schema rung | Yes | Yes |
| Discovery, state, action rungs | Through provider calls | None |

The simplest loader is the CSV set, since it is already flat tables.

### The opposing case

- SOURCED [F16]: The specification page itself does not name person, organization,
  activity or location types. I confirmed the association pattern only from older
  releases [F20].
- SOURCED (first report's S21): NIEM defines the payload of an exchange. It is a shared
  vocabulary for messages, not a description of any one system's records.
- LOOKED AND FOUND NOTHING: immigration or intelligence listed as domains on the 6.0 page.
- INFERENCE: you cannot test it "against FALCON", because FALCON's own types are not
  public (first report, Q3).
- NOT DONE: I did not download or parse the files. Loadable is a judgment from the
  published formats, not a test.

### Where both hold

NIEM gives you the half Terraform lacks (links between things) and lacks the half Terraform
has (live systems behind the types). Neither gives you verbs.

---

## Q6. Who funds each group cited?

**What would prove my case wrong:** a group with no discoverable funding; or funding that
runs opposite to the direction its work points.

Rule 14 applies throughout: a group's own statement is a claim. Tax filings (Form 990) are
forced publications and rank P1; I mostly reached them through an aggregator.

| Group | Used for | Funding found | Rank of source |
|---|---|---|---|
| CSIS | Maven analysis | Top corporate tier ($250,000 and up) includes Lockheed Martin, Northrop Grumman, General Dynamics, General Atomics, Amazon, NVIDIA. OpenAI at $100,000-249,999. Microsoft and Google at $50,000-99,999. Palantir, Anthropic, Anduril not listed. A separate list of U.S. and allied government donors exists; not read. [F23][F24] | P2, fetched |
| EPIC | FALCON records, *Gilmore* brief | About $3.0 million revenue, 95% contributions. Also takes court-directed awards from privacy class-action settlements. [F26] | P1 via aggregator, excerpt |
| Brennan Center | Classification testimony | $57.9 million revenue, 88% contributions, $313 million in assets. Says it takes no government money and has 40,000 donors. [F27] | P1 via aggregator; P2 for its own statement |
| Knight Institute | Justice Department opinions case | Founded with $60 million, half from the Knight Foundation and half from Columbia University. [F28] | P2, excerpt |
| Campaign for Accountability | Plaintiff in that case | About $2.8 million revenue, 93% contributions. Largest recorded grantmakers 2020-2024: New Venture Fund $1.0 million, Open Society $600,000, Omidyar Network Fund $550,000. [F29] | P1 via aggregators, excerpt |
| Federation of American Scientists | Host of secrecy archive | 56 grantmakers 2020-2024, led by Walton Family Foundation $18.4 million. An aggregator also records $40.6 million in federal awards. [F30] | P4 built on P1, excerpt |
| EFF | *Gilmore* brief | Says about 60% of revenue came from individual donors. [F31] | P2, excerpt |
| ACLU | Section 215 case | Says no government funding; dues, individuals, foundations. [F32] | P2, excerpt |

### What it changes

- SOURCED [F23]: The Maven analysis comes from a think tank funded at its top tier by four
  defense contractors, and it relied on unpublished vendor documents (first report S10).
- SOURCED [F25], EXCERPT ONLY: A rival think tank's tracker argues CSIS promotes programs
  its donors profit from. That tracker is itself an advocacy product.
- INFERENCE: this does not undercut the facts I took from CSIS (who oversees Maven, what is
  public). It is a reason not to lean on its judgments of how well Maven works.
- INFERENCE: for the litigating groups, funders shape which cases get brought. They do not
  change what a court wrote.
- SOURCED [F23]: IBM, which owns HashiCorp, and OpenAI both appear on the CSIS donor list.
  Vendor documents (Palantir, Microsoft, HashiCorp) are sellers describing their product.
- UNSOURCED: ownership and revenue of the press outlets used (Reuters, Government
  Executive, TechTarget, Gartner). Not searched.
- Government sources are funded by appropriation, and an agency describing its own system
  is making a claim about itself.
- Me: built by Anthropic, a party to the Maven dispute.

### The opposing case

- SOURCED [F23][F24]: CSIS publishes its donors by tier. That is more than most. The page
  gives no policy on donor influence.
- LOOKED AND FOUND NOTHING: Palantir money at CSIS. Only the corporate page was read.
- INFERENCE: every group here shows the same shape, 88-95% from contributions. Funding by
  donation is the norm for this kind of work and does not by itself show capture.

---

## Not found, and why (rule 18)

| Looked for | Search or fetch | Likely reason |
|---|---|---|
| A document designating Maven a national security system | "Maven Smart System" "national security system" designation | The determination is an internal form with no publication duty [F2] |
| Text of the March 9, 2026 program-of-record memo | Same search | Obtained by press, not released |
| FALCON 2014 version full text | DHS page gives no link [F11] | Only the summary was reachable |
| Text dated March 2021 in the FALCON file | Two reads of [F10] | The 2021 change is the January note |
| Person, organization, event types named in NIEM 6.0 | Fetch of [F16] | The spec page describes structure, not content; the types are in the XSD and CSV files, not opened |
| Current Knight Institute funding | One search | Only founding figures surfaced |
| CSIS government donor names | Fetch of [F24] | Names are on a separate page, not opened |
| Press outlet ownership | Not searched | Out of time for this pass |

## Search terms used (rule 4)

- "Maven Smart System" "national security system" designation classified Impact Level 6 program of record memo
- NIST SP 800-59 identifying national security system who determines
- GAO April 2025 CJADC2 Maven Smart System
- NIEM 6.0 release niemopen XSD CMF JSON-LD
- NIEM core PersonType OrganizationType ActivityType association type
- CSIS corporation donors defense contractors Palantir
- EPIC funding sources Form 990 cy pres
- Brennan Center funders annual report Form 990
- Knight First Amendment Institute $60 million Knight Foundation
- Campaign for Accountability funding donors 990
- Federation of American Scientists funders
- EFF funding sources; ACLU funding sources

Direct fetches: 40 U.S.C. 11103; DHS FALCON publication page; FALCON PIA-032(b) (two
reads); 82 FR 20905; *Gilmore* slip opinion; NIEM Model 6.0; CSIS donor pages; SP 800-59.

---

## Sources (rule 19)

All United States federal unless marked.

| # | Title | Link | Rank | Date | Read | Supports |
|---|---|---|---|---|---|---|
| F1 | 40 U.S.C. 11103 | https://www.law.cornell.edu/uscode/text/40/11103 | P1 | Enacted 2002; in force | Fetched | The five-prong definition |
| F2 | NIST SP 800-59, identifying a national security system | https://csrc.nist.gov/pubs/sp/800/59/final (read via https://corpora.tika.apache.org/base/docs/govdocs1/666/666459.pdf) | P1 | 2003-08; still listed as final | Fetched | Six questions; who decides; no publication |
| F3 | Marine Corps press release on Maven Smart System | https://www.marines.mil/News/Press-Releases/Press-Release-Display/Article/4305728/marine-corps-partners-with-chief-digital-and-artificial-intelligence-office-and/ | P2 | 2025 | Excerpt | Calls it a command and control platform |
| F4 | DefenseScoop on the program-of-record memo | https://defensescoop.com/2026/04/03/palantir-maven-feinberg-directive/ | P4, memo obtained not released | 2026-04-03 | Excerpt | Program of record, not security designation |
| F5 | CSIS, "What Is Maven Smart System" | https://www.csis.org/analysis/what-maven-smart-system-and-what-does-it-do | P3 | 2026-06-02 | Fetched (first report) | Classified networks |
| F6 | GAO-25-106454, Defense command and control | https://www.gao.gov/products/gao-25-106454 | P1 | 2025-04-08 | Excerpt | Background; not relied on for a claim |
| F7 | OMB M-03-22 | https://georgewbush-whitehouse.archives.gov/omb/memoranda/m03-22.html | P1 | 2003-09-26 | Fetched (first report) | Why the label removes the assessment |
| F8 | OMB M-25-21 | https://www.whitehouse.gov/wp-content/uploads/2025/02/M-25-21-Accelerating-Federal-Use-of-AI-through-Innovation-Governance-and-Public-Trust.pdf | P1 | 2025-04-03 | Fetched (first report) | Why the label removes the inventory |
| F9 | Tom's Hardware on Maven funding | https://www.tomshardware.com/tech-industry/artificial-intelligence/pentagon-formalizes-palantirs-maven-ai-as-a-core-military-system-with-multi-year-funding-platforms-investment-grows-to-usd13-billion-from-usd480-million-in-2024 | P4 | 2026-03 | Excerpt | Classified accreditation reported; not relied on |
| F10 | FALCON-SA privacy assessment update, DHS/ICE/PIA-032(b) | https://dhs.gov/sites/default/files/publications/privacy-pia-ice032b-falconsa-appendixbupdate-march2021.pdf | P1 | 2016-10-11; note 2021-01-22 | Fetched, both halves | What was added |
| F11 | DHS publication page for the FALCON assessments | https://www.dhs.gov/publication/dhsicepia-032a-falcon-search-analysis-system-falcon | P1 | Files dated 2014-01-16 and 2021-03-10 | Fetched | Version history |
| F12 | Records notice DHS/ICE-016, 82 FR 20905 | https://www.govinfo.gov/content/pkg/FR-2017-05-04/pdf/2017-09025.pdf | P1 | 2017-05-04; being folded into DHS/ICE-018 | Fetched | Routine uses A to O |
| F13 | Privacy Act exemptions, 84 FR 45641 | https://www.govinfo.gov/content/pkg/FR-2019-08-30/html/2019-18749.htm | P1 | 2019-08-30 | Fetched (first report) | Limits on sharing; accounting exempt |
| F14 | *Gilmore v. Gonzales*, slip opinion | https://epic.org/privacy/airtravel/gilmore_opinion.pdf | P1, Ninth Circuit | 2006-01-26 | Fetched | What counted as notice |
| F15 | EPIC brief in *Gilmore* | https://papersplease.org/gilmore/_dl/20061113/Gilmore%20v.%20Gonzales%20EPIC%20amicus.pdf | P3 | 2006-11 | Excerpt | The argument that lost |
| F16 | NIEM Model Version 6.0 | https://docs.oasis-open.org/niemopen/niem-model/v6.0/niem-model-v6.0.html | P2, standards body | 2025-11-28 | Fetched | Formats, licence, structure |
| F17 | NIEM 6.0 architectural changes | https://docs.oasis-open.org/niemopen/niem-6.0-arch-changes/v1.0/niem-6.0-arch-changes-v1.0.html | P2 | 2024-06-27 | Excerpt | Common Model Format |
| F18 | NIEMOpen Common Model Format repository | https://github.com/niemopen/common-model-format | P2 | current | Excerpt | Model as XML or JSON |
| F19 | OASIS release on NIEM 6.0 | https://www.oasis-open.org/?p=13433 | P2 | 2025 | Excerpt | XML, JSON, RDF support |
| F20 | NIEM 5.0 model browser, an association type | https://niem.github.io/model/5.0/nc/PersonWorkerAssociationType | P2 | 5.0 release | Excerpt | Relationships as types |
| F21 | IJIS Institute on the new NIEM generation | https://ijis.org/new-niem-generation-announced/ | P4 | 2025 | Excerpt | 20,000+ elements |
| F22 | Terraform docs, providers schema | https://developer.hashicorp.com/terraform/cli/commands/providers/schema | P2 | current | Excerpt (first report) | Comparison column |
| F23 | CSIS corporate donors | https://www.csis.org/about/financial-information/donors/corporations | P2 | Fiscal 2025 per F24 | Fetched | Donor tiers |
| F24 | CSIS donors overview | https://www.csis.org/about/financial-information/donors | P2 | Fiscal 2025 | Fetched | Categories; no influence policy stated |
| F25 | Responsible Statecraft think tank funding tracker | https://responsiblestatecraft.org/think-tank-funding-tracker/ | P4, advocacy | 2025 | Excerpt | The critique of CSIS |
| F26 | EPIC on ProPublica Nonprofit Explorer; EPIC cy pres page | https://projects.propublica.org/nonprofits/organizations/522225921 ; https://epic.org/cy-pres/ | P1 via P3; P2 | Fiscal 2024 | Excerpt | Revenue, sources |
| F27 | Brennan Center on Nonprofit Explorer; 2025 annual report | https://projects.propublica.org/nonprofits/organizations/133839293 ; https://www.brennancenter.org/about/financial-legal | P1 via P3; P2 | Fiscal 2024 | Excerpt | Revenue, assets, own statement |
| F28 | Columbia News on the Knight Institute | https://news.columbia.edu/node/1265 | P2 | 2016-05-17 | Excerpt | Founding money |
| F29 | Campaign for Accountability on Nonprofit Explorer; grant aggregator | https://projects.propublica.org/nonprofits/organizations/814080431 ; https://grantable.co/nonprofits/campaign-for-accountability-inc-morg_b1fec3f8fee844f9b81f27957578078d | P1 via P3; P4 | 2020-2024 | Excerpt | Revenue, top grantmakers |
| F30 | FAS grant aggregators | https://grantable.co/nonprofits/federation-of-american-scientists-morg_1a705e02dd854f559dc24325c737dd5e ; https://grantedai.com/org/federation-of-american-scientists-237185827 | P4 built on P1 | 2020-2024 | Excerpt | Top funders; federal awards |
| F31 | EFF, "How we fundraise" | https://www.eff.org/deeplinks/2023/11/how-we-fundraise | P2 | 2023-11 | Excerpt | Share from individuals |
| F32 | ACLU financial information | https://aclu.org/finances | P2 | current | Excerpt | Own statement on funding |

No leaked material was used. F4 reports a memo a news outlet obtained; I did not seek the
memo itself.

---

## Questions to ask next (rule 20)

1. **Has anyone requested Maven's national security system checklist under FOIA?** The form
   exists by rule and is signed and dated. Prompted by [F2] app. A.3.
2. **What does the new notice DHS/ICE-018 Analytical Records say?** FALCON's notice is being
   folded into it, so the routine uses in Q3 may already be superseded. Prompted by [F10]
   pp. 9-10.
3. **Which is right, February 2011 or February 2012?** A one-year gap in when the public
   was first told matters for anything collected in between. Prompted by [F10][F11].
4. **Has any court applied *Gilmore*'s notice standard to a rule with a criminal penalty?**
   That is where the threshold would have to rise. Prompted by [F14] pp. 1152-1153.
5. **What is in NIEM's CSV files for the Justice and Biometrics domains?** That answers
   whether a loader is a day's work or a month's. Prompted by [F16].
6. **Who are CSIS's government donors?** The Pentagon funding the think tank that explains
   the Pentagon's system would matter more than the contractors. Prompted by [F24].

## Where I'd push (rule 21)

- **Q1 is firmer but still not closed.** Two test questions met on public facts is strong.
  It is still my reading of a press release and a think tank, not the agency's signature.
- **The FALCON story is growth, not concealment.** Each version tells you more because
  each version does more. The constant omission is the vendor.
- ***Gilmore* is narrower than I made it.** It is a vagueness case about a non-criminal
  rule. Citing it as proof that secret law is allowed in general would overreach.
- **NIEM is a vocabulary, not an ontology of a system.** It will load. Whether it is useful
  depends on having real records to hang on it, and you do not have FALCON's.
- **Funding explains selection, not accuracy.** Nothing found here shows any cited group
  stating something false. It shows what each would be unlikely to say.
- **Reading depth.** Thirteen sources were fetched in full, four of them in the first pass.
  All of Q6 except CSIS rests on excerpts and aggregators.
