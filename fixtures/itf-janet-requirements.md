# itf-janet requirements

Status: Phase 1 charter, written 2026-12-01 for roadmap item 28c, on the
owner's order of 2026-12-01 (board issue #119). The governing grammar is
the amended Trace Charter grammar (`docs/projects/mimosa-grove/got/got-grammar.md`
at `5c207ee`): twenty-seven core slots, the standard vocabulary in its
section 13, the style layer in section 14, and the routing classes in
section 15.

Revised 2026-12-01 by the requirements fix round: the three owner
rulings land (D1, D2 and D5), and the corpus pin re-binds to the public
repository at tag `v0.2.0`, commit `b97f0ed1c`.

Companion records in this lane:

- [itf-janet-requirements-brief.md](itf-janet-requirements-brief.md), the
  dispatch that produced this document.
- [itf-janet-requirements-fixround-brief.md](itf-janet-requirements-fixround-brief.md),
  the dispatch for the fix round.
- [lessons.md](lessons.md), the standing lessons ledger.
- [itf-janet-requirements-outcome.md](itf-janet-requirements-outcome.md),
  the Phase 1 close-out record.
- [itf-janet-requirements-fixround-outcome.md](itf-janet-requirements-fixround-outcome.md),
  the fix-round record.
- Board: mimosa-dev/documentation #119.
- The itf-ocaml review surface:
  `docs/projects/mimosa-grove/itf-ocaml/requirements.md` and its seven
  shipped specifications.

The charter stays in the documentation tree. At scaffold time a copy
transplants into the package tree, and that copy is never committed to the
published repository.

## 1. What the library is for

ITF is the Informal Trace Format, a JSON encoding of an execution trace,
defined by ADR-015 of the Apalache project. A trace is a sequence of
states. Each state maps the declared variable names to values.

`itf-janet` is an AGPL-3.0-or-later reader and writer for ITF in Janet.
It is the instrumentation half of the quint-checktrace story. A Janet
program records its state snapshots as an ITF trace, and quint-checktrace
adjudicates that trace against a specification. The adjudication half
already exists. This library supplies the recording half.

The library is the first Janet ITF library. The ADR-015 implementation
list names `itf-py`, `itf-rs`, `Trace.ts`, the ITF Trace Viewer, Apalache
and Quint. It names no Janet implementation. A search of the Janet package
ecosystem on 2026-12-01 found none.

The family ruling of 2026-11-18 sets three sibling libraries, one per
language: `itf-ocaml` (item 28), `itf-c` (28b) and `itf-janet` (28c).
Each library is AGPL-3.0-or-later. Each library reads and writes ITF. The
owner overruled the family's read-heavy norm, so the writer is a
first-class deliverable and not a later addition.

## 2. Goals

G1. **Read an ITF trace into a Janet value.** The reader accepts the
ADR-015 forms and keeps every integer as decimal text. It reports every
refusal as a named refusal, with a kind, a JSON path where one exists and
a byte offset where the parser supplies one. The trace value carries
`vars`, `states`, `loop`, `#meta` and `params`, and it carries the names
of any top-level members beyond those five.

G2. **Write an ITF trace from a Janet value.** The writer emits ADR-015
forms, with the one documented accommodation in G6. Its output is
deterministic: the same value produces the same bytes.

G3. **Carry a documented precision boundary.** The library states which
inputs it accepts, which it refuses and why. The v0.1.0 reader is strict.
It refuses every shape that ADR-015 forbids and every shape it cannot
classify. It accepts only the deviations that G6 records.

G4. **Serve the farm's instrumentation path.** A Janet program builds a
trace value with the writer's constructors and writes the trace as bytes.
The writer refuses a value outside its contract instead of repairing it.
The reader also accepts the trace on the way back, so a recording can be
re-read and compared.

G5. **Reproduce the reference corpus verdicts.** For every fixture in the
pinned corpus (section 8), the reader reproduces the reference decoder's
verdict. It accepts the fixture that the decoder accepts and refuses the
fixture that the decoder refuses. The named refusal carries the same
path and kind where the reference names them. The acceptance contract is
section 8.

G6. **State its deviations.** The README records every entry of the
closed ledger below, with its evidence and its reason. The ledger set is
closed: an entry outside it is not a deviation for this library.

1. The unit form `{"tag":"UNIT"}` is accepted and written back. ADR-015
   admits a one-key object as a record. The operative reading is the unit
   interpretation that the anchor consumer and the ecosystem take.
2. A duplicate object member name is refused at every decoded depth.
   ADR-015 is silent on duplicates, and JSON text with a duplicate name
   is still JSON.
3. An empty `vars` array and an empty name inside `vars` are refused.
   ADR-015 requires an array of strings and requires neither the array
   nor a name to be non-empty.
4. Standalone non-canonical decimal text on a `#bigint` value is refused:
   a leading zero (`007`, `00`) and `-0`. ADR-015's grammar
   `[-][0-9]+` admits those spellings.
5. Non-canonical decimal text inside the `{s,e,c}` shape is accepted and
   preserved on read, and refused on write. An accepted trace that
   carries such text is therefore not writable.
6. A bare JSON `null` at a value position is refused. ADR-015 lists
   eleven expression forms, and none is a null. ADR-015 states that a
   variant's `value` may be of any type, so a null there is ADR-legal
   content that this library refuses.
7. A structurally malformed exact three-key `{s,e,c}` object is refused
   at every position. Structural malformation means shape only: `s` or
   `e` is not a `#bigint` object, or `c` is not an array of `#bigint`
   objects. ADR-015 permits the object as a record.
8. A state `#meta.index` that is not an integer is refused. ADR-015 says
   a state's `#meta` may be an arbitrary object, so a non-integer index
   is ADR-legal content that the library refuses.
9. A `#bigint` member whose value is not a JSON string is refused as
   non-decimal integer text. The object is structurally well formed, and
   the refusal follows the text rule.

