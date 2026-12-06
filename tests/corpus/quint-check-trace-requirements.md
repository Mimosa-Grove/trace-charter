# quint-checktrace - requirements

Status: requirements, amended 2026-11-29 for the Quint 0.34.0 pin and
the corpus externalisation (section 16); earlier state, post-review round
20 fix, with specification errata 2026-11-14 (E1-E9), 2026-11-15
(E10-E15) and 2026-11-16 (E16), listed in section 15.

Pin: Quint 0.34.0 (the accepted set `{"0.34.0"}`), Rust evaluator v0.8.0,
Apalache 0.62.4 (used for one probe only).

Evidence base: `quint-audit/docs/probes/check-trace/` (probe record,
specs, traces, outputs and tools, captured in this session) and
`docs/projects/mimosa-grove/assurance-landscape-matrix.md`.

Home: this file lives in the coordination tree until the repository is
cut. At cut time it moves to the new repository as `requirements.md`,
unchanged. Probe evidence moves with it or is cited from the
quint-audit working archive.

Requirement tags: `[E]` means the requirement is traced to probe
evidence or to a named source; `[R]` marks an item that needed an owner
ruling. Rulings D1-D5 are closed in section 12; R41 names its owner
rulings in place.

## 1. Purpose and positioning

1.1. `quint-checktrace` answers one question deterministically: given a
Quint specification and a recorded ITF trace, does each named invariant
evaluate to false in any recorded state? It reports a per-invariant
verdict and nothing else. Evidence: `assurance-landscape-matrix.md`,
row "Runtime traces"; probe record F1, F8.

1.2. The instrument is a sibling of `quint-audit`: same report
discipline, same exit-code contract, same pin discipline, independent
implementation and release cadence. The two repositories share a format
and a corpus, not code. Evidence: the scoping brief; F1.

1.3. The lane boundary is the owner ruling of 2026-11-12: the checker
validates Quint artefacts only. It does not enter the stateless-contract
domain (the Trace Charter grammar lane), implementation conformance, or
proof. Evidence: `assurance-landscape-matrix.md`, "The Quint-lane
boundary".

1.4. "Standalone" means one binary plus the pinned Quint frontend; it
does not mean zero dependencies. The checker never simulates and never
model-checks: it consumes recorded states. Evidence: F1, F8.

1.5. **Divergences from peer practice.** Each divergence is deliberate
and recorded with its reason:

- Name-only invariants: `quint run --invariant` accepts an expression;
  the checker names declarations, because Quint carries no invariant
  metadata (F12).
- Qualified names (`s::bounded`) are refused; a wrapper `val` is
  required (R3).
- Lasso states are checked once and not unrolled (R16).
- `loop` is accepted for a shape no producer output in the evidence
  base emits (F11).
- Level 2 (transition legality) is deferred (2.2), while the TLA+
  trace-validation practice the instrument is positioned against
  validates transitions as well as invariants. The deferral is a scope
  decision, revisited if Level 2 is taken.
- Verdicts are boolean per invariant (R22); Apalache's `tracee` (ADR-023)
  evaluates arbitrary named expressions over ITF states and emits their
  values. The boolean contract keeps the report to PASS or FAIL.
- State ordinals are enforced when present (R15), while ADR-015 treats a
  state's `#meta` as an arbitrary object. The check detects reordering
  only when ordinals are present: R15 accepts ordinal-free traces, so a
  reordering that renumbers the ordinals, or a trace carrying no
  ordinals at all, passes it.
- `--main` is required (R2); `quint run` defaults to the filename. A
  wrong inference would attach a trace to the wrong module silently.
- A non-empty trace-level `params` array is refused (R18 class 8),
  while ADR-015 defines `params` as an optional array of names. v0.1
  has no channel for trace-level parameters, and no producer output in
  the evidence base emits them (F1, F11); an empty array carries no
  parameters and is accepted (R13).
- `{"#unserializable":"<text>"}` (ADR-015 expression form 11) is
  refused (R18 class 11), while ADR-015 permits that form in traces. An
  unserializable value cannot be evaluated, so a verdict over it would
  be invented.
- The Rust backend's `{s,e,c}` integer object is accepted (R17), while
  ADR-015 states that integers "must be" written as `#bigint`. The
  acceptance is deliberate: the recorded traces carry the form, and the
  0.33.1 backend emitted it at or above 10^15; section 12a records the
  upstream defect. The pinned 0.34.0 writer emits the plain decimal
  `#bigint` form at or above 2^53 instead, so the acceptance now serves
  recorded evidence and third-party producers, not the current writer.
  The decoder normalises the form textually to a decimal `#bigint`
  before evaluation.
- Extra state keys are accepted and ignored, and `vars` is demoted to a
  shape check (R10, R13). ADR-015 states that each state defines a value
  for every variable named in `vars`; the checker reads state keys
  instead, because producers emit instrumentation the spec does not
  declare.
- `{"tag":"UNIT"}` is accepted as a unit tuple at positions whose
  declared type is not a record (R14). ADR-015 has no such form; the
  pinned evaluator accepts a state carrying it (probed).
- Quint accepts `{"tag":"UNIT"}` as the record `{ tag: "UNIT" }` at a
  record-typed position; the checker refuses it and exact `tag`/`value`
  objects there at decode (R18 class 16). The pinned evaluator's
  deserialisation is type-blind at this boundary and can panic or return
  a silently wrong verdict (section 2.6).
- Exit codes are computed from the checker's own verdicts (R30), where
  `quint run` returns 1 for both a violation and a runtime error. The
  split keeps a could-not-run from reading as a finding.

## 2. Scope

2.1. **Level 1 only.** v0.1 evaluates state invariants over recorded
states. For each named invariant it reports PASS with the wording "no
violation observed in this trace", or FAIL naming the invariant and the
first violating state. It never reports that an invariant holds.
Evidence: the scoping brief; F9, F10.

2.2. **Level 2 is deferred.** Transition legality (is each recorded step
a spec-sanctioned transition?) needs hand-written trace-validation
refinement specifications, which is the TLA+ practice and a design of
its own. The recorded ITF carries no trustworthy transition identity:
without `--mbt` there is no action label, and with `--mbt` the label is
the simulator's claim rather than a checked fact. Evidence: F3; the
scoping brief. The deferral is recorded here so that v0.1 does not
imply Level 2 coverage.

2.3. **Non-goals for v0.1.**

- implementation-trace conformance (mapping non-Quint observations into
  spec-level ITF); this is the successor adapter lane;
- transition legality (Level 2);
- model-based test generation;
- prose or markdown contract consumption (the Trace Charter grammar lane);
- temporal properties, liveness, fairness and deadlock checking;
- simulation (`quint run`) or verification (`quint verify`) at check
  time;
- spec linting (`quint-audit` owns that lane);
- TLA+ specifications.

2.4. **Producer scope.** The supported producer is the Quint simulator
(`quint run --out-itf`, both backends). An ITF trace from another
producer is accepted when its values decode under section 6 and every
variable the spec declares is present. Apalache temporal counterexamples
carry extra instrumentation variables and arbitrary `#meta`; those
extras are removed before evaluation (R10) and the state's own `#meta`
is replaced by the empty object (R21), so such a trace is accepted when
the spec variables are present, whatever the extras carry, subject to the
input contracts of section 6. This promise does not waive R13's shape,
R18's refusals or the type contract: an otherwise matching trace that
violates any of them is refused. Duplicate
members inside an ignored key's value are not detected or refused (R10,
R13, R18 class 2).
A trace-level `params` that is not an array, or an array that is
non-empty, is refused in v0.1 (R18 class 8); an empty array is accepted,
because it carries no parameters. The ledger in 1.5 records the reason.
Evidence: F11.

2.5. **Direction.** The checker takes a trace as input and never writes
one, changes one, or runs the spec. Evidence: F1, F8.

2.6. **Scope limits: integer range, record collision and early stop.**
The `{s,e,c}` form is bounded by i64 at decode: a `{s,e,c}` object is
refused (R17, R18 class 12) when its value does not fit i64, a positive
magnitude at or above 2^63 or a negative magnitude above 2^63. The
negative endpoint -9223372036854775808 fits exactly and is accepted, so
no unbounded decimal rendering occurs. The bound belongs to the form:
the backend that produces it cannot emit a value outside i64 (QNT600),
so the form's domain is i64 by construction. Arbitrary-decimal
`#bigint` values are accepted as text and delegated to the evaluator.
The pinned evaluator v0.8.0 evaluates one beyond i64 in a state the
checker evaluates and returns the invariant's value, so such a value
reaches a verdict and is not an exit-2 path (R14, R17). The evaluator's
exit-2 classes for an evaluation remain R21's: a non-zero exit, a panic
and unparseable output. The i64 ceiling this requirement stated at the
0.33.1 pin is superseded in the amendment log (section 16). The
scoping to evaluated states stands: a `#bigint` beyond i64 in a state
that no invariant evaluates, because R23's early stop ended every
invariant at an earlier state, never reaches the evaluator. A state at
which an invariant is not evaluated because R23's early stop already
recorded its FAIL is outside v0.1's exit-2 scope: R31 covers the
evaluations the checker performs.

At record-typed positions, the decoder refuses exact `tag`/`value`
objects and the one-key `{"tag":"UNIT"}` object at stage `decode` (R18
class 16). The pinned evaluator's type-blind deserialiser interprets
these as variant and unit values respectively. In the archived UNIT
record probe, field access panics with `Expected record`, exit 101, while
record equality returns `false` at exit 0 although the record reading is
true. Evidence: `probes/check-trace/eval-probes/checktrace-reqrev10-unit-request.json`,
`probes/check-trace/eval-probes/checktrace-reqrev10-unit-output.txt`,
`probes/check-trace/eval-probes/checktrace-reqrev11-unit-eq-request.json`
and `probes/check-trace/eval-probes/checktrace-reqrev11-unit-eq-output.txt`.

## 3. Definitions

3.1. **State**: one JSON object in the ITF `states` array, mapping each
declared variable name to an ITF value. The state's own `#meta` drives
the ordinal check (R15); the state forwarded to the evaluator carries an
empty `#meta` object (R21), so the trace's state metadata never reaches
the evaluator.

3.2. **Trace**: the top-level ITF object. Required fields are `vars`
(array of strings) and `states` (array of state objects, at least one).
Optional fields are `#meta` (arbitrary object), `params` (array) and
`loop` (integer). Evidence: ADR-015; F1.

3.3. **Invariant**: a definition in the declared main module whose IR
`qualifier` is `val`, `pureval` or `invariant` (written `val`,
`pure val` or `invariant`), whose `expr` is not a `lambda`, and whose
value at a state is a boolean. An `observation` declaration is not an
invariant: a name resolving to one is refused at stage `resolve` (R3).
Quint has no invariant metadata: the caller names invariants. Evidence:
F12; `out/instance.ir.json`; the 0.34.0 parse survey, which carries
`invariant` and `observation` as `kind` `def` with the qualifier naming
the kind (section 16).

3.4. **Verdict**: the triple (invariant name, PASS or FAIL, state index
or none). A PASS verdict covers the recorded states of this trace only.

## 4. Invocation

**R1. Command shape.** `[E]`

```
quint-checktrace <spec.qnt> <trace.itf.json> --main=<Module> \
  (--invariant=<name> | --invariants <name>...)... \
  [--format=human|json] [--quint <path>] [--evaluator <path>] \
  [--timeout=<seconds>] [--deadline=<seconds>] [--strict-source]
```

Exactly two positional arguments. Zero invariants is a usage error
(exit 2), because a check with no property would exit 0 vacuously.
Duplicate invariant names are collapsed; the report is sorted by name.
`--format` defaults to `human`. Evidence: quint's own flag forms in the
probe commands (README, Commands). The two-positional shape is this
tool's own contract, not a follow of the quint-audit CLI: R2 makes
`--main` mandatory and the trace is a separate artefact, while the
peer's Usage block shows one positional path.

**R2. `--main` is required.** `[E]`

The trace carries no module or instance name (F1, F2). The checker
therefore requires the main module explicitly and does not infer it from
the filename. This is a deliberate divergence from `quint run`'s
filename default: a wrong inference would attach a trace to the wrong
module silently. A module name that is absent from the parse IR is exit
2, listing the module names the file does contain.

**R3. Invariant selection.** `[E]`

At least one name is required. Resolution is against the main module's
own declaration list, mirroring the wrapper pattern that `quint run`
users already write for imported properties:

```quint
module Instance {
  import Spec(C = Set(1, 2, 3)) as s
  action init = s::init
  action step = s::step
  val bounded = s::bounded
}
```

`--invariant=bounded` resolves the wrapper `val` in `Instance`. A name
that is not declared in the main module is exit 2, even if a hidden
imported declaration of that name exists in the flat IR table. A
definition whose qualifier is `action` or `temporal` is exit 2,
naming the declaration, its qualifier and the accepted set. Every
definition carries `kind` `def` in the IR, so the discriminator is the
`qualifier` field: a qualifier of `def` or `puredef` is not an
invariant, exit 2, naming the declaration, its qualifier and the
accepted set. The
accepted qualifier set is `val`, `pureval` and `invariant` (section
3.3); a name resolving to any other qualifier is exit 2, naming the
declaration, its qualifier and the accepted set. 0.34.0's `observation`
qualifier is refused at stage `resolve` under that rule: an observation
denotes a sampling reachability property, not a state predicate, so
evaluating it over recorded states would invent a verdict. A
parameterised definition is exit 2: a definition is parameterised when
its `expr` object has kind `lambda`, the form the IR uses for
`val v = (n) => ...`. The parameterised refusal applies to every
accepted qualifier alike, including `invariant`. An accepted
`invariant` produces the same report row as an accepted `val`: the
resolver takes the declaration's expression, and the evaluator
evaluates it at each recorded state.
Name resolution sees only the main module's own declaration list: a name
visible only through an `export` is refused, consistent with the
hidden-import rule. Qualified names (`s::bounded`) are not accepted in
v0.1; add a wrapper `val`. Evidence: F8, F12; `out/instance.ir.json`
(`bounded` carries `kind` `def`, `qualifier` `val`); parse probe of
this session (all six qualifiers carry `kind` `def`; a parameterised
`val` carries `expr` kind `lambda`).

**R4. Version pin.** `[E]`

`--quint` defaults to `quint` on `PATH`. The checker runs
`quint --version` and requires a version string in the accepted set
`{"0.34.0"}`: a closed set of exact version strings, with no prefix,
range or prerelease matching, so a later second version is a set
extension and not a rewrite of this rule. A version outside the set is
exit 2, naming the observed version and the accepted set. The evaluator
is pinned to v0.8.0 by the sha256 of its binary, per platform: the
accepted digests form a table recorded when the pin is taken, one row
per platform the pin was verified on. The two pins move together: the
Quint version determines the evaluator release its own toolchain
fetches, and the table's row names the binary the checker accepts. The
digest lookup refuses a resolved binary whose digest is in no table
row; a release that moves the Quint pin without moving the evaluator
pin and its table row is a release-process error, which the digest
lookup does not by itself catch.
At evaluator resolution, before the parse, the checker
hashes the resolved evaluator binary and looks the digest up in that
table. A binary whose digest appears in a row is accepted, whatever its
path. A digest in no row is exit 2, stage `evaluator`, naming the
digest and the supported set. The check applies to the default path and
to an explicit `--evaluator` alike (R5). v0.1's table carries the
platforms the pin was verified on, at minimum the CI runner's platform;
R43's provisioning records each platform's digest at pin time. A
contributor on an unlisted platform extends the table with that
platform's verified digest and submits it with their change: the pin
contract is the digest-verified binary, not the platform list. The
report prints the path and, in the human format, the digest's first 12
hex characters as a display courtesy; the machine report carries the
full 64-hex digest (R28, R29). The binary offers no version query, so
no claimed version string is printed. A version bump is a release
event: the digest table gains a row, it does not gain a tolerance, and
the corpus gate re-runs against the new digest (R43). Each recorded
evidence item carries the pin that produced its current bytes: a static
producer output keeps its original pin, and a re-derived record, trace
or expected file carries the pin that produced the re-derived bytes. A
re-derivation is therefore a reviewed change rather than a silent
overwrite (R34, R46).
Evidence: the evaluator protocol is an internal interface (F8) and the
IR shape is version-coupled.

