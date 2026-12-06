# Trace Charter checker charter

Status: Phase 1 charter, written 2026-12-03 for the Trace Charter lane
(board #118). The governing grammar is the amended Trace Charter grammar,
`grammar.md` at `0.1.0` (pin P1). That
revision carries twenty-seven core slots and the two change-request
slots. The document class is DC-1, the requirements
charter class (grammar section 5).

The charter is authored under the grammar that governs it. It carries a
27-row fill table, a 25-row routing table, a decision register and a
glossary. It cites the grammar section under every rule.

## The name

The checker's name is Trace Charter. The package is `trace-charter` and
the binary is `trace-charter`.

The concept prose keeps "the grammar of traces". The identity line is
"Trace Charter: a charter conformance checker for trace specifications".

The old family abbreviation is retired from the checker's shipped surfaces.

This amendment is a name change, not a behavioural rule. It names no
pinning cell, and this paragraph is the amendment's record (the charter
amendment discipline).

The grammar's rules are frozen at the revision named in section 13.
The family rename changes the name, not a rule.

Companion records in this lane:

- `got-checker-charter-brief.md`, the dispatch that produced this
  document.
- `got-grammar-battery-reference-outcome.md`, the grammar ladder's
  closing record. The checker inherits its eight classes and its
  three slip rows.
- `got-next-phase-input.md`, the harvest. Its rows are the checker's
  enforcement targets.
- `got-charter-lock.jdn`, the review-lock record (section 5). The
  record verb creates it at slice S8.
- The tablecheck instrument,
  `got-checker-charter-tablecheck-throwaway.janet`. It re-derives
  the counts in section 12.

## The declaration block

The checker reads these declarations from a charter. This block is the
conformance config for this document (grammar section 8).

| declaration | value |
| --- | --- |
| document class | DC-1 |
| slots | the fill table in section 2 |
| term registry | section 11 |
| supersession list | section 11 |
| artefact set | the GOT-S10 row in section 2 |
| count bindings | section 12 |
| consistency pairs | section 5 |
| lock record | `got-charter-lock.jdn` |
| review record | `got-checker-charter-review.md` |
| top section | 13 |
| grammar pin | the tag `0.1.0`, pin P1 in section 13 |
| corpus pins | pins P2 to P6 in section 13 |

## 1. What the checker is for

The checker reads a charter written under the grammar and verifies its
machine-checkable properties. Those properties are the fill table's
shape, the class sets and the routing table's rows. The remaining
properties are the citation resolution, the register's
self-description and the lock record's review coverage. Grammar
section 8 fixes the four stages: the fill-table parse, the cross-slot
rules, the text classes and the report.

The checker reports named findings. It never reports silence as a
result. A run that finds nothing prints a clean line with its counts.
A run that cannot finish says so and exits with the run-level code.

The checker verifies that a decision exists and that its form is
complete. It never decides whether the decision is right. Grammar
section 11 item 1 records that seam, and the attestation slots stay
review work.

Every class claim covers every charter of the declared class at the
pinned grammar revision. That sentence is the domain sentence of
GOT-S19. It binds the report's claims to the pinned input.

The checker is scoped to the decision-slot layer. It checks the form,
the eight classes and the review lock. It checks no reasoning about
the contract's truth (grammar section 8).

The subject is a document, not a program. The checker carries no
action bodies and no typecheck of a program. The five action-body
slots take N/A fills in section 2.

The checker's report states only what the eight classes and the
review lock decide. That sentence is the overstatement argument of
GOT-S05.

## 2. The fill table

The table has one row per mandatory DC-1 slot (grammar section 5). It
carries twenty-two FILLED rows, five N/A rows and no OPEN row. The
five N/A rows are the action-body family, and each names its absent
subject.

Every value cell lists one entry per axis in registry order. Every
evidence cell leads with the origin token and answers the four
prompts. Every N/A reason names the structural absence.

