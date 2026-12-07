# The Trace Charter Grammar

Status: a design requirement. It applies to every artefact stage that cites
it. The design is complete. Section 1.2 states the adoption scope. Section
3.2 is the standard vocabulary. Section 6 is the slot registry. Section 7 is
the row form. Section 9 is the enforcement mapping. Section 10 is the style
layer.

## 1. Introduction

### 1.1 Scope

The Trace Charter grammar is a rule set with mandatory decision slots. It is
not a style list.

The grammar's sections are blanks that an author MUST fill. An emission
contract without an observation contract is an incomplete form. A refusal
taxonomy without a totality rule is an incomplete form. An output contract
without an output-form selection procedure is an incomplete form. An
incomplete form MUST fail the gate.

Each slot names the readings expected when a decision is open. A slot the
author cannot fill is an explicit open question. The author MUST route the
open question to the owner. The open question MUST NOT stay a latent gap in
prose.

The checker MUST enforce slot completeness first, and consistency second.
The style layer in section 10 is the second layer. It applies on top of
complete forms.

### 1.2 Adoption scope

The consumer order is fixed.

1. The qocq specification stage. It is the first live consumer. Its slot
   census runs before prose. Its success metric is zero missing-decision
   findings in the first review.
2. The checktrace specification stage. Its decision list adds the three
   routed slots: the generated statement-name collision policy, the report
   detail cell text and the run-level refusal channel.
3. New charters. The requirements class applies from the first draft.

The qocq specification stage is the first mandatory consumer. The checktrace
specification stage is the second. New charters follow.

## 2. Conventions

### 2.1 Rule strength

A rule states its strength with one of five keywords. The keywords carry
the meanings of RFC 2119.

- MUST states an absolute requirement. A form that fails a MUST rule fails
  the gate.
- MUST NOT states an absolute prohibition.
- SHOULD states a recommendation. An author MAY depart from a SHOULD rule
  only with a recorded reason in the evidence cell.
- SHOULD NOT states a discouraged action. An author MAY take the action
  only with a recorded reason in the evidence cell.
- MAY states a permitted option.

A sentence without a keyword is a statement of fact. It is not a rule.

### 2.2 The identifier families

The grammar defines three identifier families.

- The slot identifiers run from GOT-S01 to GOT-S25. Section 6 defines them.
- The check identifiers are SC0, SC1 and C1 to C6. Section 9 defines them.
- The class identifiers are DC-1 to DC-3. Section 4 defines them.

## 3. Definitions

### 3.1 The terms

A term is defined once in this section. Every later section uses the term
with this meaning.

| term | definition |
| --- | --- |
| slot | one mandatory decision about a contract. A slot has an identifier, a closed set of axes and a fill value. |
| fill | the value the author records for a slot. A fill is one entry per axis from the slot's closed set. |
| open slot | a slot the author cannot fill from the evidence. An open slot is an OPEN row with two readings for each affected axis and a named owner. It is a failure until the owner rules. |
| slot-check | the mechanical or attestation check that verifies a slot. A mechanical slot-check is a check class. An attestation slot-check is a named review duty. |
| complete form | an artefact whose every mandatory slot has a fill, an OPEN row with its two labelled lines or a justified N/A fill. |
| shape | the form a value or an artefact takes. An input shape is a form a contract admits or refuses. An output form is a form a contract returns. |
| node | the unit a contract accepts or refuses. An input node is an input unit. An output node is an output unit. |
| document class | the artefact type the grammar governs. The classes are the requirements charter, the specification document and the change request. |
| ledger class | a recorded defect family. Every ledger class maps to a slot or a slot-check. |
| standard vocabulary | the concept list in section 3.2. A concept has one canonical form. A listed surface variant is admitted where the variant does not carry a second grammar meaning. |
| farm | the mimosa-grove charter set. The farm's rule inventories are the rule tables in those charters. |
| clause | one decided element of the contract. |
| routing table | the per-contract decision in section 8.3. The table has one row per clause. A row names the slot, the backend that checks the clause, the coverage class and the lowering artefact. |
| lowered machine form | the machine artefact a contract emits beside its prose. GOT-S24 records the artefact. Quint is the default target. |
| equivalence contract | the comparison between reference traces and program traces. GOT-S25 carries the decision. |
| lemma | a proof obligation that a check closes or a counterexample refutes. |
| artefact pair | the observed artefact and the reference artefact. |
| count | a claim about the number of members of a named surface. A literal threshold is not a count. |
| conformance config | a declaration file consumed by a checker. A checker's hardcoded rules are not the config. |

### 3.2 The standard vocabulary

The standard vocabulary is the farm's weighted term inventory, canonicalised.
It holds 79 concepts. Each concept has one canonical form. A slot axis that
names one of these concepts MUST use the canonical form.

The table lists the 73 admitted concepts. A rank gap marks a concept below
the cut. Six concepts stay below the cut and stay repo-local; they are not
part of the standard vocabulary. The count column is the concept's count of
surface forms across the farm's charters.

The admitted variants follow.

- Refusal is the canonical noun. The verb refuse and its inflections are
  admitted surface forms. The grammar's verb uses stand.
- Kind is the canonical form for the refusal-category concept. Class is
  admitted for that concept only. Class keeps its grammar meanings. Document
  class and ledger class are the section 3.1 terms. Check class is the
  section 9 term.

Rank and precedence stay two concepts. This document uses rank for a
position in a fixed order and precedence for the resolution behaviour between
competing rules.

Cross-reference and synonym are grammar-native terms. A future sweep MUST NOT
re-flag them. Cross-reference is the subject of GOT-S20. Synonym is a GOT-S16
axis value.