G7. **Publish as a Mimosa-Grove package.** The library is an AGPL package
in the Mimosa-Grove organisation. It is listed on ADR-015 as the Janet
implementation. It ships its Quint specification set.

## 3. Non-goals

N1. **No specification evaluation.** The library decodes and encodes
traces. It does not read Quint or TLA+ sources, and it does not evaluate
invariants. It receives no declared type, so it cannot classify a value
against a declaration.

N2. **No model checking, simulation or trace generation.** The library
does not run a specification to produce a trace. It moves traces between
JSON and Janet values.

N3. **No CLI.** The library ships as a library. A converter binary is a
separate decision and it is not in this scope.

N4. **No JSON-Schema-style validation of metadata content.** The trace
`#meta` content is arbitrary by design. The library preserves it and does
not interpret `varTypes`, `source` or `status`.

N5. **No unrolling of `loop`.** A lasso trace records a loop index. The
library exposes the index and does not expand the loop.

N6. **No arithmetic on trace values.** The library renders and
round-trips values. It does not add, compare or order them. Every integer
stays decimal text.

N7. **No format conversion.** ITF to JSON Lines, ITF to TLA+ and ITF to
other trace formats stay out. The family covers one format.

N8. **No quint-checktrace integration in v0.1.0.** The adjudication half
already exists. The integration is a later consumer decision.

N9. **No certified-reader lemmas.** That tier belongs to the itf-gallina
lane. The itf-janet edge is the first Janet ITF library and the farm's
instrumentation path.

N10. **No itf-c binding.** A later fast path is a decoupled choice. It is
not in the v0.1.0 scope.

N11. **No network surface.** The library opens no socket, downloads no
corpus and fetches no remote trace.

## 4. Constraints

C1. **Licence: AGPL-3.0-or-later.** The `LICENSE` file carries verbatim
GNU text. The README ends with the standard AI-assistance line.

C2. **ADR-015 is the format authority.** The canonical document is
https://apalache-mc.org/docs/adr/015adr-trace.html. The 2023-09-14
revision forbids bare JSON numbers. Every integer is
`{"#bigint":"<decimal>"}`. The 2025-11-11 revision only clarifies variant
serialisation.

C3. **Integers never pass through a Janet number.** Every Janet core
number is a double, so a number path loses integers above 2^53. The
reader keeps every integer as decimal text. The loop index and the state
metadata index are carried as text too.

C4. **Value identity is preserved on round-trip.** A record stays a
record, a set stays a set, a tuple stays a tuple and a variant stays a
variant. The exact three-key `{s,e,c}` object stays an ordered record.
`itf-go` decodes `#set` into a list, and that loss is refused here.

C5. **Refusals are typed and located.** Each refusal names its kind and,
where the input allows, a JSON path and a byte offset. A refusal whose
class is the consumer's to assign reports no class number.

C6. **Janet version floor 1.42.1.** The farm tests Janet 1.42.1 and
1.43.0. The floor is the lower tested version. CI runs both versions.

C7. **Dependency posture: one declared dependency.** The substrate is
published janet-json 0.2.0, a declared dependency with no vendoring
(D1, owner ruling 2026-12-01). The package carries no other runtime
dependency.

C8. **UTF-8 is validated; ASCII is not required.** Traces may carry any
valid UTF-8, including the diamond operator that Apalache writes into
metadata.

C9. **The writer output is byte-stable.** Instrumented programs compare
trace digests. Two runs over the same value must produce identical bytes,
so set and map emission order is defined by rule, not by hash order.

C10. **The budget is opt-in and caller-owned.** The reader consults a
caller's budget callback once per visited node. v0.1.0 sets no default
deadline. A stop result ends the read and returns a named outcome. No
exception escapes.

C11. **Performance is measured, not asserted.** The library publishes a
decode cost per node and a budget-callback cost per node, with the
machine, the toolchain, the command and the run count.

## 5. Prior-art survey

Required subsection of Phase 1. The test is the ADD test: a fill is valid
on contracts, precision boundaries, performance or a tier that nobody
fills. It is never valid on authorship.

### 5.1 Implementations in the field

| library | language | licence | direction | integer model | validation |
|---|---|---|---|---|---|
| `itf-py` 0.5.0 | Python | MIT | read and write | Python `int`, unbounded | none beyond shape |
| `itf-rs` 0.4.0 | Rust | Apache-2.0 | read, plus serde serialisation | `dashu_int::IBig` | serde error types |
| `itf-go` | Go | Apache-2.0 | read | 64-bit `int`, panics on overflow | ad hoc `error` values |
| `Trace.ts` | TypeScript | Apache-2.0 | read, structural | `string` (kept as text) | none |
| Quint `itf.ts` | TypeScript | Apache-2.0 | read and write | `bigint` in the IR, `#bigint` on the wire | ad hoc `Either` values |
| `ocaml-quint-connect` | OCaml | MIT | read | `Int of int`, `BigInt of string` | ad hoc strings |
| `itf-ocaml` 0.1.0 | OCaml | AGPL-3.0-or-later | read and write | decimal text | named refusals with paths and offsets |

Sources: section 11.

### 5.2 What each one does

`itf-py` (konnov/itf-py, MIT, version 0.5.0) is the reference
both-directions implementation. A bare JSON number falls through its
decoder's final branch and is returned unchanged, so it accepts a form
that ADR-015 forbids. Its `#bigint` test is a membership test, not an
exact shape test.

`itf-rs` (informalsystems/itf-rs, Apache-2.0, version 0.4.0)
deserialises a trace through serde. Its `Value` type carries `BigInt`,
`Set`, `Map`, `Tuple`, `Record` and `Unserializable` modules. The crate
publishes no dedicated writer helper.

`itf-go` (informalsystems/itf-go, Apache-2.0) is the thinnest reader.
It parses `#bigint` at 64 bits and panics on overflow. It accepts a bare
JSON number as `float64`, decodes `#set` into a list, and stringifies map
keys by concatenation.

