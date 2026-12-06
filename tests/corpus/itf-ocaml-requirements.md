# itf-ocaml requirements

Written 2026-11-18. This document is the Phase 1 charter for the `itf-ocaml`
library, item 28 of the 2026-11-17 roadmap ruling. It states what the library
delivers, what it refuses to deliver, the constraints it obeys, the prior art it
must surpass, and the criteria that decide completion.

The charter lives in the documentation tree at
`~/development/docs/projects/mimosa-grove/itf-ocaml/`. At scaffold time a copy
transplants into the package tree, and that copy is never committed to the
published repository. The Q2 rider's survey note lands in the same lane
directory and stays out of the published tree.

Companion records:

- [itf-ocaml-requirements-prompt.md](itf-ocaml-requirements-prompt.md) - the
  dispatch that produced this document.
- [requirements-consolidation-map.md](requirements-consolidation-map.md) - the
  rule inventory and the no-loss walk for fix round 15.
- Board: mimosa-dev/documentation #113 (`project::other`, `tier::strong`).
- The anchor consumer's contract:
  `~/development/docs/projects/mimosa-grove/quint-check-trace/requirements.md`.
  Its rules R14 (value grammar), R17 (integer normalisation), R18 (refusal
  classes), R10 (trace variable reconciliation), R35 (the corpus gate's
  agreement rule) and R36 (edge fixtures) define the behaviour the library must
  be able to carry, the regions the anchor decodes and the comparison that AC2
  measures.

## 1. What the library is for

ITF is the Informal Trace Format: a JSON encoding of an execution trace, defined
by ADR-015 of the Apalache project. A trace is a sequence of states. Each state
maps the declared variable names to values. A check evaluates invariants over
the recorded states, and it never executes the specification.

Producers: the Quint simulator, the Apalache model checker (through
`--out-itf`) and any instrumented program that records its own states.
Consumers: checkers, viewers and test harnesses.

The family ruling of 2026-11-17 sets three sibling libraries, one per language:
`itf-ocaml` (28), `itf-c` (28b), `itf-janet` (28c). Each library is AGPL
v3-or-later. Each library reads and writes ITF. The owner overruled the
family's read-heavy norm, so the writer is a first-class deliverable and not a
later addition.

OCaml is the first of the three. The anchor consumer is `quint-checktrace`,
published on 2026-11-18, whose entire input is one ITF trace. That consumer
carries its own decoder today, and the decoder is type-directed. The library
replaces the parse and structural-decode layers of that decoder without a
change of verdict on its fixture corpus, and it keeps the value-identity and
shape duties that section 6.6 assigns. The declared-type pass, the integer
interpretations that need a type, the canonicalisation of the `{s,e,c}` member
text and the classes that depend on a declaration stay in the anchor (section
6.6).

## 2. Goals

G1. **Read an ITF trace into a typed OCaml value.** The reader accepts the
ADR-015 forms and keeps integers as exact values. It reports every refusal as a
named refusal, with a class where the class is a format fact, a JSON path where
one exists and a byte offset where the parser supplies one.
The non-decimal and non-canonical integer text refusals carry their path and
the raw value, the text or the non-string value, and the consumer assigns the
class (section 6.2). The trace type
carries `vars`, `states`, `loop`, `#meta` and `params`, and the last two pass
through as data. It also carries the names of any top-level members beyond those
five (section 6.4).

G2. **Write an ITF trace from an OCaml value.** The writer emits ADR-015 forms,
with the one documented accommodation in G6. Its output is deterministic: the
same value produces the same bytes.

G3. **Carry a documented precision boundary.** The library states which inputs
it accepts, which it refuses, and why. The v0.1.0 reader is strict. It refuses
every shape that ADR-015 forbids and every shape it cannot classify. It accepts
only the deviations that G6 records. Strictness parameterisation stays a
recorded future-version candidate (section 8, Q2); it is not a v0.1.0 option.

G4. **Serve the anchor consumer without loss.** The parse and structural-decode
layers of the `quint-checktrace` decoder become calls into the library, and the
library writer replaces the anchor's value rendering. The declared-type pass
stays in the anchor (section 6.6). The anchor's integration assigns each library
refusal the class set by the allocation in section 5.4, the per-position
outcomes of section 6.6 and the integer-text mapping of section 6.2: a
format-level class is the class the library reports; a split class stays with its
owning clause; a type-policy class stays with the anchor's typed pass; and where
the baseline also refuses the same input, the integration reports the baseline's
class at the same path. The integration preserves the measured distribution over
the 59 classed fixtures (AC2). Its fixture corpus and its corpus gate report the
same verdicts before and after (AC2).

G5. **Publish as an opam package.** The library installs with `opam install`,
builds with dune, and runs on the OCaml version that the anchor consumer pins.

G6. **State its deviations.** The README records every entry of the ledger
below, with its evidence and its reason. A deviation takes one of three forms:
the library refuses content that ADR-015 permits, it accommodates a form that
the anchor consumer needs at its own layer, or the anchor's integration reports
a different class than the baseline reports for that refusal. `itf-py` and
`itf-go` both accept bare
JSON numbers. ADR-015 revision 2023-09-14 forbids them, and this library refuses
them. A library that hides these choices leaves its callers to discover them.
The ledger set is closed:

1. The unit form `{"tag":"UNIT"}` is accepted and written back (section 6.1).
   This is the one accommodation.
2. A duplicate object member name is refused at every decoded depth (section
   6.3). ADR-015 is silent on duplicates, and JSON text with a duplicate name
   is still JSON.
3. An empty `vars` array and an empty name inside `vars` are refused under the
   class 15 `vars` rule (sections 5.4 and 6.6). ADR-015 requires an array of
   strings and requires neither the array nor a name to be non-empty.
4. Standalone non-canonical decimal text on a `#bigint` value is refused: a
   leading zero (`007`, `00`) and `-0` (section 6.2). ADR-015's grammar
   `[-][0-9]+` admits those spellings. The refusal carries no class number, and
   the integration maps it by position as section 6.2 states. Text outside that
   grammar, such as a leading `+`, is the separate non-decimal refusal, and the
   grammar does not admit it, so that refusal is not a deviation. Text inside
   the `{s,e,c}` shape passes the grammar check and is preserved verbatim
   (section 6.2). The writer refuses the non-canonical spelling, which is entry
   9. The anchor's typed pass canonicalises the member text it reads for its own
   comparison (section 6.6).
5. A structurally malformed exact three-key `{s,e,c}` object is refused at an
   `int` position, where the anchor's integration reports class 12 (section
   6.6). Structural malformation here is shape only: a member whose JSON form
   is wrong, meaning `s` or `e` not a `#bigint` object, or `c` not an array of
   `#bigint` objects. A missing `s`, `e` or `c` key is not this shape: the
   object is a record, and the library forwards it. At an `int` position the
   anchor's type check refuses that record at class 13, and a wrong member form
   draws class 12, at the classes section 6.6 states. A `#bigint` object whose
   value is not a JSON string is not shape malformation: it is the non-decimal
   integer text refusal at the member path, at the class section 6.2 states. The
   class 12 report belongs to the typed pass on grammatically valid member text.
   ADR-015 permits the object as a record, and the corpus carries no
   representative of the structural refusal.
6. The same structural refusal fires at every other position. ADR-015 permits
   the object as a record, and the anchor at `aded58c` forwarded it as a record
   (section 6.6). The integration reports the baseline's class where the
   baseline's type check refuses the object, and the refusal is class-free only
   at a record-typed position whose field types accept it (section 6.6).
7. The class-10 narrowing: an exact two-key `tag`/`value` object with a
   non-string `tag` reports class 13 at a declared type that is neither a
   variant nor a record, where `aded58c` reported class 10. R18 scopes only the
   malformed-variant clause of class 10 to a variant position (section 6.6,
   AC3).