| slot | value | evidence | status |
| --- | --- | --- | --- |
| GOT-S01 | domain: accept-iff total; node disposition: accept, entry-refuse, construct-refuse; skip: forbidden. The three inputs close the domain: the charter file, the lock record and the pinned grammar | agent; section 6; grammar section 4.1; rationale: the input contract names every accepted and refused shape; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02a | N/A: the subject is a document checker and carries no generated action-body family | agent; section 6; grammar section 4.1; rationale: the action-body family governs generated programs, which the checker does not emit; priority: none; owner: agent; risk: none | N/A |
| GOT-S02b | N/A: no action body exists to carry a coverage decision | agent; section 6; grammar section 4.1; rationale: coverage governs a body the subject does not have; priority: none; owner: agent; risk: none | N/A |
| GOT-S02c | N/A: no action body exists to carry a body-form decision | agent; section 6; grammar section 4.1; rationale: body form governs a body the subject does not have; priority: none; owner: agent; risk: none | N/A |
| GOT-S02d | N/A: no action body exists to carry a read or uniqueness boundary | agent; section 6; grammar section 4.1; rationale: the read boundary governs a body the subject does not have; priority: none; owner: agent; risk: none | N/A |
| GOT-S02e | N/A: the subject runs no classifier over an action body and no typecheck | agent; section 6; grammar section 4.1; rationale: the typecheck boundary governs a program the subject does not emit; priority: none; owner: agent; risk: none | N/A |
| GOT-S03 | kind: entry, construct, gate, run-level; detail cell: named; unreachable code: none. Each entry and construct refusal names its requirement and its fixture, and the gate and run-level kinds carry no fixture | agent; section 6.2; grammar section 4.1; rationale: the four kinds cover the input boundary and every in-document refusal; priority: none; owner: agent; risk: none | FILLED |
| GOT-S04 | order: total; selector: one deterministic rule; rank statement: once. Findings sort by the slot order, then the class order, then the line anchor, and the refusal kinds rank in the stage order stated in section 6.3 | agent; section 6.3; grammar section 4.1; rationale: one tuple comparison fixes the report order for every input; priority: none; owner: agent; risk: none | FILLED |
| GOT-S05 | disposition: construct-refuse; overstatement argument: required sentence. An omission no class names is refused as a construct, and a class-named omission reports as that class's finding. The checker never accepts an omission silently | agent; section 6.2; section 1; grammar section 4.1; rationale: an omission is a named finding or a refusal, and the report states its own limit; priority: none; owner: agent; risk: none | FILLED |
| GOT-S06 | order: ordered attempts; each step: syntactic fact; terminal fallback: refusal. The report tries a fault line, then a witness line, then the unparsed-row refusal | agent; section 6.3; grammar section 4.2; rationale: every line form follows from the parsed cells; priority: none; owner: agent; risk: none | FILLED |
| GOT-S07 | claim: pair; artefact pair: both named. The observed artefact is the charter under test, and the reference artefact is the corpus cell's pinned report | agent; section 7.2; grammar section 4.2; rationale: the comparison names both sides for every cell; priority: none; owner: agent; risk: none | FILLED |
| GOT-S08 | location: inline; naming: explicit token. A duty the machine cannot decide prints an inline witness line with the token attest | agent; section 4.3; grammar section 4.2; rationale: the report names the duty at its slot and never passes it silently; priority: none; owner: agent; risk: none | FILLED |
| GOT-S09 | condition: one lemma closes; fallback: obligation. One disagreeing mutant cell refutes the class's claim, and the refuted claim becomes a spec obligation | agent; section 7.3; section 9.2; grammar section 4.2; rationale: a single counterexample closes the refutation and the remedy is a proof obligation; priority: none; owner: agent; risk: none | FILLED |
| GOT-S10 | covers: both; regeneration: byte-exact. The inputs are the charter, the lock record and the grammar, and the outputs are the report and the lock record. The artefact set also includes the conformance config and the three Quint modules. | agent; section 6.3; section 5; grammar section 4.2; rationale: both sides are named artefacts and the report regenerates byte-exactly; priority: none; owner: agent; risk: none | FILLED |
| GOT-S11 | binding: one artefact per count; home: table. Each count in section 12 binds to one artefact. A prose statement of a count is a summary of that artefact, and the section 12 row governs when the two disagree. | agent; section 12; grammar section 4.3; rationale: one artefact per count removes the stale-copy class; priority: none; owner: agent; risk: none | FILLED |
| GOT-S12 | pin: byte hash; missing pin: refusal; regeneration: full. The corpus cells pin by blob hash, and a missing pin is a gate refusal | agent; section 5.1; section 7.2; section 13; grammar section 4.3; rationale: a byte hash over the pinned blob is the strongest available pin; priority: none; owner: agent; risk: none | FILLED |
| GOT-S13 | pins: tool, producer; location: header, prose. The grammar revision sits in the header, the corpus pins sit in section 13, and the checker version lands with slice S1 | agent; the status block; section 13; grammar section 4.3; rationale: the tool and the grammar are the two components that decide the report; priority: none; owner: agent; risk: the checker version is unpinned until S1 lands | FILLED |
| GOT-S14 | oracle: external; unit: values; independence: separate implementation. The oracle is the pinned grammar and the corpus blobs, and the checker derives its closed sets from the grammar text | agent; section 4.1; section 7.2; grammar section 4.3; rationale: the closed sets are read from the grammar, not copied into the code; priority: none; owner: agent; risk: none | FILLED |
| GOT-S15 | subject: fixture, test cell; disposition: reachable. Every fault kind and every check class has a mutant cell or a test cell | agent; section 7.3; grammar section 4.3; rationale: a kind with no cell is an unreachable claim; priority: none; owner: agent; risk: none | FILLED |
| GOT-S16 | definition: glossary; synonyms: flagged. Section 11 defines each term once, and the standard vocabulary supplies the canonical forms | agent; section 11; grammar section 4.4; rationale: the glossary removes the near-synonym class at the source; priority: none; owner: agent; risk: none | FILLED |
| GOT-S17 | rulings: data; sweep: mechanical. The grammar's registry and class table are read as data, and a declared supersession list drives the C2 sweep | agent; section 4.3; grammar section 4.4; rationale: the rulings are data the checker reads, not knowledge it copies; priority: none; owner: agent; risk: none | FILLED |
| GOT-S18 | form: two readings plus ruling target; status: settled; provenance: agent. No fill row is open, because each in-charter choice carries a doctrine verdict in section 10 | agent; section 10; grammar section 4.4; rationale: every in-charter choice carries a verdict under the doctrine; priority: none; owner: agent; risk: none | FILLED |
| GOT-S19 | domain: universal; domain sentence: present. Every class claim covers every charter of the declared class at the pinned grammar revision | agent; section 4.1; grammar section 4.4; rationale: the domain sentence bounds every claim in one place; priority: none; owner: agent; risk: none | FILLED |
| GOT-S20 | refs: section, id, artefact; anchor uniqueness: unique; staleness: tree-pinned. Every slot id resolves against the pinned grammar, and every section reference resolves in this file | agent; section 13; grammar section 4.4; rationale: the tree-pinned grammar makes a stale citation a named fault; priority: none; owner: agent; risk: none | FILLED |
| GOT-S21 | scope: in scope, non-goal, deferred with owner; routing: named owner. The three deferred clauses route to the owner through board #118 | agent; section 8; section 3; grammar section 4.4; rationale: every deferral names its owner and its reason; priority: none; owner: agent; risk: none | FILLED |
| GOT-S24 | backend per clause: Quint predicate, conformance config, pin and drift gate, none; coverage class: checked-with-a-planned-instrument, deferred-with-evidence; lowering artefact: present beside the prose. The routing section is section 3 | agent; section 3; grammar section 4.7; rationale: the backends follow the grammar's routing boundary; priority: none; owner: agent; risk: none | FILLED |
| GOT-S25 | comparison: state-equivalence per step; observable surface: ITF shapes named. The lock record's revisions are the traces, and the named shapes are records, lists and strings | agent; section 5.4; section 9.2; grammar section 4.7; rationale: the revision record is a state log, so the trace lane compares states per step; priority: none; owner: agent; risk: none | FILLED |