`Trace.ts` (informalsystems/vscode-itf-trace-viewer) is a typed view of
the raw JSON for the extension's display panel. Integers stay strings.

Quint's own `itf.ts` writes ITF from the Quint IR and reads it back into
Quint expressions. It serves the simulator and the test runner, not a
general ITF contract.

`ocaml-quint-connect` (Nomadic Labs, MIT) is the one OCaml reader outside
our family. It couples ITF reading to a step-driven replay model, keeps
machine integers in `Int of int`, accepts `Float` and `Null`, and
publishes nothing to opam.

`itf-ocaml` 0.1.0 (our family, AGPL-3.0-or-later) is the architecture
reference. It carries an in-tree JSON layer, a named-refusal taxonomy, a
documented precision boundary and a deterministic writer.

### 5.3 The Janet slot

The slot must be verified as unfilled before the project proceeds.
Searches on 2026-12-01:

- ADR-015's implementation list: no Janet entry.
- The Janet package ecosystem, the spork collection and the installed
  farm module tree: no ITF module.
- A targeted web search for a Janet ITF library: no result.

Result: the Janet ITF library slot is **unfilled**.

### 5.4 The fill

The library fills five axes:

1. **A general Janet library with a published contract.** No Janet ITF
   code exists. This library is the first entry, with a written contract
   of what it accepts and refuses.
2. **A writer in Janet.** The farm's instrumentation path needs to emit
   traces. The writer is the purpose, not a later addition.
3. **Precision boundary, as a documented contract.** No sibling states
   which forms it refuses. The itf-ocaml refusal taxonomy is the design
   input. The Janet refusal model cites the shared janet-json contract
   rather than restating it.
4. **Performance evidence.** The itf-ocaml family publishes per-node
   costs. This library carries the same discipline.
5. **A dependency-light tier that a checker or a program can adopt.**
   The ruled substrate is one pure-Janet farm package, pinned at its
   published release. The library fits a Janet program that records
   traces without adding a native build.

## 6. The decision slots

The slot registry defines the identifiers this charter uses. Each fill
follows the amended grammar's four-column form.

### 6.1 Slot definitions

- GOT-S01: acceptance totality.
- GOT-S02: the action-body family, five member slots, S02a to S02e.
- GOT-S03: refusal inventory.
- GOT-S04: precedence and tie-break.
- GOT-S05: absence and omission.
- GOT-S06: shape-selection procedure.
- GOT-S07: observation semantics.
- GOT-S08: unproved-claim routing.
- GOT-S09: refutation condition.
- GOT-S10: artefact set.
- GOT-S11: count binding.
- GOT-S12: pin and drift.
- GOT-S13: version identity.
- GOT-S14: oracle and unit.
- GOT-S15: reachable subject.
- GOT-S16: term registry.
- GOT-S17: ruling propagation.
- GOT-S18: open-question form.
- GOT-S19: claim domain.
- GOT-S20: cross-reference integrity.
- GOT-S21: scope and deferral.
- GOT-S24: lowering and routing.
- GOT-S25: trace equivalence.

### 6.2 The fill table

| slot | value | evidence | status |
| --- | --- | --- | --- |
| GOT-S01 | accept-iff total; dispositions accept, entry-refuse, construct-refuse; no skip | section 7.6; the accept-iff predicate and the closed value-form set | FILLED |
| GOT-S02a | N/A: the library has no action bodies or program variables | N1, N2; the value is data, not a transition | N/A |
| GOT-S02b | N/A: the library has no action bodies | N1, N2 | N/A |
| GOT-S02c | N/A: the library has no action bodies | N1, N2 | N/A |
| GOT-S02d | N/A: the library has no action bodies and reads no declared state | N1, N2 | N/A |
| GOT-S02e | classification refuses; the constructors and the writer refuse; there is no separate typecheck | section 7.2 and section 8, AC6; itf-ocaml AC10 | FILLED |
| GOT-S03 | kinds entry, construct and gate; detail cell named; unreachable code removed | section 7.6; the reader and writer taxonomy | FILLED |
| GOT-S04 | `json-syntax` precedes `invalid-utf8` in the total order | section 7.6; the D2 ruling of 2026-12-01 | FILLED |
| GOT-S05 | admit; overstatement argument required | section 7.4; absent and empty are distinct | FILLED |
| GOT-S06 | ordered attempts; each step a syntactic fact; terminal fallback refusal | section 7.1; the value-form dispatch order | FILLED |
| GOT-S07 | universal; artefact pair both named | section 8, AC1 and AC2; the fixture and its expected outcome | FILLED |
| GOT-S08 | separate file; explicit token | the decision register; the rulings in the fix-round outcome | FILLED |
| GOT-S09 | one lemma closes; fallback obligation | section 8, AC1; one fixture disagreement refutes the claim | FILLED |
| GOT-S10 | covers both; regeneration semantic | section 8; byte identity on the canonical set, value identity on the corpus | FILLED |
| GOT-S11 | one artefact per count; home table | section 8; the pinned-tree enumeration command | FILLED |
| GOT-S12 | byte hash; missing pin refused; regeneration full | section 8; the corpus pin is a SHA-256 over the enumerated set | FILLED |
| GOT-S13 | the declared dependency on janet-json 0.2.0, pinned at that release | section 7.9; the D1 ruling of 2026-12-01 | FILLED |
| GOT-S14 | external; bytes; separate implementation | section 11; itf-ocaml 0.1.0 and the checktrace reference decoder | FILLED |
| GOT-S15 | fixture; reachable | section 8, AC4; every refusal kind has a trigger cell | FILLED |
| GOT-S16 | glossary; synonyms flagged | section 6.3; the standard vocabulary | FILLED |
| GOT-S17 | data; manual | the decision register is data; the term registry was swept by reading | FILLED |
| GOT-S18 | two readings plus ruling target; open; agent | section 6.4; the readings and the rulings | FILLED |
| GOT-S19 | universal; domain sentence present | section 8; the claim names the pinned corpus | FILLED |
| GOT-S20 | section and id; unique; tree-pinned | this charter; the source pins in section 11 | FILLED |
| GOT-S21 | deferred with the owner; the owner is named | N8 to N11; the owner | FILLED |
| GOT-S24 | backend per clause; coverage class stated; lowering artefact N/A with reason | section 10; Phase 2 carries the Quint set | FILLED |
| GOT-S25 | state-equivalence per step; observable surface ITF shapes named | section 10; the eleven ADR-015 forms | FILLED |