8. A state `#meta.index` that is not an integer is refused under the class 6
   shape clause (sections 6.4 and 6.6). ADR-015 says a state's `#meta` may be
   an arbitrary object, so a non-integer index is ADR-legal content that the
   library refuses. The anchor at `aded58c` refuses it at class 6, the same
   model as entry 3.
9. Non-canonical decimal text inside the `{s,e,c}` shape is refused on write.
   The reader accepts that text and preserves it verbatim (section 6.2). The
   writer refuses it as `non-canonical integer text`, so an accepted trace that
   carries it is not writable. ADR-015's grammar `[-][0-9]+` admits every such
   spelling, and its record rule permits the object. The refusal is therefore a
   deviation in the write direction. The writer refuses rather than repairs, so
   an emitted trace always carries canonical text (C10, AC1, Q3). The baseline
   fixture that carries such chunk text decodes at exit 0 and is not writable
   (section 6.2). No baseline round-trip fixture carries such text.
10. A bare JSON `null` at a value position is refused as the `null value`
    refusal (section 6.1). ADR-015 lists eleven expression forms, and none is a
    null. ADR-015 states that a variant's `value` may be of any type, so a null
    there is ADR-legal content that this library refuses. In the other
    expression positions the status of a null is a reading, and this library
    takes the strict reading. The anchor at `aded58c` reports class 13 for a
    null at `int`, `str` and record positions, the class its baseline reports,
    so no class moves at those positions. Inside the exact `{s,e,c}` shape the
    same refusal fires at the inner path and the anchor's classification is
    class 12 at the object path (section 6.6).

## 3. Non-goals

N1. **No specification evaluation.** The library decodes and encodes traces. It
does not read Quint or TLA+ sources, and it does not evaluate invariants. It
receives no declared type, so it cannot classify a value against a declaration
and it cannot decide whether a `{s,e,c}` object is an integer or a record. That
work belongs to the consumer and stays there (section 6.6).

N2. **No model checking, simulation or trace generation.** The library does not
run a specification to produce a trace. It moves traces between JSON and OCaml
values.

N3. **No CLI in v0.1.** The library ships as a library. A converter binary is a
separate decision and it is not in this scope.

N4. **No JSON-Schema-style validation of metadata content.** The library runs no
schema validator over metadata. The trace `#meta` content is arbitrary by
design. The library preserves it and does not interpret `varTypes`, `source` or
`status` beyond passing them through. The contract's `#meta` checks are
trace-structure rules, not metadata content rules: the library refuses a state
`#meta` that is not a JSON object and an `index` that is not an integer
(sections 6.4 and 6.6, G6 entry 8).

N5. **No unrolling of `loop`.** A lasso trace records a loop index. The library
exposes the index and does not expand the loop.

N6. **No arithmetic on trace values.** The library renders and round-trips
values. It does not add, compare or semantically order them. Integer values need
no arithmetic library, and Q1 settled that.

N7. **No format conversion.** ITF to JSON Lines, ITF to TLA+ and ITF to other
trace formats stay out. The family covers one format.

## 4. Constraints

C1. **Licence: AGPL-3.0-or-later.** The `LICENSE` file carries verbatim GNU
text. The README ends with the standard AI-assistance line.

C2. **ADR-015 is the format authority.** The canonical document is
https://apalache-mc.org/docs/adr/015adr-trace.html. It was last revised
2025-11-11, and that revision only clarified variant serialisation.

C3. **Integers never pass through floating point.** ADR-015 requires the
`{"#bigint":"<decimal>"}` form for every integer, small or large. It gives JSON
parser integer limits as its reason and cites RFC 7159. A `float` carries 53
bits of mantissa, so any integer path through `float` loses values above 2^53.
The format requirement prevents that loss as a consequence.

C4. **Value identity is preserved on round-trip.** A record stays a record, a
set stays a set, a tuple stays a tuple and a variant stays a variant. The exact
three-key `{s,e,c}` object stays an ordered record at every position, except in
two cases (section 6.6). A structurally malformed object is refused at every
position: shape only, a member whose JSON form is wrong. The integration reports
the class that section 6.6 assigns at that position, which is the baseline's
class wherever the baseline refuses the object. A member whose value is not a
decimal string is the library's
non-decimal refusal (section 6.2). The anchor's typed pass reads a grammar-valid
object as an integer at a position whose declared type is `int` (section 6.6).
`itf-go` decodes `#set` into a list. That loss is refused here.

C5. **Refusals are typed and located.** Each refusal names its kind and, where
the input allows, a JSON path and a byte offset. A refusal whose class is the
consumer's to assign reports no class number. The library is type-blind, so a
position-only mapping cannot decide between class 10 and class 12 at one path
(section 6.2). The non-decimal and non-canonical integer text refusals are that
case. A caller that reports errors to users needs the kind and the location.

C6. **The build is dune and opam, with generated opam files.** The anchor
consumer uses `(lang dune 3.17)`, `(generate_opam_files true)` and a version
string in `dune-project`. The library follows that layout.

C7. **Zero runtime dependencies.** The library carries its own JSON layer (Q7)
and represents integers as decimal text (Q1). No runtime library
dependency exists beyond `ocaml`. The generated opam file names `dune` as a
build dependency and `odoc` with `with-doc`, as the anchor's own opam file does.
Its dune `libraries` field names no library beyond the standard library.

C8. **Performance is measured, not asserted.** The anchor consumer records 212
ns per value node on a flat list of 4,000,000 elements, 1.698 s for 8,000,002
nodes, on one machine. The library publishes a comparable figure and a
reproduction command, as `itf-py`, `itf-rs` and `itf-go` do not.

C9. **UTF-8 is validated; ASCII is not required.** Traces may carry any valid
UTF-8, including the diamond operator that Apalache writes into metadata.

C10. **The writer output is byte-stable.** Instrumented programs compare trace
digests. Two runs over the same value must produce identical bytes, so set and
map emission order is defined by rule, not by hash order. The writer sorts set
elements and map entries by rendered form; record fields keep insertion order
(Q10).

C11. **The budget is opt-in and caller-owned.** The reader consults a caller's
budget callback once per visited node. v0.1.0 sets no default deadline and hides
none. With no callback, the read runs to completion. A stop result ends the read
and returns a named outcome; no exception escapes. The callback's cost is
measured and published.

## 5. Prior-art survey

Required subsection of Phase 1. The test is the ADD test: a fill is valid on
contracts, precision boundaries, performance or a tier that nobody fills. It is
never valid on authorship.

### 5.1 Implementations in the field

| library | language | licence | direction | integer model | validation |
|---|---|---|---|---|---|
| `itf-py` 0.5.0 | Python | MIT | read and write | Python `int`, unbounded | none beyond shape |
| `itf-rs` 0.4.0 | Rust | Apache-2.0 | read, plus serde trace and value serialisation | `dashu_int::IBig` | serde error types |
| `itf-go` | Go | Apache-2.0 | read | 64-bit `int`, panics on overflow | ad hoc `error` values |
| `Trace.ts` | TypeScript | Apache-2.0 | read, structural | `string` (kept as text) | none |
| `Itf` in `ocaml-quint-connect` | OCaml | MIT | read | `Int of int`, `BigInt of string`, plus `Float` and `Null` | ad hoc strings; a result for JSON errors and I/O errors |

Sources: see section 9.

### 5.2 What each one does

`itf-py` (konnov/itf-py, MIT, version 0.5.0) is the reference both-directions
implementation. It exposes `trace_from_json`, `trace_to_json`, `state_from_json`,
`state_to_json`, `value_from_json` and `value_to_json`. Records arrive as
`namedtuple`, sets as `frozenset`, maps as `frozendict` and variants as
decorated classes. Integers become Python `int`, so precision is native and
unbounded. Its README calls the library intentionally minimalistic, and its one
dependency is `frozendict`.