No row is OPEN, so the table carries no readings line and no routing
line. Section 10 records the decisions that would otherwise stay open.

### 2.1 The slot register

The register defines each slot id this file cites. The definitions are
the grammar's registry names (grammar section 4).

- GOT-S01: acceptance totality.
- GOT-S02: the action-body family, five member slots, S02a to S02e.
- GOT-S03: the refusal inventory.
- GOT-S04: precedence and tie-break.
- GOT-S05: absence and omission.
- GOT-S06: the output-form selection procedure.
- GOT-S07: observation semantics.
- GOT-S08: unproved-claim routing.
- GOT-S09: the refutation condition.
- GOT-S10: the artefact set.
- GOT-S11: count binding.
- GOT-S12: pin and drift.
- GOT-S13: version identity.
- GOT-S14: oracle and unit.
- GOT-S15: the reachable subject.
- GOT-S16: the term registry.
- GOT-S17: ruling propagation.
- GOT-S18: the open-question form.
- GOT-S19: the claim domain.
- GOT-S20: cross-reference integrity.
- GOT-S21: scope and deferral.
- GOT-S24: lowering and routing.
- GOT-S25: trace equivalence.

## 3. The routing table

The table has one row per clause (grammar section 4.7). A row names the
slot, the backend, the coverage class and the lowered machine form. For
a class-level clause the row names the slot whose decision the class's
implementation serves. The backends follow the grammar's boundary: state-machine clauses route to
Quint, and shape and classification clauses route to the conformance
config (grammar section 15).

| clause | slot | backend | coverage class | the lowered machine form |
| --- | --- | --- | --- | --- |
| the input domain and the accept-iff totality | GOT-S01 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the slot-completeness parse (SC0) | GOT-S18 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the cross-slot inventory (SC1) | GOT-S04 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the refusal kinds and their detail cells | GOT-S03 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the finding order and the tie-break | GOT-S04 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the report's output-form selection | GOT-S06 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the observed and reference artefact pair | GOT-S07 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the unproved-claim routing and the witness line | GOT-S08 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the refutation condition | GOT-S09 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the artefact set and byte-exact regeneration | GOT-S10 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the count bindings | GOT-S11 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the corpus pins and the missing-pin refusal | GOT-S12 | pin and drift gate | checked-with-a-planned-instrument | the pins table |
| the lock record's fill hashes | GOT-S12 | Quint predicate | checked-with-a-planned-instrument | the Q3 lock state machine |
| the checker and grammar version pins | GOT-S13 | pin and drift gate | checked-with-a-planned-instrument | the header block |
| the oracle, the unit and the independence | GOT-S14 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the reachable subjects | GOT-S15 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the term registry (C1) | GOT-S16 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the ruling sweep (C2) | GOT-S17 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the cross-reference integrity (C4) | GOT-S20 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the consistency pairs (C5) | GOT-S24 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the criterion shape (C6) | GOT-S19 | conformance config | checked-with-a-planned-instrument | the conformance config |
| the trace equivalence | GOT-S25 | Quint predicate | checked-with-a-planned-instrument | the Q3 traces |
| the attestation content read | GOT-S01 | none | deferred-with-evidence | N/A with the reason |
| the clause decomposition | GOT-S24 | none | deferred-with-evidence | N/A with the reason |
| the criterion wording's adequacy | GOT-S19 | none | deferred-with-evidence | N/A with the reason |

The counts are zero checked-now, twenty-two checked-with-a-planned-instrument
and three deferred-with-evidence. The coverage count is a count, and it
binds to this table in section 12.