No fill table row is open after the rulings of 2026-12-01. The two
readings stay in the register as the record of what the owner chose
between.

**Readings (GOT-S04):** Reading 1 collects the grammar condition and the
UTF-8 condition over the whole input, then the total order selects
`json-syntax` first. Reading 2 validates UTF-8 in a pre-pass and refuses
`invalid-utf8` before any grammar rule.

**Ruling (GOT-S04):** the owner ruled Reading 1 on 2026-12-01.

**Routing (GOT-S04):** settled by the owner on 2026-12-01; decision
register D2; the itf-ocaml UTF-8 pre-pass stands as the admitted
divergence in the alignment note.

**Readings (GOT-S13):** Reading 1 vendors the JSON layer inside
itf-janet, so the pin set is the itf-janet version and the Janet floor.
Reading 2 depends on jennystats/json, so the pin set adds that package
version in the manifest.

**Ruling (GOT-S13):** the owner ruled Reading 2 on 2026-12-01, naming
published janet-json 0.2.0.

**Routing (GOT-S13):** settled by the owner on 2026-12-01; decision
register D1; the manifest carries the dependency pin.

### 6.3 The term registry

The charter uses the amended grammar's standard vocabulary. The canonical
forms are: refusal (the noun; the verb refuse is admitted), kind (the
refusal category; class is admitted only for that concept), artefact,
normalisation, pin, rank (a position in a fixed order) and precedence
(the resolution between competing rules).

Two terms are local to this lane. A **trace value** is the Janet value a
trace decodes into. A **class-free refusal** is a refusal whose class
number the consumer assigns.

Two referenced identifiers are defined here for the reference check.

- ADR-015: the Apalache decision record that defines ITF (section 11).
- SHA-256: the digest algorithm that pins the acceptance corpus (AC11).

### 6.4 The decision register

State: settled means the evidence settles the decision, and the
provenance is named. Open means the owner rules, and the two readings are
recorded. No row is open at this revision.

| id | decision | readings | state |
| --- | --- | --- | --- |
| D1 | the JSON substrate | vendored layer, or jennystats/json dependency | settled: declared dependency on published janet-json 0.2.0, by the owner ruling of 2026-12-01; no vendoring |
| D2 | the parse-refusal semantics | collect-then-order, or the UTF-8 pre-pass | settled: collect-then-order, by the owner ruling of 2026-12-01; the itf-ocaml pre-pass stands as the admitted divergence |
| D3 | the Janet version floor | 1.42.1, or 1.43.0 | settled: 1.42.1, the lower farm-tested version |
| D4 | the round-trip acceptance contract | byte identity, or decode agreement plus value identity | settled: agreement plus value identity, with byte identity on the canonical set |
| D5 | the API surface shape | the recommended tagged-outcome surface, or a variant | settled: the tagged-outcome surface, by the owner ruling of 2026-12-01 |
| D6 | the itf-c fast path | bind later, or never | settled: non-goal for v0.1.0, N10 |
| D7 | the family scope decisions | reader and writer; AGPL; Mimosa-Grove; ADR-015 listing | settled by the 2026-11-18 owner ruling |

D1, D2 and D5 carry the owner's ruling of 2026-12-01. D3 and D4 follow
family precedent, and the owner may overrule them.

**D1 readings and costs.** Reading 1, vendored: itf-janet carries its own
parser and encoder. The cost is a second implementation of the shared
refusal contract and its tests. The benefit is a zero-dependency
artefact that stands alone in the Mimosa-Grove organisation. Reading 2,
dependency: itf-janet depends on jennystats/json 0.2.x and cites its
contract. The cost is a cross-organisation dependency and a coupled
release. The benefit is one shared refusal model and less code. The
recommendation is Reading 1, because the family's language-foreign
artefacts stand alone and because external adoption is an ADR-015 goal.

**D1 ruling.** The owner ruled Reading 2 on 2026-12-01 and overruled the
recommendation. The recorded reasoning follows. The janet-json rewrite
exists to be the farm's reusable JSON substrate. The no-vendored-siblings
canon applies. One refusal dialect must hold across the farm. The ruling
sanctions the org-crossing precedent, the first Mimosa-Grove package
with a declared jennystats dependency. This charter records that
sanction so no later session re-opens it.

**D2 readings and costs.** Reading 1, collect-then-order: the parse stage
runs the grammar scan and the UTF-8 scan over the whole input and the
total order selects the kind. Reading 2, pre-pass: the UTF-8 scan runs
first and decides the kind. The cost of Reading 1 is a second scan.
The cost of Reading 2 is a named divergence from the Janet substrate
contract and from the family's newer parser. The recommendation is
Reading 1, because the Janet substrate already implements it and because
the divergence is versioned in the itf-ocaml lane.

**D2 ruling.** The owner ruled Reading 1 on 2026-12-01, for consistency
with the janet-json substrate. The itf-ocaml UTF-8 pre-pass stands as
the admitted divergence in the alignment note (section 11).

**D5 surface.** The library exports one package, `itf-janet`,
with modules `itf/value`, `itf/reader` and `itf/writer`. A read returns
a tagged outcome table: `{:status :ok :trace t}`, `{:status :refused
:refusal r}` or `{:status :stopped :visit v}`. A refusal carries
`:kind`, `:path`, `:offset`, `:text` and `:class`. An integer is a
decimal-text string in a tagged value. A trace value carries `:vars`,
`:states`, `:loop`, `:meta`, `:params` and `:extras`. The surface is the
farm's house shape. It carries tagged outcomes, the total refusal order,
and a path and a byte offset on every refusal where the input supplies
them.