**R5. Evaluator resolution.** `[E]`

`--evaluator` selects the Rust evaluator binary, and R4's digest check
applies to it unchanged: a binary whose digest is in no row of the
pinned table is exit 2, stage `evaluator`, naming the digest and the
supported set. The default is the pinned
directory, `$HOME/.quint/rust-evaluator-v0.8.0/quint_evaluator`. If that
path is absent, the checker looks for
`$HOME/.quint/rust-evaluator-v*/quint_evaluator` as diagnostic
enrichment only: the glob exists so the refusal message can name what
was found, and a glob hit never supplies an accepted evaluator. Zero
matches, more than one match, or a match outside the pinned version is
exit 2 with the expected path in the message. "Outside the pinned
version" is decided from the directory name; the binary has no version
query. The checker never downloads anything and never writes under
`$HOME/.quint`. Evidence: F8.

**R6. Subprocess discipline.** `[E]`

Every subprocess is argv-only, no shell, no network; this construction
is a design property of the implementation, checkable by code review
(R21, A14). `quint parse` has a fixed 120-second timeout, independent of
`--timeout` and bounded by the deadline: the parse timeout is min(120
seconds, the deadline remaining when the parse starts). Each evaluator
call has a per-call timeout (`--timeout`, default 30 seconds). The whole
run has a total deadline (`--deadline`, default 300 seconds), which
bounds every stage including the parse; a deadline too small for a
single parse fails at the deadline with exit 2, stage `parse`, never an
undefined race. `--timeout`, `--deadline` and the gate's
`--gate-deadline` accept positive integers in seconds; in gate mode
`--timeout` and `--deadline` are accepted too, and the gate applies them
to every checker invocation it makes (R35, E11). Zero, negative,
fractional, non-numeric and non-finite values are usage errors: exit 2,
stage `usage`, naming the flag and received value. An immediate timeout
is not a usable check, so `--timeout=0` is a usage error. A `--timeout`
larger than `--deadline` is a usage error (exit 2). A per-call timeout or a deadline expiry is exit 2, never a
PASS. Evidence: the run-pin discipline and exit-2 contract in the
quint-audit README (Usage) and requirements.md (section 7); a timeout is
never a pass.

**R45. `--version` and `--help`.** `[E]`

`--version` prints the tool name and version (`quint-checktrace 0.1.0`),
matching R42's release contract. `--help` prints the command shape (R1)
and the flag defaults, and exits 0. Both are recognised before any other
argument validation, so `--version` succeeds with no other arguments.
Evidence: the peer surfaces - `quint --version` prints the version and
`quint-audit` exposes the same flags.

## 5. Spec and instance resolution

**R7. Parse contract.** `[E]`

The spec is read with `quint parse --out <ir.json> --source-map
<map.json> <spec.qnt>`. The checker consumes the IR's `modules`, `table`
and `errors`, and the source map for diagnostic spans. A parse that
exits non-zero, or whose IR has a non-empty `errors` array, is exit 2.
The IR is preserved exactly when forwarded to the evaluator: integer
literals in the table are kept as exact text, never re-encoded through a
floating-point representation. Evidence: F14; the `quint parse --help`
output.

**R8. Variable set.** `[E]` for the one- and two-level naming rules
below (E13).

The checker derives the expected trace variable names from the IR: the
main module's own `var` declarations, plus variables reached through
instance imports recursively and through parameterless imports. The
observed naming rule is:

- a main-module variable `v` appears as `v`;
- a variable `v` of a module imported into `Main` as alias `a` appears
  as `Main::a::v`;
- a variable `v` of a module imported into `Main` without an alias, as
  `import M(args).*`, appears as `Main::M::v`: the imported module's
  name stands where an alias would, because the instance has none;
- a variable `v` declared in a module imported into `Main` by a
  parameterless import, `import N.*` or `import N as x`, appears
  unqualified as `v`: a parameterless import adds the imported
  module's own variables to the importing module's namespace, and the
  alias names the module, not its variables;
- at a second instance level the qualifier is the direct importer's
  module name plus the alias, not a recursive path: a variable `x`
  declared in `Inner`, imported into `Mid` as `i`, where `Mid` is
  imported into the main module `Outer` as `m`, appears as `Mid::i::x`,
  not `Outer::m::i::x`;
- at a second instance level an unaliased instance qualifies by the
  imported module's name in the alias slot: a variable `x` declared in
  `Inner`, imported into `Mid` without an alias as `import Inner(args).*`,
  where `Mid` is imported into `Outer` as `m`, appears as `Mid::Inner::x`;
  the segment is the direct importer's module name plus the imported
  module's name, never a recursive path;
- a module's own variables are qualified the same way, by the importing
  alias: `Mid`'s own variable `y` appears in `Outer`'s trace as
  `Outer::m::y`.

Evidence: F2; `out/plain.itf.json`, `out/const-instance.itf.json`,
`out/instance.ir.json`; `fixtures/nested-instance.itf.json`, whose
`vars` are `["Mid::i::x", "Outer::m::y"]`, and
`fixtures/two-instance.itf.json`. The unaliased case is evidenced by the
corpus wrappers' traces, `vIconL1c::njuggleIconMachine::attSecs` among
them, and by the implementation tree's
`test/regressions/imports/unaliased-instance.itf.json`, whose `vars` are
`["UnMain::Lib::v"]`; the parameterless case by the same tree's
`test/regressions/imports/star.itf.json` and `alias.itf.json`, both
carrying `["v", "w"]`, and by the transitions trace, whose `vars` are
the unqualified `mazeId`, `platform`, `px`, `py` and `won`. The
two-level unaliased composition is measured at both pins
(`Mid::Inner::x` beside `Outer::m::y`, and `Mid::Inner::x` beside
`Outer2::Mid::y`) and is pinned by the resolver's second-level
unaliased instance cell.

Both levels are probed by the corpus: `fixtures/nested-instance`
carries the one- and two-level shapes and `fixtures/two-instance`
carries two instance imports at one level. The naming rule is
evidenced for the observed one- and two-level shapes, not
extrapolated; the recursive extension of the `Main::a::v` form
(`Outer::m::i::x`) is not the observed rule and is not implemented. A
mixed module (own variables plus an instance import) is probed at the
imported level: `Mid` in `fixtures/nested-instance` owns `y` and
imports `Inner` as `i`, and the trace carries `Outer::m::y` beside
`Mid::i::x`. A main module that carries own variables beside an
instance import is the combination of the two evidenced shapes, `v`
unqualified and `Main::a::w`, and has no separate fixture. If the
checker cannot derive a variable path unambiguously, or the IR contains
a module shape it does not model - a parameterless import whose module
carries an instance, a parameterless import inside an instance path, an
instance whose imported module is absent from the IR, a recursive
instance chain - it is exit 2 with the unresolved path; it never
guesses. Two parameterless imports that introduce the same name make
the path ambiguous, and that collision is exit 2 as well.

**R9. Constants and instance bindings.** `[E]`

Constants are resolved from the IR table, including instance overrides
(`importedFrom.overrides`). No extra flag is needed: the evaluator
resolved `bounded` on `instance.qnt` and `xInC`, which reads `C`, on
`const-used-instance.qnt`. A module whose invariant reads an unbound
constant is an evaluation error (exit 2); Quint reports QNT500 for the
same input. Evidence: F8; `out/const-used-bare.stdout.txt`.

**R10. Trace variable reconciliation.** `[E]`

For every expected variable, the variable must be present in every
state; a missing variable is exit 2, naming the variable, the state
index and the JSON path. The ignored-variable set derives from STATE
KEYS, not from the trace's `vars` array: a key present in any state that
the spec does not declare, except a reserved key, is removed from the
state before it is forwarded to the evaluator and is listed as ignored
in the report. The state's `#meta` is the only reserved key in v0.1: the
forwarded state carries the empty object in its place (R21), and the key
never appears in `ignored_vars`. An ignored key is never inspected
further, never normalised and never refused (R17). Duplicate-member
refusal does not reach inside its value (R13, R18 class 2). The `vars` array is
validated for shape only (R13) and does not drive reconciliation. This
covers `mbt::actionTaken`, `mbt::nondetPicks`, and Apalache's
`__`-prefixed instrumentation.
Evidence: F3, F11; probe of this session, a state with an extra key
(`"b":{"#bigint":"9007199254740993"},"extra":{"#bigint":"7"}`) returned
`{"results":[{"value":true}]}` (rc 0) from `quint_evaluator
evaluate-at-state-from-stdin`, and a state reduced to its declared
variables (`count`, `log`) plus `#meta`, taken from
`out/plain-mbt.itf.json` state 1, returned `{"results":[{"value":true}]}`
(rc 0) through the same call.

**R11. `#meta.source` is recorded, not authoritative.** `[E]`

The trace's `#meta.source` is printed in the report (R28). By default a
difference from the supplied spec path is an information line, not a
refusal: traces are copied and renamed. `#meta.source` and
`#meta.status`, when present, must be strings: a present non-string
value is treated as absent for comparison and reporting, with an
information line naming the field and its JSON type, no
`source-mismatch` token and no rendered source or status value. R29's
`trace.source_type` and `trace.status_type` retain the type diagnostics
in the JSON report. The value's type alone never causes a refusal; under `--strict-source` the
value counts as absent, so the absent-source rule below applies. When
`#meta.source` is present as a string and differs from the supplied
spec path, the summary line carries the exact token `source-mismatch`
in both formats (R28, R29, R44), so the mismatch is visible without
reading the information lines. With `--strict-source`, a present
`#meta.source` that differs from the supplied spec path is exit 2 at
stage `decode`, because the metadata is read during decoding,
comparing the full recorded path; an absent `#meta.source` under
`--strict-source` is also exit 2 at stage `decode` (strict means
strict). The absent-source refusal names the trace's `#meta` path in
its diagnostic, because the containing object is the only location the
decoder can name when the member itself is absent (A4). The corpus gate
runs with `--strict-source` (R35, R43). The
supplied spec and `--main` decide the model either way. Evidence: F1
(`out/plain.itf.json` carries the command-line path).

## 6. ITF decoding

**R12. Decoder ownership.**

The new repository implements its own ITF decoder. It does not link,
vendor or depend on quint-audit's OCaml modules. A few hundred lines of
duplicated decoding is the accepted price of independent release
cadence. The refusal discipline is copied as a contract, not as code.

**R13. Required shape.** `[E]`

The top level must be a JSON object with:

- `vars`: an array of strings, non-empty after duplicate removal; no
  remaining string may be empty (R18 class 15);
- `states`: an array of objects, at least one.

Optional fields: `#meta` (object; R18 class 2), `loop` (integer) and `params`
(an array of names, per ADR-015). An empty `params` array is accepted
because it carries no parameters; a non-empty one is refused, and so is
a present `params` that is not an array, including `null`, a string and
a number (R18 class 8). Anything else at the top level is ignored with
an information line and named in the report's unknown-field list (R29).
Duplicate JSON object member names are refused at every depth of every
object the checker decodes: the top-level object, the trace's `#meta`,
state objects, each state's `#meta` and every object nested inside any
decoded region, including declared variable values and either `#meta`,
regardless of values or parser retention choice (R18 class 2). R11 reads
the trace `#meta`'s source and status, so parser retention can change
source reporting and strict-source verdicts; the fail-closed rule applies.
Ignored keys' values are never decoded (R10), so duplicates inside them
are neither detected nor refused. Detecting them would require inspecting
those values, which R10 forbids. Duplicate
`vars` array entries are collapsed; Quint's `--mbt` output contains
exact duplicates. The `vars` array is validated for shape only: it does
not drive variable reconciliation, which reads state keys (R10).
Evidence: F1, F3.

**R14. Value grammar.** `[E]`

The decoder accepts the ADR-015 grammar:

| form | value |
|---|---|
| JSON boolean | bool |
| JSON string | string |
| `{"#bigint":"<decimal>"}` | integer, arbitrary precision |
| JSON array | list |
| `{"#tup":[...]}` | tuple |
| `{"#set":[...]}` | set |
| `{"#map":[[k,v],...]}` | map |
| JSON object without a recognised `#` key | record |
| `{"tag":"<name>","value":<expr>}` (exactly two keys), declared type not a record | variant |
| `{"tag":"UNIT"}`, declared type not a record | unit tuple |
| `{"#unserializable":"<text>"}` | refusal, see R18 |

A record field name that starts with `#` and is not a recognised
constructor is a refusal, never a record. At a record-typed position, the
exact two-key `tag`/`value` object and the exact one-key
`{"tag":"UNIT"}` object are refused (R18 class 16), regardless of field
types. A `tag`-bearing object with fields beyond the exact two-key form
is a record. At a non-record-typed position the exact two-key form is a
variant and the exact one-key UNIT form is a unit tuple; other
`tag`-bearing objects are records. The exactly-two-key variant rule
follows ADR-015 (form 10); the pinned distribution ships the evaluator
binary only. The UNIT form is not an ADR-015 form and its producer-side
provenance is unrecorded; it is retained at non-record-typed unit-tuple
positions because the pinned evaluator returns true for unit equality
in `probes/check-trace/eval-probes/checktrace-reqrev11-unit-request.json`
(output `checktrace-reqrev11-unit-output.txt`, exit 0). Variant equality
also returns true in `probes/check-trace/eval-probes/checktrace-reqrev11-variant-request.json`
(output `checktrace-reqrev11-variant-output.txt`, exit 0). R36 pins the
record, variant and refusal cases. Evidence: F5; ADR-015; these probes.
Integer range: see section 2.6.

**R15. State ordinals.** `[E]`

A state's `#meta` must be a JSON object when present; any other type is
a refusal (R18 class 6), naming the JSON path, because it cannot carry
an ordinal. A state's `#meta.index` is optional. When present it must be
an integer equal to the state's array position. If any state carries an
index, every state must carry one. A duplicated index, an index that
differs from the array position, or a partial presence is exit 2, naming
the offending index and JSON path. When absent throughout, array order
is the ordinal.
Evidence: F1.

**R16. Loop.** `[E]`

A top-level `loop` is accepted when it is an integer in
`[0, len(states)-1]`. Every listed state, including the loop prefix and
the loop body, is checked once as an ordinary state; the loop is not
unrolled. A loop index outside the range is exit 2. No producer in the
probe set emitted a `loop`; the fixture is hand-written from ADR-015.
Evidence: F11.

**R17. Integer normalisation.** `[E]`

Two integer encodings are accepted:

1. ADR-015 `{"#bigint":"<decimal>"}`, arbitrary precision as text. The
   decimal form is not bounded by i64: v0.8.0 evaluates values beyond
   i64 and returns the invariant's value (section 2.6); the i64 bound
   applies only to the `{s,e,c}` form (item 2).