The candidate concepts follow, in rank order.

| rank | term | family | count |
| --- | --- | --- | --- |
| 1 | refusal | refusal-taxonomy | 813 |
| 2 | kind | refusal-taxonomy | 543 |
| 3 | state | property-contract | 404 |
| 4 | path | format-constraint | 373 |
| 5 | spec | property-contract | 369 |
| 6 | entry | refusal-taxonomy | 245 |
| 7 | pin | format-constraint | 208 |
| 8 | byte | format-constraint | 205 |
| 9 | invariant | property-contract | 203 |
| 10 | key | format-constraint | 190 |
| 11 | code | refusal-taxonomy | 186 |
| 12 | member | format-constraint | 184 |
| 13 | gate | refusal-taxonomy | 164 |
| 14 | property | property-contract | 162 |
| 15 | ruling | process-slot | 156 |
| 16 | acceptance | process-slot | 146 |
| 17 | bound | format-constraint | 146 |
| 18 | count | format-constraint | 143 |
| 19 | action | property-contract | 142 |
| 20 | decision | process-slot | 141 |
| 21 | grammar | format-constraint | 133 |
| 22 | offset | format-constraint | 121 |
| 23 | init | property-contract | 117 |
| 24 | owner | property-contract | 113 |
| 25 | requirement | process-slot | 105 |
| 26 | definition | format-constraint | 103 |
| 27 | encoding | format-constraint | 101 |
| 28 | anchor | process-slot | 100 |
| 29 | unit | observation-contract | 91 |
| 30 | step | property-contract | 88 |
| 31 | evidence | observation-contract | 88 |
| 32 | verdict | refusal-taxonomy | 86 |
| 33 | artefact | observation-contract | 81 |
| 34 | construct | refusal-taxonomy | 72 |
| 35 | question | process-slot | 68 |
| 36 | duplicate | format-constraint | 67 |
| 37 | scope | process-slot | 65 |
| 38 | charter | process-slot | 64 |
| 39 | obligation | property-contract | 63 |
| 40 | finding | property-contract | 59 |
| 41 | claim | observation-contract | 58 |
| 42 | machine | property-contract | 56 |
| 43 | utf-8 | format-constraint | 53 |
| 44 | rank | refusal-taxonomy | 52 |
| 45 | depth | format-constraint | 51 |
| 46 | format | format-constraint | 49 |
| 47 | oracle | observation-contract | 42 |
| 48 | canonical | format-constraint | 42 |
| 49 | reachability | observation-contract | 41 |
| 50 | observation | observation-contract | 40 |
| 51 | totality | refusal-taxonomy | 38 |
| 52 | determinism | observation-contract | 36 |
| 54 | diagnostic | refusal-taxonomy | 35 |
| 55 | normalisation | format-constraint | 35 |
| 56 | non-goal | process-slot | 33 |
| 57 | predicate | property-contract | 33 |
| 58 | provenance | observation-contract | 31 |
| 59 | criterion | process-slot | 30 |
| 60 | deferral | process-slot | 30 |
| 61 | conformance | observation-contract | 28 |
| 62 | constraint | process-slot | 27 |
| 63 | hash | format-constraint | 25 |
| 64 | coverage | property-contract | 24 |
| 65 | witness | observation-contract | 24 |
| 66 | registry | format-constraint | 23 |
| 67 | independence | observation-contract | 21 |
| 68 | drift | format-constraint | 20 |
| 69 | supersession | process-slot | 19 |
| 70 | amendment | process-slot | 16 |
| 71 | precedence | refusal-taxonomy | 15 |
| 74 | goal | process-slot | 9 |
| 76 | severity | property-contract | 6 |
| 77 | escalation | process-slot | 5 |

A charter's term registry (GOT-S16) defines each term once. It draws the
canonical form from this table where the concept appears.

A later sense-resolved count is a re-count and a new grammar amendment.

## 4. The document classes

The classes run in this order. Each class carries the full core registry. A
slot that does not bear on the document MUST get an N/A fill with its
reason. The N/A status marks a whole slot the document class does not
require. It MUST NOT mark an axis. The reason names the structural absence
the fill rests on: the absent subject or the out-of-class condition. SC0
checks that the reason names the absence. N/A is a decision, never a skip.

- DC-1: the requirements charter class.
- DC-2: the specification document class.
- DC-3: the change request class.

| class | mandatory slots | class note |
| --- | --- | --- |
| DC-1 requirements charter | GOT-S01, GOT-S02a to GOT-S02e, GOT-S03 to GOT-S21, GOT-S24, GOT-S25 | the first class; every core slot is mandatory |
| DC-2 specification document | GOT-S01, GOT-S02a to GOT-S02e, GOT-S03 to GOT-S21, GOT-S24, GOT-S25 | same registry; GOT-S06 to GOT-S10 carry the proof and observation decisions |
| DC-3 change request | GOT-S01, GOT-S02a to GOT-S02e, GOT-S03 to GOT-S25 | Required rows: the full core registry plus GOT-S22 and GOT-S23. Substantive fills: GOT-S06 to GOT-S09 when GOT-S23 records a spec amendment, and GOT-S25 when GOT-S22 records a behaviour or contract change. Otherwise the slot carries N/A with the citation that names the out-of-class condition. |

The requirements charter is the first class. The qocq specification stage is
its first live consumer. The checktrace specification stage is the second.
New charters follow with the requirements class from birth.

## 5. The fill-table form

### 5.1 The table

An artefact MUST carry one fill table at the head of its contract sections.
The table has four columns and one row per mandatory slot.