**D5 ruling.** The owner ruled the recommended surface on 2026-12-01.

## 7. The contract the library must carry

The contract follows the itf-ocaml review surface wherever the Janet
language permits. Section 9 records each inheritance row with its
provenance.

### 7.1 Value forms

The accepted forms are ADR-015's: JSON boolean, JSON string,
`{"#bigint":"<decimal>"}`, JSON array for a list, `{"#tup":[...]}`,
`{"#set":[...]}`, `{"#map":[[k,v],...]}`, a JSON object with no
leading-`#` member for a record, a JSON object with exactly the two
members `tag` and `value` whose `tag` is a JSON string for a variant,
and `{"#unserializable":"<text>"}` for a value that cannot be
serialised.

A bare JSON `null` is not one of these forms. The reader refuses a null
where an expression is required, as the `null value` refusal, at the
value-decode stage, with the JSON path. The value type carries no null
constructor.

Four shape rules hold at every decoded depth. An object that carries a
leading-`#` member carries that member and no other. An unknown
`#`-prefixed member, more than one `#` member, a `#` member beside any
other member and a record field that starts with `#` are refusals of
kind `hash-shape`. A `#set` or a `#tup` value is a JSON array. A `#map`
entry is a two-element array. The `#bigint` form carries its decimal text
as a JSON string.

The shape-selection procedure is an ordered set of syntactic attempts.
The order is: null, bare number, duplicate member, `hash-shape`, the
constructor dispatch, then the shape and record readings. Each step is a
syntactic fact about the node. The terminal fallback is a refusal. This
order settles the overlap cases, so a `#bigint` object with a second
member is a `hash-shape` refusal at the member path before the
`{s,e,c}` check applies.

### 7.2 Integer text

Every `#bigint` text must match ADR-015's grammar `[-][0-9]+`: an
optional minus sign followed by a digit run. A `#bigint` member whose
value is not a JSON string is refused by the same rule, because a value
that is not a string carries no decimal text to match.

A standalone `#bigint` value must also carry canonical text. Canonical
text is an optional minus sign followed by a digit run with no leading
zero, except for the single value `0`. The reader refuses `007`, `00`
and `-0` as `non-canonical integer text`.

The `{s,e,c}` object carries the same grammar in a fixed three-member
shape. Every `#bigint` member passes the grammar check. The library
preserves the member text verbatim, sign, exponent and chunks alike. It
applies no canonicality check inside the shape. The writer refuses
non-canonical member text.

No integer path uses a Janet number. The loop index and the state
metadata index are decimal text on the trace value. A caller that needs
an arithmetic value converts explicitly and accepts the 53-bit limit.
This rule is C3 and it is the Janet-shaped adaptation of itf-ocaml Q1.

### 7.3 Duplicate members and offsets

The library uses the ruled substrate, published janet-json 0.2.0 (D1).
Duplicate object member names are refused at every decoded depth, and
byte offsets survive into diagnostics.

The library exposes the parse stage and the value-decode stage
separately. The parse stage returns the tree with byte offsets and
per-object member lists, duplicates included. The value-decode stage
refuses a duplicate member in every object it decodes. A consumer that
ignores a region feeds only the regions it decodes to the value stage.

The refusal field model is shared with the Janet substrate. A refusal is
a value with `kind`, `path`, `offset` and `text`. The parse stage
refuses `json-syntax` and `invalid-utf8`. The value stage refuses
`duplicate-member` and the ITF value kinds. The model cites the
jennystats/json contract rather than restating it, and a local
reinterpretation is a defect.

### 7.4 Trace structure

A trace is a JSON object. `vars` is an array of non-empty strings.
`states` is a JSON array of objects. The trace `#meta`, when present, is
an arbitrary JSON object. `params` is an array of strings when present.
Members beyond these five are accepted and carried unread, and their
names are reported on the parsed trace.

Absence and emptiness are distinct. An absent `params` member differs
from an empty `params` array. An absent `#meta` differs from a `#meta`
that is not an object. An absent `loop` differs from a `loop` that is
not an integer. The reader admits every ADR-legal absence. The reader
refuses a present member of the wrong shape. The charter states this
rule once, and every absence cell reads against it.

Each state is a JSON object. A state `#meta`, when present, is a JSON
object. Its `index` member, when present, is an integer. A `#meta` that
is not an object and an `index` that is not an integer are refusals. A
`loop` member that is present and not an integer is a refusal.

`params` is carried as data. The reader accepts an array, empty or not,
and exposes it on the trace value. Every element is a JSON string, and
the reader refuses an element that is not a string. An empty string is a
valid `params` element. The non-empty rule applies to `vars` names, not
to `params`.

### 7.5 The writer

The writer emits canonical bytes. It writes no insignificant whitespace.
It emits record fields in insertion order and `tag` before `value` in a
variant. It sorts set elements and map entries by rendered form. String
escaping is minimal: only the characters that JSON requires, with the
short escapes where they apply. Output is UTF-8, with no `\u` escape
for a non-ASCII character. Every integer is a `#bigint` with canonical
decimal text.

The writer refuses a value outside its contract instead of repairing it.
It refuses non-canonical integer text, a string that is not valid UTF-8
and a map entry that is not a pair. The unit form writes back as
`{"tag":"UNIT"}`. That is the one accommodation.

Two runs over the same value produce identical bytes. The sort is by
rendered form, not by hash order, so the output is stable across
processes.

### 7.6 The refusal model

A refusal names its kind, its JSON path where one exists, its byte
offset where the parser supplies one and its raw text where the integer
rule requires it. A refusal whose class is the consumer's to assign
carries no class number.

The kinds are:

- Entry refusals: an argument outside the entry point's domain.
- Parse refusals: `json-syntax` and `invalid-utf8`.
- Trace-shape refusals: trace object, `vars`, `states`, `#meta`, `loop`
  and `params` shapes.
