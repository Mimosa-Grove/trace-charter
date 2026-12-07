# The Trace Charter Grammar: Commentary

Status: the companion document to the grammar at `grammar.md`. The grammar
defines the language. This document explains why the language takes its
present form. The commentary carries no rule of its own. A conflict between
this document and the grammar resolves in favour of the grammar.

## 1. The measured baseline

A requirements document written under the ten base rules alone can pass every
style check and still carry missing decisions.

Four high-severity findings were missing decisions. The charter had no
output-form selection procedure. It had no observation contract. Its
accept-iff predicate was not total. Its refusal inventory had gaps.

A style checklist catches reference-level defects. It cannot force a
decision. A decision nobody knew was needed stays invisible to the checklist
and to its author. The slot is the mechanism that makes the decision
unskippable at authoring time.

The target is testable: zero missing-decision findings in the first review of
a stage that uses a complete slot set. The baseline is the four missing
decisions above.

## 2. The authoring history

The grammar grew from the qocq specification stage. The qocq charter's
sections 5.1 to 5.4 decide the accepted action shapes. The family produced
five open questions in the requirements stage.

At authoring time the slot table would have forced each decision before
prose. The grammar states an excerpt of that table in section 11.1. The five
questions and their filled answers sit in section 11.2.

Before the slots, the five decisions lived in prose. Each question reached
review and cost a review pass. After the slots, the author answers six
questions before the first contract sentence. The questions are which body
forms are admitted, how many assignments each variable takes, whether
coverage is total, whether an init body may read state, how many init actions
a module carries and where a typecheck-refused shape lands.

The five questions were contract-subset decisions. They remain owner
rulings. The slot does not move the authority. It moves the moment: the
owner sees the question at authoring time.

## 3. The class mapping

Every recorded defect class maps to a slot or a slot-check. Each class was
checked against all three document classes. No class is unmapped.

### 3.1 The contract-domain classes

| class | slot | note |
| --- | --- | --- |
| non-total accept-iff and the superset hole | GOT-S01 | the domain closes over the typed IR |
| the nested-any shape | GOT-S02c | body form axis |
| the partial-assignment shape | GOT-S02b | coverage axis |
| the duplicate-assignment shape | GOT-S02a, GOT-S02e | assignment-count and typecheck-boundary axes |
| the duplicate-init sibling and the uniqueness clause | GOT-S02d | declaration-uniqueness axis |
| the constructor enumeration | GOT-S02a to GOT-S02e | declaration and construction axes |
| the init-read fixture gap | GOT-S02d, GOT-S15 | read boundary plus reachable subject |
| the witness condition | GOT-S07, GOT-S08 | observation semantics plus unproved routing |
| the observation contract | GOT-S07 | claim form and artefact pair |
| the output-form selection rule | GOT-S06 | ordered attempts and terminal fallback |
| the refusal inventory gaps | GOT-S03 | kind and detail axes |
| the run-scope contradiction | GOT-S05, GOT-S03 | absence disposition plus construct refusal |
| the bundle-classification sentence | GOT-S16, GOT-S19 | term registry plus claim domain |
| the anchor-collision instrument defect | GOT-S20, GOT-S14 | anchor uniqueness plus reference and unit |
| the instrument-versus-bytes class | GOT-S14 | the reference is the corpus bytes; the unit is stated |
| the stale change-request anchor class | GOT-S20 | tree-pinned anchors |
| a stale count or a count disagreement | GOT-S11 | one artefact per count |
| superseded vocabulary | GOT-S17 | ruling data and the sweep |
| the statement-name collision policy | GOT-S20 | anchor uniqueness |
| the report detail cell text | GOT-S03 | detail cell axis |
| the run-level refusal channel | GOT-S03 | run-level kind |
| a latent open question | GOT-S18 | two readings plus routing |

### 3.2 The count and vocabulary classes

| class | slot | note |
| --- | --- | --- |
| the count and evidence-binding class | GOT-S11 | one artefact per count |
| the stale-supersession class | GOT-S17, GOT-S11 | ruling sweep plus count home |
| the vocabulary classes | GOT-S16 | term registry |
| refusal precedence between two applicable rules | GOT-S04 | total order |
| a partial precedence order | GOT-S04 | total order |
| a stated cell no input can reach | GOT-S15 | reachable subject |
| kind determinism broken by check order | GOT-S04, GOT-S06 | deterministic selector |
| a missing detail row | GOT-S03 | detail cell |
| an overstated claim | GOT-S19 | claim domain |
| an unstated tie-break | GOT-S04 | total order |
| stale round prose | GOT-S17, GOT-S11 | supersession plus count home |
| a conditional detail stated unconditionally | GOT-S19 | claim domain |