| slot | value | evidence | status |
| --- | --- | --- | --- |
| GOT-S01 | domain: accept-iff total; node disposition: accept, entry-refuse, construct-refuse; skip: forbidden | agent; section 5.3; fixture map; rationale: an incomplete form fails the gate; priority: none; owner: agent; risk: none | FILLED |

### 5.2 The authoring procedure

The procedure has five duties. They run in this order.

1. The slot census runs before any contract prose lands. The author opens
   the fill table for the document class and writes one row per slot. The
   author fills what the evidence supplies and routes what it does not.
2. Every open slot routes to the owner before prose. The routing states the
   measured facts first, exactly two readings, the cost of each, a
   recommendation and a single answer.
3. The forms are the artefact. Each contract section is the detail behind
   one or more fills. A section that decides something no slot carries is a
   finding against the grammar. The grammar MUST be amended before the
   section lands.
4. The first review reports its missing-decision count. The target for a
   complete slot set is zero missing decisions.
5. A deferral MUST have a recorded transformation attempt. The attempt
   applies the standard vocabulary first, then the farm's rule inventories,
   then a named external pattern library. If rules exist, the clause is
   rewritten and the original word leaves the charter. If no rules exist,
   the deferral lands with the original word and the attempts recorded.
   Section 8.3 carries the count.

The style rules run after completeness. The style layer in section 10 is the
second layer.

## 6. The slot registry

The registry has twenty-seven core slot identifiers in five families.
GOT-S02 is a family of five member slots. The change-request class adds two
slots, GOT-S22 and GOT-S23. The routing and trace family is GOT-S24 and
GOT-S25, in section 6.6. The identifiers use the GOT-S prefix and do not
collide with charter identifiers.

### 6.1 Contract domain (CD)

| slot | mandatory decision | axes (closed set) | open output | slot-check |
| --- | --- | --- | --- | --- |
| GOT-S01 | Acceptance totality | domain: accept-iff total / enumerated refusals / partial with named gap. node disposition: accept / entry-refuse / construct-refuse. skip: forbidden | two readings plus the unclosed region named | SC0, C5, AT |
| GOT-S02a | Assignment count | none / one / many | the count and its two readings | SC0, SC1 |
| GOT-S02b | Coverage | all / partial | the coverage and its two readings | SC0, SC1 |
| GOT-S02c | Body form | conjunctive / disjunctive / nested | the form and its two readings | SC0, SC1 |
| GOT-S02d | Read and uniqueness boundary | read: no state read / state read allowed. uniqueness: at most one / many | the boundary and its two readings | SC0, SC1, AT |
| GOT-S02e | Typecheck boundary | classification refuses / typecheck refuses / both | the boundary and its two readings | SC0, SC1 |
| GOT-S03 | Refusal inventory | kind: entry / construct / gate / run-level. detail cell: named / empty. unreachable code: none / removed / marked | the missing kind and its two readings | C1, C3, C4, SC0 |
| GOT-S04 | Precedence and tie-break | order: total / partial with named ties / unordered. selector: one deterministic rule / check order. rank statement: once / per section | the competing kinds and the two orders | C5, SC1 |
| GOT-S05 | Absence and omission | disposition: accept / entry-refuse / construct-refuse. overstatement argument: required sentence / none | the omitted shape and its two dispositions | SC0, SC1, AT |

Two rules govern the contract-domain slots. Only the first binds a decision.
An empty axis value MUST be an open question with exactly two readings. It
MUST NOT be a default (GOT-S18, GOT-S01). The EARS keywords are an optional
prose convention under GOT-S01. The convention adds no slot.

Every refused shape MUST have a named requirement and a reachable fixture
(GOT-S03, GOT-S15). A refusal without both is an incomplete form.

The GOT-S03 detail cell names the requirement and the fixture for each entry
and construct refusal. The detail cell is named for entry and construct
refusals and empty for gate and run-level refusals, which have no input-shape
fixture.

The GOT-S02d fill names its read surface and counted subject in the decision
sentence. The axes pin the boundary. The sentence names what the boundary
governs.

The disposition values of GOT-S05 reuse the GOT-S01 node-disposition forms.
A skip disposition is forbidden (GOT-S01). An unstated disposition is an
open question, never a value.

The GOT-S01 node disposition covers input nodes. A gate or run-level refusal
is recorded in GOT-S03 and carries no node disposition.

The GOT-S01 value cell records `forbidden` for the skip axis. The 5.1
example and the 11.1 example both record it.

Four rules extend the acceptance-criteria family. Each rule binds a slot and
its slot-check.

The enumeration-binding rule binds GOT-S01. A claim over a surface MUST bind
the surface's enumeration to the artefact that generates it. The sweep's
completeness derives from the code's or the corpus's own structure, such as
the classifier's opcode list, the type rows or the manifest. Effort MUST NOT
supply the enumeration. GOT-S11 applies the same binding to a count.

The corpus-binding rule binds GOT-S01. A criterion that binds an external
corpus MUST classify the corpus's population row by row at authoring time.
The four classes are format-owned, consumer-owned, out-of-scope and unstated.
The criterion binds the format-owned rows only. A count without a classified
population is an unfalsifiable contract.

The external-standard rule binds GOT-S01 and GOT-S19. A charter that
promises conformance to an external specification MUST enumerate that
specification's own rules at authoring time. A promise over a standard the
charter has not read fully is an under-promise. The first review finds it.