Each deferred row carries a recorded transformation attempt (grammar
section 6 duty 5). The attempts are the standard vocabulary, the farm's
rule inventories and the external pattern libraries (Dwyer and EARS).
No rule decides whether a reviewer's argument is right. No rule decides
where one clause ends and the next begins. No rule decides whether a
criterion's wording is adequate. The three words stay deferred with the
attempts recorded.

The deferred rows route to the owner through board #118. The grammar's
fake-100-per-cent trap is the reason the rows stay deferred. A
judgement dressed as a machine check is the failure (grammar section
15).

## 4. The eight classes

The checker supplies the eight classes of the grammar's enforcement
mapping (grammar section 8). Two are slot classes and six are text
classes. The class table's fourth column is the finding kind each class
emits. The kind set is closed: nine fault kinds, one witness kind and
four refusal kinds.

| class | the property it asserts | what it refuses | finding kind |
| --- | --- | --- | --- |
| SC0 | every mandatory slot of the declared class has one row, a status in the closed set, a closed-set value on every settled axis, an N/A reason naming the structural absence, an OPEN pair of labelled lines in table order and an evidence cell with an origin token | a missing row, an empty value outside an OPEN row, a value token on the open axis, an unknown axis value, an invalid status, an OPEN row without both lines, an N/A row without a reason, an N/A reason that names no structural absence, an evidence cell without an origin, a second row for any slot and a row whose slot id is outside the registry | slot |
| SC1 | the six cross-slot rules in section 4.1 hold over the filled rows, and the routing table carries one row per clause with its four attributes | a disagreeing cross-slot pair, a kind ranked twice and one rank stated twice, two artefacts for one count, an S05 disposition outside the S01 forms, an S24 fill that contradicts the routing table, an affected slot's readings line that disagrees with its carrier's and a routing row with a missing attribute | consistency |
| C1 | every term in the registry is defined once, and a variant pair is flagged | a second definition of one concept, and a listed variant that carries a second grammar meaning | term |
| C2 | no superseded form appears after a ruling | a superseded term named by the declared supersession list | ruling |
| C3 | every count and every claim binds to its named artefact | a count with no binding, and a second copy of a count | claim |
| C4 | every section, id, artefact and anchor resolves, and every register entry is defined once | an unresolved citation, a duplicate anchor, a dangling artefact and a register entry with no definition | reference |
| C5 | every declared consistency pair agrees | a disagreeing pair | pair |
| C6 | every criterion names an artefact this project controls and a checkable predicate | a criterion with no artefact, a criterion with no backend and pass condition, and a criterion bound to an artefact the project does not control | criterion |

The witness kind is attest. It never gates. It names an attestation
duty at its slot (grammar section 8).

The four refusal kinds are the input boundary, not the document's
faults. An entry refusal is an input the checker cannot accept. A
construct refusal is an omission no class names, such as an omitted
section, or a row or line that does not parse. A gate refusal is a pin,
a record schema or a record state the run needs. A run-level refusal is
a run that did not complete. Section 6 fixes their codes.

### 4.1 The SC1 inventory

SC1's rule list is composed here from the landed grammar text (the
routed item GOF-008). The inventory is closed by the grammar's routed bindings. A cross-slot
rule whose binding routes to this inventory (GOF-008) appears below. A
rule whose check the grammar assigns to another class stays there.

1. One rank per refusal kind (grammar section 8, the SC1 row).
2. One artefact per count (grammar section 8, the SC1 row, and
   GOT-S11).
3. The GOT-S05 dispositions reuse the GOT-S01 node-disposition forms
   (grammar section 4.1).
4. The GOT-S24 fill and the routing table agree: every clause has one
   row, every row names the four attributes, and the fill records the
   table's aggregate (grammar section 4.7 and section 15).
5. An affected slot's readings line states the readings its carrier's
   line names (grammar section 4.6).
6. Where two components implement one contract, both derive from a
   single generated table (grammar section 8, the dual-implementation
   rule).

The sixth rule is a design rule. The checker reports it where a charter
names two implementing artefacts and no shared generated table.

### 4.2 What the checker reads and what it cannot

The checker reads the fill table, the routing table, the declaration
block, the registry parsed from the pinned grammar and the lock record.
It reads no reasoning and no prose claim that a class does not state.

The checker also reads the document's numbered prose sections as one set. The
declaration block declares the document's top section. The mandatory
prose-section set is every top-level numbered section from 1 to the declared
top, with no gap. The conformant cell fixes the anatomy: sections 1 to 9,
the scope, the requirements, the terms, the fill table, the routing table, the
N/A reasons, the exemption rows, the guess points and the reconciliation. The
checker refuses an absent top-section declaration at the pre-parse gate
(section 6.2). A missing number in the set is a construct refusal (section
6.2). A gap below the declared top anchors at the next present heading. An
empty tail beyond the declared top anchors at the last present heading. A
section numbered above the declared top sits outside the set. Subsection
numbers are not part of the set.

Three duties stay review work. The evidence cell's four prompts are a
review duty (grammar section 4.6 and section 8). The OPEN row's reading
content is a review duty. The attestation slots' arguments are review
duties. The checker emits one witness line per FILLED attestation slot
and one per missing prompt answer, and it never scores either as a
fault. The OPEN row's routing line already discloses its readings
review. No witness line prints for that duty.