- Value-form refusals: `null value`, bare number, `hash-shape`,
  `#set`, `#tup` and `#map` shapes.
- Integer-text refusals: `non-decimal integer text` and
  `non-canonical integer text`.
- The structural `{s,e,c}` refusal.
- Construct refusals: a value constructor's argument outside its
  contract.
- Gate refusals: the writer's refusal of a value outside its contract.

A refusal carries a class number when the class is a format fact. The
format-level classes follow the itf-ocaml allocation. The integer-text,
null and structural refusals are class-free, because the consumer's
declared type decides the class. The library is type-blind.

The precedence order is total. The parse-stage pair is settled by D2.
The order is `json-syntax`, then `invalid-utf8`. The remaining order is
settled: an entry refusal precedes a parse refusal, a parse refusal
precedes a trace-shape refusal, a trace-shape refusal precedes a
value-form refusal, a value-form refusal precedes an integer-text
refusal, and a construct refusal precedes a gate refusal. The rank
statement appears once, here.

### 7.7 The `{s,e,c}` shape and the consumer boundary

An object whose member names are exactly `s`, `e` and `c` is the
`{s,e,c}`-shaped object. The library preserves it as an ordered record
with those three fields in that order. It never reads the object as an
integer. It validates the structural contract at its value-decode stage.
Each of the three members must be present in its documented form. `s`
and `e` are `#bigint` objects. `c` is a JSON array of `#bigint`
objects.

A wrong member type, a `#bigint` member that lacks its key and a `c`
member that is not an array of `#bigint` objects are structural
refusals. A `#bigint` member whose value is not a JSON string, and a
`#bigint` member whose text leaves the grammar, are the `non-decimal
integer text` refusal at that member path. The value-form rules run
first, so the structural refusal covers only a member that is a valid
form but not a `#bigint` object.

The boundary is structural fact versus type fact. The library owns the
structure, the grammar, the duplicate rule and the value forms. The
consumer owns the declared type, the i64 bound, canonicalisation and
the integer reading. A consumer that reads the `{s,e,c}` object as an
integer canonicalises the member text and applies its own bound.

The value type keeps the structural distinctions that a typed consumer
needs. The exact two-member `tag`/`value` object whose `tag` is a JSON
string and the exact one-member `{"tag":"UNIT"}` object each get their
own constructor. An exact two-member object whose `tag` is not a JSON
string stays a record with an ordered field list. The record constructor
refuses the member sets that another branch claims: the exact `tag` and
`value` pair with a string tag, the one-member `tag` set, and the
`s`, `e`, `c` set in any order other than shape order. That refusal is
`ambiguous record shape`.

### 7.8 Resource bounds

The budget is opt-in. The reader consults a caller's callback once per
visited node. v0.1.0 sets no default deadline and hides none. A caller
that passes no callback gets no budget check. A stop result ends the
read and returns a named stopped outcome carrying the node count, the
JSON path and the byte offset of the stopping node. The callback's cost
is measured and published.

### 7.9 The JSON substrate boundary

The substrate must supply four facts. It must retain member order at
every depth. It must retain duplicate member names and both key offsets.
It must carry the byte offset of every node. It must retain every number
lexeme verbatim.

A general JSON library supplies none of the four. That is why itf-ocaml
carries its own layer. janet-json 0.2.0 supplies all four, and its
charter names itf-janet as a consumer of the shared refusal model.

The decision is D1, settled on 2026-12-01. The substrate is published
janet-json 0.2.0, a declared dependency. This section states the
contract that substrate meets.

### 7.10 The API surface

The settled surface is one package, `itf-janet`, with modules
`itf/value`, `itf/reader` and `itf/writer`. The reader exports `read`,
`decode-trace` and `decode-value`. The writer exports `write` and
`write-value`. The value module exports one validated constructor per
accepted form.

A read returns a tagged outcome table. A refusal is a table with
`:kind`, `:path`, `:offset`, `:text` and `:class`. An accepted trace is
a table with `:vars`, `:states`, `:loop`, `:meta`, `:params` and
`:extras`. The reading is D5, settled on 2026-12-01.

## 8. Acceptance criteria

The corpus pin is the public quint-checktrace repository,
`https://github.com/Mimosa-Grove/quint-checktrace`, tag `v0.2.0`,
commit `b97f0ed1c`, read on 2026-12-01. That tree carries 143
`.itf.json` files: 125 fixture traces with expected outcomes in
`fixtures/`, eight hand-verified fixtures and ten unmodified producer
traces. The reader accepts 80 of the 143 and refuses 63 at the decode
stage. The counts are one artefact each, and the enumeration command is
section 8.1.

AC1. For every accepted fixture, the reader accepts and the writer
re-emits a value that the reader accepts again. For every refused
fixture, the reader refuses with a named kind and the JSON path that the
expected outcome records. The refusal class matches where the expected
outcome records a class.

AC2. Semantic round-trip holds for every accepted fixture: read, then
write, then read returns a value equal to the first read. The comparison
is by value identity, not by bytes.

AC3. Byte identity holds on the library's canonical fixture set. That
set has one round-trip fixture per ADR-015 form, and its bytes satisfy
the canonical form: no insignificant whitespace, the writer's member
order, minimal escaping, UTF-8 without `\u` escapes and canonical
decimal `#bigint` text. The set is the itf-ocaml canonical-corpus shape,
adapted to Janet.

AC4. Every refusal kind has a trigger cell and a non-trigger cell. A
cell states the kind, the path and the offset where the input supplies
one. A class-free kind states that fact. A classed kind states the
class.

AC5. Every ADR-015 form has a read cell and a write cell. The cells
include the unit form, `#unserializable` and the `{s,e,c}` record. The
writer emits no bare JSON number for an integer.

AC6. The value constructors enforce their contracts. A constructor
refuses an argument outside its contract, and the writer refuses a value
outside its contract. Cells cover a refused construction and a refused
write.