Two behaviours matter for this project. First, a bare JSON number falls through
the decoder's final branch and is returned unchanged, so `itf-py` accepts a form
that ADR-015 forbids. Second, `#bigint` is tested by membership, not by exact
shape, so a record whose field set includes a `#bigint` key cannot be
represented. Neither behaviour is a defect for exploratory work in a prompt. Both
matter to a checker that must report what it accepted.

`itf-rs` (informalsystems/itf-rs, Apache-2.0, version 0.4.0, Rust 1.65 floor)
deserialises a trace into a caller's own types through serde. It provides
`trace_from_str`, `trace_from_value`, `from_str` and `from_value`. Its `Value`
type carries `BigInt`, `Set`, `Map`, `Tuple`, `Record` and `Unserializable`
modules, and `BigInt` keeps arbitrary precision in `dashu_int::IBig`. The trace
type derives `Serialize` and the crate depends on `serde_json`, so a caller can
serialise a trace through serde. The crate publishes no dedicated writer
helper, and its own description calls it a library for consuming traces.
ADR-015's implementation list calls it "(de-)serializing".

`itf-go` (informalsystems/itf-go, Apache-2.0) is the thinnest of the four. It
declares `Trace`, `State` and `Expr`, and it reads a file with `LoadFromFile`.
Four properties limit its use: `#bigint` is parsed with `strconv.ParseInt` at 64
bits and panics on overflow; a bare JSON number is accepted as `float64`; `#set`
decodes to a list; and map keys are stringified by concatenation, with a source
comment that records the resulting collision risk. Its README example is
unfinished. It is not listed among the ADR implementations.

`Trace.ts` (informalsystems/vscode-itf-trace-viewer, Apache-2.0) is a typed view
of the raw JSON for the extension's display panel. It provides predicates
(`isMapObject`, `isSetObject`, `isTupleObject`, `isSumObject`, `isBigintObject`)
and difference helpers over sets, tuples and maps. Integers stay strings. It
decodes nothing into native values and writes nothing.

`Itf` inside `ocaml-quint-connect` is the one OCaml implementation in the field.
The archived GitHub mirror (mathiasbourgoin, MIT) states that development moved
to Nomadic Labs on GitLab, and the GitLab project is public and active. The
claims here were read at GitLab `master`, commit `48c03f16`, on 2026-11-18. Its
reader exposes `parse_string` and `parse_file`, and it builds model-based-testing
steps: `action_name`, `bindings`, `nondet_picks`, with `mbt::actionTaken` and
`mbt::nondetPicks` handled explicitly. Both reader entries return a result for
JSON errors and for I/O errors. `parse_file` catches `Sys_error` and returns
`Error ("File error: ...")`. Its `Value.t` carries `Int of int`, `Float of
float`, `Null` and `BigInt of string`.

No opam package exists for it, and the opam package page returns 404.

### 5.3 The OCaml slot

The slot must be verified as unfilled before the project proceeds. Searches on
2026-11-18:

- opam, full package-name list on this machine (opam 2.6.1): no package matches
  `itf`, `apalache` or `informal trace`. The only Quint-named package is
  `quint-audit`, which is ours and which lints specifications.
- GitHub repository search, `itf language:OCaml`: one result, an unrelated
  course repository with no ITF content.
- GitHub repository search, `quint language:OCaml`: three results, namely
  `quint-audit`, `quint-checktrace` and `ocaml-quint-connect`.
- ADR-015's own implementation list names `itf-py`, `itf-rs`, `Trace.ts`, the
  ITF Trace Viewer, Apalache and Quint. It does not name `itf-go` and it does
  not name any OCaml library.

Result: the standalone OCaml ITF library slot is **unfilled**. One OCaml reader
exists inside a larger model-based-testing harness, and it is not published to
opam.

### 5.4 The fill

The library fills five axes:

1. **A general OCaml library with a published contract.** The one OCaml reader
   in the field sits inside a model-based-testing harness, is absent from opam,
   and publishes no written contract of what it accepts and refuses. This
   library is the general entry: reader and writer, on opam, with the precision
   boundary stated as a contract a caller reads before adoption.
2. **A writer in OCaml.** `ocaml-quint-connect` writes nothing. `itf-go` and
   `Trace.ts` write nothing. `itf-rs` serialises traces through serde but
   publishes no writer helper. `itf-py` writes through a dedicated API, and it
   is the only sibling that publishes one. This library is the first OCaml
   implementation with a writer.
3. **Precision boundary, as a documented contract.** No sibling states which
   forms it refuses. The anchor consumer defines sixteen refusal classes, the
   class 10 and class 12 split for integer text and the textual
   normalisation of the Rust backend's `{s,e,c}` integer object. That contract
   is the design input, and no sibling carries it. Six classes are format-level
   and the library carries them in full: 1, 2, 4, 9, 14 and 15. Four are split
   along the structural and type line: the library carries the shape clause of
   6, 7 and 8 - including the `params` element rule, which no declaration can
   change - and the value-form clause of 10, and the anchor carries the
   remaining clause of each. Six are type-level or policy-level and stay in the
   anchor: 3, 5, 11, 12, 13 and 16 (section 6.6). The `null value` refusal is a
   library clause whose class the anchor assigns at a value position: the
   integration reports class 13 there, and class 12 at the object path inside the
   `{s,e,c}` shape (sections 6.1 and 6.6).
4. **Performance evidence.** No sibling publishes a decode cost. The anchor
   consumer publishes per-node numbers and a reproduction command. The library
   carries the same discipline, which also protects the consumer's deadline
   feature.
5. **A dependency-light tier that a checker can adopt.** `itf-py` pulls
   `frozendict`, `itf-rs` pulls `dashu-int`, `serde`, `serde_json` and
   `serde_with`, and the OCaml reader in the field pulls `yojson`. The anchor
   consumer's library depends on `unix` alone. A library that fits that profile
   is adoptable by a checker without adding a parser or a number library against
   its will. This library adds no runtime dependency at all (C7, Q7).

The overlap with `ocaml-quint-connect` is real and it is recorded, not hidden.
That project couples ITF reading to a step-driven replay model, keeps machine
integers in `Int of int`, accepts `Float` and `Null`, and publishes nothing to
opam. Q6 ruled that this combination leaves room for the general library
(section 8).

## 6. The contract the library must carry

The anchor consumer already encodes the format decisions that a library reader
must reproduce or deliberately change. This section names them so that the
specification phase starts from evidence.

### 6.1 Value forms

The accepted forms are ADR-015's: JSON boolean, JSON string,
`{"#bigint":"<decimal>"}`, JSON array for a list, `{"#tup":[...]}`,
`{"#set":[...]}`, `{"#map":[[k,v],...]}`, a JSON object with no leading-`#`
field for a record, a JSON object with exactly the two keys `tag` and `value`
whose `tag` is a JSON string for a variant, and `{"#unserializable":"<text>"}`
for a value that cannot be serialised.

A bare JSON `null` is not one of these forms. ADR-015 states that a variant's
`value` may be of any type, so a null there is ADR-legal content that this
library refuses. The reader refuses a null where an expression is required as
the `null value` refusal, at the value-decode stage, with the JSON path and no
class number (section 6.6). The value type carries no null constructor (G6
entry 10). The anchor at `aded58c` refuses the same value at class 13 at an
`int`, a `str` and a record position, and the integration reports class 13. A
probe linked against `aded58c` measures the three rows at `states/0/x`. A null
inside the exact three-key `{s,e,c}` shape draws the same refusal at the inner
path; the anchor's classification for that input is class 12 at the object path
(section 6.6).

Four shape rules hold at every decoded depth. An object that carries a
leading-`#` key carries that key and no other member. An unknown `#`-prefixed
key, more than one `#` key, a `#` key beside any other member and a record field
that starts with `#` are refusals (anchor class 9). A `#set` or a `#tup` value
is a JSON array. A `#map` entry is a two-element array. The `#bigint` form
carries its decimal text as a JSON string. A `#bigint` value that is not a JSON
string is refused by the grammar rule of section 6.2.