The writer-completeness rule binds GOT-S01 and cross-references the
uniform-outcome rule in section 6.2. An acceptance contract over a writer
MUST state the writer's full behaviour. Every reader rule's writer
counterpart MUST land in the same landing. The acceptance criteria sweep the
writer's edge inputs explicitly. The inputs are nil, empty and absent.

### 6.2 Output and observation (OO)

| slot | mandatory decision | axes (closed set) | open output | slot-check |
| --- | --- | --- | --- | --- |
| GOT-S06 | Output-form selection procedure | order: ordered attempts / unordered predicate. each step: kernel fact / syntactic fact / heuristic. terminal fallback: obligation / refusal / named alternative | the missing step and the two routes | SC0, SC1 |
| GOT-S07 | Observation semantics | claim: universal / existential with reachability / pair / none. artefact pair: both named / one named | the claim form and its two readings | SC0, C5, AT |
| GOT-S08 | Unproved-claim routing | location: separate file / inline / refused. naming: explicit token / none | the routing and its two readings | C3, SC0 |
| GOT-S09 | Refutation condition | condition: both lemmas close / one lemma closes / no condition. fallback: continue route / obligation | the failure case and the two fallbacks | SC0, C5 |
| GOT-S10 | Artefact set | covers: inputs / outputs / both. regeneration: byte-exact / semantic / none | the omitted artefact and its two dispositions | C3, C4 |

The Dwyer occurrence and order pattern names are an optional vocabulary for
GOT-S07. The EARS keywords are an optional prose convention under GOT-S06.
Neither addition changes a closed axis.

The GOT-S07 fill names which member of the artefact pair a one-named claim
records.

The uniform-outcome rule binds GOT-S06 and GOT-S03. An API surface MUST state
the output form of every entry point's return and of every named value. A
surface that defines one entry point's outcome and leaves another's unstated
has an undefined error path and an undefined output form. A tagged-outcome
ruling for one read is the seed. The rule generalises it to every entry
point. The writer counterpart is the writer-completeness rule in section
6.1.

### 6.3 Evidence and provenance (EP)

| slot | mandatory decision | axes (closed set) | open output | slot-check |
| --- | --- | --- | --- | --- |
| GOT-S11 | Count binding | binding: one artefact per count / prose copy / no artefact. home: caption / table / prose | the count and its two homes | C3, C5 |
| GOT-S12 | Pin and drift | pin: normalised hash / byte hash / none. missing pin: refusal / warning. regeneration: full / partial | the pin scope and its two readings | C3, C4, SC1 |
| GOT-S13 | Version identity | pins: tool / producer / evaluator / library. location: header / manifest / prose | the unpinned component and its two locations | C1, C3 |
| GOT-S14 | Oracle and unit | oracle: external / internal / none. unit: bytes / code points / nodes / values. independence: separate implementation / shared / unknown | the oracle and its independence reading | SC0, C3, AT |
| GOT-S15 | Reachable subject | subject: fixture / test cell / gate oracle / spec model / none. disposition: reachable / removed / marked | the unreachable cell and its two dispositions | C4, C6 |

### 6.4 Vocabulary and handling (VH)

| slot | mandatory decision | axes (closed set) | open output | slot-check |
| --- | --- | --- | --- | --- |
| GOT-S16 | Term registry | definition: first use / glossary / undefined. synonyms: flagged / allowed | the term pair and its two readings | C1 |
| GOT-S17 | Ruling propagation | rulings: data / prose / none. sweep: mechanical / manual / none | the ruling and its two sweep scopes | C2 |
| GOT-S18 | Open-question form | form: two readings plus ruling target. status: open / settled. provenance: draft / person / agent | the question and its two readings | SC0, C6 |
| GOT-S19 | Claim domain | domain: universal / shape-specific / conditional. domain sentence: present / absent | the claim and its two domains | SC0, AT |
| GOT-S20 | Cross-reference integrity | refs: section / id / line anchor / artefact. anchor uniqueness: unique / collision allowed. staleness: tree-pinned / unpinned | the reference and its two resolutions | C4 |
| GOT-S21 | Scope and deferral | scope: in scope / non-goal / deferred with owner. routing: named owner / none | the deferred item and its two routings | C6, AT |

The GOT-S18 status axis is the document's open-question state. It is open
when the fill table carries an OPEN row and settled when it carries none.

The GOT-S18 form axis carries one value, two readings plus ruling target. A
decision with one reading is settled. It fills its slot normally. A gap the
evidence leaves open routes through the OPEN row.

A scope the document does not state is an open question with two readings
(GOT-S18). It never fills the GOT-S21 slot.

### 6.5 Change-request class

| slot | mandatory decision | axes (closed set) | open output | slot-check |
| --- | --- | --- | --- | --- |
| GOT-S22 | Change classification | alters: behaviour / contract / error shape / performance / published claim / none. evidence: before and after / none | the change class and its two readings | C3, C6 |
| GOT-S23 | Spec-gate decision | decision: spec amendment / no spec with reason. battery: required / not required with reason | the decision and its two readings | C6, C5 |

### 6.6 Routing and trace (RT)

| slot | mandatory decision | axes (closed set) | open output | slot-check |
| --- | --- | --- | --- | --- |
| GOT-S24 | Lowering and routing | backend per clause: Quint predicate / conformance config / pin and drift gate / none. coverage class: checked-now / checked-with-a-planned-instrument / deferred-with-evidence. lowering artefact: present beside the prose / N/A with the reason | the clause without a routing row and its two backends | C3, C6 |
| GOT-S25 | Trace equivalence | comparison: state-equivalence per step / per-trace adjudication / none. observable surface: ITF shapes named / free prose | the comparison and its two readings | C3, C6 |