2. The Rust backend's object
   `{"s":{"#bigint":"<int>"},"e":{"#bigint":"<int>"},"c":[{"#bigint":"<int>"},...]}`:
   the sign, the exponent and each chunk arrive as `#bigint` objects.
   Under 0.33.1 every probed backend emission at or above 10^15 carried
   this form, and a boundary control at 10^15-1 carried the plain
   `#bigint` form (archived emission probe:
   `eval-probes/checktrace-reqrev14-boundary-itf.json`). The pinned
   0.34.0 writer emits the plain decimal `{"#bigint":"<decimal>"}` form
   at or above 2^53 instead, so the earlier threshold is an observation
   about the superseded writer, not a rule about the current one. The
   object form stays accepted because the recorded traces carry it and a
   third-party producer may emit it. The fixture set re-checks both
   writer forms at each version bump. The decoder accepts the object form
   in any position whose spec resolved type is `int`.

For form 2 the validations operate on the decimal strings the objects
carry. `s` is the sign, `e` the exponent and `n` the stored group
count; `c` holds base-10^14 groups big-endian with trailing zero groups
omitted, and `e + 1` is the total decimal width. The magnitude is the
weighted sum of the chunks at their base-10^14 positions with the low
groups zero. Equivalently, its decimal text is the leading chunk's
digits followed by each non-leading chunk left-padded to exactly 14
digits, followed by zero padding on the low end to `e + 1` digits in
total. Chunk concatenation is not the rule: joining the stored digits
without padding mis-renders any value whose non-leading chunk is short
of 14 digits. Validation is string-shaped: `s` in {-1, 1}; `e` is
non-negative and `c` is non-empty; every chunk in [0, 10^14); the
leading chunk nonzero; the last stored chunk nonzero, so a trailing
zero chunk is refused; the group-count bound `n <= ceil((e + 1) / 14)`,
so the stored groups fit the stated width; the width equality
`digits(leading chunk) + 14 * (ceil((e + 1) / 14) - 1) == e + 1`, which
requires the leading chunk to fill the top group of the padded width
exactly; and the i64 bound, split by sign: `e + 1 > 19` is refused; a
positive value's 19-digit magnitude is compared as a string against
`9223372036854775808` and refused when it is at least that, because
2^63 exceeds the i64 maximum; a negative value's magnitude is refused
only when it is above `9223372036854775808`, because
-9223372036854775808 is the i64 minimum and fits exactly. `s` and `e`
are canonical decimal integers: no `+` sign and no leading zero (zero
itself is `0`), and a `-` only where the value is negative, so `+1`,
`01` and `-0` are refused. Chunk text is read the same way rather than
refused for its spelling: every chunk's `#bigint` text is parsed as a
decimal integer and rendered from its numeric value in canonical form
(no `+`, no leading zeros), so `{"#bigint":"01"}` is chunk value 1 and
renders as `1`, padded per the rule above where it is not the leading
chunk. `{s,e,c}`-shaped means exactly those three
keys: an object carrying them plus any other key is not this form and
is decoded as a record. Any violation is exit 2 (R18 class 12). The
decoder normalises this form to a decimal `#bigint` before evaluation by
rendering the digits under the rule above, never through a
floating-point encode. The `{s,e,c}` form cannot represent zero: the
non-empty `c` array, the nonzero leading chunk and the nonzero last
stored chunk rules exclude every zero spelling, including `c=[0]` and an
empty `c`. A producer emitting zero uses the decimal `#bigint` form,
which the decoder accepts. A Quint or evaluator version bump re-runs the
big-int fixture set before the pin moves. Evidence: F6, F7;
`out/bigs.itf.json` (the rule holds for all four probe values),
`out/shapes-ts.itf.json`; the probe record's F6 entry carries the dated
erratum for its archived chunk formula (section 14), and the two-form
statement above is normative where the erratum's shorthand is
ambiguous.

Normalisation is type-directed only in deciding whether a `{s,e,c}`
object is an integer or a record. R14's `tag`/`value` classification
also uses the resolved declared type, with record collisions refused
under R18 class 16; it is decoding, not normalisation.
Three rules, no others:

- In a declared key, a `{s,e,c}`-shaped object is an integer when the
  spec's resolved type for that position is `int`, and is normalised.
  Where the resolved type is any other type, the same three keys are a
  record, forwarded as decoded: never normalised, and never refused for
  its shape.
- Ignored keys (R10) are removed from the state before it is forwarded.
  They are not normalised and do not reach the evaluator.
- A state's `#meta` is never normalised, and its content is never
  forwarded: the forwarded state carries an empty `#meta` object (R21).

The resolved type comes from the variable's type annotation in the IR,
descending by construction through record fields, list elements, set
elements, map keys and values, tuple slots and variant payloads. A
`const` annotation naming a type alias (`{"kind":"const","name":"Row"}`)
is expanded through the IR's type declarations before descent: the
annotation carries an `id` that indexes the IR's flat `table`, whose
entry is a `typedef` declaration carrying the alias's `type`, and that
type is descended. A declared position whose type is parametric (a type
parameter of the declaration, not a parameterised concrete type such as
`List[int]`, which the descent rule above resolves), whose alias names
no declared typedef, or is otherwise unresolvable is `cannot be
resolved`, and the decoder refuses, fail-closed, naming the variable
and the type annotation. That branch is defensive: a top-level variable
declaration's type is concrete in Quint, so the unresolved case is
reachable only through the descent's defensive design, not through a
specification a producer can write. The refusal stays (fail-closed) and
no fixture is required for it. Resolution covers every position the
descent reaches within each declared variable's value, not only the
positions where a `{s,e,c}`-shaped object appears: R18 class 13's type
check needs the resolved type at every descended position.
No bignum arithmetic is needed: the normalisation is textual (section
2.6). Evidence: F6, F7; `out/bigs.itf.json`, `out/shapes-ts.itf.json`.

A bare JSON number in a variable's value position is refused (R18 class
10). Metadata integers are validated as bare JSON integers by their own
rules: `#meta.index` (R15) and the top-level `loop` (R16). No bare
number is routed through a floating-point representation. Refusal is
conformance with ADR-015 revision 2023-09-14, which states that each
integer is written as `#bigint` and "The use of JSON numbers is not
allowed anymore"; it is not a divergence, so 1.5 gains no entry for it.
Evidence: ADR-015, Revisions.

**R18. Refusal classes.** `[E]`

Every refusal is exit 2 with a single diagnostic naming the stage, the
JSON path where a JSON path exists, and the byte offset when the JSON
parser supplies one. The pre-parse classes (class 1, and the
invalid-UTF-8 half of class 14) have no JSON path: they name the stage
and the byte position only, per A4. The classes are:

1. Not JSON, truncated JSON, or trailing data.
2. Top level not an object; missing or wrong-typed `vars` or `states`;
   a `vars` array containing a non-string element, naming the element and
   its JSON path; a present top-level `#meta` that is not a JSON object, naming the
   member and its JSON path; a duplicate member name in any decoded object at any depth, naming
   the member and its JSON path, regardless of values or parser retention
   choice. This includes the top-level object, the trace's `#meta`, state
   objects, each state's `#meta` and every object nested inside any decoded
   region, including declared variable values and either `#meta`; it excludes
   the uninspected values of ignored keys (R10, R13).
3. `states` empty.
4. A state not an object.
5. A declared variable absent from a state.
6. A state's `#meta` not a JSON object; `#meta.index` present and not
   an integer, duplicated, or not equal to the array position; or
   partial presence of `#meta.index` across states. An integer here is
   a bare JSON integer lexeme. A number written with an exponent or a
   decimal point is refused.
7. `loop` present and not an integer in range. An integer here is a
   bare JSON integer lexeme. A number written with an exponent or a
   decimal point is refused.
8. `params` present and not an array (including `null`, a string and a
   number), or an array that is non-empty: trace-level parameters have
   no evaluation channel in v0.1; an empty array is accepted.
9. An unknown `#`-prefixed constructor; more than one `#` key; a
   record field starting with `#`.
10. `#bigint` not a decimal string; a bare JSON number in a value
    position (variable values only: `#meta.index` and `loop` are
    integers by R15 and R16); `#set`/`#tup` not arrays; a `#map` entry
    not a two-element array; a malformed variant, meaning the exact
    two-key `tag`/`value` object whose `tag` is not a JSON string,
    classified by value form wherever the exact two-key form appears
    (R14), regardless of the declared type. A payload that cannot
    be typed at a variant position is class 13, not class 10.
11. `#unserializable`.
12. A malformed Rust big-integer object (R17). At an `int` position a
    standalone `#bigint` text is canonical decimal. It has no leading
    zero except the value zero itself, and no `-0`.
13. A value that cannot be typed against the spec's declaration (for
    example an int where a record is declared, or a `List[int]` carrying
    a string), naming the variable and state. R14's type-directed
    classification applies here; record collisions are refused under
    class 16 whether or not their fields type-check. The check is eager over
    each declared variable's value: it applies at every position R17's
    descent rule reaches - alias expansion, record fields, list
    elements, set elements, map keys and values, tuple slots and variant
    payloads. A union variant is typed through its payload: a payload of
    type `int` carrying a `{s,e,c}` object is normalised (R17), and a
    payload that cannot be typed is refused. Ignored keys are removed
    before typing (R10) and a state's `#meta` is not type-checked and is
    not forwarded (R21). Evidence: the evaluator probe recorded in
    the round-5 findings, a `List[int]` variable carrying
    `["not-an-int"]` with a literal `true` expression returned rc 0 from `quint_evaluator
    evaluate-at-state-from-stdin`, so the evaluator cannot be relied on
    to refuse a malformed nested value: the check cannot be lazier than
    the descent.
14. Invalid UTF-8, or a JSON string that is not valid UTF-8.
15. `vars` empty, or containing an empty string after duplicate removal:
    a remaining empty string is not a variable name.
16. At a position whose resolved declared type is a record, an object
    with exactly the two keys `tag` and `value`, or exactly the one key
    `{"tag":"UNIT"}`. Refuse at stage `decode`, naming the state index,
    variable, JSON path and both readings: record fields per R14, and
    variant or unit per the pinned evaluator's type-blind deserialisation.
    This applies whether or not the fields type-check against the record
    declaration. Check eagerly in the same pass as class 13, at every
    position reached by R17's descent rule.

The decoder is fail-closed: a value it cannot classify is a refusal,
never a PASS. There is no partial report on exit 2.

**R19. ASCII policy.** `[E]`

The model text's ASCII restriction does not apply to traces. `#meta` and
string values may carry any valid UTF-8; Apalache's
`variables-to-expressions` metadata contains the diamond operator.
Evidence: F11.

## 7. Evaluation contract

**R20. Every recorded state is checked, up to R23's early stop.** `[E]`

Each invariant is evaluated at every recorded state, including state 0,
except that R23's early stop ends an invariant that has already failed:
no evaluation follows its first violation. A violation at the initial
state is a FAIL at state 0; Quint's Rust backend reports the same.
Evidence: F8 (`init-fail`), F9.

**R21. Evaluation mechanism.** `[E]`

The checker calls Quint's Rust evaluator with
`evaluate-at-state-from-stdin`. The input is:

```json
{"table": <the parse IR table>,
 "state": <one ITF state object>,
 "exprs": [<the invariant definition's expr node>]}
```

The output is `{"results":[{"value":<itf value>}|{"error":<quint
error>}]}`. The results array is positionally aligned with the request's
`exprs` array: `results[i]` is the result for `exprs[i]`, and the array
must have the same length as `exprs`; a count mismatch is exit 2 at
stage `evaluate`, naming both counts, so a silent missing verdict is
impossible. The error object carries `code`, `message` and `#trace` but no expression id, so
position is the only mapping; R22's per-invariant attribution and R43's
precedence fixtures rely on it. One call per state carries every
invariant still active at that state. A non-zero evaluator exit, a panic
or unparseable output is exit 2, never a verdict (F7). The evaluator
does not fail to read a `{s,e,c}` object: it deserialises the object as
a record and evaluates expressions over the record, so a comparison
against the intended integer is silently wrong at exit 0 (a value that
normalises to 10^15 compares false against `1000000000000000`; archived
probe: `probes/check-trace/eval-probes/evalprobe2.janet`, case
`sec-eq`). The recorded panic (`value.rs`) arises separately, from an
operator that requires an integer. Silent wrong verdicts at exit 0 are the worst
failure class, and they are why R17's normalisation and R18 class 16's
record-collision refusal are mandatory. The
state sent to the evaluator is the normalised state from R17 with R10's
ignored keys removed, never the raw `{s,e,c}` form, and its `#meta` is
the empty object `{}` whatever the trace's state metadata contains:
ADR-015 permits arbitrary state metadata; the pinned evaluator's
deserialiser accepts a state whose `#meta` carries the index and
string-valued extras, and rejects a state whose `#meta` carries a
non-string extra or that lacks `#meta` entirely (the archived probes);
the metadata is non-authoritative (R11), so the checker forwards none of
it. The trace's own `#meta` still drives
the ordinal check (R15), and the trace-level `#meta` still prints in the
report (R28). Three probes fix the shape through
`quint_evaluator evaluate-at-state-from-stdin`: a state without the
field returned rc 1 with a deserialisation error naming the missing
`#meta` field; a state carrying an empty `#meta` object returned
`{"results":[{"value":true}]}` (rc 0), recorded in
`checktrace-reqrev2-findings.md`; and a state whose `#meta` carried
`{"index":0,"extra":42}` was rejected before evaluation with exit 1,
`invalid type: integer 42, expected a string` (round-6 findings,
`checktrace-reqrev6-meta.json`). The call is argv-only,
no shell, no network (R6). The evaluator is the semantic authority; the
checker does not reimplement Quint expression semantics. This choice is deliberate:
it guarantees agreement with Quint's own evaluation, keeps the checker
to its own decoder and report, and avoids a second evaluator drifting
from the language. The rejected alternative is an in-process evaluator
over the IR: it would make the checker independent of the evaluator
binary but would reimplement builtins, lambdas, sets, maps, variants
and big integers, with a divergence risk that the corpus gate would
have to police.

**R22. Boolean result required.** `[E]`

An invariant result must be a JSON boolean. A result with an error
object is exit 2 naming the invariant, the state index and the Quint
error code (for example `QNT502 Variable x not set`). A successful
non-boolean value is exit 2 naming the invariant, the state index and
the observed value's ITF form (for example `#tup`); the diagnostic names
no Quint error code, because the successful value carries none. Evidence:
F8; `probes/check-trace/eval-probes/checktrace-reqrev12-nonboolean-request.json`
and `checktrace-reqrev12-nonboolean-output.txt`.

**R23. Early stop per invariant.** `[E]`

An invariant that fails at state i is recorded as FAIL at i and is not
evaluated at later states. The other invariants continue to the end of
the trace. The report names the first violating state only. The early
stop is this tool's report-shape decision: the verdict needs the
earliest witness, and later evaluations of an invariant already
recorded FAIL add no information. It is not derived from the producer's
own stopping. Evidence: F9, F10 record what the producer does, not what
an independent checker must do; `out/violating.itf.json` ends at the
first violating state and `out/two-inv.stdout.txt` names only the
failing invariant.

**R24. No simulation, no verification.** `[E]`

The only Quint invocations are `quint --version` and `quint parse`. The
checker never calls `quint run`, `quint verify`, `quint test` or the
evaluator's `run` command. Trace production belongs to the caller and
the corpus gate. Evidence: F9 (rc conflation), F8 (parse table is
sufficient).

**R25. Determinism.** `[E]`

The same spec, trace and pinned versions produce a byte-identical
report, for the same invocation: the spec, trace and evaluator path
spellings as given are part of the report, and v0.1 applies no path
canonicalisation. No timestamps, random seeds or environment-dependent
ordering enter the report. Invariant rows are sorted by name. F8 records
the evaluator's request and response shapes, not a proof of purity.
A11 tests the determinism requirement for both report formats.

## 8. Report and exit codes

**R26. PASS wording.** `[E]`

A PASS row says exactly `no violation observed in this trace`. The words
"holds", "valid", "verified", "proved" or "correct" must not describe a
PASS. A PASS covers the recorded states only, not the specification.
Evidence: the quint-audit sampled-results discipline; the scoping brief.