AC7. The budget callback is opt-in and is consulted once per visited
node. A read with no callback completes with a count of zero. A callback
that returns a stop result ends the read and returns the stopped
outcome, even where a later refusal waits.

AC8. The package installs and loads under Janet 1.42.1 and 1.43.0. The
package name is `itf-janet`, the licence is AGPL-3.0-or-later, and the
README ends with the AI-assistance line. The dependency set is the
settled D1 substrate, published janet-json 0.2.0.

AC9. The benchmark records the decode cost per node and the
budget-callback cost per node. It names the machine, the Janet version,
the command and the run count, and it states that the numbers are
one-run observations.

AC10. The style gate and the clean-room gate pass on every published
file.

AC11. The corpus pin is recorded as a SHA-256 over the enumerated fixture
set: `e54554f5560f50520164a2a2a6d3058b7b25b9c94c822fafa8d33146967b08a5`.
The digest covers the 143 enumerated paths at `b97f0ed1c`, each as a
sorted `<digest>  <path>` line, hashed as one file. A missing or stale
pin is a refusal, not a warning.

AC12. The shipped Quint specification set passes `quint verify` and the
`quint-audit` lint. The set is Phase 2 work and its seven modules follow
the itf-ocaml spec-set shape.

### 8.1 The count bindings

| count | value | artefact |
| --- | --- | --- |
| corpus fixtures | 143 | `find fixtures -name '*.itf.json'` at tag `v0.2.0`, commit `b97f0ed1c` |
| fixture traces with expected outcomes | 125 | `fixtures/*.expected.json` |
| hand-verified fixtures | 8 | `fixtures/hand-verified/*.expected.json` |
| producer traces | 10 | `fixtures/traces/*.itf.json` |
| reader-accepted fixtures | 80 | the 62 decode successes, the 8 hand-verified and the 10 producer traces |
| reader refusals | 63 | the decode-stage fixtures |
| exit-0, exit-1, exit-2 root fixtures | 41, 10, 74 | the expected-outcome files (one exit-0 expectation records `expected_report.exit`) |
| corpus SHA-256 | `e54554f5560f50520164a2a2a6d3058b7b25b9c94c822fafa8d33146967b08a5` | the sorted digest lines over the enumerated set, hashed as one file |

The roadmap's "500+" fixture figure is not reachable at this pin. The
reachable tree carries 143. The count binding is a finding, and the
lessons ledger records it.

The previous binding read the workbench tree at `9486626`, which carried
142 `.itf.json` files. The `v0.2.0` tree adds one trace,
`fixtures/bigint-s-two-chunk.itf.json`, a class-12 decode refusal. The
corpus total moves 142 to 143. The expected-outcome set moves 124 to
125. The refusals move 62 to 63. The accepted count stays 80.

The enumeration covers one further `.itf.json` file whose directory
name carries a newline. That file sits outside the edge set, the
hand-verified set and the producer-trace set, and it carries its own
expected outcome.

## 9. Architecture inheritance from itf-ocaml

Every row cites its itf-ocaml provenance. CARRY means the decision is
adopted as it stands. ADAPT means the decision is adopted with a named
Janet-shaped change. DIFFER means the decision is not adopted, and the
reason is stated.

| area | itf-ocaml provenance | disposition | itf-janet decision |
| --- | --- | --- | --- |
| reader and writer are both first-class | requirements section 1; the 2026-11-18 family ruling | CARRY | G2 and the writer in section 7.5 |
| module shape: one library with value, reader and writer | Q5, AC7 | ADAPT | one Janet package with `itf/value`, `itf/reader` and `itf/writer` (D5) |
| named-refusal taxonomy with kind and location | G1, C5, section 5.4 | CARRY | section 7.6; the shared field model |
| class-free refusals where the consumer assigns the class | section 6.2, section 6.6 | CARRY | integer-text, null and structural refusals |
| the shared Janet refusal contract | none (itf-ocaml predates it) | ADAPT | the declared janet-json 0.2.0 dependency supplies the contract, section 7.3 |
| canonical writer emission order | Q10, C10, AC1 | CARRY | section 7.5 |
| the boundary-refusal discipline | section 6.1, section 6.3 | CARRY | duplicate members, `#` collisions, record-field collisions |
| the `{s,e,c}` structural contract | Q11, section 6.6 | CARRY | section 7.7 |
| the type-blind library boundary | section 6.6, Q11 | CARRY | section 7.7 |
| integer model: decimal text, no arithmetic | Q1, C3 | CARRY | C3; Janet numbers are doubles, so the rule is mandatory |
| validated value constructors | Q3, AC10 | CARRY | AC6; the record-shape law |
| strict reader, strictness deferred | Q2 | CARRY | G3 |
| opt-in per-node budget callback | Q8, C11, AC11 | CARRY | section 7.8, AC7 |
| in-tree JSON layer, zero dependencies | Q7, C7 | DIFFER | no in-tree layer: the D1 dependency on janet-json 0.2.0, section 7.9 |
| UTF-8 validation | C9, class 14 | CARRY | C8 |
| parse-refusal semantics | the UTF-8 pre-pass in `lib/json.ml` | ADAPT | D2 ruling: collect-then-order; the pre-pass stands as the admitted divergence |
| canonical-corpus byte identity | AC1 | ADAPT | AC3; the producer corpus cannot be byte-identical |
| anchor agreement over a fixture corpus | AC2 | ADAPT | AC1; the corpus is the checktrace fixture tree at tag `v0.2.0`, commit `b97f0ed1c` |
| measured baseline practice | C8, AC6, `docs/benchmarks.md` | CARRY | C11, AC9 |
| the seven-module spec-set shape | `specs/`; impl plan section 2 | CARRY | AC12; the modules are Phase 2 |
| CI triad and the spec gate | AC7; the three workflow files and `scripts/spec-gate.sh` | CARRY | AC8; GitHub, GitLab and Tangled |
| AGPL and the README posture | C1; the published README | CARRY | C1, AC8 |
| the closed deviation ledger | G6, AC5 | CARRY | G6 |
| the publication arc | the 0.1.0 publication record; repo-prep | CARRY | Phase 3 and repo-prep |
| no CLI, no arithmetic, no conversion | N1 to N7 | CARRY | N1 to N7 |
| the Janet version floor | Q4 (OCaml 5.3) | ADAPT | C6; Janet 1.42.1 |
| the OCaml package name convention | Q5 | ADAPT | `itf-janet`, family naming |
| the specification-first order | the itf-ocaml spec-first lane | CARRY | Phase 2 after this charter |