The routing table has one row per clause. Section 8.3 states its rules.
GOT-S24 carries the table as a decision. GOT-S25 carries the comparison that
the trace rows use. When GOT-S24 records a lowering artefact, the GOT-S10
artefact set includes it.

## 7. The row form and its rules

### 7.1 The value cell

A value cell lists one entry per axis in registry axis order. An axis name
MAY precede its value, separated by a colon. A present axis name is the
registry's axis name for that axis. For an unnamed axis, the present name is
the slot's mandatory decision name. A label is compared case-insensitively. A
semicolon separates entries and a comma separates set members. Optional
spaces around a separator do not change the parse. A decision sentence, when
present, begins after a full stop that closes the last entry.

### 7.2 The status

The status is FILLED, OPEN or N/A. A settled question fills its row. An open
question takes the OPEN status (GOT-S18). A slot that does not bear on the
document takes N/A (section 4). An axis whose values are dispositions records
the set of applicable values, one token per value.

The one-value rule: a single-valued axis records one value token. An axis
that admits several values for the document records the set of applicable
values. An axis is single-valued unless the evidence shows several values
apply. The GOT-S24 fill row's value names its routing section as section N.
The one-value rule does not apply to that row. An axis value of none is a
fill. Only the N/A status marks a slot that does not bear on the document.

### 7.3 The open row

An OPEN row is followed by two lines outside the table. When the table
carries more than one OPEN row, the labelled line pairs follow the table in
the OPEN rows' table order. Each line begins with its label and a colon,
`readings:` then `routing:`. The readings line names exactly two readings for
each affected axis. A reading states one candidate answer for the axis. A
reading MAY cover several closed-set values. The routing line names the owner
and the escalation record. Neither line MAY be empty.

In an OPEN row the value cell carries every axis the evidence settles. The
axis left open takes no value token and the readings line names it. SC0
applies the one-value rule to the settled axes. An OPEN row with no settled
axis leaves the value cell empty.

### 7.4 The N/A row and the partly-bearing slot

An N/A row carries a reason in the value cell. "N/A: no generated proof in
this document" is a fill. An empty cell outside an OPEN row with no settled
axis is not a fill.

An axis value of none or no condition that leaves a related axis without a
decision makes its slot partly bearing. An axis whose subject is absent also
makes its slot partly bearing. A subject is absent when the input the axis
governs does not exist. The subject-absence trigger applies only on an axis
inside a bearing slot, and only where no axis value applies. An N/A slot is
not a bearing slot, so the trigger never makes it an OPEN row. A none value
or no condition removes the subject of a related axis. A structural absence
removes the subject without a none value. A related axis is an axis whose
subject a none value or no condition removes, in the same slot or in a
sibling slot. A none value that leaves no related axis without a decision is
a complete fill. A partly-bearing slot is an OPEN row. The none-value rule
above still fills the axis that carries none. It does not fill a related
axis. When a none value leaves a sibling slot without a decision, the carrier
slot and the affected slot both take the OPEN status. The carrier's readings
line names every affected slot and states the two readings of each affected
axis. An affected slot's readings line states the readings the carrier's line
names for that slot. A sibling slot is another slot in the same family.

The carrier slot is the slot whose none value or structural absence leaves an
axis without a decision. An affected slot is the sibling slot whose axis
loses its subject.

Per-axis N/A inside a FILLED row is not available. The readings line states
the bearing decision and the open one. The N/A status marks a slot that does
not bear on the document (section 4). It never marks an axis.

The ruled instances are six. GOT-S02a's none count leaves GOT-S02c without a
body form. GOT-S02a's none count also leaves GOT-S02b's coverage axis without
a subject. GOT-S09's no-condition value leaves its fallback axis without a
decision. GOT-S12's none pin leaves the missing-pin and regeneration axes
without a decision. GOT-S06's unordered predicate leaves its step axis
without a subject. GOT-S04's unordered order leaves its rank-statement axis
without a subject.

### 7.5 The evidence cell

The evidence cell leads with the decision's origin (draft, person or agent).
A section citation MAY follow the origin value in the same cell. An empty
axis value is an open question with two readings (GOT-S18). It is never a
default.

The evidence cell answers all four prompts for every decision: rationale,
priority, owner and risk. Each answer carries its prompt's label. The cell
answers none for a prompt with no content.

### 7.6 The parse faults

The checker parses this table. Faults that fail slot completeness are a
missing row, an empty value outside an OPEN row and a value token on the open
axis. An unknown axis value and an invalid status also fail it. An OPEN row
without both labelled lines, an N/A row without a reason and an evidence cell
without an origin token also fail slot completeness. An N/A reason that names
no structural absence also fails slot completeness. A second row for any slot
also fails slot completeness. A fill row whose slot identifier is outside the
registry also fails slot completeness. The duplicate fault anchors at the
second row. The non-registry fault carries the row's own identifier and sorts
after every registry slot. SC0 checks every settled axis against the settled
set and the open axis against empty.

## 8. The consistency rules

### 8.1 The cross-slot rules (SC1)

SC1 applies six rules to the filled rows.

1. A refusal kind MUST carry exactly one rank. The rank MUST be stated once.
2. Every count MUST bind to one artefact.
3. The GOT-S05 dispositions MUST reuse the GOT-S01 node-disposition forms.
4. The GOT-S24 fill MUST agree with the routing table. Every clause MUST
   carry one row. Every row MUST name the four attributes. The fill MUST
   record the table's aggregate.
5. An affected slot's readings line MUST state the readings its carrier's
   line names.
6. Where two components implement one contract, both MUST derive from a
   single generated table. A drift between the components is then
   unrepresentable rather than detectable.