**R27. FAIL content.** `[E]`

A FAIL row names the invariant, the state index and a rendering of the
violating state in the fixed report grammar below: the state's variable
map with variables sorted by name and each value rendered by that grammar.

- boolean: `true` or `false`;
- integer: decimal digits with a leading `-` when negative; the
  `{s,e,c}` form is normalised first (R17), so the object never appears;
- string: double-quoted, with `\` and `"` escaped and control characters
  as `\uXXXX`; this JSON-style escape is for the report only, not a Quint
  literal: the pinned frontend retains it as six literal characters
  (archived round-13 control-character probes). All other characters are
  emitted verbatim;
- list: `[a, b]`; tuple: `(a, b)`; unit: `()`;
- set: `Set(a, b)` with elements sorted by their rendered text;
- map: `Map(k1 -> v1, k2 -> v2)` with entries sorted by rendered key;
- record: `{ f: v }` with fields sorted by name;
- variant: `Tag(value)`.

The rendering consumes the decoded value: the exact one-key `{"tag":"UNIT"}`
object at a unit-typed position (R14) renders `()`, as the integer form renders
its decimal text and not its `{s,e,c}` object.

Separators are `, ` throughout. The whole rendering is capped at 200
Unicode characters (not bytes). When the cap is exceeded, the longest
prefix that fits with the ellipsis is kept and `...` replaces the
omitted tail; the ellipsis counts toward the 200. The truncated prefix
ends at a character or complete `\uXXXX` escape boundary before the
cap, and the ellipsis follows; the report never carries a partial
escape. The JSON report carries the full forwarded state at that index,
untruncated: declared
keys with integers normalised (R17), `#meta` the empty forwarded object
(R21), ignored keys stripped (R10); R29 fixes the shape. Evidence: the
scoping brief ("quotes the violating state").

**R28. Human report.** `[E]`

The header carries the spec path, the main module, the trace path, the
trace's `#meta.source` (R11), the state count, the trace's declared
`#meta.status` (informational), the Quint version, the evaluator path
and its sha256 prefix (R4, R5), and the mode `checktrace`. A trace
without `#meta.status` renders `status=absent`; a trace without
`#meta.source` renders `source=absent`. A present non-string
`#meta.source` or `#meta.status` is treated as absent (R11): the same
`source=absent` or `status=absent` rendering, with the information line
naming the field and its JSON type. Every human-output line that
interpolates a caller-controlled string renders each such value on a
single line with control characters escaped as `\uXXXX` (R27), never
raw. This covers header fields (spec path, trace path, evaluator path,
main module name and string values of `#meta.source` and `#meta.status`),
ignored-variable names, unknown top-level field names and values in the
source-mismatch information line. It applies to the human report and to
human-readable stderr lines in JSON mode (R29). No output line other
than the checker's own summary line may take the summary form. The JSON
report carries the raw strings, with native JSON escaping. A line after the header states
that the verdict covers recorded states only. Rows follow, then a
summary line. Example:

```
── Trace check: violation/two-inv.qnt (module TwoInv) ──────────
   trace: out/two-inv.itf.json  source=violation/two-inv.qnt
   states=4  status=violation
   Quint 0.34.0  evaluator .../quint_evaluator sha256=<12 hex>  mode checktrace
   The verdict covers the recorded states only; it is not a proof.

Invariants
   belowThree         ✗  FAIL at state 3: { count: 3 }
   positive           ✓  PASS - no violation observed in this trace

Summary: 1 pass, 1 fail (exit 1)
```

When `#meta.source` is present as a string and differs from the
supplied spec path
without `--strict-source`, the summary line carries the exact token
`source-mismatch` after the exit clause: `Summary: 0 pass, 1 fail (exit
1) source-mismatch` (R11).

The example above and the JSON example in R29 depict different
invocations of the same spec; each is internally consistent.

Status glyphs follow the family: `✓` pass, `✗` fail. There is no warn
class.

**R29. Machine report.** `[E]`

`--format=json` emits one object with fixed field names:

```json
{
  "tool": {"name": "quint-checktrace", "version": "0.1.0"},
  "mode": "checktrace",
  "spec": {"path": ".../two-inv.qnt", "main": "TwoInv",
           "quint_version": "0.34.0", "ir_sha256": "..."},
  "trace": {"path": ".../two-inv-belowThree.itf.json", "sha256": "...",
            "source": "violation/two-inv.qnt", "status": "violation",
            "source_mismatch": true, "states": 4, "loop": null, "ignored_vars": [],
            "unknown_top_level_fields": []},
  "evaluator": {"path": "...", "sha256": "..."},
  "invariants": [
    {"name": "belowThree", "verdict": "fail", "state": 3,
     "state_value": {"count": {"#bigint": "3"}, "#meta": {}},
     "rendering": "{ count: 3 }"}
  ],
  "summary": {"pass": 0, "fail": 1},
  "exit": 1
}
```

