# The Qocq subset-expansion charter

Status: requirements charter, written 2026-12-06 for the Qocq roadmap lane.
The governing grammar is the Trace Charter grammar at `0.1.0` (pin P1).
The document class is DC-1, the requirements charter class (grammar section 4).
The charter is composed from the gap survey (pin P2) and the roadmap note.

The charter carries a twenty-seven row fill table, a fourteen row routing
table, a decision register and a glossary. It cites the grammar section
under every rule.

## The declaration block

The checker reads these declarations from the charter. The block is the
conformance config for this document (grammar section 9).

| declaration | value |
| --- | --- |
| document class | DC-1 |
| slots | the fill table in section 2 |
| term registry | section 11 |
| artefact set | the GOT-S10 row in section 2 |
| count bindings | section 12 |
| consistency pairs | section 5 |
| review record | `qocq-roadmap-outcome.md` |
| top section | 13 |
| grammar pin | the tag `0.1.0`, pin P1 in section 13 |
| corpus pins | pins P2 to P6 in section 13 |

## 1. What the roadmap is for

Qocq translates a documented subset of Quint into Gallina and refuses
every other construct with one code. The gap survey measured four
published specification sets against that subset. No file in the four
sets reaches emit today. The module layer refuses first, and the
collection layer carries the rest.

This charter states the requirements for the subset expansion. It
governs the accepted domain, the refusal surface and the proof closure
of the translator. It does not design the implementation.

Every claim in this charter covers every construct of the four pinned
specification sets at their published commits. That sentence is the
domain sentence of GOT-S19.

The raw material is the gap survey (pin P2) and the roadmap note. Where
the two disagree, the survey's evidence governs.

## 2. The fill table

The table has one row per mandatory DC-1 slot (grammar section 4). It
carries twenty-seven FILLED rows, no OPEN row and no N/A row. The
residue location row is FILLED with the separate-file ruling, and the
residue inventory is pinned in section 13.

Every value cell lists one entry per axis in registry order. Every
evidence cell leads with the origin token and answers the four prompts.