### 8.2 The consistency pairs (C5)

The grammar fixes how rows must agree. C5 compares every consistency pair
that the charter declares. A consistency pair is two declared values that
must agree. The charter declares its pairs in the fill table's
evidence-bearing sections. C5 diffs each pair mechanically.

### 8.3 The routing table and the trace loop

The routing table is a decision slot. GOT-S24 carries it. Each clause the
contract decides has one routing row. A row names the slot, the backend, the
coverage class and the lowering artefact. The routing table sits beside the
fill table. The GOT-S24 fill row names its section.

The backends are the Quint predicate, the deterministic conformance config
and the pin and drift gate. The Trace Charter grammar emits the input for an
existing checker. It never re-implements a checker. A clause with
state-machine semantics routes to Quint. The Quint-lane boundary stands.
Shape, taxonomy and precision clauses route to the conformance config.
Versioning clauses route to the pin and drift gate. A clause with no backend
is a deferred-with-evidence row. The recorded reason names why no machine
backend applies.

Checked-now means the backend exists today. Checked-with-a-planned-instrument
means the backend is a named future lane. Deferred-with-evidence means human
judgement with the reason recorded. A charter MUST show its count for each
class. The deferred count carries the recorded attempts beside it (section
5.2, duty 5). The target is every clause of every requirement routed at
authoring time. Every routed requirement is then checked or explicitly
deferred with a recorded reason.

The trace loop is the forward requirement. The chain runs from the Trace
Charter grammar to the Quint predicate, to `quint run --mbt --out-itf`, to
checktrace adjudication and to itf-janet capture. The grammar makes the chain
easy. It does not build the chain.

1. The machine lowering is a first-class output. A completed contract carries
   its lowered machine form beside the prose when at least one clause has a
   machine backend. A contract whose clauses are all deferred records N/A with
   the reason. GOT-S24 records the artefact.
2. The slots name the observable surface in ITF's own terms. The state
   variables and value shapes are named in the ITF value grammar's terms. The
   terms are the `#bigint` string rule, lists, records, `#tup`, `#set`, `#map`
   and variants. The reference traces and the program traces then share a
   schema by construction.
3. Quint-shaped lowering is the default target. `--out-itf` is the working
   trace generator over Quint specs. Other lowerings stay optional.
4. The equivalence contract is a slot. GOT-S25 names state-equivalence per
   step or per-trace adjudication. The comparison is never improvised per
   lane.

A contract names its comparison once, in GOT-S25. Every trace lane uses that
comparison.

## 9. The enforcement mapping

The checker supplies six check classes. The grammar adds two.

| id | check | type |
| --- | --- | --- |
| SC0 | Slot completeness: every mandatory slot has a row, a valid status and an evidence cell with an origin token. A FILLED slot requires a closed-set value. An N/A row requires a reason in the value cell. The reason names the structural absence: the absent subject or the out-of-class condition. An OPEN row requires both labelled lines. Only an OPEN row with no settled axis leaves the value cell empty. A second row for any slot and a row whose slot identifier is outside the registry also fail slot completeness. | mechanical |
| SC1 | Slot consistency: cross-slot rules, such as one rank per refusal kind and one artefact per count | mechanical |
| C1 | Term registry: one definition per term; undefined near-synonyms flagged | mechanical |
| C2 | Ruling propagation: superseded vocabulary swept after each ruling | mechanical |
| C3 | Claim-evidence binding: every count and claim bound to its named artefact | mechanical |
| C4 | Cross-reference integrity: section, id, artefact and line-anchor resolution | mechanical |
| C5 | Consistency-pair graph: declared pairs diffed mechanically | mechanical |
| C6 | Acceptance-criterion shape: every criterion names its artefact and a checkable predicate | mechanical |

A checkable predicate names a backend and the pass condition it evaluates.

The dual-implementation rule in section 8.1 binds SC1 and C5.

The slot-to-check map is the last column of the registry tables. AT marks an
attestation slot. An attestation slot is checked by a named review duty, and
the review record cites the slot. The review record for an attestation slot
carries one claim table per claim. The table has five columns (Method,
Possible, Claim, Drawback and Probe). Method names the checking method.
Possible states what the method can claim. Claim states the claim. Drawback
states the method's limit. Probe names the check that exercises the claim.
One table sits per claim. The review record also answers the evidence cell's
four prompts for every decision. It answers none for a prompt with no
content. The attestation slots are GOT-S01, GOT-S02d, GOT-S05, GOT-S07,
GOT-S14, GOT-S19 and GOT-S21.

| slot | checks | attestation duty |
| --- | --- | --- |
| GOT-S01 | SC0, C5 | domain closure argued in the review record |
| GOT-S02a | SC0, SC1 | none |
| GOT-S02b | SC0, SC1 | none |
| GOT-S02c | SC0, SC1 | none |
| GOT-S02d | SC0, SC1 | the read and uniqueness boundary argued against the corpus |
| GOT-S02e | SC0, SC1 | none |
| GOT-S03 | C1, C3, C4, SC0 | none |
| GOT-S04 | C5, SC1 | none |
| GOT-S05 | SC0, SC1 | overstatement sentence read in review |
| GOT-S06 | SC0, SC1 | none |
| GOT-S07 | SC0, C5 | claim form argued in the review record |
| GOT-S08 | C3, SC0 | none |
| GOT-S09 | SC0, C5 | none |
| GOT-S10 | C3, C4 | none |
| GOT-S11 | C3, C5 | none |
| GOT-S12 | C3, C4, SC1 | none |
| GOT-S13 | C1, C3 | none |
| GOT-S14 | SC0, C3 | oracle independence argued in the review record; the unit is stated |
| GOT-S15 | C4, C6 | none |
| GOT-S16 | C1 | none |
| GOT-S17 | C2 | none |
| GOT-S18 | SC0, C6 | none |
| GOT-S19 | SC0 | claim domain read in review |
| GOT-S20 | C4 | none |
| GOT-S21 | C6 | scope routing read in review |
| GOT-S22 | C3, C6 | none |
| GOT-S23 | C6, C5 | none |
| GOT-S24 | C3, C6 | none |
| GOT-S25 | C3, C6 | none |