These rules apply to every decoded node before the `{s,e,c}` member-form check
of section 6.6. A forbidden form inside `s`, `e` or `c` therefore draws its
class 9 refusal, its class 10 refusal or the `null value` refusal at the inner
path.

Three forms need a consumer policy because ADR-015 does not settle them alone:

- The `{s,e,c}` object. It carries a sign, a base-10 exponent and base-10^14
  chunk groups in exactly the three keys `s`, `e` and `c`. The Rust backend
  emits it at or above 10^15; the anchor records that threshold as a working
  rule from probed emissions, re-checked at each version bump. The library
  preserves the exact three-key object as an ordered record at every position
  and validates its structural contract (section 6.6). The anchor's typed pass
  reads that record as an integer at a position whose declared type is `int`,
  applies the signed
  64-bit bound (class 12) and normalises its member text to canonical decimal
  `#bigint` text without arithmetic.
- The unit form `{"tag":"UNIT"}`. ADR-015's record rule admits a one-key object
  as a record, so this object is a degenerate record form. The operative reading
  is the unit interpretation that the anchor consumer and the ecosystem take.
  The anchor accepts it only at a position whose declared type is the unit type
  (`Ir_types.Tuple []`), because the pinned evaluator (the Rust evaluator v0.7.1
  that the anchor's install contract pins by the sha256 of its binary) accepts
  unit equality. At `int`, `str` and non-empty tuple positions it refuses the
  value at class 13, and at a record-typed position it reports the class 16
  collision. `check_type` accepts `Unit` only against `Ir_types.Tuple []`
  (`lib/decoder.ml` 545). The record collision is at `:569-571` and the type
  error is at `:581`. A probe linked against `aded58c` measures class 13 at the
  three non-record types and class 16 at a record. The library carries it as a
  value constructor and writes it back. The README records this reading as the
  one documented accommodation (G6, AC5), and the deviation ledger carries it.
- `{"#unserializable":...}`. ADR-015 permits it as expression form 11. The
  anchor consumer refuses it (class 11), because a checker cannot evaluate such
  a value. The library accepts it as a value constructor and writes it back.

### 6.2 Integer text

The reader keeps every integer as decimal text, never as a float
(C3, Q1). Two encodings carry that text, and the type-directed part stays with
the anchor (section 6.6, Q11).

Every `#bigint` text must match ADR-015's grammar `[-][0-9]+`: an optional
minus sign followed by a digit run. The rule holds for a standalone `#bigint`
value and for a `#bigint` member of the `{s,e,c}` shape, and it covers the
member value as well as the text. A `#bigint` member whose value is not a JSON
string at all, such as `{"#bigint":5}`, is refused by the same rule: a value
that is not a string carries no decimal text to match. Text outside that
grammar, such as `+1` or `12a`, is the same named format refusal,
`non-decimal integer text`, at the value-decode stage. It carries the JSON path
and the raw value, the text or the non-string value, and it carries no class
number: the consumer assigns the class (section 6.6). The baseline reaches
class 10 for both cases in the anchor's structural pass, at the member path or
the value path. `fixtures/bigint-s-noncanonical` carries
`s = {"#bigint":"+1"}` and records class 10 at `states/0/x/s`;
`fixtures/class10-bigint` records class 10 for a standalone `12a`. No corpus
fixture carries a non-string `#bigint` value.

The integer constructor's contract is the `[-][0-9]+` grammar. It accepts
any text that matches the grammar and keeps the text exactly as given,
whatever its spelling.

A standalone `#bigint` value, one that is not a member of the `{s,e,c}` shape,
must also carry canonical text. Canonical text is an optional minus sign
followed by a digit run with no leading zero, except for the single value `0`.
The reader refuses `007`, `00` and `-0` as `non-canonical integer text`, with
the JSON path and the raw text and no class number. The consumer assigns the
class. ADR-015's grammar admits those spellings, so their refusal is ledger
entry 4 (G6). The class is position-scoped. At a declared `int` position the
anchor at `aded58c` accepts those spellings, because its check tests the
optional minus and the digit run only, and its integration assigns class 12 to
the library's refusal. At a `str` or a record position the baseline refuses the
same value at class 13 at the same path, and the integration reports class 13.
A probe linked against `aded58c` measures class 13 at `states/0/x` for `007` and
`-0` at a `str` position and for `007` at a record position. No baseline fixture
carries a non-canonical standalone `#bigint`, so no baseline verdict changes. A
value beyond the evaluator's 64-bit range is accepted at decode and delegated
downstream, where it surfaces as an evaluator error rather than a silent
wraparound.

The `{s,e,c}` object carries the same meaning in a fixed three-key shape. The
library keeps the exact three-key object as an ordered record at every position
and validates its structure (section 6.6). Every `#bigint` member passes the
grammar check, and the library preserves its decimal text verbatim, sign,
exponent and chunks alike. It applies no canonicality check inside the shape.
The reader accepts and preserves non-canonical member text; the writer refuses
it as `non-canonical integer text`. An accepted trace that carries such member
text is therefore not writable.
The anchor's typed pass reads the record as an integer at a position whose
declared type is `int`. It canonicalises the member text, applies the signed
64-bit bound and refuses a value outside that range (class 12), before any
delegation. The bound is decided on the textual magnitude, with no arithmetic
and no range library. The reading of the object, the canonicalisation of its
text, the bound and class 12 are the anchor's, per Q11.

The baseline fixtures that carry non-canonical text inside the shape keep their
verdicts. `fixtures/bigint-chunk-noncanonical` carries `01` and
`00000000000001` chunk text and expects exit 0. That text passes the grammar,
and the anchor reads chunk value 1. `fixtures/bigint-s-negative-zero` (`-0`)
and `fixtures/bigint-e-noncanonical` (`01`) pass the grammar, and the anchor's
typed pass refuses them at class 12 at `states/0/x`.
`fixtures/bigint-s-noncanonical` (`+1`) leaves the grammar; the library's
non-decimal refusal carries `states/0/x/s`, and the anchor's integration reports
the class 10 that its baseline records at that path.

Q1 settled the representation: canonical decimal text, no arithmetic and no
zarith dependency. Q7 settled the dependency set: the in-tree JSON layer and
nothing else.

### 6.3 Duplicate members and offsets

The library keeps its own JSON layer (Q7). Duplicate object member names are
refused at every decoded depth, and byte offsets survive into diagnostics.
Standard JSON libraries drop both.

The library exposes the parse stage and the value-decode stage separately. The
parse stage returns the tree with byte offsets and per-object member lists,
duplicates included. The value-decode stage refuses a duplicate member in every
object it decodes. A consumer that ignores a region feeds only the regions it
decodes to the value stage. That split is how the anchor keeps its acceptance of
a duplicate inside an ignored state key (section 6.6).

### 6.4 Trace structure

A trace is a JSON object. `vars` is an array of non-empty strings. `states` is a
JSON array of objects. The trace `#meta`, when present, is an arbitrary JSON
object (N4). `params` is an array of strings when present. Members beyond these
five are accepted and carried unread, and their names are reported on the parsed
trace. The library does not bound the top-level member set, because ADR-015 does
not.

Each state is a JSON object. A state `#meta`, when present, is a JSON object.
Its `index` member, when present, is an integer. A `#meta` that is not an object
and an `index` that is not an integer are format violations that the library
refuses. The anchor consumer keeps the class 6 ordinal clauses at its own layer:
index equality, a duplicated index and partial presence (section 6.6, AC2).

A `loop` member that is present and not an integer is a format violation that
the library refuses. The anchor consumer keeps its class 7 range refusal at its
own layer (section 6.6, AC2).

`params` is carried as data (Q9). The reader accepts an array, empty or not, and
exposes it on the trace value. An empty array is carried as empty data; the
baseline's `fixtures/params-empty` carries `"params": []` and expects exit 0,
and the anchor's R18 class 8 states the acceptance. Every element is a JSON
string, and the reader refuses an element that is not a string. That refusal is
the class 8 element clause: a format fact that no declaration can change, so the
library reports class 8 (section 5.4). The baseline refuses every non-empty
`params` array at class 8 at `params` first, so no baseline fixture isolates the
element rule and no baseline verdict changes. An empty string is a valid `params` element; the
non-empty rule applies to `vars` names, not to `params`. A `params` member that
is not an array is a format violation and is refused. The anchor consumer keeps
its class 8 refusal of a non-empty array at its own layer (section 6.6, AC2).

### 6.5 Resource bounds

The anchor consumer ticks a clock once per visited node and stops on a deadline.
A hostile trace cannot hold the process open. The measured cost is 212 ns per
node. A library without a budget passes that problem to every caller.

Q8 rules the library's answer: an opt-in budget callback that the reader
consults once per visited node (C11). The cost of the consultation is measured
and published (AC6). v0.1.0 has no default deadline. A caller that passes no
callback gets no budget check, and the library hides no timeout of its own. The
anchor's clock tick and deadline stay its own layer, and the callback is the
hook that carries them.

### 6.6 The boundary with the anchor consumer

The anchor's decoder is type-directed. Its value decoder and its type check each
carry the resolved declared type, and its entry point takes the declaration list
(R14, R17, R18 classes 13 and 16). A general ITF library reads the format and
never reads a specification (N1), so it has no declared type at any position.
The boundary follows from that split. The owner ruled it on 2026-11-18
(section 8, Q11).

> **Owner ruling, 2026-11-18.** The boundary is confirmed at the strictest form.
> The type-blind library preserves the exact `{s,e,c}` three-key object as an
> ordered record. It also validates the structural contract of that shape:
> three keys, `s` a `#bigint` object whose text is a JSON string, `e` and `c` in
> their documented forms. Structural malformation means shape only: a member
> whose JSON form is wrong (`s` or `e` not a `#bigint` object, `c` not an array
> of `#bigint` objects). It is a named format refusal at a named point.
> Non-decimal member text is never structural malformation: it is the separate
> named refusal `non-decimal integer text` at that member path, and its
> baseline representative is `fixtures/bigint-s-noncanonical` at class 10 at
> `states/0/x/s`. Every semantic decision stays with the anchor's typed pass:
> the i64 bound, class 12 and canonicalisation, including the class 12 report
> for grammatically valid member text. The line is structural fact versus type
> fact. The class 6, 7 and 8 shape splits below draw the same line.

The library owns five layers:

1. Byte input and JSON parsing, with byte offsets and duplicate-member detection
   at every decoded depth (Q7, section 6.3).
2. Trace structure: the top-level object, `vars`, `states`, `#meta`, `loop`,
   `params` and the members beyond those five (section 6.4).
3. Value decode: the ADR-015 forms and the shape rules (section 6.1), the
   `null value` refusal (section 6.1), the decimal grammar of every `#bigint`
   text, standalone and inside the `{s,e,c}` shape (section 6.2), and the
   structural contract of that shape. Canonicality of a shape member's text, its
   sign value, its exponent, its chunk range and width, and the i64 bound are
   not this layer's.
4. The value type, including the constructors for the variant pair, the unit
   form and `#unserializable`. It carries no null constructor.
5. The writer.

The anchor keeps four layers:

1. Declared-type resolution from the specification and the descent that carries
   it (R17).
2. Type-directed classification and typing: the exact two-key `tag`/`value`
   object and the one-key unit object at a record-typed position (class 16), the
   value-versus-declaration check (class 13), the integer reading of a preserved
   `{s,e,c}` record at a position whose declared type is `int`, the
   canonicalisation of that record's member text, the class 12 decisions (the
   i64 bound and the canonical normalisation) and the class assignment for the
   library's integer-text and null refusals (sections 6.1 and 6.2).