| slot | value | evidence | status |
| --- | --- | --- | --- |
| GOT-S01 | domain: accept-iff total; node disposition: accept, entry-refuse, construct-refuse; skip: forbidden. The accepted domain is the scalar core plus the seven capabilities of section 4, and every other construct is refused with one code | agent; section 4; the gap survey's subset table; grammar section 6.1; rationale: the survey classifies every construct family row by row, so the domain closes; priority: high; owner: agent; risk: the temporal layer is excluded and every temporal construct is refused | FILLED |
| GOT-S02a | assignment count: one. The one-step rule assigns each state variable once per action | agent; section 4; the gap survey's subset table (the one init, one step and named sub-actions row); grammar section 6.1; rationale: the translator admits one state machine and the one-step rule fixes one assignment per variable, a narrowing of the survey's admitted shape recorded in section 4; priority: none; owner: agent; risk: a nondeterministic draw may assign a drawn value, and the count stays one | FILLED |
| GOT-S02b | coverage: all. Every action assigns every state variable | agent; section 4; the gap survey's subset table (the one init, one step and named sub-actions row); grammar section 6.1; rationale: the one-step rule gives every variable one assignment per action; priority: none; owner: agent; risk: none | FILLED |
| GOT-S02c | body form: conjunctive. Each action body is one conjunction and an admitted draw becomes a step relation | agent; section 4; the gap survey's subset table (the one init, one step and named sub-actions row); grammar section 6.1; rationale: one conjunctive body keeps the step relation expressible; priority: none; owner: agent; risk: a nested disjunction is refused as a construct | FILLED |
| GOT-S02d | read: state read allowed; uniqueness: at most one. A step body reads the state and a module carries one init and one step | agent; section 4; the gap survey's subset table (the one init, one step and named sub-actions row); grammar section 6.1; rationale: the translator admits one machine with one init and one step; priority: none; owner: agent; risk: a library entry carries no machine and takes no body | FILLED |
| GOT-S02e | typecheck boundary: classification refuses. The classifier refuses an unsupported construct with one code before the typecheck | agent; section 4; the gap survey's subset table (the one init, one step and named sub-actions row); grammar section 6.1; rationale: the ranking in the classifier decides the refusal before Gallina sees the term; priority: none; owner: agent; risk: none | FILLED |
| GOT-S03 | kind: entry, construct, gate, run-level; detail cell: named; unreachable code: none. An entry refusal covers an unreadable or non-ASCII source and a construct refusal carries one code | agent; section 7; the gap survey's finding table; grammar section 6.1; rationale: the four kinds cover the input boundary and every in-document refusal; priority: none; owner: agent; risk: none | FILLED |
| GOT-S04 | order: total; selector: one deterministic rule; rank statement: once. The classifier prints the highest obstruction, so one total order over the codes decides every report | agent; section 7; the gap survey's ranking table; grammar section 6.1; rationale: one deterministic selector settles every competing code; priority: none; owner: agent; risk: none | FILLED |
| GOT-S05 | disposition: construct-refuse; overstatement argument: required sentence. An unsupported construct is refused and never accepted silently. A clean emit says the construct is admitted, not that the invariant is proved | agent; section 7; section 1; grammar section 6.1; rationale: a refusal is a named code and the report states its own limit; priority: none; owner: agent; risk: none | FILLED |
| GOT-S06 | order: ordered attempts; each step: kernel fact; terminal fallback: obligation. The emitter tries a kernel fact first and leaves the residue as an obligation | agent; section 4; grammar section 6.2; rationale: the proof closure ends in an obligation and never in a refusal; priority: high; owner: agent; risk: the residue stays explicit and unproved | FILLED |
| GOT-S07 | claim: pair; artefact pair: both named. The observed artefact is the emitted proof and the reference artefact is the bounded model-check result | agent; section 4; grammar section 6.2; rationale: the showcase compares a bounded check with a kernel-checked proof; priority: high; owner: agent; risk: the two artefacts cover one invariant, not every trace | FILLED |
| GOT-S08 | location: separate file; naming: explicit token. The residue inventory lives in `qocq-roadmap-residue.md` and the charter pins it by digest | person; the owner ruling of 2026-12-06 in the fill brief (option 2); section 4; grammar section 6.2; rationale: the owner ruled the separate-file location and a separate file keeps the two artefacts apart; priority: high; owner: the project owner; risk: the residue edits never touch the charter's bytes | FILLED |
| GOT-S09 | condition: one lemma closes; fallback: obligation. One disagreeing fixture refutes a capability and the refuted claim becomes an obligation | agent; section 6; grammar section 6.2; rationale: a single counterexample closes the refutation and the remedy is an obligation; priority: none; owner: agent; risk: none | FILLED |
| GOT-S10 | covers: both; regeneration: byte-exact. The inputs are the four spec sets and the corpus and the outputs are the proof and the refusal report | agent; section 13; grammar section 6.2; rationale: both sides are pinned artefacts and the report regenerates byte-exactly; priority: none; owner: agent; risk: none | FILLED |
| GOT-S11 | binding: one artefact per count; home: table. Each count in section 12 binds to one artefact | agent; section 12; grammar section 6.3; rationale: one artefact per count removes the stale-copy class; priority: none; owner: agent; risk: none | FILLED |
| GOT-S12 | pin: byte hash; missing pin: refusal; regeneration: full. The survey and the grammar pin by blob hash, and the four spec sets pin by their commits | agent; section 13; grammar section 6.3; rationale: a byte hash over the pinned blob is the strongest available pin; priority: none; owner: agent; risk: an upstream commit pin carries no local bytes | FILLED |
| GOT-S13 | pins: tool, producer, evaluator, library; location: header, prose. The qocq tool, the Quint producer, the Rocq evaluator and the MathComp library are not pinned by this charter, and section 13 carries no tool pin. The gap survey's limits record Quint 0.34.0 | agent; section 13; the gap survey's limits; grammar section 6.3; rationale: the tool, the producer, the evaluator and the library decide the report; priority: none; owner: agent; risk: the qocq version is unpinned until the first expansion release | FILLED |
| GOT-S14 | oracle: external; unit: values; independence: separate implementation. The oracle is the Quint producer and the four published spec sets, and the classifier reads its codes from the code table | agent; section 4; section 13; grammar section 6.3; rationale: the codes derive from the grammar of the survey, not from the implementation; priority: none; owner: agent; risk: none | FILLED |
| GOT-S15 | subject: fixture, test cell; disposition: reachable. Every refusal code has one fixture and every accepted family has one classifier cell | agent; section 7; grammar section 6.3; rationale: a code with no cell is an unreachable claim; priority: none; owner: agent; risk: none | FILLED |
| GOT-S16 | definition: glossary; synonyms: flagged. Section 11 defines each term once and the survey supplies the canonical forms | agent; section 11; grammar section 6.4; rationale: the glossary removes the near-synonym class at the source; priority: none; owner: agent; risk: none | FILLED |
| GOT-S17 | rulings: data; sweep: none. The code table and the capability list are data, and no term is superseded in this document | agent; section 4; grammar section 6.4; rationale: the rulings are data the translator reads, and the document supersedes no term; priority: none; owner: agent; risk: none | FILLED |
| GOT-S18 | form: two readings plus ruling target; status: settled; provenance: agent. No capability row stays open, and the fill table carries no OPEN row | agent; section 10; grammar section 6.4; rationale: the grammar derives the status from the fill table's OPEN rows and the residue ruling closes the last one; priority: none; owner: agent; risk: none | FILLED |
| GOT-S19 | domain: universal; domain sentence: present. Every capability claim covers every construct of the four pinned spec sets | agent; section 1; grammar section 6.4; rationale: the domain sentence bounds every claim in one place; priority: none; owner: agent; risk: none | FILLED |
| GOT-S20 | refs: section, id, artefact; anchor uniqueness: unique; staleness: tree-pinned. Every slot id resolves against the pinned grammar and every section reference resolves here | agent; section 13; grammar section 6.4; rationale: the tree-pinned grammar makes a stale citation a named fault; priority: none; owner: agent; risk: none | FILLED |
| GOT-S21 | scope: in scope, non-goal, deferred with owner; routing: named owner. The capability stack is in scope. The temporal layer is a non-goal, and its owner routing records the owner ruling of 2026-12-06. The per-spec strengthening is a non-goal owned by the spec sets' own authors. The showcase selection is deferred to the project owner | agent; section 8; section 10; grammar section 6.4; rationale: every deferral names its owner and its reason and a non-goal names its owners; priority: none; owner: agent; risk: the temporal non-goal's target is a trimmed copy of the pinned file | FILLED |
| GOT-S24 | backend per clause: Quint predicate, conformance config, pin and drift gate, none; coverage class: checked-now, checked-with-a-planned-instrument, deferred-with-evidence; lowering artefact: present beside the prose. The routing section is section 3 | agent; section 3; grammar section 6.6; rationale: the backends follow the grammar's routing boundary; priority: none; owner: agent; risk: none | FILLED |
| GOT-S25 | comparison: none; observable surface: free prose. The roadmap compares a bounded check with a kernel proof per invariant and it carries no trace lane | agent; section 4; grammar section 6.6; rationale: the product is a proof per invariant, not a trace comparison; priority: none; owner: agent; risk: none | FILLED |