That reading is D9 in section 10. The grammar's SC0 fault list is
closed, and the four prompts are checked by the review record.

### 4.3 The attestation slots

The attestation slots are GOT-S01, GOT-S02d, GOT-S05, GOT-S07,
GOT-S14, GOT-S19 and GOT-S21 (grammar section 8). Six bear on this
document, and one does not. GOT-S02d is an N/A row, so it carries no
duty here.

The review record for this charter carries one claim table per
attestation claim. The table has the five columns of grammar section 8:
Method, Possible, Claim, Drawback and Probe. The review record also
answers the evidence cell's four prompts.

The review record sits at `got-checker-charter-review.md`. It is a
forward artefact. The review that reads the attestation duties produces
it, and the fix round's outcome record carries the claim tables until
the record lands. The declaration block names the record.

## 5. The review-lock check

The review lock is the candidate SC-class check (harvest row 12, from
the Vibestack review). It maintains a machine-readable record of which
fills changed between charter revisions. It refuses a revision whose
changed fills no session reviewed. The charter declares one
consistency pair. The pair is the lock record's fill hashes against
the charter's current fills. The check verb diffs it.

The check is not one of the grammar's eight classes. The grammar has no
revision-record slot, and this charter adds none. The check operates on
the lock record, and it reports the fault kind review-lock.

### 5.1 The record's form

The record sits beside the charter, at the path the declarations name.
It is a JDN file, the lane's machine-record form (`got-ledger-vocab-v2.jdn`
is the precedent). It carries at most one entry per fill row, sorted by slot id.

| field | value |
| --- | --- |
| slot | the slot id, such as GOT-S12 |
| fill | the byte hash of the value cell and the status, with runs of whitespace collapsed to one space |
| status | recorded, reviewed or stale |
| reviewer | the review token, empty on a recorded fill |
| revision | the charter's byte hash at the recorded revision |

The four states of section 5.2 are row states. An absent row carries
no entry, so it carries no status.

The fill hash is SHA-256 over the UTF-8 bytes of the normalised value
cell and status, hex-encoded. The revision hash is SHA-256 over the
charter's UTF-8 bytes at the recorded revision, hex-encoded. The value
cell and the status are joined by one newline. The section 13 blobs are
git blob hashes.

The fill hash normalises first, then hashes once. Two runs over
one charter produce one byte-identical record (GOT-S10).

### 5.2 The revision state machine

One fill row moves through four states. The transitions are the record
verbs, and the spec set pins them (section 9.2).

1. Absent: the record carries no entry. The check refuses it.
2. Recorded: the record carries the current fill. A review has not
   happened.
3. Reviewed: a session read the fill, and the entry names its token.
4. Stale: the entry's hash differs from the current fill. The check
   refuses it.

A change to a reviewed fill makes the row stale. The record verb then
writes the current fill and returns the row to recorded, so the diff
shows the change.

### 5.3 The refusal rule and the frozen verb

The check verb is read-only. It refuses an absent fill, a stale fill
and a fill whose status is recorded. A refused fill is a review-lock
fault, and the run exits zero.

The record verb writes the changed fills as recorded. It reports them
as witness lines and exits zero. A review then names the token and
writes the reviewed status.

The frozen verb is the CI form. It records nothing and fails wherever
the record would change. It refuses an absent fill and a stale fill.
The frozen verb refuses an absent or stale record as a gate refusal
and exits two. That is the analogue of the frozen-CI fail-closed mode
of the source review (harvest row 12).

The frozen verb guards the record's currency. The check verb guards the
review. CI runs both.

### 5.4 The trace lane

The record is a state log, so it carries the trace lane (GOT-S25). A
revision sequence is a trace, and the comparison is state-equivalence
per step. The ITF shapes are records, lists and strings. A step
divergence is a claim fault on the trace-equivalence claim.

The trace lane is also a spec-first obligation. The Quint module Q3
pins the state machine, and its traces are the reference traces
(section 9.2).

## 6. The input contract

The checker accepts three inputs: the charter file, the lock record and
the pinned grammar. The grammar is the registry's source, so a run
without it cannot start. A class run reads the charter and the pinned
grammar, and the lock record is optional. The three lock verbs read the
lock record beside the two class-run inputs. The frozen verb is the
class run's CI form.

### 6.1 The declarations

The checker reads the declaration block at the charter's head. The
block names the class, the slots, the terms, the artefacts, the count
bindings, the consistency pairs, the top section and the pins (grammar
section 8).

The block is the conformance config (the routed item GOF-009). The
charter declares its own surfaces and no second copy exists. The
checker derives the class's mandatory slot set and every closed axis
set from the pinned grammar. The derivation is the enumeration-binding
rule (grammar section 4.1, harvest row 1).

### 6.2 The refusals

The four refusal kinds are the input boundary (GOT-S03). Each entry and
construct refusal names its requirement and a reachable fixture. The
gate and run-level kinds carry no fixture.