3. Consumer policy that the format permits and the checker refuses: an empty
   `states` array (class 3), the `#meta.index` ordinal clauses (class 6), the
   `loop` range (class 7), a non-empty `params` array (class 8) and
   `#unserializable` (class 11).
4. The verdict, report and exit-code logic.

Three interface rules follow.

The library's value type keeps the structural distinctions that the typed pass
needs. The exact two-key `tag`/`value` object whose `tag` is a JSON string and
the exact one-key `{"tag":"UNIT"}` object each get their own constructor.
Structural decode gives that two-key form the variant reading and the one-key
form the unit reading. An exact two-key object whose `tag` is not a JSON string
stays a record with an ordered field list (C4). The typed pass reads the shape
from the field list: it refuses both readings at a record-typed position
(class 16), and it can apply its malformed-variant rule (class 10), instead of
guessing.

At a declared variant position the typed pass reports class 10 for that
malformed variant. At any other non-record position the record fails the
type-versus-declaration check (class 13). The decoder at `aded58c` refused class
10 at every non-record position. R18 scopes only the malformed-variant clause of
class 10 to a variant position; its other clauses are the value-form refusals,
which this document assigns to the library (sections 5.4 and 6.6). The corpus
pins the variant position (`fixtures/class10-variant-tag`). It carries six
class-10 fixtures outside any variant position: four value-form fixtures
(`fixtures/class10-tup`, `fixtures/class10-set`, `fixtures/class10-map` and
`fixtures/class10-bare-number`) and two integer-text fixtures
(`fixtures/bigint-s-noncanonical` at `states/0/x/s` and
`fixtures/class10-bigint` for the standalone `12a`). All six keep their
class-10 verdicts. No baseline fixture covers the changed position (G6, AC3).

The library keeps a JSON path and a byte offset on every decoded node. It
refuses a duplicate member in every object it decodes, and the anchor decodes
only the regions that R10 keeps (an undeclared state key is removed unread). The
split is why a duplicate inside an ignored state key keeps its accepted status.

The library's writer replaces the anchor's value rendering. It emits the unit
form `{"tag":"UNIT"}` exactly as the library reads it. That rule is the one
documented accommodation (section 6.1, AC4).

**The `{s,e,c}` shape.** An object whose member names are exactly `s`, `e` and
`c` is the `{s,e,c}`-shaped object. The library preserves it as an ordered
record with those three fields in that order. It never reads the object as an
integer. It validates the structural contract of the shape at its value-decode
stage. Each of the three keys must be present in its documented form. `s` and
`e` are `#bigint` objects; `c` is a JSON array of `#bigint` objects.

A wrong member type, a `#bigint` member that lacks its key and a `c` member that
is not an array of `#bigint` objects are structural format refusals. They fire
type-blind at the value-decode stage. A `#bigint` member whose value is not a JSON
string, and a `#bigint` member whose text does not match the `[-][0-9]+`
grammar, are the `non-decimal integer text` refusal at that member path (section
6.2). The value-form rules run first (section 6.1), so the structural refusal
covers only a member that is a valid form but not a `#bigint` object. A probe
linked against `aded58c` measures the order at an `int` position: `s =
{"#bigint":"1","x":2}` is class 9 at `states/0/x/s`, `c = [1]` is class 10 at
`states/0/x/c/0` and `c = [{"a":1}]` is class 10 at `states/0/x/c/0/a`.
`c = [{"#tup":[]}]` is a valid form that is not a `#bigint` object, so it draws
the structural refusal, reported as class 12 at `states/0/x`. The library checks
structure and grammar only: key presence, the documented JSON form of each
member, the array form of `c`, the string form of each `#bigint` value and the
decimal grammar of each member text. It does not check canonicality, the sign
value, the exponent value, the chunk range or the width; those are the anchor's.
It preserves the member text verbatim in the record, and the anchor's typed pass
reads it numerically and canonicalises it (section 6.2, R17). An object with the
three names plus any other member is not this shape and is a record (R17). An
object with fewer than the three names is not this shape either: it is a record,
and the library forwards it.