### 2.1 The slot register

The register defines each slot id this file cites. The definitions are
the grammar's registry names (grammar section 6).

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

The table has one row per clause (grammar section 6.6). A row names the
slot, the backend, the coverage class and the lowered machine form. The
backends follow the grammar's boundary: a state-machine clause routes to
Quint, and a shape or classification clause routes to the conformance
config (grammar section 8).

| clause | slot | backend | coverage class | the lowered machine form |
| --- | --- | --- | --- | --- |
| the accepted domain and the one ranked code | GOT-S01 | conformance config | checked-now | the classifier |
| the multi-module input and the library entry | GOT-S01 | conformance config | checked-with-a-planned-instrument | the module fixtures |
| the quantifier and lambda translation | GOT-S01 | conformance config | checked-with-a-planned-instrument | the quantifier fixtures |
| the nondeterministic step relation | GOT-S02c | conformance config | checked-with-a-planned-instrument | the draw fixtures |
| the match translation | GOT-S01 | conformance config | checked-with-a-planned-instrument | the variant fixtures |
| the collection layer | GOT-S01 | conformance config | checked-with-a-planned-instrument | the collection fixtures |
| the scalar residue | GOT-S01 | conformance config | checked-with-a-planned-instrument | the arithmetic fixtures |
| the proof closure | GOT-S06 | Quint predicate | checked-with-a-planned-instrument | the proof-closure model |
| the pinned spec sets and the survey | GOT-S12 | pin and drift gate | checked-with-a-planned-instrument | the pins table |
| the temporal layer | GOT-S21 | none | deferred-with-evidence | N/A with the reason: no machine backend applies and showcase 4's target is the trimmed `main.qnt` with the three temporal declaration blocks removed |
| the per-spec invariant strengthening, a non-goal | GOT-S21 | none | deferred-with-evidence | N/A with the reason: no machine backend applies and the spec sets' own authors own the work |
| the showcase selection | GOT-S21 | none | deferred-with-evidence | N/A with the reason: no machine backend applies and no rule decides whether a spec set is worth a showcase |
| the residue location decision | GOT-S08 | none | deferred-with-evidence | N/A with the reason: no machine backend applies and the location decision is a document-form choice |
| the trace-equivalence decision | GOT-S25 | none | deferred-with-evidence | N/A with the reason: no machine backend applies and the comparison decision is none, so the charter carries no trace lane (D7) |