Verdicts are `pass` and `fail`. A `pass` row carries `name` and
`verdict` only: `state`, `state_value` and `rendering` are omitted, not
set to null. `state_value` is the full forwarded state at that index,
untruncated: the declared variables as sent to the evaluator (integers
normalised per R17), plus `#meta`, the empty object sent to the
evaluator (R21); ignored keys are stripped (R10), so they do not appear.
Every sha256 field carries the full 64-hex digest of the named
artefact's bytes: `spec.ir_sha256` the IR JSON file,
`trace.sha256` the trace file, `evaluator.sha256` the evaluator binary
(R4). The human format's 12-hex prefix is a display courtesy (R28).
`trace.source` and `trace.status` are the trace's own metadata,
rendered `null` when absent or when the present value is not a string
(R11's type rule: treated as absent). `trace.source_mismatch` is a
boolean present on every exit-0 or exit-1 report; it is true exactly when
`#meta.source` is a present string differing from the supplied spec path
(R11), and false otherwise, including when the source is absent or
non-string. `trace.source_type` and
`trace.status_type` are present only when the corresponding `#meta`
field is present as a non-string, and carry its observed JSON type name
such as `number`. Each is absent when its corresponding field is absent
or a string. Field names are fixed; the schema
ships as `docs/report-schema.json`, includes `trace.source_mismatch` and
covers exit-0 and exit-1 reports. On exit 2 no report object is emitted in either format: a
single diagnostic is printed to standard error as plain text in both
formats, never a JSON object, and it never contains a PASS row.
In `--format=json`, on exit 0 or 1 standard output carries exactly one
JSON document and nothing else; on exit 2 standard output is empty.
The information lines (an unknown top-level field,
R11's source mismatch, the ignored-variables list) and the summary line
are printed to standard error, subject to R28's escaping rule; the
document carries their machine-readable forms (`trace.source`, `trace.status`,
`trace.source_type`, `trace.status_type`, `trace.source_mismatch`,
`trace.ignored_vars`,
`trace.unknown_top_level_fields`, `summary`).
`trace.unknown_top_level_fields` lists the names, sorted by name, of
unknown top-level fields, satisfying the machine-readable promise for
that information line; ignored state keys remain in `trace.ignored_vars`,
sorted by name by the same rule. The human format is unchanged:
information lines and the summary line print as described in R28.
Evidence: the quint-audit report contract, adapted to a trace-centric
shape.

**R30. Exit codes.** `[E]`

- `0`: every requested invariant passed on every recorded state.
- `1`: at least one requested invariant failed.
- `2`: the check did not complete: usage error, missing or mismatched
  Quint, missing evaluator, parse failure, decode refusal, unresolved
  invariant, evaluation error, timeout, internal error.

Exit 2 is never a spec violation. Exit 1 is never a could-not-run. The
checker's exit code is computed from its own verdicts, never from
Quint's exit code: Quint returns 1 for both an invariant violation and a
runtime error (F9).

**R31. Precedence.** `[E]`

An evaluation error in any evaluation the checker performs makes the
whole run exit 2, even if another invariant failed. A completed FAIL
does not mask a later could-not-evaluate. A state at which an invariant
is not evaluated because R23's early stop already recorded its FAIL is
outside v0.1's exit-2 scope (section 2.6). Evidence: the quint-audit
exit-2 contract (README, Usage; requirements.md, section 7); exit 2 is
never a spec violation.

## 9. Corpus and self-consistency gate

**R32. Corpus source.** `[E]`

The test corpus is the A10 corpus: 67 specification files, 47 first-party
real, 18 third-party, 2 synthetic, 18,115 newline-terminated lines
(counted as `\n` bytes across the 67 files the manifest names; a final
unterminated line is not counted). The corpus is external: it lives in
`Mimosa-Grove/quint-corpus` and is pinned at commit `a6ddb644`. The
authority for provenance and licence is `corpus/PROVENANCE.md` in the
pinned corpus tree, which carries one row per file with its sha256 and
its declared minimum Quint version; the copy this repository carried had
no sha256 column. The corpus tree is not part of this repository: the
gate and the gate suite obtain its bytes through the fetch contract in
R37, which materialises the manifest-scoped subset and verifies it. Four
files carry an unterminated final line, giving 18,119 whole lines when
those four are added to the 18,115 newline-terminated lines. The 18,127
figure this requirement carried before the amendment counted the archived
branch copy of the corpus, not the published bytes; the amendment log
(section 16) records the correction and the evidence for it.

**R33. Runnable-entry manifest.** `[E]`

The corpus does not carry invariant metadata (F12), and not every entry
is runnable: a textual scan (F13, `out/corpus-shape.stdout.txt`) found
45 entries with both `action init` and `action step`, 22 that lacked one
or both (including 2 with `init` but no `step`). The scan is indicative,
not dispositive: comments can match, so a row's runnability is settled
by its derivation records, not by the count. The gate therefore uses a
reviewed manifest: one row per runnable main module, identified by
`(path, main)`, listing that main's invariants with per-invariant expected
statuses: `derive`, or `exclude` with a recorded reason. It is total over
the corpus: each file has at least one row. A file with multiple runnable
mains has one row for each main. For example, `icon-machine.qnt` has
separate `vIconL1c` and `vIconL1k` wrappers, each declaring `invSolo`.
Review here means each row carries its derivation records: for each
invariant, the `quint run` command, its stdout, its stderr and its exit
code, from which the triple was admitted (R34). Each committed
derivation record also carries the sha256 of its spec file and of every file the spec transitively imports,
recorded at derivation time from Quint's own module resolution during
`quint parse --source-map`. The digest set is generated mechanically by
the committed derivation script from that source map; it is not
hand-written. The script relativises the absolute paths Quint's source
map emits against the corpus tree root, so each record's spec-file and
import entries are recorded as corpus-relative paths, the same form as
the manifest's `path` field. A recorded path therefore resolves against
the corpus tree without re-resolving the module graph. The QNT5xx
exclusion code arrives on stderr (`Error [QNT500]: ...`) while the
`[error]` marker arrives on stdout, so the exclusion record cites both
streams (R34). The split-stream capture `out/const-used-split.stdout.txt`
and `out/const-used-split.stderr.txt` shows this assignment for the
recorded ConstUsed fixture (F9). `entries` in the gate's count (R35) means the corpus
`.qnt` files; `runnable` and `excluded` count manifest rows (R35), not
files. `runnable` counts rows with at least one admitted triple. The
row-level classification is derived from the invariant statuses: a row is runnable when at least one invariant is
`derive`, and a row with no `derive` invariant is excluded with its
recorded reasons. A main with no invariant carries a row with an empty
`invariants` array and a row-level exclusion `reason`. A file with no runnable main carries
one exclusion row with `main` set to `null`, an empty `invariants` array
and a row-level `reason`. Each `path` is relative to the corpus tree root,
the `corpus/` directory containing `real/`, `third-party/` and
`synthetic/`. A `path` that is absolute or contains a
parent-directory segment is a gate failure: exit 2, stage `resolve`,
naming the row. A row:

```json
{"path": "real/janet-stats/specs/km-logrank.qnt",
 "main": "kmLogrank",
 "invariants": [
   {"name": "<name>", "status": "derive"},
   {"name": "<other-name>", "status": "exclude",
    "reason": "<recorded reason>"}],
 "max_steps": 20,
 "seed": "0x1"}
```

The manifest is part of the validator repository, not the corpus, and
stays there after the corpus is externalised (R37): the manifest, the
derivation records and the traces are this repository's evidence, and
they bind the corpus by digest. It is total over the corpus: every
corpus `.qnt` file carries at least one row, and every invariant in each
recorded main carries a status, `derive` or `exclude` with a recorded
reason. A row without invariants carries a
row-level `reason` instead (library module, no invariant, no runnable
main, a Quint run error). A
corpus entry with no manifest row is exit 2, stage `resolve`, naming
the entry (R44): absence is never read as exclusion, and classification
cannot complete while entries are unaccounted for. A
manifest entry whose file is absent is a gate failure: exit 2, stage
`resolve` (R44). A manifest with two rows carrying the same `(path,
main)` is a gate failure: exit 2, stage `resolve`, naming the duplicate.
A row whose `invariants` array repeats a name is a gate failure: exit 2,
stage `resolve`, naming the row and the name.

The exclusions are re-examined whenever the Quint pin or the evaluator
pin moves (R34). Two rows move at the 0.34.0 pin: the
`third-party/quint/bankTest.qnt` row becomes a derive row naming its
`totalSupplyInv` invariant, because the QNT601 exclusion it recorded no
longer reproduces, and the
`third-party/cosmwasm-to-quint/oaksecurity_cosmwasm_ctf_01_stubs.qnt`
row keeps its exclusion with the typecheck regression added to its
reason. A manifest row whose recorded exclusion reason no longer
reproduces at the pin is corrected in the same change, never left to
read as current.

**R34. Triple derivation.** `[E]`

The derivation expands each manifest row with a main into one triple per
invariant, identified by `(path, main, invariant)`, and runs:

```
quint run <path> --main=<main> --backend=rust --max-samples=1 \
  --max-steps=<max_steps> --seed=<seed> \
  --invariant=<name> --out-itf=<trace-for-name>
```

One invariant per run avoids a multi-conjunct ambiguity: with
`--invariants a b`, Quint reports only the conjuncts that are false at
the first state where the conjunction fails. F10 shows the naming of
the failure printed in its recorded run. If two invariants fail at
different states, the combined run does not disambiguate the expected
set; this is the design reason for one run per invariant. One
run per invariant gives a binary verdict for that invariant, a
counterexample trace that ends at its first violation, and a trace that
can be recorded and replayed without re-simulating.

All corpus derivations run from the corpus tree root, the `corpus/`
directory containing `real/`, `third-party/` and `synthetic/`, with the
spec path supplied relative to that directory. The trace's `#meta.source`
therefore records that relative spelling, and the manifest's `path`
carries the same corpus-relative path. Each committed derivation record
includes its command and the `--invariant` flag naming the invariant.

A triple is admitted only when the stdout carries `[ok] No violation
found` or `[violation] Found an issue`. The 0.34.0 shape
`[warning] No violation found, but no trace reached <name>` is never an
admission and never a substitute for `[ok]`: a derivation whose stdout
carries it is refused, exit 2 at stage `resolve`, naming the entry and
the invariant, because a no-violation triple must carry `[ok]`.
`[error] Runtime error` on stdout and any QNT5xx diagnostic on stderr
exclude that entry and invariant, recorded with the error code read from
stderr (`Error [QNT500]: ...`) and both streams cited (R33).
Quint's exit code and `#meta.status` are not admission tests: both
conflate failure modes (F9). The recorded traces, the stdout and stderr records, the exit codes and
the manifest are committed so CI does not re-run the simulations.

Records and traces are re-derived when the Quint pin or the evaluator
pin moves, and not otherwise: a change to the checker's own version
string does not re-record them. A re-derivation rewrites every record
and every trace as one reviewed diff, refreshes the `#meta` timestamp
each trace carries, and revisits every manifest exclusion reason (R33).
The gate's `agree` count is what proves the replay; the table is
committed only when it equals the admitted triple count.

**R35. Agreement rule.** `[E]`

The gate is a mode of the checker binary:
`quint-checktrace --gate <corpus-root> <manifest-path>
<fixture-set-path> [--timeout=<seconds>] [--deadline=<seconds>]
[--gate-deadline=<seconds>]` (E11), subject to R1's flag domain rules; a
`--timeout` or `--deadline` given here is applied to every checker
invocation the gate makes; the three positional inputs replace the check
invocation's two. For every admitted triple `(path, main, invariant)`, with its
recorded trace and Quint verdict, the gate invokes the checker with `--strict-source` (R11); that check
compares the recorded corpus-relative `#meta.source` with the spec path
as supplied to the checker. The replay invocation runs from the corpus
tree root and supplies the same path spelling relative to that `corpus/`
directory (R33, R34):

- `[ok]`: the checker exits 0 and reports PASS for the invariant;
- `[violation]`: the checker exits 1, reports FAIL, and the failing
  state is the last state of the trace. Quint's counterexample is the
  prefix ending at the first violation (F9, `init-fail`); an earlier
  failing state would mean the recorded trace carries a violation Quint
  did not stop at;
- a checker exit 2 on an admitted triple is a disagreement.

Before invoking the checker for an admitted triple, the gate reads the
recorded trace's `#meta.source` and compares it with the replay path
spelling it will supply. That source is a metadata field read from the
committed file, not a Quint invocation. A mismatch is a registry
failure: exit 2, stage `resolve`, naming the entry, the recorded source
and the expected spelling, because the record does not describe a replay
the gate can run. The settled rule stands for genuine checker failures:
a checker exit 2 on an admitted triple whose source matched is a
disagreement, exit 1.

The gate prints `entries=<n> runnable=<n> triples=<n> agree=<n>
disagree=<n> excluded=<n> fixtures=<n> fixtures_disagree=<n>` and an
END-MARKER, the exact line `== END OF GATE RUN ==`. `fixtures` counts
the hand-verified fixtures evaluated; `fixtures_disagree` counts fixture
disagreements. The counts line and the END-MARKER are printed on every
gate exit: 0, 1 and every exit-2 refusal (registry, inventory,
zero-triples, expiry). A missing END-MARKER is a crashed gate, never a
pass. `entries` counts the corpus `.qnt` files at
gate start, before any validation. At this amendment the manifest holds
102 rows over the 67 files: 75 runnable rows, 85 admitted triples and 27
exclusion rows, so a clean replay prints `agree=85` with `disagree=0`
(R33, R34).
`runnable` and `excluded` count manifest rows, not files; `runnable`
counts rows with at least one admitted triple (R33, R34). Per-row-per-
invariant outcomes roll up to the row: a row with
one admitted triple and one errored invariant is counted once in
`runnable`, and its errored invariant is named in the exclusion list
with its QNT code. A row that carries no `derive` invariant is counted in
`excluded` with its recorded reasons or QNT codes, never in `runnable`.
When classification completes, `runnable` plus `excluded` equals the
total number of manifest rows, which may exceed `entries` when a file has
multiple mains. This equality holds for exits 0 and 1, the zero-triples
refusal and expiry after classification completes. The gate validates the
registry and hand-verified inventory before classifying rows and before
invoking any checker; classification completes before the first checker
invocation. On a registry or inventory validation failure, expiry during
that validation, or expiry partway through classification, the counts
line prints `entries=<n>` and zero for `runnable`, `triples`, `agree`,
`disagree`, `excluded`, `fixtures` and `fixtures_disagree`: nothing has
been accounted yet. The runtime-exclusion check reads the COMMITTED derivation records (R33, R34), never a fresh simulation: Quint is not re-run for
it, consistent with R34's no-rerun rule. The registry inventory is the
spec path, `--main` value and `--invariant` name in each row's committed
derivation commands. The gate compares all three fields with the row's
manifest path, main and invariant entries. A record whose path or main
differs from the row it is offered for, or whose invariant is absent
from that row's entries, is an unrecorded runtime exclusion, exit 2 at
stage `resolve`, naming the entry and invariant. This binds the two
`icon-machine.qnt` wrappers to their own records even though both name
`invSolo` (R33). The gate recomputes the sha256 of each record's spec file and every
recorded transitive import from the current corpus tree and compares
them with the derivation-time digests (R33). The current corpus tree is
the materialised fetch directory (R37), which the gate takes as its
first argument; no repository path supplies it. Any mismatch is a registry
failure, exit 2 at stage `resolve`, naming the entry, file and both
digests. A record whose digest set is absent or malformed (a missing
digest field, a non-64-hex digest, a missing spec-file digest) is a
registry failure: exit 2 at stage `resolve`, naming the entry and the
defect. A recorded path that escapes the corpus tree after
normalisation, or names a file absent from the current tree, is also a
registry failure: exit 2 at stage `resolve`, naming the entry, the
recorded path and the defect. The completeness of the recorded closure
rests on the derivation script's construction from Quint's own
resolution; the gate checks existence, containment and well-formedness
without re-deriving the module graph. No Quint discovery is performed.
For each manifest row, every invariant's expected status is compared against that invariant's
recorded derivation outcome, taken from the committed stdout, stderr
and exit code. Each manifest invariant must have exactly one matching
committed derivation record. Each matching record must classify as exactly
one recognised outcome: error when stdout carries `[error] Runtime error`
and stderr carries a QNT5xx diagnostic; success when stdout carries
`[ok] No violation found` or `[violation] Found an issue`. The
`[warning] No violation found, but no trace reached <name>` shape is
neither success form: a record whose stdout carries it has no
recognised outcome, and a record carrying it beside `[ok]` or
`[violation]` is a registry failure under the rule below (R34). Both error
signals in one record, including the two streams cited under R33, form one
error outcome. A matching record carrying exactly one error signal is an
incomplete record and a registry failure, exit 2 at stage `resolve`, naming
the entry, invariant and missing stream. A missing matching record,
multiple matching records, a record with no recognised outcome, a record classified as both success
and error, or a record carrying both success forms is a registry failure:
exit 2 at stage `resolve`, naming the entry, invariant and defect. An
ambiguous outcome grounds neither admission nor exclusion. The recorded
exit code must agree with the classified outcome: 0 for `[ok]`, 1 for
`[violation]` or error. An inconsistent recorded exit code is a registry
failure: exit 2 at stage `resolve`, naming the entry, invariant and
recorded exit code. The exit code does not distinguish violation from
runtime error and is not an admission test (R34). A recorded error (`[error] Runtime error` on stdout, and
a QNT5xx diagnostic on stderr) where the manifest says `derive` is an
unrecorded runtime exclusion: exit 2, stage `resolve`, naming the entry
and the invariant. A recorded success (`[ok] No violation found` or
`[violation] Found an issue`) where the manifest says `exclude` is also
an unrecorded runtime exclusion with the same exit, stage and diagnostic.
An `exclude` matched by a recorded error is its recorded justification
and needs no action. An exclusion presumes a derivation error; a success
falsifies that premise and must be corrected in the manifest at commit
time, not admitted at gate time. With that registry, an all-but-one-excluded sample
can pass only if the manifest itself recorded those exclusions, so a
narrow sample is a manifest-authoring decision reviewed at manifest
commit time, not a gate-time escape. The two failure classes are
disjoint and named: an unrecorded runtime exclusion is a registry
failure, exit 2 at stage `resolve`, settled from the committed records
before any checker invocation. The gate reads the hand-verified fixture
set from its committed home and checks its inventory before any checker
invocation. An absent inventory, fewer than six fixtures or a missing
required R46 category is exit 2 at stage `resolve`, naming the deficiency.
A checker exit 2 on an admitted triple is a disagreement, exit 1, because
the checker could not reproduce a
recorded verdict. A zero `triples` count is exit 2: zero agreements is
not an agreement, and a gate that admits nothing is a could-not-run.
The refusal prints the counts line with the completed classification's
real row counts and `triples=0`. The gate's `--gate-deadline` bounds the
whole gate run and defaults to 600 seconds. Expiry exits 2. A settled
disagreement does not change the exit: a run that expires after settling
one or more disagreements exits 2, and the counts line keeps the settled
`disagree` and `fixtures_disagree` counts. When the gate deadline fires, in-flight
checker calls are abandoned and their results are discarded and never
counted; after completed classification the row counts remain complete,
while the counts line's triple and agreement counts cover only work
settled before expiry. The abandoned in-flight calls issue no
disagreement verdicts; disagreements settled before expiry remain
counted in `disagree` and `fixtures_disagree`. A checker timeout
resolved before expiry remains a checker exit 2 on an admitted triple
and a disagreement, exit 1.

The gate evaluates the hand-verified fixture set after the corpus
triples, as the last phase. Expiry during the fixture phase prints
complete row counts and complete corpus triple counts, with `fixtures`
and `fixtures_disagree` covering only fixtures settled before expiry.

The gate keeps the exit contract: 0 when every admitted corpus triple and
every hand-verified fixture agrees, 1 when either instrument has any
disagreement and the gate completes, 2 when the gate itself could not
run, including expiry and a zero admitted-triple count.
Evidence: F9, F10; the gate exit contract follows the quint-audit README
(Usage) and requirements.md (section 7).

**R46. Hand-verified fixture set.**

The corpus gate's verdicts and the checker's verdicts are produced by
the same evaluator binary (R24, R35), so the gate cannot see an
evaluator semantics defect: the oracle and the instrument under test
would be the same binary. The assurance set therefore includes a small
hand-verified fixture set, kept apart from the corpus triples. Each
fixture states its spec, its invocation shape and an expected outcome
derived from the specification text alone, and records its derivation.
After the derivation, a one-time cross-check against the pinned
evaluator is permitted and encouraged: its requests and captures may
be committed under `probes/` and listed there, and the derivation
record states the hand reasoning and the cross-check as separate,
later steps. The hand oracle's independence is the OUTCOME's
independence, not a prohibition on post-hoc verification. The expected
diagnostic may name the error code the cross-check confirmed. An
expected outcome is the COMPLETE result of
the invocation: the exact exit code and the full set of expected
verdict rows, one row per invariant the fixture expects the checker to
report (PASS, or FAIL with its exact hand-derived state index), with
every invariant expected silent recorded as expected absent. An
expected verdict row is the complete report row: it records the
invariant name, the verdict and, for FAIL, the exact hand-derived state
index, and it may record the rendering and the forwarded `state_value`,
hand-derived from the trace and the specification text for hand
fixtures (E10). The agreement contract is on the name, the verdict and
the index; a recorded rendering or `state_value` that differs from the
checker's output is a disagreement, and every field a row carries must
match the report contract (R29). Each expected file also carries a machine-readable
`category` field naming one of the six categories: `pass`,
`violation`, `initial-state-violation`, `evaluation-error`,
`multi-invariant-precedence` and `big-integer`. The gate reads the
category from the expected files and refuses an inventory that lacks
any of the six (R35). An expectation that lists rows without the exit code,
or that leaves an
invariant of the invocation unaccounted for, is not an expected
outcome. An exit-2 fixture's expected outcome is the exit code 2 and
the named stage. A derivation record states in plain language the
property the fixture checks, the complete expected result and the
reasoning from the spec text to it. The set carries at least six
fixtures: one pass, one violation, one init-state violation, one
evaluation-error case (expected outcome: exit 2 at the named stage),
one multi-invariant precedence case, and one big-integer case.
Agreement is checked against the complete result, not per row: every
expected verdict row must equal the checker's row of that name,
including the FAIL state index the fixture derived; every invariant
recorded as expected silent must have no checker row; no unexpected row
may appear; and the exit code must equal the expected exit code. A
matching row beside a wrong, extra or missing row, or beside a wrong
exit code, is a disagreement, not partial agreement. A FAIL state-index
expectation lives in that row, so any other reported index, or no FAIL
row, is a disagreement; an exit-2 outcome agrees when the run exits 2
at the named stage. R35's last-state condition is not inherited: it is
a consequence of Quint's counterexample prefixing and governs corpus
triples only. R20 and R23 decide a hand-verified fixture's expected
FAIL index, and its derivation record states that index and the
reasoning to it. A disagreement on any outcome is a gate failure under
the combined success condition (R35), and the set does not enter the corpus counts
(`entries`, `runnable`, `triples`, `agree`, `disagree`, `excluded`); it
carries its own two fields, `fixtures` and `fixtures_disagree` (R35).
Evidence: R35; F7 (the evaluator's silent wrong value on its own
`{s,e,c}` encoding).

**R36. Edge fixtures.** `[E]`

Hand-crafted ITF fixtures each carry an expected exit code; a refusal
fixture also states its expected diagnostic, and an acceptance fixture
states its expected accepted outcome. They cover at least:

- an evaluator response fixture with state index 0, `b` declared as a
  unit tuple and state value `{"tag":"UNIT"}`, and an invariant expression
  whose evaluator IR is the tuple `(b, ())`. Its successful result is
  `{"#tup":[{"#tup":[]},{"#tup":[]}]}`: exit 2, naming the invariant,
  state index and `#tup` value form, with no Quint error code;
- a FAIL fixture whose violating state contains a newline string, with
  the report rendering `{ text: "\u000a" }` pinned byte-exactly; A11's
  determinism check applies to this fixture;
- a trace whose `#meta.source` contains a newline followed by forged
  `Summary:` text, and a trace whose file path contains a newline followed
  by forged `Summary:` text: in each case the human header renders the
  value escaped on a single line and the report contains exactly one
  summary line, byte-checked;
- a state with an undeclared key whose name contains a newline followed by
  forged `Summary:` text: the ignored-vars information line renders the
  name escaped on one line and the report contains exactly one summary
  line, byte-checked;
- malformed CLI values: zero, negative, non-numeric, fractional and
  non-finite values for each of `--timeout`, `--deadline` and
  `--gate-deadline`, each exit 2 at stage `usage`; the same errors on the
  gate invocation (R35) also exit 2 at stage `usage`;
- truncated JSON; trailing bytes; a plain non-JSON byte sequence
  (class 1); top level an array;
- `states` empty; state not an object; missing declared variable;
- wrong-typed `vars` and `states` (class 2); `vars: ["x", 1]`, exit 2
  at stage `decode` with the class-2 diagnostic naming the element and its
  JSON path; a trace whose top-level
  `#meta` is a string and one whose top-level `#meta` is a number, each
  exit 2 at stage `decode` with the class-2 diagnostic naming the member
  and its JSON path; a state object with two
  `count` members carrying different values, refused with exit 2 and a
  diagnostic naming `count` and its JSON path (class 2); a state with
  an ignored key whose object value has duplicate members is accepted,
  with the key in `ignored_vars` and no duplicate diagnostic;
- duplicate ordinals; ordinal/position mismatch; absent ordinals, and
  the partial-presence case where some states carry an index and some
  do not (class 6);
- a state `#meta` that is not a JSON object (class 6); `#meta.source`
  and `#meta.status` present as a non-string (treated as absent: an
  information line, `source=absent` or `status=absent`, no
  `source-mismatch` token, no rendered source or status value, no
  refusal), and the same under `--strict-source` for `source` (the
  absent-source refusal);
- `loop` valid, out of range, negative;
- extra `mbt::` variables; Apalache `__` instrumentation; a state with
  an extra unrelated key;
- every R14 value form, including a `tag`-bearing object with other
  fields that is not the exact two-key `tag`/`value` form (classified as
  a record); an exact two-key `tag`/`value` object at
  a position whose declared type is not a record (classified a variant)
  and the same object at a record-typed position (refused under class 16);
  the declared-record collision case: a hand-written `Collision` spec with
  `type TaggedRecord = { tag: str, value: int }`, state variable `r`
  initialised to `{ tag: "hello", value: 42 }` and invariant
  `r.tag == "hello"`. Its corresponding ITF state exits 2 at stage
  `decode` with the class-16 diagnostic; a second collision fixture
  declares `b: { tag: str }`, supplies `{"tag":"UNIT"}` and evaluates
  `b.tag == "UNIT"`: it also exits 2 at `decode` with the class-16
  diagnostic. Evidence: `probes/check-trace/eval-probes/checktrace-reqrev10-unit-request.json`
  and `probes/check-trace/eval-probes/checktrace-reqrev10-unit-output.txt`;
  and `{"tag":"UNIT"}` at a non-record-typed position (the unit tuple);
- an unknown `#`-prefixed constructor (`{"#foo":1}`); more than one `#`
  key in one object; a record field starting with `#` (class 9);
- malformed `#bigint`, `#set`, `#tup`, `#map` and variant forms
  (class 10); a bare JSON number in a value position (class 10);
- `#unserializable`;
- a value that cannot be typed against the declaration, for example an
  int where a record is declared, or a `List[int]` carrying a string
  (class 13);
- Rust big-int objects: 10^15, 9007199254740993, 999999999999999999,
  a negative value, the `i64` maximum (`9223372036854775807` in
  `{s,e,c}` form, e=18, leading chunk `92233`, second chunk
  `72036854775807`, and its `#bigint` twin, accepted with identical
  verdicts), and the `i64` minimum (hand-written, because the Rust
  backend cannot emit it: `x' = -9223372036854775808` fails with QNT600,
  so the `{s,e,c}` object and its `#bigint` twin are both fixtures); the
  width, chunk-range, zero-leading-chunk,
  trailing-zero-chunk, width-mismatch, `s`, empty-`c` and negative-`e`
  refusals; the group-count refusal (`s=1, e=15, c=[10,1,1]`, exit 2);
  non-canonical `s`/`e` text (`+1`, `01`), refused; a non-canonical
  chunk spelling (`{"#bigint":"01"}`), parsed as chunk value 1 and
  rendered `1` padded (R17); an object carrying
  `s`, `e` and `c` plus another key, decoded as a record; the i64 bound
  refusals (`s=1, e=999999999999999991, c=[10]`, a positive 19-digit
  magnitude at or above `9223372036854775808`, and a negative magnitude
  above `9223372036854775808`, all exit 2); the same values in `#bigint`
  form for verdict equality, with the `i64` minimum's twin-verdict
  promise checked by the evaluator accepting that `#bigint` value
  (probed rc 0);
- a TypeScript-backend trace whose evaluated state carries a `#bigint`
  beyond i64: the pinned evaluator v0.8.0 evaluates it, so the checker
  reports the invariant's verdict on the trace instead of exiting 2. The
  fixture's expected outcome is a verdict row, never an exit 2 raised by
  the value's magnitude (section 2.6; the v0.7.1 exit-2 expectation is
  superseded in the amendment log);
- an empty `vars` array, a `vars` array whose entries are all empty
  strings, collapsing to one empty name, and `vars: ["x", ""]`: each
  exits 2 at stage `decode` with the class-15 diagnostic;
- an empty `params` array (accepted), a non-empty one (class 8), and a
  wrong-typed `params` (`null`, a string, a number; class 8);
- a non-UTF-8 byte sequence in a string.

**R37. Corpus fetch.** `[E]`

The corpus is external. The gate and the gate suite obtain its bytes from
`Mimosa-Grove/quint-corpus` at the pinned commit `a6ddb644`, through a
committed fetch script that materialises a manifest-scoped subset into a
gitignored directory outside the tracked tree, defaulting to `.corpus` in
the working directory. The fetch is total and
fail-closed:

1. It clones or fetches the corpus repository at the pinned commit. A
   different commit, or a clone that cannot reach the pinned commit, is
   a failure.
2. It copies one file per distinct `path` in the manifest (67 files at
   this amendment) into the materialisation directory, keeping the
   corpus-relative layout. The directory holds exactly those files. The
   materialisation path is covered by the repository's ignore rules: an
   override whose target is not gitignored is a failure naming the
   target.
3. It verifies each copied file's sha256 against its row in the pinned
   corpus tree's `corpus/PROVENANCE.md`. A manifest path with no
   provenance row, or a digest mismatch, is a failure.
4. It exits zero only when the directory holds exactly the copied files,
   each verified, and non-zero on any other outcome, naming the file and
   the defect.
5. A second run without network succeeds from the cache.

The materialisation directory is named by `QUINT_CORPUS_DIR`, defaulting
to `.corpus`. The gate recomputes the recorded derivation-time digests
over the materialised tree (R35) as a second, independent integrity
check; neither check substitutes for the other. A local run without the
fetch fails closed with a named absence: the gate and the gate suite
refuse, and the checker's single-trace mode does not consult the corpus.
The eight entries the corpus repository carries beyond the manifest stay
out; the manifest is extended to them only in a later change, when their
records can be derived and reviewed. The manifest-scoped scope is
required because the gate refuses an entry with no manifest row (R33,
R44).

The sequencing this requirement carried at D2 is complete: the corpus is
spun out, and this requirement now states the consumer contract. The
reasoning stands: the corpus is shared evidence infrastructure with its
own licence amalgam and cadence, and a branch-clone path in CI is not
reproducible for a third party. Evidence: R32; the pinned corpus tree's
`corpus/PROVENANCE.md`.

## 10. Repository, toolchain and release

**R38. Repository and binary name.** `[E]`

Resolved (D1): repository `quint-checktrace`, binary
`quint-checktrace`, report mode word `checktrace`. The prefix matches
`quint-audit` and keeps the family visible on the forge. Evidence: D1
(owner ruling 2026-11-13).

**R39. Implementation stack.** `[E]`

Resolved (D4): OCaml 5.3, dune 3.17, the same stack as quint-audit, with
Yojson, Cmdliner, Alcotest and QCheck, and Zanuda for linting. No
bignum dependency: integer normalisation is textual (R17, D4). No OCaml
module is imported from quint-audit. The language is not observable
from the requirements; D4 fixes it. Evidence: D4.

**R40. Repository structure.**

`bin/` (CLI), `lib/` (decoder, resolver, evaluator client, report),
`test/` (unit, property and fixture tests), `test/corpus/` (the
manifest, the derivation records, the derivation script and the
recorded traces; the corpus specifications themselves are fetched,
never stored, R37),
`fixtures/hand-verified/` (the hand-verified fixture set, which the gate
invocation names as its third argument, R35, R46), `scripts/` (the
corpus fetch, R37),
`docs/` (report schema, manifest schema, derivation-record schema,
decoder contract, corpus gate), `bin/evaluator-digests.json` (the
per-platform evaluator digest table installed beside the binary, R4),
`requirements.md`, `README.md`, `LICENSE`,
`dune-project`, `<name>.opam`.

**R41. Licence and publication rules.** `[R]`

The licence and publication rules are owner rulings, not probe evidence.
AGPL-3.0-or-later, licence text from gnu.org byte-verified. README ends
with the standard AI-assistance line. The ecosystem line ends "Jenny is
just Janet." only where the repository belongs to the jennystats
ecosystem; this repository is a Mimosa-Grove verification instrument,
so the line is not used. Alternatives link to their repositories
(quint-co/quint, apalache-mc/apalache, the ITF viewers). No process
vocabulary, no internal paths, no CR numbers in published text.

**R42. Version.**

The new repository starts at 0.1.0 and follows its own cadence.
quint-audit stays 0.1.x. The pin pair (Quint 0.34.0, evaluator v0.8.0)
is part of the version contract: a release states it.

**R43. Tests and CI.**

`dune build` and `dune runtest` are green before any release, and
Zanuda's lint gate is clean. The test set includes: decoder fixtures
(R18, R36), QCheck property tests for the decoder (the total-classification property: every byte
sequence yields a value or a refusal class, and normalisation
round-trips), scripted evaluator stub fixtures (a stubbed evaluator
binary driving the verdict-map precedence cases below), the instance and
nested instance fixtures (R8), the big-int normalisation equivalence
(R17), report determinism (two runs byte-identical), exit-code fixtures
for 0, 1 and 2, the verdict-map precedence fixtures below, the
hand-verified fixture set (R46), the corpus fetch contract (R37), and
the corpus gate (R34, R35).
Property runs are seed-controlled and reproducible: every property run
takes an explicit seed, uses a fixed recorded default when unset, and
prints the seed it used.
Registry-comparison fixtures cover a recorded error against `derive`, a recorded success against `exclude`, a manifest
invariant with no matching record, multiple matching derivation records
for one manifest invariant, a record with no recognised outcome, a
record whose stdout carries the `[warning]` shape, a
record classified as both success and error, a record carrying both
success forms, a record with only `[error] Runtime error` on stdout and
no stderr diagnostic, a record with only a QNT5xx diagnostic on stderr
and no stdout `[error] Runtime error` marker, and a record with `[ok] No
violation found` and recorded exit code 101; each exits 2 at stage
`resolve`, with each lone-marker refusal naming the missing stream and
the inconsistent-exit refusal naming the recorded exit code. A paired-error record
against `exclude` is accepted, counted in `excluded`, and fails nothing.

The precedence fixtures are named here, each with its expected exit
code:

- (a) an evaluation error at a later state than an earlier FAIL: exit 2;
- (b) an evaluation error and a FAIL in the same batched evaluator call:
  exit 2;
- (c) R23's early stop does not mask a later error for a still-active
  invariant: exit 2.

CI runs a single-pin pipeline on both forges: one Quint 0.34.0 install,
its `--version` asserted before any job step runs, one suite run and one
gate replay. The evaluator binary is installed by the Quint toolchain's
own release installer for the pinned version (0.34.0 fetches v0.8.0 into
`$HOME/.quint/`), cached at
`$HOME/.quint/rust-evaluator-v0.8.0/quint_evaluator`, and checked before
the run against the same per-platform digest table the runtime check
uses (R4). The corpus fetch (R37) is a CI step per forge, cached between
runs; it adds no binary to the toolchain audit, because `git` and
`sha256sum` are already on that list, and the audit names every binary a
job invokes before the job runs. A tag pipeline runs the same
`spec-verify` table as a branch pipeline: the release tag is where the
bounded-verify table is re-proved against the pin, so the tag must
build. Provisioning records each installed platform's digest at pin
time; v0.1's table carries at minimum this runner's platform. The
installer command is not recorded in the probe archive; the CI script
states it when the pin is taken, and the owner confirms it at CI
wiring. The gate runs on the CI provider's standard Linux runner class
with the CLI's default `--deadline` (R6) and with `--strict-source`
(R11), and the CI step fails on gate exit 1 (a disagreement, including a
checker exit 2 on an admitted triple) and on gate exit 2 (the gate
itself could not run).
The under-five-minute gate target is measured at implementation; the
whole gate run is bounded by the default `--gate-deadline` of 600 seconds
(R35), independently of each checker's `--deadline`.

**R44. Failure visibility.** `[E]`

Every stage that can fail prints which stage it reached, and the list
is the failure order, earliest first: `usage`, `quint`, `evaluator`,
`parse`, `decode`, `resolve`, `evaluate`, `internal`. The evaluator
resolution and digest check precede the parse, so a run with both a
malformed spec and an evaluator digest in no table row reports the
evaluator refusal. A parse timeout reports stage `parse`; an
evaluator-call timeout reports stage `evaluate`. R11's `--strict-source`
refusal is reported at stage `decode`, because the metadata is read
during decoding. A silent empty output
is never a pass; the END-MARKER discipline applies to the gate
(`== END OF GATE RUN ==`, R35), and the checker's summary line is
mandatory on exit 0 or 1 and has the exact form
`Summary: <n> pass, <n> fail (exit <n>)`, with the optional
` source-mismatch` token of R11. Evidence: the quint-audit README,
Usage (a run that did not execute is exit 2, not a finding); R35's
END-MARKER rule.

## 11. Acceptance criteria

A1. A clean trace with a passing invariant exits 0 and prints the PASS
wording exactly; the PASS row says "no violation observed in this
trace" and does not contain "holds".

A2. The `violating.qnt` triple exits 1, names `belowThree` and state 3,
and quotes `{ count: 3 }`; the JSON report carries the full state at
index 3.

A3. The `init-fail.qnt` triple exits 1 with state 0 as the violating
state.

A4. Every R18 refusal class has a fixture that exits 2 with a stage,
with a JSON path where one exists, and with the byte offset when the
parser supplies one. The pre-parse classes (class 1, and the
invalid-UTF-8 half of class 14) carry a stage and a byte position only:
no JSON path exists for them. No refusal fixture exits 0 or 1.

A5. The Rust big-int fixtures and their `#bigint` twins produce
identical verdicts; the `{s,e,c}` state is normalised before evaluation
and does not reach the evaluator unnormalised.

A6. The const-instance spec and instance produce the same verdicts as
Quint; a nested instance and a two-instance spec pin the variable
naming rule.

A7. An `--mbt` trace's extra state keys are removed before evaluation
(R10) and the verdicts are unchanged; the ignored names are listed in
both reports, and a state's `#meta` never appears among them (R10's
reservation). An extra key whose value is a `{s,e,c}`-shaped object
outside the chunk grammar does not cause a refusal, because ignored keys
are stripped unread. A trace whose `vars` array omits a variable the
states carry is not refused on that ground alone (R10).