**Class outcomes at the shape.** The ruling is stricter than the anchor's
decoder at one point. At a position whose declared type is not `int`, `aded58c`
forwarded a structurally malformed exact-three-key object as a record, and the
library refuses it wherever the exact shape appears. A structural refusal is a
library format refusal with a name and a location. The integration assigns its
class by position, and the baseline at `aded58c` measured by a probe sets each
row:

| declared type | baseline at `aded58c` | integration report |
|---|---|---|
| `int` | class 12 at `states/0/x` | class 12 at `states/0/x` |
| `str` | class 13 at `states/0/x` | class 13 at `states/0/x` |
| `list int` | class 13 at `states/0/x` | class 13 at `states/0/x` |
| `tuple [int]` | class 13 at `states/0/x` | class 13 at `states/0/x` |
| record that rejects the fields | class 13 at `states/0/x` | class 13 at `states/0/x` |
| record that accepts the fields | accepted, exit 0 | class-free library refusal |

The class-free case is the last row only: a record-typed position whose field
types accept the object. Every other non-`int` row reports the baseline's
class 13 at the same path. At an `int` position the anchor's `decode_rust_bigint`
refuses a member that is not a single-key `#bigint` string and a `c` that is not
an array with class 12 (`lib/decoder.ml` 209-253, reached at 488-495); the
anchor's integration reports that class for the library's structural refusal. It
runs only under the exact three-key shape, so it makes no missing-member refusal.
A missing `s`, `e` or `c` key makes the object a record, which the library
forwards; at an `int` position the anchor's type check refuses that record at
class 13, and a wrong member form draws class 12, both at `states/0/x` by a
probe linked against `aded58c`. A non-decimal member value, text or non-string,
never reaches that typed refusal, because the library's grammar check refuses it
first and the anchor's integration reports class 10 at the member path (section
6.2). No class beyond the anchor's sixteen is created.

**The null inside the shape.** The value-form rules run first at every decoded
node (section 6.1). A null at `s`, at `e` or inside `c` therefore draws the
`null value` refusal at the inner path, `states/0/x/s` for example, with no
class number. The anchor's classification assigns class 12 at the object path
`states/0/x`, the class its baseline reports for the same input. An accepted
member form draws the structural refusal instead, with its class row above. The
baseline rows measured by a probe linked against `aded58c` are: `s = null` and
`c = [null]` at class 12 at `states/0/x`, `c = [true]` and `c = ["1"]` at class
12 at `states/0/x`, and `c = [{"#bigint":5}]` at class 10 at
`states/0/x/c/0`.

Every class-12 fixture (AC2's distribution) holds a structurally valid
exact-three-key object: its `s` and `e` members are single-key `#bigint`
objects with string text, and its `c` member is an array of the same. At least
fourteen carry a semantic violation. The violation is in the sign, the exponent,
the chunk range, the chunk width, the chunk count, canonicality or the i64
bound. The four fixtures named here are examples, not the set.
`fixtures/bigint-sign` carries a sign text that is neither `1` nor `-1`;
`fixtures/bigint-empty-chunks` carries an empty `c`;
`fixtures/bigint-s-two-chunk` carries the sign text `2` with
`c = [{"#bigint":"1"}]` and `e = {"#bigint":"0"}`, the same sign-text
violation as `fixtures/bigint-sign` (`lib/decoder.ml` 225-229); and
`fixtures/bigint-width-mismatch` carries the wrong width. The library forwards
every class-12 fixture as a record. The anchor refuses them in its typed pass at
class 12 (`lib/decoder.ml` 225-319), exactly as at baseline, so their verdicts
are unchanged. `fixtures/ignored-malformed-bigint` carries an empty `c` in an
ignored key; that object is semantically malformed, the same label as
`fixtures/bigint-empty-chunks`, and R10 strips the key unread, so the fixture
expects exit 0.

ADR-015 permits such an object as a record, so the structural refusal is a
documented deviation (G6, AC5). The corpus carries no representative of it: no
baseline fixture carries a structurally malformed exact-three-key object (shape
only: a member whose JSON form is wrong) at any position. The grammar refusal is
separate, and its baseline representative is `fixtures/bigint-s-noncanonical`:
that object is structurally well formed, its member text `+1` leaves the
grammar, the library reports `non-decimal integer text` at `states/0/x/s`, and
the anchor's integration reports the class 10 that its baseline records at that
path. The class 12 mapping belongs to the typed pass on grammatically valid
text: `fixtures/bigint-s-negative-zero` (`-0`) and
`fixtures/bigint-e-noncanonical` (`01`) pass the grammar, and the anchor's typed
pass refuses them at class 12 at `states/0/x`.

The record fixture (`fixtures/bigint-record-shape`) carries a fourth key and
stays a record. The gate comparison is therefore unaffected (R36 of the anchor
contract, which gives every edge fixture an expected exit code). AC3 adds cells
for both positions.

Refusal ownership follows the same split. The library owns every clause that a
declaration cannot change: JSON syntax (class 1), trace and state shape (classes
2 and 4), the class 6 shape clause (`#meta` not an object and `#meta.index` not
an integer), the class 7 shape clause (`loop` present and not an integer), the
class 8 shape clauses (`params` present and not an array, and a `params` element
that is not a string), the value-form clauses of classes 9 and 10 (the
hash-constructor rules of class 9 and the bare-number, `#set`, `#tup` and `#map`
shape rules of class 10), the decimal-grammar clause of class 10 (text outside
`[-][0-9]+` and a `#bigint` value that is not a JSON string, a named refusal
without a class number, section 6.2), the UTF-8 clause (class 14), the `vars`
name rules (class 15), the `null value` refusal at a value position (section
6.1) and the structural contract of the `{s,e,c}` shape.

The anchor owns every clause that a declaration or a checker policy decides: an
empty `states` array (class 3), declared-variable presence (class 5), the class
6 ordinal clauses (index equality, a duplicated index and partial presence), the
class 7 range clause, the class 8 non-empty clause, `#unserializable` (class
11), class 12, the type check (class 13), the record collision (class 16) and
the malformed-variant clause of class 10.

The library's taxonomy names its own refusals. A refusal whose class is the
consumer's to assign reports no class number. The library is type-blind, and one
path can carry class 10 or class 12 depending on the text's grammar (section
6.2). The non-decimal and non-canonical integer text refusals carry their path
and the raw text. The anchor's integration assigns each library refusal the
class that the allocation in section 5.4 sets and the per-position outcomes
above set. The assignment follows the refusal kind and the path in every other
case. A format-level class is the class the library reports. A split class
stays with its owning clause, and a type-policy class stays with the anchor's
typed pass. The integration preserves the measured distribution over the 59
classed fixtures (AC2). AC2 compares the result.

The specification phase starts on the ruled boundary.

## 7. Acceptance criteria

AC1. For every round-trip fixture in the acceptance corpus, a trace reads into a
value and writes back to bytes that are byte-identical to the fixture's
canonical bytes. The canonical form has these properties. No insignificant
whitespace: no space after `:` or `,`, no indentation and no trailing newline.
Object members emit in the order that C10 requires: record fields in insertion
order, and `tag` before `value` in a variant. String escaping is minimal: only
the characters that JSON requires, with the short escapes where they apply.
Output is UTF-8, with no `\u` escape for a non-ASCII character. Every integer is
`#bigint` with canonical decimal text: no leading zero and no sign on zero. The
acceptance corpus is every fixture under `tests/fixtures/` in the library tree,
and it has two kinds. A round-trip fixture carries canonical bytes. A refusal
fixture carries an expected named refusal and its JSON path, and an expected
refusal class where the document assigns one to that refusal (G1, C5). The
integer-text refusals carry no class number (section 6.2), so their fixtures
record the named refusal and the path only, and AC1 asserts the refusal itself
for them. The byte comparison of AC1 applies to round-trip fixtures only. The
round-trip direction starts from their canonical bytes. Refusal fixtures are
covered by the refusal cells of AC3, not by the byte comparison.