| kind | trigger | exit code | fixture |
| --- | --- | --- | --- |
| entry | no fill table, no declared class, an unknown class, an unreadable input | 2 | the entry-refusal mutants |
| construct | an omission no class names, such as an omitted section, or a row or line that does not parse | 1 | the construct-refusal mutants |
| gate | a missing grammar pin, a missing top-section declaration, a missing corpus pin, an unresolvable record schema, or an absent or stale record under the frozen verb | 2 | none, per grammar section 4.1 |
| run-level | the run did not complete | 3 | none, per grammar section 4.1 |

An omitted section is a construct refusal (GOT-S05). The mandatory
prose-section set is the declared set in section 4.2, and a missing
number in that set is an omitted section. An omission a
class names as a fault reports as that class's finding. The construct
refusal names an omission no class names. The checker never accepts an
omission silently.

### 6.3 The report and the error surface

A fault line carries the kind, the line anchor, the slot or clause and
the message. A witness line carries the kind attest, the anchor and the
duty. A refusal line carries the kind, the input path and the reason.

The checker reports one refusal line. The refusal kinds rank in the
run's stage order: entry, then pre-parse gate, then construct, then
post-parse gate, then run-level. A kind's rank is the order of its
earliest stage. The kind ranks are entry, gate, construct and
run-level. The first trigger reached is reported.

The grammar pin, the top-section declaration and the record schema are
checked at the pre-parse gate. The corpus pins and the frozen verb's record
check run at the post-parse gate.

The summary line carries the counts by kind and the total. The run ends
with the marker CHECKER END-MARKER. A run without the marker is a
crashed run, and the harness reports it as one.

The report is deterministic. Findings sort by the slot order, then the
class order, then the line anchor (GOT-S04). Two runs over one input
produce byte-identical reports (GOT-S10). A run that completes and
reports findings exits zero. A construct refusal exits one, an entry or
gate refusal exits two, and a run that does not complete exits three
(D10).

## 7. The acceptance criteria

Every criterion binds an artefact this project controls and a checkable
predicate (C6). No third-party artefact gates a criterion.

The reference artefact is the corpus cell's pinned report (GOT-S07).
The observed artefact is the charter under test.

### 7.1 The criteria

AC1. On the conformant DC-1 cell, the checker reports zero faults and
six witness lines. The cell is the pinned probe charter of section 7.2.

AC2. On the adopted DC-1 cell, the checker reports the pinned baseline,
fifty-eight slot faults and one hundred and fourteen witness lines.
The itf-janet charter is the cell.

AC3. On the adopted DC-2 cell, the checker reports the pinned baseline,
eighty-six slot faults and one hundred and seven witness lines. The
qocq slot table is the cell.

AC4. On the two pre-grammar charters, the checker refuses at the entry
boundary. It exits two with one entry refusal line per file and no
fault kind. The two files carry no fill table, and that state is their
known state under the grammar.

AC5. Every fault kind has one mutant cell, and the mutant yields exactly
one finding of that kind at the expected anchor. The mutant set has
eleven cells, nine for the fault kinds and two for the entry and
construct refusals.

AC6. Two consecutive runs over one input produce byte-identical reports.
A charter whose fill rows arrive in shuffled order produces the same
finding order.

AC7. The check verb refuses an absent, stale or recorded fill as a
review-lock fault, and the run exits zero. The record verb writes and
exits zero. The frozen verb writes nothing. It refuses an absent or
stale record as a gate refusal and exits two.

AC8. The record round-trips. Recording an unchanged charter changes no
record byte, and a reviewed fill keeps its status across a re-record.

AC9. The spec set's three modules pass `quint verify` and the
`quint-audit` lint, and the test suite mirrors every invariant. The lock
record's ITF traces replay under the state-equivalence comparison.

AC10. The checker's own C6 run over this charter reports zero criterion
faults. Every criterion above names an artefact and a predicate.

### 7.2 The corpus cells

The corpus is the farm's four charters plus the conformant cell. The
pins are byte hashes of the blobs at their stated revisions.

| cell | document | pin | class | the pinned report |
| --- | --- | --- | --- | --- |
| conformant DC-1 | `got-reference-probe-contract-throwaway.md` | P2 | DC-1 | zero faults, six witnesses |
| adopted DC-1 | `itf-janet/requirements.md` | P3 | DC-1 | fifty-eight slot faults, one hundred and fourteen witnesses |
| adopted DC-2 | `qocq/specs/slot-table.md` | P4 | DC-2 | eighty-six slot faults, one hundred and seven witnesses |
| pre-grammar | `itf-ocaml/requirements.md` | P5 | none | one entry refusal |
| pre-grammar | `quint-check-trace/requirements.md` | P6 | none | one entry refusal |

The two adopted cells carry known deviations from the amended SC0. The
baselines are the known-good states of the adopted decisions, not a
claim of conformance. A divergence from a baseline is a claim fault
on the corpus comparison. The counts are re-derived by the
tablecheck instrument. The
corpus-binding rule classifies both adopted populations row by row.
Every fill row is format-owned, so both baselines count SC0 parse
faults only. The corpus carries no DC-3 cell. The class-set derivation
is spec work in Q1. The first live DC-3 charter is the conditional-row
shape's test.

The conformant cell is the positive control. It carries 27 rows, two
OPEN rows and six N/A rows, and it passed the reference arm's sixteen
probe checks.