The counts are one checked-now, eight checked-with-a-planned-instrument
and five deferred-with-evidence.

The slot column names the fill-table slot whose decision the clause implements.
The backend column names the checking instrument. The coverage class names the
evidence state: checked-now and checked-with-a-planned-instrument name a
backend, and deferred-with-evidence names human judgement with its reason
recorded (grammar section 8.3). A non-goal clause with no machine backend
therefore takes the deferred-with-evidence class, and its scope decision sits
in section 8 and GOT-S21.

Each deferred row carries a recorded transformation attempt (grammar section
5.2, duty 5). The attempts are the standard vocabulary, the farm's rule
inventories and the survey's construct ranking with its occurrence counts. For
the temporal layer, the survey ranks `always` at rank 17 and no rule decides
whether an excluded layer's demand outweighs its refusal cost. For the per-spec
invariant strengthening, the standard vocabulary and the farm's rule
inventories name no rule, and no rule decides whether a proof obligation is
worth closing by hand. For the showcase selection, the survey's ranking
measures construct demand and not spec-set value, and no rule decides whether a
spec set is worth a showcase. For the residue location, the standard vocabulary
and the farm's rule inventories name no rule, and the owner ruled the
separate-file location (D6). For the trace equivalence, the standard vocabulary
and the farm's rule inventories name no rule, and no rule decides a trace
comparison when the comparison decision is none (D7). The five rows carry the
deferred-with-evidence class with the attempts recorded.

## 4. The capability stack

The stack is the build order. Every capability is wanted by all four
spec sets, so one build order serves all of them. The capability list is
the accepted domain's expansion.