A8. A hand-written `loop` fixture yields each loop state's verdict
exactly once, and a FAIL recorded at a loop-state index carries that
index; no criterion depends on unrolling. An Apalache temporal trace
with instrumentation is accepted when all spec variables are present and
the trace satisfies the decoder contract (R13, R18) and section 6's type
contract.

A9. `#meta.status` is not authoritative: a trace with status `ok` and a
failing invariant exits 1; a trace with status `violation` and all
invariants passing exits 0.

A10. The corpus gate prints the R35 counts line and END-MARKER; exit 0
requires `disagree=0` and `fixtures_disagree=0`, and exit 1 when either
instrument has any disagreement and the gate completes; a gate that
expires exits 2 even when a disagreement has already been settled. A
gate run whose hand-verified
inventory is absent, has fewer than six fixtures or lacks a required R46
category exits 2 at stage `resolve`. `entries` counts files; `runnable` and `excluded` count
rows, whose sum is the manifest row count whenever classification
completes, including exits 0 and 1, zero-triples refusal and gate expiry
after classification. `entries` is counted at gate start, before any
validation. Registry or inventory validation failure, expiry during that
validation or expiry partway through classification prints `entries=<n>`
and zeros for all other counts (R35); zero-triples refusal keeps the
completed classification's row counts. Expiry after classification
keeps complete row counts, with triple and agreement counts covering
only work settled before expiry; expiry during the fixture phase keeps
complete row counts and complete corpus triple
counts, with `fixtures` and `fixtures_disagree` covering only fixtures
settled before expiry. A multi-main file has a row per runnable main,
with triples distinguished by `(path, main, invariant)`.
A manifest with two rows carrying the same `(path, main)`, or a row
whose `invariants` array repeats a name, fails the gate with exit 2 at
stage `resolve`, naming the duplicate.
A deliberately doctored recorded verdict (or a mutated trace) makes the gate fail, proving the gate is not vacuous. A manifest
that admits no triples exits 2 with `triples=0` on the counts line, and
a corpus entry with no manifest row exits 2 at stage `resolve`, naming
the entry; classification cannot complete with unaccounted entries.
A runtime exclusion of an invariant the manifest recorded as `derive`,
a recorded success for an invariant the manifest recorded as `exclude`,
an invariant named in a row's committed derivation commands but absent
from that row's manifest entries, or a derivation record whose spec path
or `--main` differs from the row it is offered for, fails the gate with
exit 2 at stage `resolve`. A derivation record whose spec or transitive
import sha256 no longer matches the corpus tree fails the gate at
`resolve`, exit 2, naming the entry, file and both digests (R33, R35).
A manifest invariant with no matching
committed record, multiple matching records, a matching record with no
recognised outcome, a record classified as both success and error, or a
record carrying both success forms is a registry failure with the same
exit and stage, naming the entry, invariant and defect. A recognised error
outcome has `[error] Runtime error` on stdout and a QNT5xx diagnostic on
stderr; both signals together are one error outcome. A matching record
with exactly one error signal is a registry failure at `resolve`, exit 2,
naming the entry, invariant and missing stream. A recognised success
outcome has `[ok] No violation found` or `[violation] Found an issue` on
stdout, and the `[warning]` shape is not a success outcome (R34, R35). An
ambiguous outcome grounds neither admission nor exclusion.
The recorded exit code must be 0 for `[ok]` and 1 for `[violation]` or
error; an inconsistent exit code is a registry failure, exit 2 at
`resolve`, naming the entry, invariant and recorded exit code (R35). The
exit code alone does not admit a triple (R34). The gate compares all
three fields: path, main and invariant.
This is settled from those commands and their committed derivation records (the
gate does not re-run Quint or discover invariants for this check); a
checker exit 2 on an admitted triple remains a disagreement (exit 1), so the registry and disagreement classes are
distinguishable by exit code and diagnostic. A mixed row is gated on
its `derive` invariants and accepted on its recorded exclusions (R35's
registry rule).