### 7.3 The mutant set

The mutant set is one named cell per fault kind, plus one per fixtured
refusal kind. Each cell is a copy of the conformant cell with one fault
introduced. A cell that yields no finding, or more than one, refutes
the class's claim (GOT-S09). The refuted claim becomes a spec
obligation.

The mutant cells are the reachable subjects of every fault kind
(GOT-S15). The review-lock mutant pairs the conformant record with a
copy of the conformant cell. The copy changes one fill, so the changed
fill is stale. The S1 cells reach the remaining entry and gate shapes.
An S7 report-line cell reaches the unparsed row.

## 8. The non-goals

The checker does no prose judgement beyond the machine-checkable
properties. It checks no claim's truth and no argument's quality.

The checker never edits a charter. It reports, and the author lands.

The checker interprets no grammar rule beyond the settled rulings. A
defect in the grammar is an escalation to the owner, never a local
reading.

The checker never amends the grammar. A new slot or a new class is
owner work under grammar section 17.

The checker does not repair the pre-grammar charters. Their missing
tables are named entry refusals, not a repair queue.

The lane does not publish or push. The charter and its records stay in
the documentation tree.

## 9. The verification arc

The arc runs the house ladder: the flash arm heals, the strong arm
verifies and the reference arm measures. The stopping rule governs the
fix rounds (the battery protocol).

### 9.1 The charter's own battery

The flash arm reads this charter against the grammar and lands every
doctrine-decidable finding in-arm. The strong arm verifies the healed
charter on a fresh clone and never self-fixes. The reference arm runs
last and reports the slip tally.

The ladder closes on the reference arm's clean run with zero findings
of any severity. That is the grammar ladder's closure form.

Each arm's closing instrument is named upfront. The flash arm closes on
the four gates of section 9.4. The strong arm closes on the same gates
plus an independent citation sweep. The reference arm closes on the
corpus probe.

### 9.2 The spec-first phase

The spec set runs before the implementation. It pins the checker's
formal content in three Quint modules.

Q1 models the fill table's completeness rules. Its state is the table
index, the fault set, the consistency set, the pair-order result and the
phase. The tables are constants. Its predicates are the class sets, the
status rules and the carrier and affected-slot rules.

Q2 models the refusal taxonomy. It pins the kinds, the stages and the
total precedence order.

Q3 models the review lock's revision state machine. It pins the four
states, the transitions and the invariants: no reviewed fill without a
token, no reviewed fill with a stale hash and no frozen write.

Every module passes `quint verify` and the `quint-audit` lint. The
test suite mirrors each invariant against the implementation. The
routing split is stated in section 3: the state-machine clauses route
to the Quint predicate and the shape and classification clauses route
to the conformance config.

### 9.3 The implementation series

The S-series follows the spec phase. Each slice lands green with its
closing instrument.

| slice | content | closing instrument |
| --- | --- | --- |
| S0 | the fill-table parse and SC0 | the tablecheck instrument on this charter and the corpus baselines |
| S1 | the input contract and the declaration block | the entry and gate refusal cells |
| S2 | the six SC1 rules | six mutant cells |
| S3 | C1 and C2 | the term and ruling cells |
| S4 | C3 and C6 | the claim and criterion cells |
| S5 | C4 | the reference cells and the citation instrument |
| S6 | C5 | the pair cells |
| S7 | the report form, the order and the determinism | the byte-identity run |
| S8 | the lock record and its three verbs | the lock cells and the Q3 traces |
| S9 | the corpus run and the baselines | the five corpus cells |

### 9.4 The gates

The charter passes four gates in fresh processes: the document triad,
the STE check, the citation check and the tablecheck instrument. The
counts re-derive against the grammar's baseline.

The battery and the spec phase follow this CR's close-out. The charter
does not claim their results.

## 10. The decision register

Every in-charter choice carries a doctrine verdict (the doctrine's
classification mandate). Each verdict names the two readings and the
criterion that separated them.

| id | decision | the readings | the separating criterion | citation |
| --- | --- | --- | --- | --- |
| D1 | The checker reports findings and never edits | findings alone, or findings plus repair | fail-closed: repair would hide a fault in a mutation | the CR brief, item 6; section 8 |
| D2 | The kind set is one kind per class plus the refusals and the witness | one kind per class, or one generic finding kind | determinism: the kind is a pure function of the class | grammar section 8; section 4 |
| D3 | The SC1 inventory is the six landed cross-slot rules | the composed inventory, or an open set | fail-closed: an open set leaves a rule unchecked | grammar section 8; section 4.1 |
| D4 | The conformance config is the charter's own declaration block | a separate config file, or the charter's declarations | determinism: one copy cannot drift from the document | grammar section 8; section 6.1 |
| D5 | The lock tracks every fill row, N/A included | every row, or the FILLED rows | truth: an N/A reason change is a decision change | grammar section 5; section 5.1 |
| D6 | The check refuses any fill whose status is recorded | refuse recorded fills, or pass them | fail-closed: a recorded fill is unreviewed | section 5.3 |
| D7 | The lock carries the trace lane | a trace lane, or none | truth: the record is a state log, so a comparison exists | grammar section 4.7; section 5.4 |
| D8 | The routing split follows the grammar's boundary | the grammar's boundary, or a per-clause choice | determinism: the boundary is a stated rule, not a preference | grammar section 15; section 3 |
| D9 | The four-prompt gap is a witness, not an SC0 fault | a fault, or a witness | truth: SC0's fault list is closed and the prompts are a review duty | grammar section 4.6; section 4.2 |
| D10 | The exit codes separate findings from refusals | four codes, or two | fail-closed: a broken run must not read as a faulty charter | section 6.2 |
| D11 | The action-body family takes N/A rows | N/A rows, or filled rows | truth: the subject carries no action body | grammar section 5; section 2 |
| D12 | The corpus cells pin baselines, not a clean claim | baselines, or an expected-clean cell | truth: the adopted cells carry measured deviations | section 7.2 |
| D13 | The report is byte-regenerable | byte-exact, or semantic | determinism: a sorted report is a pure function of the input | grammar section 4.2; section 6.3 |
| D14 | The review-lock check adds one fault kind outside the eight classes | a ninth fault kind, or the check reports an existing kind | determinism: the kind is a pure function of the check | grammar section 8; section 4; section 5 |