| capability | what it admits | the survey finding it answers |
| --- | --- | --- |
| multi-module input | import and instance declarations, and a library entry with no machine | QGS-001 and QGS-002 |
| quantifiers and lambda | forall, exists and the lambda form, with the Gallina translation scheme | QGS-008; the survey's construct ranking, rank 2 (851 occurrences) |
| nondeterministic draws | a draw from a state set, with any and oneOf as step relations | QGS-007 |
| match on variants | the match form and its refusal row | QGS-011 |
| the collection layer | union, filter, size, powerset, mapBy, fold, subseteq and exclude on MathComp-backed sets | QGS-009 |
| the scalar residue | division, modulo, power, const, plain def, map values and the `get()` reader, List and concat, payload variants and the `Option[...]` type, and record-element sets | QGS-004, QGS-006, QGS-010, QGS-012, QGS-013, QGS-014 and QGS-015 |
| proof closure | the base case and the step emitted as obligations, with the residue explicit | the survey's invariant counts (section 9) |

The four spec sets carry residue beyond the shared stack. The residue
inventory in `qocq-roadmap-residue.md` (pin P7) lists one section per
spec set, with each item's source and its destination class. An item's
class records the survey's routing and not a schedule.

The strengthening of each spec's own invariant set stays human work over
MathComp. This charter does not plan that work.

The machine shape narrows the gap survey's subset row, which admits one init,
one step and named sub-actions. The one-step rule fixes one assignment per
state variable per action. The survey pin in section 13 makes a change to that
row a named change.

The showcase order is fixed. ChonkyBFT is first: its inductive invariant
is the unfinished work and the comparison is a bounded check against a
kernel-checked proof. Aztec is second, HotShot third and ZKsync fourth.
Showcase 1 needs the tuple family and the inductive port before its target
files emit. The residue inventory (pin P7) records both.

The stack follows the survey's construct ranking with one recorded deviation:
the draws (rank 11) precede match (rank 5). The stack orders by dependency and
the ranking orders by demand. Every action needs its step relation, and a draw
is a step relation. Match refines a body that the step relation already
carries. Section 1 makes the survey's evidence govern, so the deviation is
recorded here.

### 4.1 The survey findings

The capability table cites one survey finding per surface. The register
defines each cited finding once.

- QGS-001: multi-module input.
- QGS-002: a library entry with no machine.
- QGS-004: the const declarations.
- QGS-006: the plain def declarations.
- QGS-007: draws from a state set.
- QGS-008: quantifiers.
- QGS-009: set algebra and combinators.
- QGS-010: map values.
- QGS-011: match.
- QGS-012: division, modulo and power.
- QGS-013: List and list operations.
- QGS-014: set types with record or int elements.
- QGS-015: sum variants with payloads.

## 5. The consistency pairs

The charter declares one pair. The capability list in section 4 and the residue
inventory in `qocq-roadmap-residue.md` must together name the same surfaces as
the gap survey's finding table. QGS-009's family splits across the two
artefacts: the capability list names the shared operators and the residue
inventory names the per-set operators. QGS-014's surface is an entry of the
capability list. The survey pin in section 13 fixes the survey's bytes, so a
drift between the lists is a named change.

The pair is checked at authoring time by the survey comparison. No lock
record exists for this charter, so the machine pair check is not armed.

## 6. The acceptance criteria

Every criterion binds an artefact this project controls and a checkable
predicate (C6). No third-party artefact gates a criterion.

AC1. On the pinned ChonkyBFT files, the classifier of section 3 reports
one code per file and refuses every entry.

AC2. The capability table in section 4 carries one row per shared
capability and each row names its survey finding.

AC3. The fill table in section 2 carries one row per mandatory slot and
the checker reports zero faults.

AC4. The routing table in section 3 carries one row per clause and every
row names its four attributes.

AC5. The showcase order in section 4 names ChonkyBFT first and matches the
order the roadmap note records.

AC6. The pins table in section 13 pins the grammar and the survey by
blob hash and a missing pin refuses the run.

AC7. The refusal surface in section 7 lists the four refusal kinds and
every entry or construct kind names a fixture.