AC2. The anchor consumer replaces the layers that section 6.6 assigns to the
library, and it keeps its typed pass (Q11). The baseline is `quint-checktrace`
commit `aded58c`, tag `0.1.0`. Two artifacts carry the comparison, and each
proves a different part of it.

The first artifact is the gate's R35 counts line and its END-MARKER
(`== END OF GATE RUN ==`). The runner is the checker's gate mode with the
repository's own paths:

`quint-checktrace --gate test/corpus/corpus test/corpus/manifest.json test/corpus/hand-verified`

The corpus tree holds 67 specification files at the baseline, and the
hand-verified set holds eight fixtures. The per-category totals (`entries`,
`runnable`, `triples`, `agree`, `disagree`, `excluded`, `fixtures` and
`fixtures_disagree`) must be equal between the two runs. Both runs record
`disagree=0` and `fixtures_disagree=0`. This artifact proves corpus-total
agreement and, for the two exit-2 hand-verified fixtures, agreement on the exit
code, the stage prefix and the `must_contain` tokens. For the other six it
compares `expected_report` and `expected_silent`. No branch reads a class field,
and no hand-verified fixture carries a class field, so the artifact proves no
refusal class. Two of the eight are exit-2 evaluate refusals (`hand-precedence`,
`hand-evaluation-error`), so the set does carry refusal fixtures; neither one
names a class.

The second artifact is the anchor's `dune runtest` suite (`run_tests.sh` step 4,
`test/corpus_support.ml`). The suite exercises the 133 expected fixtures under
`fixtures/`, drawn from the 134 specifications that `run_tests.sh:16` counts for
the step-3 parse (`fixtures/spec.qnt` is a shared module with no expectation).
The suite selects the 59 fixtures whose free-text `requirement` field records a
class by their expected exit 2, and it compares the stage, the message tokens
and the class. It calls the decoder, the resolver and the metadata extractor in
process, and it never spawns the checker, so it compares no process exit code.
The decode refusal it asserts is the condition that the checker maps to exit 2.
The metadata comparison includes `unknown_top_level_fields`, so the fixture with
members beyond the five is checked there (section 6.4). The anchor's integration
keeps the full class allocation of section 5.4 and the per-position outcomes of
section 6.6. The measured distribution over the 59 classed fixtures is:

| class | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| fixtures | 3 | 6 | 1 | 1 | 1 | 5 | 2 | 4 | 3 | 7 | 1 | 16 | 3 | 1 | 3 | 2 |

The integration preserves that distribution, so those 59 keep their expected
classes. For the other 18, which record no class, the suite makes no class
claim. The four unclassed decode refusals take the decode-refusal branch and
assert a decoder error, the stage and their `must_contain` tokens;
`fixtures/vars-element` pins `decode`, `vars`, `1` and `vars/1`. The byte offset
is compared only where a class 1 or a class 14 diagnostic pins one
(`test/corpus_support.ml:376-381`), so no offset check applies to these four.
The nine resolve refusals get the resolve-stage and token checks. The five
evaluate and usage fixtures must decode successfully; the suite makes no further
claim for them because none carries an `expected_report`. This artifact proves
class agreement for the 59 labelled fixtures and no class claim for the other 18.

The suite also carries `fixtures/bigint-chunk-noncanonical`, which expects a
successful decode of `01` and `00000000000001` chunk text. That text passes the
grammar, and the library preserves it verbatim (section 6.2), so that fixture
keeps its exit-0 verdict and this artifact can pass.

The library's own AC3 taxonomy cells carry the class preservation that the
anchor artifacts cannot witness. The anchor artifacts witness the fixtures that
the baseline ships. They cannot witness a class that the library introduces, so
AC3 proves the class map and AC2 proves that the swap keeps the baseline
verdicts.

Three class outcomes after the swap have no counterpart in the compared fixture
set, and no baseline fixture covers any of the three inputs. The first is a
class that moves. An exact two-key `tag`/`value` object with a non-string `tag`
reports class 13 after the swap at a declared type that is neither a variant nor
a record, where `aded58c` reported class 10. R18 scopes only the
malformed-variant clause of class 10 to a variant position (G6, AC3). The second
is a value that the baseline accepts at an `int` position. A standalone
non-canonical `#bigint` value at a declared `int` position is accepted by
`aded58c` and reported as class 12 after the swap; at a `str` or a record
position both reports are class 13 (G6 entry 4, section 6.2). The third is a
structural refusal at a non-`int` position. The baseline refuses that object at
class 13 wherever its type check rejects the record, and accepts it only at a
record-typed position whose field types accept it; the integration reports class
13 in the first case and the library's class-free refusal in the second (section
6.6). The class claim therefore covers the compared fixture set, and its three
exceptions are named here.

AC3. The specification phase enumerates the library's refusal taxonomy by name,
one named refusal per refusal that the library can produce. Every entry in the
taxonomy has a cell that triggers it and a cell that does not. A cell states the
library's named refusal and its location. A refusal whose class is the
consumer's to assign carries no class number, and the cell that crosses the
boundary states the class that the anchor's integration reports (section 6.6).
Every ADR-015 value form has a read cell and a write cell. The acceptance
duties add cells for a non-empty `params` array read as data (Q9, section 6.4),
for an empty `params` array read as empty data (section 6.4), for a `params`
element that is not a string and is refused (section 6.4), for a top-level trace
member beyond the five carried and reported (section 6.4), for a trace without a
`#meta` member read successfully (section 6.4), for `#unserializable` read and
written, and for the unit form read and written.

The `{s,e,c}` duties add seven cells: a structurally valid three-key object read
as an ordered record at a position whose declared type is not `int`; the same
object written back unchanged; a structurally malformed three-key object whose
input is a member whose JSON form is wrong, refused by the library at a
non-`int` position and reported by the anchor with the class that section 6.6
assigns at that position; the same wrong-member-form input at an `int` position,
refused by the library and reported by the anchor with the class that section
6.6 assigns at an `int` position; the anchor's class-12 bound refusal at an
`int` position; a `null` inside the shape, refused by the library at the inner
path and reported by the anchor with the class that section 6.6 assigns at the
object path; and an overlapping input, a `#bigint` object that carries a second
member at `s`, refused by the value-form rule of section 6.1 as class 9 at
`states/0/x/s` before the member-form check of section 6.6 applies. Each library
cell states the library's named refusal and its JSON path. A missing-key object
is a record, not a structural input; the class 13 boundary cell covers its
refusal at an `int` position.

The integer-text duties add three cells: a `{s,e,c}` member whose text is not a
decimal string or whose value is not a JSON string, refused by the library at
the member path and reported by the anchor with the class that section 6.2
assigns at that path; a standalone non-canonical value at an `int` position,
refused with its path and reported with the class that section 6.2 assigns
there; and the same value at a `str` position, refused with its path and
reported with the class that section 6.2 assigns there.

The null duty adds one cell: a bare JSON `null` at a value position, refused by
the library with its path and reported by the anchor with the class that
section 6.1 assigns.

The boundary duties add one cell per anchor-owned clause in section 6.6: class
3, class 5, the class 6 ordinal clauses, the class 7 range clause, the class 8
non-empty clause, class 11, class 12, class 13, class 16, class 10's
malformed-variant clause and the narrowed class-10 position. The narrowed
position reports class 13 at a declared type that is neither a variant nor a
record. Each boundary cell shows the anchor refusing, with the expected class
number.