The checker runs in four stages. Stage one parses the fill table and applies
SC0. Stage two applies SC1 and the cross-slot rules. Stage three applies C1 to
C6 over the filled text. Stage four writes one report line per slot with its
line anchor.

The checker is config-driven. The document declares its class, its slots, its
terms, its artefacts, its count bindings, its consistency pairs and its top
section. The checker hardcodes no document. It fails closed on a missing
table, an unparseable row, an unknown class and a missing top-section
declaration. A slot fault fails slot completeness (section 7).

The declaration block declares the document's top section. The mandatory
prose-section set is every top-level numbered section from 1 to the declared
top, with no gap. The checker refuses three shapes: an absent declaration, a
gap below the declared top and an empty tail beyond it. An absent declaration
is a gate refusal at the pre-parse gate. A gap below the declared top anchors
at the next present heading, and an empty tail anchors at the last present
heading. A section numbered above the declared top sits outside the set.

The checker is scoped to the decision-slot layer. It checks the form and the
six text classes. It checks no reasoning about the contract's truth.

The grammar carries no checker code. The checker is a separate implementation
that this document specifies.

## 10. The style layer

The style layer runs second, after slot completeness (section 1, section
5.2). It has two parts.

### 10.1 The ten base rules

Every grammar-governed text MUST satisfy the ten base rules. They are the
grammar's content rules.

1. A term MUST have one definition. The term is defined once, at first use,
   and MUST NOT be redefined in a later section.
2. Every count MUST bind to a named artefact. Prose MUST cite the artefact
   and MUST NOT copy its numbers.
3. Every refusal kind MUST be named in the refusal table before it appears
   in the sweep table.
4. A section MUST NOT state what another section's acceptance criterion
   already decides. The criterion cites the rule. It does not restate it.
5. Where kinds or classes compete, one total order MUST decide. The order is
   stated once.
6. An item MUST NOT be left open when a settled item implies the answer. An
   open question MUST name two readings and the ruling it needs.
7. Every stated cell MUST have a reachable subject. A rule, a code or a
   table row that no input can reach MUST be removed or marked with the
   fixture that exercises it.
8. A claim MUST state its domain. A property proved for one shape MUST NOT
   carry a sentence that reads as a claim for every shape.
9. A tie inside one construct MUST be ranked. When one construct can trigger
   two rules, the table ranks them rather than leaving the choice to check
   order.
10. Prose MUST cite the artefact and MUST NOT repeat its content. A table's
    caption carries its own counts and hashes, and prose cites the table.

### 10.2 The STE-derived subset

The STE-derived subset is the companion at sentence level. The subset is one
idea per sentence, active voice and simple tenses. It caps a sentence at 25
words and a paragraph at six sentences. It keeps one term with one meaning
and bans intensifiers and em dashes. The subset MUST NOT override a technical
term. A technical term keeps its meaning against a plain-English preference.
No approved-word dictionary enters. No licence review applies. The term
registry and the synonym search serve the approved-word dictionary's
function, per document.

### 10.3 Spelling

House spelling is British. Artefact and normalisation are canonical. The
forms artifact and normalization are refused in grammar-governed text. A code
identifier keeps its code spelling.

The STE checker, the technical-writing rules and the style checks are the
instruments. Together they enforce the layer.

## 11. Worked examples

The qocq charter's sections 5.1 to 5.4 decide the accepted action shapes. The
table below is an excerpt. A complete fill table carries every mandatory slot
(section 5).

### 11.1 The slot table as the charter would have carried it

| slot | value | evidence | status |
| --- | --- | --- | --- |
| GOT-S01 | domain: accept-iff total; node disposition: accept, entry-refuse, construct-refuse; skip: forbidden. The typed IR closes the acceptance domain | agent; section 5; the typed-IR totality decision; rationale: the typed IR closes the acceptance domain; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02a | assignment count: one. The init and step bodies carry one assignment per variable | agent; sections 5.1 to 5.4; rationale: the family fixes one assignment per variable; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02b | coverage: all. The init and step bodies carry full coverage | agent; sections 5.1 to 5.4; rationale: the family requires full coverage; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02c | body form: conjunctive. The init and step bodies carry one conjunctive form | agent; sections 5.1 to 5.4; rationale: the family admits one conjunctive form; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02d | read: state read allowed; uniqueness: many. The init body reads no state and carries at most one init | agent; sections 5.1 to 5.4; rationale: the family separates init and step reads; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02e | classification refuses. The producer's typecheck boundary is recorded | agent; sections 5.1 to 5.4; rationale: the classification refuses the five shapes; priority: none; owner: agent; risk: none | FILLED |
| GOT-S03 | kind: entry, construct, gate; detail cell: named; unreachable code: removed. The detail cell names the requirement and the fixture for each entry and construct refusal | agent; section 5.5; section 5.6; rationale: each refusal kind names its fixture; priority: none; owner: agent; risk: none | FILLED |
| GOT-S04 | order: total; selector: one deterministic rule; rank statement: once | agent; section 5.5 ranking table; rationale: one deterministic selector settles ties; priority: none; owner: agent; risk: none | FILLED |
| GOT-S06 | order: ordered attempts; each step: kernel fact; terminal fallback: obligation. The attempts are the declaration kind, the init check, shape A and shape B | agent; section 6.1; rationale: the attempts end in an obligation; priority: none; owner: agent; risk: none | FILLED |
| GOT-S15 | subject: fixture; disposition: reachable. Each refusal shape has a fixture | agent; the acceptance criterion and the fixture map; rationale: each refusal shape has a reachable fixture; priority: none; owner: agent; risk: none | FILLED |