## 7. The refusal surface

The translator stops an input at four kinds. An entry refusal covers an
unreadable source, a non-ASCII byte or a source the Quint parser
rejects. A construct refusal names one unsupported declaration or
construct with its code. A gate refusal stops a run whose pinned input
is absent. A run-level refusal reports a run that did not complete.

Every entry and construct refusal names a fixture. The four kinds close
the refusal surface, and no fifth kind is added without a grammar
amendment. The detail cell is named for the entry and construct kinds
and empty for the gate and run-level kinds, which carry no input-shape
fixture.

## 8. The non-goals

The temporal layer stays out of scope, per the owner ruling of 2026-12-06
(option 1). ZKsync's temporal declarations and the always operator are
refused, and this charter does not plan them. The declarations are
declaration-separable. Showcase 4's target is the trimmed `main.qnt` with
the three temporal declaration blocks removed (lines 617-630, 823-832 and
1394-1396). The 52 state invariants stay intact in the trimmed file.

The per-spec invariant strengthening is out of scope. That work is human
work over MathComp, and it stays with the spec's own authors.

The language plan stays closed. Qocq is OCaml and the expansion does not
re-open the plan gate.

No corpus entry lands from this charter. The four spec sets stay in the
survey working area.

## 9. The verification arc

The charter's gate is the Trace Charter checker over the pinned grammar.
The command is `trace-charter run` with the charter and the grammar. A
clean run reports zero faults and one witness line per attestation slot.

The brief check and the document check run first. The style check runs
after the checker.

The adversarial battery runs in a fresh session. This charter does not
claim the battery's results.

## 10. The decision register

Every in-charter choice carries a doctrine verdict (the doctrine's
classification mandate). Each verdict names the two readings and the
criterion that separated them. The residue location carries the owner's
ruling.

| id | decision | the readings | the separating criterion | doctrine verdict | citation |
| --- | --- | --- | --- | --- | --- |
| D1 | The accepted domain is the survey's admitted families plus the seven capabilities | accept-iff total, or enumerated refusals | the survey classifies every family row by row, so the domain closes | DOCTRINE-DECIDABLE | the gap survey's subset table |
| D2 | The shared stack is the build order | the shared capabilities, or one spec set first | all four sets need every shared item | DOCTRINE-DECIDABLE | section 4 |
| D3 | The refusal carries one ranked code | one ranked code, or one code per construct | the classifier prints the highest obstruction | DOCTRINE-DECIDABLE | section 7 |
| D4 | ChonkyBFT is the first showcase | ChonkyBFT first, or Aztec first | the roadmap note records the owner's priority for ChonkyBFT | DOCTRINE-DECIDABLE | section 4 |
| D5 | The residue stays an obligation | an obligation, or a refusal | the proof closure must close the residue or name it | DOCTRINE-DECIDABLE | section 4 |
| D6 | The residue location is a separate file | a separate file, or inline | the owner ruled option 2 on 2026-12-06 | DOCTRINE-DECIDABLE (owner) | the owner ruling in the fill brief; the GOT-S08 row in section 2 |
| D7 | The charter carries no trace lane | a trace comparison, or none | the showcase compares invariants, not traces | DOCTRINE-DECIDABLE | section 4 |
| D8 | The temporal layer is a non-goal | in scope, or out of scope | the owner ruled option 1 on 2026-12-06, and the declarations separate at declaration level | DOCTRINE-DECIDABLE (owner) | the owner ruling in the ruling brief; the separability fact in the fix round's outcome; section 8 |

No verdict is a tie. No decision escalates, and no settled roadmap
decision was re-decided.

## 11. The glossary

The glossary defines each term once (GOT-S16). The canonical forms
follow the survey where the survey names a surface.