No verdict is a tie. No decision was escalated, and no settled grammar
ruling was re-decided.

## 11. The glossary

The glossary defines each term once (GOT-S16). The canonical forms
follow the standard vocabulary (grammar section 13).

- charter: a document written under the grammar, with a fill table and
  a declared class.
- fill row: one row of the fill table, one per mandatory slot.
- finding: one report line that a class rule raised.
- fault: an admitted surface form of finding in the grammar's own
  usage. A fault line is a finding.
- witness line: one report line that names a review duty and never
  gates.
- refusal: the checker's stop under one of the four refusal kinds,
  from the refused input to the run that did not complete.
- kind: the finding kind or the refusal kind of one report line.
- report: the checker's output for one run, with its fault lines, its
  witness lines, its summary line and its end marker.
- lock record: the machine-readable revision record of section 5.
- SHA-256: the hash algorithm the fill and revision hashes use
  (section 5.1).
- review token: the session or person name that a reviewed fill
  carries.
- supersession list: the charter's ruled term replacements; the list
  names frozen mode, superseded by the frozen verb.
- document class: one of DC-1, DC-2 and DC-3 (grammar section 5).
- conformance config: the charter's declaration block, which the
  checker reads.
- clause: one decided element of a contract (grammar section 3).
- routing row: one row of the routing table, one per clause.
- lowered machine form: the machine artefact a contract emits beside
  its prose (grammar section 3).
- mutant cell: one corpus cell with one fault introduced.
- DC-1: the requirements charter class.
- DC-2: the specification document class.
- DC-3: the change request class.
- GOF-008: the routed SC1 inventory item, settled in section 4.1.
- GOF-009: the routed input declaration item, settled in section 6.1.

## 12. The count bindings

Each count binds to one artefact (GOT-S11). The artefacts are this
file's surfaces and the instrument's output.

| count | value | artefact |
| --- | --- | --- |
| slot identifiers in the grammar registry | 29 | the registry tables, parsed by the instrument |
| fill rows in this charter | 27 | the fill table in section 2 |
| FILLED rows | 22 | the fill table's status column |
| N/A rows | 5 | the five action-body rows |
| OPEN rows | 0 | the fill table's status column |
| classes | 8 | the class table in section 4 |
| SC1 rules | 6 | the inventory in section 4.1 |
| fault kinds, witness kinds, refusal kinds | 9, 1, 4 | the kind set in section 4 |
| lock states | 4 | the state machine in section 5.2 |
| routing rows | 25 | the routing table in section 3 |
| routed planned, deferred, checked-now | 22, 3, 0 | the routing table's coverage column |
| acceptance criteria | 10 | section 7.1 |
| corpus cells | 5 | the corpus table in section 7.2 |
| glossary terms | 23 | section 11 |

## 13. Pins and sources

The pins are byte hashes of the git blobs at the stated revision
(GOT-S12). A missing pin is a gate refusal.

| pin | revision | blob |
| --- | --- | --- |
| P1 the grammar | `0.1.0` | `9bbe2c031a44257935f3a42902525e63676dfdcb` |
| P2 the conformant cell | `0.1.0` | `df234703c08244332fdba956b02eb1c50e45ce0d` |
| P3 the itf-janet charter | `0.1.0` | `22125d0baf78275958059177ef3c9e6678ed5673` |
| P4 the qocq slot table | `0.1.0` | `9dada0114f05319f4f0efc10258172428d1aeb1b` |
| P5 the itf-ocaml charter | `d44db9e` | `01a2d3a2ee98db751e7afabecd355c73e7cd8d96` |
| P6 the checktrace charter | `0.1.0` | `5be720c110410ea5830af456f25cec319d38c58b` |

The grammar sections cited by this charter are sections 3, 4, 4.1 to
4.4, 4.6, 4.7, 5, 6, 8, 11, 13, 15 and 17. Every GOT-S id in this file
resolves against the registry at the pinned revision.

The sources are the CR brief, the reference outcome, the harvest, the
Vibestack review and the four farm charters. The grammar governs where
the two disagree.