### 11.2 The five latent decisions as filled slots

| question | latent decision at authoring time | slot | filled answer | artefact |
| --- | --- | --- | --- | --- |
| the nested-any shape | may a non-init `all` body carry a nested `any` group? | GOT-S02c | form conjunctive only; a nested group is refused as a construct, rank 14 | `test/refusals/nested-disjunction.qnt` |
| the partial-assignment shape | must a non-init body assign every variable? | GOT-S02b | coverage all; a body that assigns none or some is refused as a construct, rank 14 | `test/refusals/partial-assignment.qnt` |
| the duplicate-assignment shape | may one variable receive two updates? | GOT-S02a, GOT-S02e | assignment count one per variable; duplicate updates refused as a construct, rank 14, because the parse tree carries both updates | `test/refusals/duplicate-assignment.qnt` |
| the duplicate-init sibling | how many init actions may a module carry? | GOT-S02d | uniqueness at most one; the producer refuses a second `init` at parse, so the at-least-one clause holds exactly when the file declares `action init` | producer refusal, parse stage |
| the init-read fixture gap | may an init body read a state variable? | GOT-S02d, GOT-S15 | read boundary no state read; refusal as a construct, rank 14; the acceptance criterion names the fixture that reaches it | the init-read refusal fixture |

### 11.3 The authority

The five decisions are contract-subset decisions. They remain owner rulings.

## 12. Maintenance and amendment

A new ledger class MUST enter the mapping at the next grammar revision. It
MUST map to an existing slot or a new slot. A new slot is a grammar
amendment. The amendment MUST record its class, its axes, its open output and
its slot-check.

A new accept or refuse shape is an owner ruling. The grammar records the
ruling.

The grammar's own standard applies to the grammar. A decision this document
leaves to the reader is a missing slot.

## Annex A. The one-page form summary

The summary is a reading aid. The numbered rules above are authoritative.

| surface | form |
| --- | --- |
| the fill table | four columns: slot, value, evidence, status. One row per mandatory slot. |
| the value cell | one entry per axis in registry order. An axis name MAY precede its value with a colon. A semicolon separates entries. A comma separates set members. |
| the status | FILLED, OPEN or N/A. Only an open question takes OPEN. Only a slot that does not bear on the document takes N/A. |
| the OPEN pair | a readings line and a routing line follow the table. Each line names exactly two readings, or the owner and the escalation record. |
| the evidence cell | the origin token, optional section citations and the rationale, priority, owner and risk prompts. |
| SC1 | six cross-slot rules: one rank per kind, one artefact per count, S05 reuses the S01 forms, the S24 fill agrees with the routing table, an affected slot's readings agree with its carrier's and two implementations derive from one generated table. |
| the eight checks | SC0, SC1, C1, C2, C3, C4, C5 and C6. |
| the routing table | one row per clause, with the slot, the backend, the coverage class and the lowering artefact. |
| the document classes | DC-1 requirements charter, DC-2 specification document, DC-3 change request. |

## Annex B. Open seams

The grammar leaves six seams open. Each is recorded with its disposition.

1. The checker proves that a decision exists, not that the decision is right.
   The attestation slots GOT-S01, GOT-S02d, GOT-S05, GOT-S07, GOT-S14,
   GOT-S19 and GOT-S21 remain review work. The grammar makes the seam
   visible. It does not close it by machine.
2. Slot-census completeness is not mechanically decidable. The registry is a
   fixed list, and a new decision family is a grammar amendment. GOT-S21
   routes the new family to the owner. The fixed list is the mitigation.
3. The fill table needs a parseable form. A prose-only fill is unchecked.
   The checker fails closed on prose, so an author cannot bypass the table.
4. An open slot waits for the owner. The grammar cannot force an answer. The
   owner's ruling governs, and prose waits for it.
5. The specification and change-request class tables are provisional until
   their first live consumers report. The qocq specification stage is the
   first test of the specification class.
6. The trace loop is a forward requirement. No consumer has run the chain, so
   the lowering artefact and the equivalence contract are unproven until one
   does.

The contract-subset authority does not move. A new accept or refuse shape is
an owner ruling. The slot surfaces the decision earlier.

## Annex C. Differences from the previous revision

The previous revision numbered the slot registry as section 4, the document
classes as section 5 and the enforcement mapping as section 8. This revision
numbers them as section 6, section 4 and section 9.

The previous revision stated the definitions as prose and the standard
vocabulary near the end. This revision states the definitions as the
vocabulary table at the front, in section 3.

The previous revision named ten base rules without stating them. This
revision states the ten base rules in section 10.1.

The previous revision carried the measured baseline, the class sweep, the
former pending slots and the qocq narrative inside the grammar. This
revision moves them to the commentary.

The previous revision carried Open seams as section 11. This revision
demotes them to Annex B.

Every rule keeps the meaning it carried in the previous revision. No slot,
axis, closed set or check changed.