No row is re-derived. No row is blocked by an open decision.

## 10. Routing and the trace loop

The routing table has one row per contract clause. The backends are the
Quint predicate, the deterministic conformance config and the pin and
drift gate. A clause with state-machine semantics routes to Quint. A
shape, taxonomy or precision clause routes to the conformance config. A
versioning clause routes to the pin and drift gate.

| clause | backend | coverage class |
| --- | --- | --- |
| acceptance totality and the refusal order | Quint predicate | checked-with-a-planned-instrument |
| value forms and the four shape rules | Quint predicate | checked-with-a-planned-instrument |
| integer grammar and canonicality | Quint predicate | checked-with-a-planned-instrument |
| the `{s,e,c}` structure and the boundary | Quint predicate | checked-with-a-planned-instrument |
| trace structure and the absence rules | Quint predicate | checked-with-a-planned-instrument |
| the refusal taxonomy and its locations | Quint predicate | checked-with-a-planned-instrument |
| writer determinism and order | Quint predicate | checked-with-a-planned-instrument |
| the budget callback | Quint predicate | checked-with-a-planned-instrument |
| canonical byte identity | conformance config | checked-with-a-planned-instrument |
| corpus acceptance and refusal agreement | conformance config | checked-with-a-planned-instrument |
| duplicate-member refusal at every depth | conformance config | checked-with-a-planned-instrument |
| the value-constructor refusals | conformance config | checked-with-a-planned-instrument |
| the corpus pin and the version pins | pin and drift gate | checked-with-a-planned-instrument |
| the parse-stage kind pair | Quint predicate | checked-with-a-planned-instrument |
| the JSON substrate pin | pin and drift gate | checked-with-a-planned-instrument |
| the API surface shape | conformance config | checked-with-a-planned-instrument |

Coverage counts: 0 checked-now, 16 checked-with-a-planned-instrument, 0
deferred-with-evidence.

The three former deferrals re-classify by the owner rulings of
2026-12-01. The parse-stage kind pair routes to the Quint predicate,
because the total order is fixed. The JSON substrate pin routes to the
pin and drift gate, because the manifest pins janet-json 0.2.0. The API
surface shape routes to the conformance config, because the
tagged-outcome surface is fixed. The recorded transformation attempt
stands. The standard vocabulary, the farm's rule inventories and the
family precedent decide no substrate, no refusal order and no API
shape. The owner ruled all three.

The trace loop is the forward requirement. The chain runs from the
charter to the Quint predicates, to the bounded verify runs, to the
fixture adjudication and to the Janet capture. This charter makes the
chain explicit. It does not build the chain.

The equivalence contract is state-equivalence per step. Two traces are
equivalent when their state sequences have the same length and every
state pair is equal by value identity over the eleven ITF forms. A
per-trace digest is supporting evidence, not the comparison. The
observable surface uses the ITF shapes by name: boolean, string,
`#bigint`, list, `#tup`, `#set`, `#map`, record, variant, unit and
`#unserializable`.

## 11. Sources

All URLs were read on 2026-12-01 unless a date is stated.

| source | reference |
|---|---|
| ADR-015, canonical | https://apalache-mc.org/docs/adr/015adr-trace.html (last revised 2025-11-11) |
| the amended grammar | `docs/projects/mimosa-grove/got/got-grammar.md`, `5c207ee` |
| itf-ocaml charter | `docs/projects/mimosa-grove/itf-ocaml/requirements.md` |
| itf-ocaml specifications | `docs/projects/mimosa-grove/itf-ocaml/specs/`, seven files |
| itf-ocaml implementation plan | `docs/projects/mimosa-grove/itf-ocaml/itf-ocaml-impl-plan.md` |
| itf-ocaml published tree | `~/development/itf-ocaml-publish`, tag 0.1.0 |
| itf-ocaml benchmark | `itf-ocaml-publish/docs/benchmarks.md` |
| the fixture corpus | https://github.com/Mimosa-Grove/quint-checktrace, tag `v0.2.0`, commit `b97f0ed1c` |
| the roadmap row | `docs/projects/jennystats/prioritised-roadmap.md`, item 28c |
| the Janet substrate contract | `docs/projects/jennystats/janet-json-020-requirements.md` |
| the parse-order alignment note | `docs/projects/mimosa-grove/itf-ocaml/alignment-janet-json-020-parse-order.md` |
| `itf-py` | https://github.com/konnov/itf-py, v0.5.0, MIT |
| `itf-rs` | https://github.com/informalsystems/itf-rs, v0.4.0, Apache-2.0 |
| `itf-go` | https://github.com/informalsystems/itf-go, Apache-2.0 |
| `Trace.ts` | https://github.com/informalsystems/vscode-itf-trace-viewer, Apache-2.0 |
| Quint `itf.ts` | https://github.com/quint-co/quint, `src/itf.ts`, Apache-2.0 |
| `ocaml-quint-connect` | https://gitlab.com/nomadic-labs/ai-harness/ocaml-quint-connect, `48c03f16`, MIT |

## 12. Documentation standard

This document follows Simplified Technical English writing rules: one
idea per sentence, one term for one meaning and active voice. The
amended grammar's style layer governs where it and STE differ. House
spelling is British. The forms artefact and normalisation are canonical.
No ASD-STE100 compliance is claimed.