- charter: this document, written under the pinned grammar with one declared class.
- fill row: one row of the fill table, one per mandatory slot.
- finding: one report line that a class rule raised.
- fault: one admitted surface form of finding in the grammar's own usage.
- witness line: one report line that names a review duty and never gates.
- refusal: the translator's stop for one unsupported or unreadable input.
- kind: the class of one refusal or one finding.
- capability: one construct family the expansion admits.
- classifier: the qocq binary that prints one ranked code per input file.
- spec set: one published Quint specification set under measurement.
- scalar core: the admitted arithmetic, record, enum and machine fragment.
- module layer: the module, import and instance declarations.
- collection layer: the set, list and map operations over admitted values.
- temporal layer: the temporal declarations and the always operator.
- nondeterministic draw: an action value chosen from a state set at run time.
- step relation: the relation between the before and after states of one step.
- residue: the proof work that the base case and the step do not close.
- proof obligation: one residue claim handed to the Rocq checker.
- proof closure: the base case and the step, emitted with the residue named.
- showcase order: the shipped sequence of the four spec sets.
- pinned commit: the published commit that fixes one spec set's bytes.
- document class: one of DC-1, DC-2 and DC-3 (grammar section 4).
- conformance config: the charter's declaration block, which the checker reads.
- clause: one decided element of a contract (grammar section 3).
- routing row: one row of the routing table, one per clause.
- lowered machine form: the machine artefact a contract emits beside its prose.
- open row: one fill row whose evidence leaves one axis open for the owner.
- deferral: one clause routed to the owner with its attempts recorded.
- non-goal: one clause the document explicitly excludes.
- survey: the gap survey, the census of the four spec sets (pin P2).
- DC-1: the requirements charter class.
- DC-2: the specification document class.
- DC-3: the change request class.

## 12. The count bindings

Each count binds to one artefact (GOT-S11). The artefacts are this
file's surfaces and the survey's tables.

| count | value | artefact |
| --- | --- | --- |
| capability families | 7 | the capability table in section 4 |
| spec sets | 4 | the pins table in section 13 |
| fill rows | 27 | the fill table in section 2 |
| FILLED rows | 27 | the fill table's status column |
| OPEN rows | 0 | the fill table's status column |
| N/A rows | 0 | the fill table's status column |
| routing rows | 14 | the routing table in section 3 |
| acceptance criteria | 7 | section 6 |
| refusal kinds | 4 | the refusal surface in section 7 |
| glossary terms | 33 | section 11 |
| consistency pairs | 1 | section 5 |

## 13. Pins and sources

The pins are git blob hashes for the local artefacts and published
commits for the upstream spec sets (GOT-S12). A missing pin is a gate
refusal.

| pin | revision | blob or commit |
| --- | --- | --- |
| P1 the grammar | `0.1.0` | `a13e62c512264535c7b8b18fc29641542c8ca43f` |
| P2 the gap survey | `f258ba2` | `a3ab8bb866fefdad054a6afad4752307618906bf` |
| P3 the ChonkyBFT spec set | `5f571c4` | `5f571c435f99c08f2db2fb4460d572819229fa93` |
| P4 the Espresso HotShot spec set | `ed6af60` | `ed6af6062f30e102977eae2e96a7197988ad3973` |
| P5 the ZKsync Governance spec set | `24db0b5` | `24db0b5e84ab0c8ba5d2cce5838531ce2ba65520` |
| P6 the Aztec Governance spec set | `6fee2e4` | `6fee2e4f6dbbe632cf62b411e344e1a008642cd7` |
| P7 the residue inventory | `sha256` | `ba084347500acfa867ac2fc4c25a9ef6098ecb604b810dd64087ba50f708263b` |

P7 is the sha256 digest of `qocq-roadmap-residue.md` in this directory. P7 is
not a corpus pin.

The grammar sections cited by this charter are grammar sections 3, 4, 5,
6, 7, 8 and 9. Every GOT-S id in this file resolves against the registry
at the pinned revision.

The sources are the gap survey, the roadmap note and the four published
spec sets. The grammar governs where the two disagree.