AC4. Every writer path emits an ADR-015 form, with the one documented
accommodation (the unit form, section 6.1). Integers emit as canonical decimal
`#bigint` text. No writer path emits a bare JSON number for an integer.

AC5. The README records each entry of the G6 ledger, with its evidence and its
reason, one bullet per entry. The G6 list is the complete set; an entry outside
it is not a deviation for this document. The form is the deviation ledger of
`quint-checktrace` (its `requirements.md`, section 1.5): a bullet list, with the
evidence and the reason on each entry.

AC6. A published benchmark records the decode cost per node and the
budget-callback cost per node. It names the machine (CPU model, core count,
memory), the toolchain (OCaml version, dune version, build profile), the command
and the run count. The record states that its numbers are one-run observations.

AC7. `opam install itf-ocaml` succeeds on OCaml 5.3 and `dune build` is clean.
The installed package exposes findlib library `itf` with one top-level module
`Itf` carrying the `Value`, `Reader` and `Writer` submodules (Q5). The README
names `ocaml-quint-connect` as the existing OCaml reader sibling (Q6). CI is
green on GitHub, GitLab and Tangled: a GitHub Actions workflow, a GitLab CI
configuration file and a Tangled pipeline, each in its own file.

AC8. The library has no dependency on Quint, Apalache or any external binary,
and no runtime library dependency beyond `ocaml` (C7). The generated opam file
names `ocaml`, plus `dune` as a build dependency and `odoc` with `with-doc`.
That is the set dune generates. The anchor's own opam file carries the same
build and documentation entries. No other package appears in `depends`. No
dune `libraries` field names a library beyond the standard library.

AC9. The style gate and the clean-room gate pass on every published file.

AC10. The value type admits construction only through validated constructors
(Q3). A constructor refuses an argument outside its contract, and the writer
refuses a value outside its contract instead of repairing it. The taxonomy names
each of these refusals, including non-decimal integer text on construction,
non-canonical integer text on write, a string that is not valid UTF-8 and a
map entry that is not a pair. Cells cover a refused construction and a refused
write, and each cell asserts the named refusal.

AC11. The reader API has no deadline parameter and no default deadline. The
budget callback is the only stop hook (C11). A long read with no callback is
supporting evidence for that absence, not proof of it.

A cell counts budget-callback calls: the reader calls the callback once per
visited node. A read with no callback completes over the same fixture with a
count of zero. A callback that returns a stop result ends the read and returns
a stopped outcome, one of the reader's named result variants. The stopped
outcome carries the node count, the JSON path and the byte offset of the
stopping node. Budget exhaustion is a named
outcome, not an exception that escapes to the caller. A cell proves the stop:
the callback stops at a fixture whose later nodes would trigger a refusal. The
read returns the stopped outcome instead of that refusal.

## 8. Rulings (owner, 2026-11-18)

Q1. Ruled: canonical decimal text, no arithmetic, no zarith dependency. The
reader checks ADR-015's `[-][0-9]+` grammar on every `#bigint` text, standalone
or inside `{s,e,c}`, and refuses a non-decimal string as a named format refusal
without a class number (section 6.2). It refuses a non-canonical spelling of a
standalone value (a leading zero, `-0`) as a second named refusal, also without
a class number; the consumer assigns the class. The writer refuses non-canonical
input rather than repairing it. The reading of the `{s,e,c}` object, the
canonicalisation of its member text, the sign value, the exponent, the chunk
range and width, the i64 bound and class 12 stay with the anchor's typed pass
(section 6.6, Q11). Zarith's arithmetic normalisation collapses distinct byte
strings and relaxes exactly the surface the refusal classes guard.

Q2. Ruled: strict reader for v0.1.0. Rider: the `ocaml-quint-connect`
reader's strictness handling is surveyed as evidence before the reader
specification freezes, and the survey note lands in this lane directory. The
strictness parameterisation is a recorded future-version candidate.

Q3. Ruled: value type plus `to_json` with validated construction; the writer
refuses non-canonical input. Rider: the per-state recorder surface and the
strictness parameterisation are documented as future-version candidates in the
specification phase's plan, so the additive path is on the record before
v0.1.0.

Q4. Ruled: OCaml floor 5.3 to match the anchor consumer (dune 3.17,
ocamlformat 0.29.0, Zanuda 2.0.0 unchanged).

Q5. Ruled: opam package `itf-ocaml`, findlib library `itf`, one top-level
module `Itf` carrying `Value`, `Reader` and `Writer` as submodules. The family
convention (itf-py, itf-rs, itf-go, later itf-c and itf-janet) keeps the
language in the package name.

Q6. Ruled: proceed as scoped, reader and writer. The README names
`ocaml-quint-connect` (Nomadic Labs, MIT) as the existing reader sibling
outside opam; this library is the general, dependency-light, both-directions
entry with a published contract.

Q7. Ruled: in-tree JSON layer (the anchor's 266-line parser pattern), zero
dependencies. Duplicate-member detection at every depth, byte offsets for
diagnostics and verbatim integer text are contract requirements a general
parser does not support.

Q8. Ruled: opt-in budget callback consulted per node, cost documented, no
hidden default deadline in v0.1.0.

Q9. Ruled: `params` carried as data. The principle: the library is strict
about format violations and faithful to ADR-015-legal content; the anchor
consumer keeps its refusal at its own layer, and AC2 is unaffected.

Q10. Ruled: the writer sorts set elements and map entries by rendered form;
record fields keep insertion order.

Q11. Ruled (2026-11-18): the section 6.6 boundary is confirmed at the strictest
form. The type-blind library preserves the exact `{s,e,c}` three-key object as
an ordered record and validates the structural contract of that shape: three
keys, `s` a `#bigint` object whose text is a JSON string, `e` and `c` in their
documented forms. Structural malformation means shape only: a member whose JSON
form is wrong (`s` or `e` not a `#bigint` object, `c` not an array of `#bigint`
objects). It is a named format refusal at a named point.
Non-decimal member text is never structural malformation: it is the separate
named refusal `non-decimal integer text` at that member path, and its baseline
representative is `fixtures/bigint-s-noncanonical` at class 10 at
`states/0/x/s`. Every semantic decision stays with the anchor's typed pass: the
i64 bound, class 12 and canonicalisation, including the class 12 report for
grammatically valid member text. The line is structural fact versus type fact,
and the class 6, 7 and 8 shape splits draw it the same way.

## 9. Sources

All URLs were read on 2026-11-18.

| source | reference |
|---|---|
| ADR-015, canonical | https://apalache-mc.org/docs/adr/015adr-trace.html (last revised 2025-11-11) |
| `itf-py` | https://github.com/konnov/itf-py, v0.5.0, MIT |
| `itf-rs` | https://github.com/informalsystems/itf-rs, v0.4.0, Apache-2.0 |
| `itf-go` | https://github.com/informalsystems/itf-go, Apache-2.0 |
| `Trace.ts` | https://github.com/informalsystems/vscode-itf-trace-viewer, `src/Trace.ts`, Apache-2.0 |
| `ocaml-quint-connect` | https://gitlab.com/nomadic-labs/ai-harness/ocaml-quint-connect, `master` at `48c03f16`, MIT; archived mirror https://github.com/mathiasbourgoin/ocaml-quint-connect |
| anchor consumer, published tree | https://github.com/Mimosa-Grove/quint-checktrace, commit `aded58c`, tag `0.1.0` |
| anchor consumer, decode contract | `docs/projects/mimosa-grove/quint-check-trace/requirements.md`, R10, R14, R17, R18, R35, R36 |
| anchor consumer, benchmark | `quint-checktrace` `docs/benchmarks.md` |
| opam package list | local switch, opam 2.6.1 |

## 10. Documentation standard

This document follows Simplified Technical English writing rules (one idea per
sentence, one term one meaning, active voice). No ASD-STE100 compliance is
claimed.