### 3.3 The reference and observation classes

| class | slot | note |
| --- | --- | --- |
| the anchor-collision class | GOT-S20 | anchor uniqueness |
| the instrument-versus-bytes class | GOT-S14 | unit and reference independence |
| the stale change-request anchor class | GOT-S20 | tree-pinned anchors |
| the spec review gap classes | GOT-S15, GOT-S21 | every surface names its coverage class |
| a deferred cell | GOT-S21 | deferral routed to an owner |
| a stale citation | GOT-S20, GOT-S11 | reference resolution plus count home |
| the two known triad rows | GOT-S20 | reference integrity |
| the reference and the instrument share an implementation | GOT-S14 | independence axis |

## 4. The former pending decisions

Three decisions were pending before this grammar. They are registry slots
now. The statement-name collision is GOT-S20. The report detail cell is
GOT-S03. The run-level refusal channel is GOT-S03.

## 5. The standard vocabulary provenance

The standard vocabulary is the farm's weighted term inventory, canonicalised.
It holds 79 concepts. The count is the sum of each concept's surface forms
across 16 charters. The count is a whole-token, case-insensitive sum, not a
sense-resolved count. The rank is approximate for a concept that pools
several senses. The candidate verdict is unaffected.

A concept used by three or more repos is a candidate for the standard
vocabulary. The cut admits 73 concepts. Six concepts stay below the cut and
stay repo-local. The six are lexeme, refutation, assumption, fail-closed,
trust-surface and disposition. Three of the six already carry a grammar
meaning. Refutation names GOT-S09. Disposition is a GOT-S01 axis name.
Fail-closed states the checker's behaviour in grammar section 9. The cut
governs charter vocabulary and does not reach the grammar's own axis names.

Two merges produced the admitted variants. The first merge made refusal the
canonical noun and admitted the verb refuse and its inflections. The second
merge made kind the canonical form for the refusal category and admitted
class for that concept only.

The sweep dropped two placeholder rows: cross-reference and synonym. Both are
grammar-native terms, so a future sweep does not re-flag them.
Cross-reference is the subject of GOT-S20. Synonym is a GOT-S16 axis value.

A later sense-resolved count is a re-count and a new grammar amendment.

## 6. The ten base rules

The ten base rules were first written for the qocq requirement text. The
published grammar named them four times without stating them. This revision
states them in grammar section 10.1. The rules keep their meaning. The
wording is general and names no lane.

The rules prevent the defect classes in the qocq lane. Refusal precedence
between two applicable rules comes from rule 5 and rule 9. A partial
precedence order comes from rule 5. A stated cell no input can reach comes
from rule 7. Kind determinism broken by check order comes from rule 9. A
missing detail row comes from rule 3. An overstated claim comes from rule 8.
An unstated tie-break comes from rule 9. Stale round prose comes from rule
10. A conditional detail stated unconditionally comes from rule 8.

## 7. The rule rationales

The grammar's section 6.1 states four acceptance-criteria rules. Each rule
prevents one failure.

The enumeration-binding rule prevents a coverage claim from resting on one
node class. A coverage count of 66 of 66 over grammar-node classes can miss
the type-row gaps. A sweep that enumerates one node class only therefore
under-covers the domain.

The corpus-binding rule prevents a criterion from binding refusals that the
library cannot own. A criterion can bind 33 of 63 refusals that the library
cannot own. The population classification prevents that over-binding.

The external-standard rule prevents an under-promise over a standard the
charter has not read. A conformance promise can name a state-coverage rule
that the charter never states. The enumeration requirement prevents that
under-promise.

The writer-completeness rule pairs every reader rule with its writer
counterpart. A reader-side uniform-outcome rule can expose an unstated writer
handling of nil members. The uniform-outcome rule in section 6.2 pairs the
two output forms in the same way. A surface can return a tagged outcome for
one read and leave the parse export's output form unstated.

The dual-implementation rule in section 8.1 keeps two components on one
generated table. Two components that disagree about one grammar can cost
repeated correction.

The routing rule records a coverage class for every clause. The trap is a
fake 100 per cent. A judgement claim dressed as a machine check is the
failure. A recorded deferral is the better row.

The style layer runs second. A style rule improves a complete form and does
not complete one. An incomplete form cannot pass by being written well.