A11. Two consecutive runs on the same inputs produce byte-identical
human and JSON reports, including the JSON `unknown_top_level_fields`
array sorted by name (R29).

A12. A missing evaluator, a wrong Quint version, a timeout and a
non-boolean invariant result each exit 2 with the named stage; a parse
timeout names `parse` and an evaluator-call timeout names `evaluate`.
A run carrying both a malformed spec and an evaluator whose digest is
in no table row exits 2 at stage `evaluator` (R44's failure order).
None exits 0 or 1.

A13. A `--format=json` report on exit 0 or exit 1 validates against the
shipped schema; the schema and R29 agree on the field names, the 64-hex
digest fields, `trace.source_type`, `trace.status_type`,
`trace.source_mismatch`, the
`trace.unknown_top_level_fields` array and the forwarded-state shape of
`state_value`. An exit-2
diagnostic is plain text on standard error in both formats and is not a
schema document.

A14. The command never invokes `quint run`, `quint verify`, `quint test`
or the evaluator's `run` through PATH resolution: the PATH shim in the
test suite records every Quint invocation and asserts the R24
allowlist, that only `quint --version` and `quint parse` appear. The
argv-only, no-shell, no-network construction is a design property of
R6 and R21, checked by code review, not by the shim.

A15. `dune build`, `dune runtest` and Zanuda's lint gate are green; the
README states the exact commands and the pinned versions.

A16. `--strict-source` is enforced: a trace whose `#meta.source`
differs by full path from the supplied spec path exits 2, and a trace
with no `#meta.source` exits 2 under the flag. Without the flag the same
inputs exit 0 or 1, printing the mismatch on an information line or
`source=absent` (R28; R11).

A17. A trace whose `#meta.source` is present and whose full path
differs from the supplied spec path, checked without `--strict-source`,
exits 0 or 1 and prints the exact token `source-mismatch` on the summary
line in both formats. The JSON report carries `trace.source_mismatch` as
`true` in this case; the field is false when the source matches, is absent
or is non-string (R29). The same mismatching inputs under
`--strict-source` exit 2 (R11; A16).

A18. The resolver refusals are enforced: a `--main` name absent from the
module list exits 2 naming the module names; an `--invariant` naming a
definition absent from the main module exits 2 naming the declarations; a
definition outside the accepted qualifier set (`val`, `pureval`,
`invariant`) named as an invariant (an `action`, `temporal`, `def`,
`puredef` or `observation`) exits 2 naming the declaration, its qualifier
and the accepted set; and a parameterised `val`, `pureval` or `invariant` exits 2. An
`invariant` declaration named with either flag form resolves and is
evaluated as an invariant. Every refusal is exercised by a fixture or an
acceptance command (R2, R3, D5).

## 12. Rulings - RESOLVED 2026-11-13 (owner)

**D1. Repository and binary name.** RESOLVED: `quint-checktrace`. The
earlier recommendation wrote the name as `quint-check-trace`; the ruling
drops one hyphen. Repository, binary and report mode word follow.

**D2. Corpus home and timing.** RESOLVED: `quint-corpus` confirmed.
The three-step sequencing stands (merge the A10 branch, develop
path-configured, spin out at CI wiring) WITH one addition: at spin-out,
quint-audit is updated to find the new corpus home - its corpus
consumers (the audit sweeps and the corpus gate) repoint to the corpus
repository, pinned at a recorded commit (a data dependency, not a
library dependency). Amended 2026-11-29: the spin-out is complete; the
corpus lives in `Mimosa-Grove/quint-corpus` and the pin is the commit
`a6ddb644`, so the pin form is a commit rather than a tag (R37).

**D3. Evaluator coupling.** RESOLVED: the internal
`evaluate-at-state-from-stdin` protocol is the semantic authority,
with the version pin and fail-closed behaviour. Quint expression
semantics are never reimplemented.

**D4. Implementation stack.** RESOLVED with a refinement: OCaml 5.3,
dune, Yojson, Cmdliner, Alcotest, QCheck, and Zanuda for linting (the
ocaml-dev skill's gate). **Zarith is dropped**: the Rust backend caps
integers at i64 by language rule (QNT600 outside the range - quint.sh
integers lesson), so the normalisation target is i64 and the {s,e,c}
normalisation is string-shaped (chunks are base-10^14 digits big-endian
with trailing zero groups omitted; rendering is the per-group padded
rule in R17; validations are string checks).
No bignum arithmetic is needed. For `{s,e,c}` objects the i64 bound is
enforced at decode (R17). Arbitrary-decimal `#bigint` values
(TypeScript-backend traces) are accepted as text and delegated to the
evaluator. Amended 2026-11-29: the pinned evaluator v0.8.0 evaluates a
value beyond i64 and returns the invariant's value, so the sentence
that such a value surfaces as an evaluator input panic or a
deserialisation error (exit 2) through R21's non-zero/panic clause is
superseded (section 2.6, R36); the exit-2 classes remain a non-zero
exit, a panic and unparseable output. The Zarith drop stands: the
`{s,e,c}` form's producer cannot emit a value outside i64, so that
form's decode bound is unchanged (R17). QNT600 is a simulator-time
diagnostic and does not describe the evaluate-at-state path (F6).
Documented in the scope limits.

**D5. Invariant selection interface.** RESOLVED: the repeatable
`--invariant` / `--invariants` interface with no invariant discovery.
Quint has no invariant metadata (F12); discovery would guess. A missing
name exits 2 naming the module's actual declarations.

## 12a. Upstream issue (owner-approved in principle)

F6/F7 is an upstream defect pair in the Rust backend: the ITF
emission deviates from ADR-015's documented integer encoding (chunks
instead of decimal `#bigint`), and the evaluator, given that encoding
in a state, deserialises the object as a record and evaluates
expressions over the record, returning a silently wrong value at exit
0 for comparisons; a recorded panic follows only from an operator that
requires an integer. One issue on
`informalsystems/quint` covering both, filed after a duplicate check
against the existing issues. The local R17 normalisation is the
workaround. If the upstream fix lands first, the recorded traces are
regenerated with the fixed backend before the normalisation is removed;
until then, recorded `{s,e,c}` traces keep replaying through it. The
issue also covers evaluator deserialisation shadowing record-typed
positions carrying either an exact `tag`/`value` object or the one-key
`{"tag":"UNIT"}` object as variant and unit values respectively; the
shadowing can return a silently wrong equality verdict at exit 0 as well
as causing a field-access panic.

## 13. Follow-up and dispatch

13.1. The five rulings in section 12 close the requirements. The
authoring session then cuts the repository (orphan main, 0.1.0, licence,
README, CI skeleton, this document moved in unchanged) and dispatches
the implementation as a Change Request with a project plan and a test
plan. The repository copy of this requirements document is exempt from
R41's published-text rules because internal paths and process vocabulary
form part of the requirements record; the README and other published
files follow R41.

13.2. The implementation CR owns the test-first order: decoder fixtures,
the evaluator client, the invariant resolver, the report and the corpus
gate, in that order. The gate is the acceptance instrument, not a
post-hoc check.

13.3. Spec-first decision for the validator's own logic: RESOLVED, no
Quint verdict-map spec for v0.1. The verdict and exit mapping is a
three-state machine (PASS, FAIL, could-not-run) and the decoder is a
total function with a refusal class for every unhandled shape. Two
independent review rounds concurred that property tests, the corpus gate
and a scripted evaluator stub are the assurance for v0.1. The revisit
trigger is Level 2: transition legality is the stateful shape a spec
pays for. The decision is recorded here so the omission is a decision,
not an oversight.

**Amendment, 2026-11-29 (owner directive).** The no-spec decision above is
superseded: Quint specifications are preferred to prose contracts wherever
possible. The validator's contracts are modelled in the repository's `specs/`
directory - `refusal-taxonomy.qnt`, `resolve-naming.qnt`,
`verdict-and-exit.qnt` and `derivation-record.qnt` - and
`scripts/spec-gate.sh` lints each module and runs its bounded `quint verify`
and contract runs. The corpus gate and the property tests remain the empirical
instruments alongside the models. The supersession is recorded in
`docs/projects/mimosa-grove/checktrace/checktrace-cr-034-specreview-outcome.md`
section 9 and `checktrace-cr-034-specauthor-outcome.md`.

13.4. An adversarial pass on the decoder and the refusal surface runs
before the first release, with external hand-crafted ITF fixtures and a
fresh session. The author session does not run its own brief.

13.5. The board issue for the requirements milestone is opened by the
authoring session, not by this scoping session. The corpus spin-out
(R37) is tracked on the same board.

## 14. Evidence index

| id | fact | artefact |
|---|---|---|
| F1 | ITF skeleton, metadata, no module identity | `out/plain.itf.json`, `out/const-instance.itf.json`, `out/violating.itf.json` |
| F2 | qualified variable names for instances | `out/instance.ir.json`, `out/const-instance.itf.json` |
| F3 | action labels only with MBT; duplicate MBT vars | `out/plain-mbt.itf.json` |
| F4 | variable order differs by backend | `out/shapes.itf.json`, `out/shapes-ts.itf.json` |
| F5 | value encodings | `out/shapes.itf.json` |
| F6 | Rust big-int object and chunk formula, corrected by the dated erratum in the probe record | `out/bigs.itf.json`, `out/bigs.stdout.txt`; probe record F6 (erratum 2026-11-13) |
| F7 | evaluator decodes its own big-int object as a record: wrong value at exit 0, panic from an integer operator | panic: `out/shapes-rust-eval.stdout.txt`; the TypeScript form's `true` result: `out/shapes-ts-eval.stdout.txt`; silent comparison at exit 0: `eval-probes/evalprobe2.janet` (`sec-eq`) |
| F8 | evaluator protocol, instances, consts, errors | `tools/eval-at-state.janet`, `out/*.ir.json`, `out/*.itf.json`, `out/min-eval.json` |
| F9 | finite violating trace; rc and status conflate errors | `out/violating.*`, `out/const-used-bare.*`, `out/init-fail.*` |
| F10 | per-invariant output names failures only | `out/two-inv.stdout.txt` |
| F11 | lasso and instrumentation shape | `out/lasso.itf.json`, `out/lasso.stdout.txt`, `out/lasso-tlc.stdout.txt`; probe record F11 (TLC produced no ITF file) |
| F12 | invariants are ordinary vals | `out/instance.ir.json`, corpus specs |
| F13 | corpus runnability count | `out/corpus-shape.stdout.txt` |
| F14 | IR integer forwarding | `out/bigs-eval-table-float.stdout.txt`, `out/min-eval.json` |

The full probe record, commands and observations are in
`quint-audit/docs/probes/check-trace/README.md`.

## 15. Specification errata

Sixteen errata have been applied to this document. Each names its target
requirement, its date and the specification review round that exposed it.
Round 1 is `checktrace-specrev1`, round 2 is `checktrace-specrev2`, round 4
is `checktrace-specrev4`, round 5 is `checktrace-specrev5`, round 7 is
`checktrace-specrev7` and round 9 is `checktrace-specrev9`. E15 arose during
implementation and names its slice in place of a review round; E16 arose
during the whole-tree conformance battery and names that battery in place of
a review round.

| id | date | target | round | change |
|---|---|---|---|---|
| E1 | 2026-11-14 | R11, R44 | 1 | The `--strict-source` refusal is exit 2 at stage `decode`, because trace metadata is read during decoding. |
| E2 | 2026-11-14 | R17 | 1 | The `{s,e,c}` form cannot represent zero: the non-empty chunk array, the nonzero leading chunk and the nonzero last stored chunk rules exclude it, and a producer emitting zero uses the decimal `#bigint` form, which the decoder accepts. |
| E3 | 2026-11-14 | R18 class 10 | 1 | A malformed variant is defined: a two-key `tag`/`value` object at a position whose declared type is a variant, where `tag` is not a JSON string. A payload that cannot be typed at a variant position is class 13, not class 10. |
| E4 | 2026-11-14 | R17 | 1 | Parametric means a type parameter of the declaration, not a parameterised concrete type such as `List[int]`, which the descent rule resolves. |
| E5 | 2026-11-14 | R46 | 1 | An expected verdict row records the invariant name, the verdict and, for FAIL, the exact hand-derived state index; the rendering and `state_value` are the checker's report contents, not part of the hand set's expected outcome. (Amended by E10.) |
| E6 | 2026-11-14 | R46 | 2 | The expected-outcome contract gains the machine-readable `category` field, one of the six named categories. R35's inventory refusal reads it. |
| E7 | 2026-11-14 | A18 (new) | 2 | A new acceptance criterion covers the resolver refusals: an absent `--main` module name, a missing invariant name, a non-`val` definition and a parameterised `val`, each exit 2 with the named diagnostic (R2, R3, D5). Every refusal is exercised by a fixture or an acceptance command. |
| E8 | 2026-11-14 | R33 | 2 | A manifest `path` that is absolute or contains a parent-directory segment is a gate failure: exit 2 at stage `resolve`, naming the row. |
| E9 | 2026-11-14 | R17 | 2 | The parametric-refusal sentence is marked defensive: a top-level variable declaration's type is concrete in Quint, so the unresolved case is reachable only through the descent's defensive design. The refusal stays (fail-closed) and no fixture is required for it. |
| E10 | 2026-11-15 | R46, E5 | 4 | An expected verdict row is the complete report row: besides the invariant name, the verdict and the FAIL state index it may record the rendering and the forwarded `state_value`, hand-derived from the trace and the specification text for hand fixtures. The agreement contract is on the name, the verdict and the index, and a recorded rendering or `state_value` that mismatches the checker's output is a disagreement. |
| E11 | 2026-11-15 | R35, R6 | 4 | The gate command shape gains the optional `--timeout` and `--deadline` flags, which the gate applies to its checker invocations; R6 names them for the gate mode. |
| E12 | 2026-11-15 | R46 | 5 | A hand fixture's expected outcome is derived from the specification text alone; after the derivation a one-time evaluator cross-check is permitted and encouraged, its requests and captures may be committed under `probes/` and listed, and the derivation record states the hand reasoning and the cross-check as separate, later steps. The hand oracle's independence is the outcome's independence, not a prohibition on post-hoc verification; the expected diagnostic may name the error code the cross-check confirmed. |
| E13 | 2026-11-15 | R8 | 7 | The nested-instance naming rule is evidenced, not extrapolated: at a second instance level the state variable's qualifier is the direct importer's module name plus the alias (`Mid::i::x` for `x` declared in `Inner`, imported into `Mid` as `i`, where `Mid` is imported into the main module `Outer` as `m`), not the recursive `Outer::m::i::x`. Both levels and the imported mixed module are probed by `fixtures/nested-instance`; the recursive extension is not implemented. |
| E14 | 2026-11-15 | R43 | 9 | Property runs are seed-controlled and reproducible: every property run takes an explicit seed, uses a fixed recorded default when unset, and prints the seed it used. |
| E15 | 2026-11-15 | R43, R39 | slice 2 | The repository test suite and CI validate reports against the shipped OCaml schema validator, checked against a committed set of expected accept/refuse pairs derived once from the Janet conformance proof's recorded run. The Janet validator is a working-tree maintenance tool kept in the specification tree, not a repository file; a schema change re-derives the expected pairs with one manual run there. The fixture-regeneration and Quint-parse gates keep their Janet and Quint toolchain until the port that replaces the fixture generator lands. |
| E16 | 2026-11-16 | R7 | whole-tree | The signed 64-bit minimum's IR spelling (`iuminus` of the magnitude `9223372036854775808`) is rewritten to the negative decimal literal `-9223372036854775808` when the IR is forwarded to the pinned evaluator, because the evaluator refuses the magnitude form. The node id and value are preserved and no other IR bytes change. |
## 16. Amendment log - 2026-11-29

This section records the amendment that moves the charter to Quint 0.34.0
and externalises the corpus. Each row names the requirement text it
landed, the change-control section that decided it, and the cell the
implementation battery runs to pin it. The change-control document is
`checktrace-cr-034-corpus.md` in this project's workbench; its section
numbers are the trace, and it carries the measurements.

| surface | text amended | landed contract | decided by | pinning cell |
|---|---|---|---|---|
| version pin | header, R4, R28, R29, R42 | the accepted Quint set is `{"0.34.0"}`, a closed set of exact version strings with no prefix, range or prerelease matching; a version outside it is exit 2 at stage `quint`, naming the observed version and the accepted set | 8(a), 6.2 | 0.34.0 accepted and a run completes; 0.33.1 refused at stage `quint` with the observed version and the accepted set named |
| evaluator pin | header, R4, R5, R43 | the evaluator pin is v0.8.0 and moves with the Quint pin; the sha256 table gains a row, never a tolerance | 8(a), 7.5, C3 | the v0.8.0 binary resolves at stage `evaluator`; a mutated digest row is refused with the digest and the supported set named |
| above-i64 bigints | 2.6, R36 | a `#bigint` beyond i64 in an evaluated state yields the invariant's verdict and is not an exit-2 path; the `{s,e,c}` decode bound stays | 7.5, 8(e) | the above-i64 fixture reports a verdict row and exits 0 or 1, never 2 on the value's magnitude |
| declaration kinds | 3.3, R3, A18 | the accepted qualifier set is `val`, `pureval` and `invariant`; a name outside it, including `observation`, is refused at stage `resolve`, naming the declaration, its qualifier and the accepted set; the lambda refusal applies to every accepted qualifier | 8(f), 7.1 | a nullary `invariant` produces the same report row (name, verdict, and for FAIL the state index, `state_value` and rendering) as an equivalent `val`; a parameterised `val`, `pureval` and `invariant` are each refused at `resolve`; an `observation` named by either flag form is refused at `resolve`, naming the declaration, the qualifier and the accepted set |
| corpus source | R32 | 67 specification files (47 real, 18 third-party, 2 synthetic) and 18,115 newline-terminated lines, in `Mimosa-Grove/quint-corpus` at commit `a6ddb644`; `corpus/PROVENANCE.md` there is the provenance and licence authority and carries the sha256 column | 6.1, 8(b), 10 | the fetch materialises 67 files, each verified against its provenance row |
| corpus fetch | R37, R40 | a committed fetch script materialises one file per distinct manifest path into a gitignored directory, verifies each file's sha256 against the pinned `PROVENANCE.md`, and exits non-zero on a digest mismatch, a missing file, a path with no provenance row or an unreachable pin; a second run succeeds offline from the cache; the gate and the gate suite fail closed with a named absence when the corpus is absent | 8(b), AC6 | a mutated corpus byte, a manifest path missing from the materialisation and an absent corpus each fail closed; an override to a target the repository's ignore rules do not cover fails closed naming the target; a second offline run succeeds |
| in-repo evidence | R33, R40 | the manifest, the derivation records and the traces stay in the repository; the hand-verified fixture set is read from `fixtures/hand-verified` and the duplicate corpus copy is gone | 8(c) | the gate's third argument resolves to `fixtures/hand-verified`, and no `.qnt` file is listed under the removed corpus path |
| verdict table | R33, R34, R35, A10 | records and traces are re-derived when the Quint or evaluator pin moves and not otherwise; every exclusion reason is revisited in the same change; the `bankTest` row becomes a derive row naming `totalSupplyInv`; 76 rows over 67 files give 52 runnable rows, 56 triples and 24 exclusion rows | 7.8, 8(d) | the gate prints `entries=67 runnable=52 triples=56 agree=56 disagree=0 excluded=24` and exits 0 |
| warning shape | R34, R35, A10 | `[warning] No violation found, but no trace reached <name>` is refused as a derivation, is neither success form, and never substitutes for `[ok]` | 7.4, AC11 | a derivation record carrying the warning line is refused at stage `resolve` |
| CI | R43 | one 0.34.0 install with its version asserted on both forges, one suite run, one gate replay, the corpus fetch cached per forge, and a tag pipeline that re-proves the `spec-verify` table | 11.1, 12 | both forge pipelines are green and the tag pipeline runs `spec-verify` |
| evidence provenance | R4 | recorded evidence carries the pin that produced it, per fixture | 8(d), 8(e) | a static 0.33.1-produced trace keeps its origin statement when the fixture expectations are regenerated at the pin; a re-derived trace carries the new pin |

### Amendment log - 2026-11-29, ruling B (naming rule and registration)

Ruling B composes the unaliased instance naming case into R8 and registers
the mains the corpus census found without a row. The stage-discipline bend
(tooling work in the requirements stage) is the owner's explicit sanction;
the strong verify arm re-runs on the healed tree.

| surface | text amended | landed contract | decided by | pinning cell |
|---|---|---|---|---|
| unaliased instance naming | R8 | an instance import without an alias names its variables `Main::M::v`, the imported module's name standing where the alias would | ruling B, fix round 5 | `test/resolver_cases.ml` "unaliased instance"; `test/regressions/imports/unaliased-instance.qnt` |
| parameterless import naming | R8 | a parameterless star or named import introduces the imported module's own variables unqualified as `v`; a name introduced twice is exit 2 | ruling B, the fix round 5 doctrine sub-decision | "star import variables", "named import variables" and "import collision" cells; `star.qnt`, `alias.qnt` |
| verdict table | R33, R34, R35, A10 | the 22 wrapper mains, `transitions`, `cataloguePartB`, `DiningPhilosophers5` and `two_phase_commit_tests` register; 102 rows over 67 files give 75 runnable rows, 85 triples and 27 exclusion rows | ruling B, 8(d) | the gate prints `entries=67 runnable=75 triples=85 agree=85 disagree=0 excluded=27 fixtures=8` and exits 0 |

### Amendment log - 2026-11-29, verify round 4 fix (second-level unaliased naming)

Verify round 4 measured the two-level unaliased composition at both pins
and found it derived by the resolver but unstated in R8 and unpinned. Fix
round 6 lands the R8 bullet and the evidence sentence verbatim from the
verify outcome. The pinning cell is implementation-tree work and lands
with the implementation CR; the deferral is recorded there and in the fix
outcome.

| surface | text amended | landed contract | decided by | pinning cell |
|---|---|---|---|---|
| second-level unaliased naming | R8 bullet, R8 evidence sentence | at a second instance level an unaliased instance qualifies by the imported module's name in the alias slot, the segment being the direct importer's module name plus the imported module's name, never a recursive path; measured at both pins | QCR-V4-002, verify round 4, fix round 6 | the resolver's second-level unaliased instance cell (`test/resolver_cases.ml`), landing with the implementation CR (deferral recorded) |

### Amendment log - 2026-11-29, spec battery ruling (strict-source diagnostic path)

The specification battery's strong verify arm left one missing decision:
R11 names the strict-source refusal's field for a present source and no
location for an absent one, while A4 asks for a JSON path where one
exists. The owner ruled reading B on 2026-11-29: the refusal an absent
source produces names the trace `#meta` path. This log records the
sentence and its pinning cell.

| surface | text amended | landed contract | decided by | pinning cell |
|---|---|---|---|---|
| strict-source diagnostic path | R11 | the absent-source refusal under `--strict-source` names the trace `#meta` path in its diagnostic, so the refusal carries a JSON path for a present and an absent source alike; the exit code and the stage do not move | ruling B on the spec battery's absent-source finding, 2026-11-29 (outcome `checktrace-cr-034-specbatt-strongfix-outcome.md`) | `i_strict_source` and `r_strict_source` in `specs/refusal-taxonomy.qnt`; the implementation's diagnostic text cell lands with the implementation CR (routed) |

### Amendment log - 2026-12-01, merge battery rulings (integer text and lexeme rows)

The itf-swap merge battery probed integer text and metadata integer forms
outside the compared corpus. The owner ruled the library's canonical-text
rule at int positions and the lexeme reading of R17's integer sentence.
This log records the two class-table sentences and their pinning cells.

| surface | text amended | landed contract | decided by | pinning cell |
|---|---|---|---|---|
| canonical integer text | R18 row 12 | at an int position a standalone `#bigint` text is canonical decimal: no leading zero except the value zero itself, and no `-0`; the refusal is class 12 | QSM-004 ruling B, merge battery 2026-12-01 | `test/swap_cases.ml` "probe table ruled verdicts" rows c07, c08, c09, c11 and c31 |
| metadata integer lexeme | R18 rows 6 and 7 | an integer at `#meta.index` and `loop` is a bare JSON integer lexeme; a number written with an exponent or a decimal point is refused at class 6 and class 7 | QSM-005 ruling A, merge battery 2026-12-01 | `test/swap_cases.ml` "probe table ruled verdicts" rows c19, c21, c39, c40 and c42 |

### Amendment log - 2026-12-01, class-10 scoping correction (the merge battery re-run's escalation)

The itf-swap merge battery's re-run escalated the class-10 scoping: the
healed tree refuses the exact two-key `tag`/`value` form with a
non-string `tag` at a declared-`str` position as class 10 (the 0.2.0
baseline's verdict, restored by the anchor-JSON typed pass), while
E3's definition scoped class 10 to a variant-declared position. The
owner ruled reading B: R14's classification governs - the class
follows the value form, and the declared type governs acceptance (the
QSM-003 ruling), not classification. This log records the row's
amended sentence and the routing row withdrawing the itf-ocaml AC2
exception.

| surface | text amended | landed contract | decided by | pinning cell |
|---|---|---|---|---|
| malformed variant | R18 row 10 | the malformed variant is the exact two-key `tag`/`value` object whose `tag` is not a JSON string, classified by value form wherever the exact two-key form appears (R14), regardless of the declared type; E3's declared-type scoping is superseded; the payload-typing sentence stands | ruling B on the merge battery re-run's escalation, 2026-12-01 | `test/swap_cases.ml` pinned row c12 |
| routing row R-5 | the itf-ocaml charter AC2 exception 1 | the exception that recorded the swapped tree's class 13 at a declared-`str` position is WITHDRAWN: the healed tree restores the 0.2.0 class-10 verdict, so the exception describes no live deviation; the withdrawal routes to the itf-ocaml lane | ruling B, 2026-12-01 | the itf-ocaml lane's record (board #113) |

Identifier register for this amendment:

- QSM-003: the itf-swap merge battery's class-free-refusal escalation,
  defined in `checktrace-itfswap-merge-battery-outcome.md`.
- QSM-004: the itf-swap merge battery's canonical-integer-text
  escalation, defined in the same outcome.
- QSM-005: the itf-swap merge battery's metadata-lexeme escalation,
  defined in the same outcome.
- R-5: the routing row this entry lands, withdrawing the itf-ocaml
  AC2 exception 1.
- ADR-015: the Apalache decision record that defines the ITF format.
- ADR-023: the Apalache decision record defining the `tracee`
  trace-expression evaluator, cited in section 1.5's divergences.

### Superseded readings

Each entry is text that no longer holds about the current state. The
amended requirement carries the correction; these lines record what it
replaced and the evidence for the correction.

- R32's 18,127 newline-terminated lines: measured over the archived
  branch copy, not the published bytes, which measure 18,115 (6.1, and
  the line-count deviation in section 10, with the corpus discovery
  record's two independent counting methods).
- 2.6's and R36's exit-2 path for a `#bigint` beyond i64: that was the
  v0.7.1 evaluator's panic; v0.8.0 evaluates the value and returns a
  verdict (7.5).
- D4's clause that arbitrary-decimal `#bigint` values beyond i64 exit 2:
  amended in place above (7.5).
- R37's tag pin form: the pin is the commit `a6ddb644` (8(b)); D2
  carries the note.
- R32's corpus location, `/home/phillc/development/.qa-corpus/corpus` on
  branch `feature/a10-corpus`: the corpus is a published repository at a
  pinned commit (the location deviation in section 10).
- The `{s,e,c}` writer threshold read as a rule about the current writer:
  it is a 0.33.1 observation, and the 0.34.0 writer emits the plain
  decimal form at or above 2^53 (7.3).
- R4's `requires exactly 0.33.1` and its `naming both versions` message:
  the accepted set is `{"0.34.0"}`, and a refusal names the observed
  version and the accepted set (8(a), 6.2).
- R4/R5/R42/R43's evaluator v0.7.1 pin: v0.8.0 moves with the Quint pin
  (7.5, C3).
- The verdict table's 52 runnable rows, 56 triples and 24 exclusion rows:
  the 8(d) state, superseded by ruling B's 75/85/27 over 102 rows (the
  ruling-B log above and AC4).
- 3.3's and R3's val-and-pureval invariant definition and A18's
  non-`val` refusal enumeration with its parameterised-`val`-only
  refusal: the accepted qualifier set is `val`, `pureval` and
  `invariant`; an `observation` is refused at `resolve`, and an accepted
  `invariant` produces the same report row as an accepted `val`
  (8(f), 7.1).
- R40's `test/corpus/` home for the hand-verified fixture set: the set
  is read from `fixtures/hand-verified`, and the derivation script stays
  beside the records it generates (8(c)).

### Unchanged by this amendment

The sweep re-read every requirement. These contracts were checked and
left as they stand, so the sweep's result is stated rather than implied:
the ITF value grammar and the `{s,e,c}` decoder bound (R14, R17; R17's
item 1 amended by the verification chain, 2026-11-29), the
refusal classes and their stages (R18, R44), the report field names and
exit codes (R25, R26, R27, R29, R30, R31), the evaluator protocol and
the argv-only construction (R6, R21), the gate's exit contract and
END-MARKER discipline (R35), and the hand-verified fixture contract
(R46). Only the version token in the R28 and R29 examples moved. The
0.34.0 parse IR is byte-identical for every existing specification in
this repository and in the corpus, so no decode or resolve rule changed
beyond the accepted qualifier set (7.1).
