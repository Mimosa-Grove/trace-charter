# Trace Charter

Part of the Mimosa Grove family of formal verification tools.

Trace Charter is comprised of three separate aspects:

1. The Trace Charter, the core document, records a project's decisions. Each decision is one row. The row names the decision, its evidence and its ruling.

2. The Trace Charter grammar is the rule set used to create the document. It specifies the rows a charter must carry. It fixes the form of each row. It states how the rows must agree with each other.

3. The Trace Charter checker checks the document against the grammar. It reports every missing, malformed or inconsistent row. It does not judge the decision itself. The check is deterministic where two runs over one input produce byte-identical reports. No model and no opinions sit in the checking path.

The grammar is located in the document at [`grammar.md`](https://gitlab.com/mimosa-grove/trace-charter/-/blob/main/grammar.md).

The diagramme shows how the three parts fit together.

```mermaid
flowchart LR
    g["Trace Charter grammar<br/>(grammar.md)"] -- "the rules used to create it" --> d["Trace Charter document<br/>(a decision charter)"]
    d -- "checked against" --> c["Trace Charter checker"]
    g -- "checked against" --> c
    c --> o["verdict rows: pass / fail"]
```

The grammar defines three document classes.

DC-1 is a requirements charter.
DC-2 is a specification document.
DC-3 is a change request.

## The Trace Charter grammar

The grammar at `grammar.md` in this repository carries the rule set. Section 6 is the slot registry. Section 4 is the mandatory slot set for each document class. Section 9 is the enforcement mapping.

A slot names one mandatory decision. The author records the decision in one row of the fill table. The four columns are slot, value, evidence and status. The value lists one entry per axis of the slot's closed set. The evidence cell names the decision's origin and answers the prompts for rationale, priority, owner and risk. The status is FILLED, OPEN or N/A.

The grammar also fixes how rows must agree. SC1 applies the cross-slot rules. C5 compares every consistency pair that the charter declares. The routing table adds one row per clause.

A charter is conformant when every mandatory slot of its class carries a well-formed row. The rows must agree. A well-formed row holds a closed-set value for each settled axis and an origin token in the evidence cell.

## Documentation

The repository carries five documentation surfaces.

- `grammar.md` states the grammar: the mandatory decision slots, the row form, the consistency rules and the style layer.
- `docs/grammar-commentary.md` explains the grammar. It carries the measured baseline, the authoring history and the class mapping.
- `docs/specs/` carries the specification set for the checker. The three Quint modules state the completeness, refusal and lock models.
- `docs/release-notes-0.3.0.md` states the changes in this release.
- `fixtures/oracle/` carries the captured baselines. The test suite replays them against the checker.

## Authoring a charter

The grammar's section 5.2 states the authoring procedure in full.

1. Choose the document class: DC-1 a requirements charter, DC-2 a specification document, DC-3 a change request.
2. Copy the fill-table form for that class from the grammar.
3. Write one row per mandatory slot: the decision, its evidence and its ruling.
4. Register every term the charter uses, once.
5. State the consistency pairs the rows claim.
6. Verify with `dune exec -- trace-charter run <charter> grammar.md`. Each finding names its slot and its fault kind.

A missing slot reports as an SC0 finding. A broken agreement reports as an SC1 or C5 finding. The report order is the fix order.

## Why the checker exists

A prose contract can omit a decision. A style checklist cannot force a decision nobody wrote down. The Trace Charter grammar turns each mandatory decision into a slot with a closed set of axes.

The checker reads a charter and verifies its machine-checkable properties. The properties are the fill table's shape, the eight check classes and the routing table's rows. The checker also verifies the citation resolution, the term registry and the review lock.

The checker verifies that a decision exists and that its form is complete. It never decides whether the decision is right and it never edits a charter.

## Quick start

The checker needs OCaml 5.3 or later and dune 3.17 or later. From the repository root, build the tree and run the suite.

```sh
opam install . --deps-only --with-test
dune build
./run_tests.sh
```

The suite prints `RESULT: pass` and the test count with zero failures.

Run the checker on the charter in the fixture set.

```sh
dune exec -- trace-charter run fixtures/vendor/charter.md grammar.md
```

The run prints six witness lines, a summary line and the end marker.

```
SUMMARY attest=6 total=6
CHECKER END-MARKER
```

## Install

`opam install .` installs the `trace-charter` command from the generated opam file. A local build needs no install.

```sh
dune exec -- trace-charter run <charter> <grammar>
```

## Using the checker

The command takes one verb and its inputs.

| verb | inputs | action |
|---|---|---|
| `run` | a charter and the grammar | the class run, with every finding |
| `run --sources <file>` | the same, plus a structured-source manifest | the class run, plus the warning-class checks |
| `check` | a charter and the grammar | the review-lock check and the C5 pair findings |
| `record` | a charter and the grammar | writes the declared lock record |
| `review` | a charter, the grammar, a slot id and a token | names the token on one recorded fill |
| `frozen` | a charter and the grammar | the CI form, which writes nothing |

A run that completes exits 0, with or without findings. A construct refusal exits 1. An entry or gate refusal exits 2. A run-level refusal exits 3.

## What it checks

The checker supplies the eight classes of the grammar's enforcement mapping.

| class | the property it asserts | fault kind |
|---|---|---|
| SC0 | the mandatory slot set is complete | `slot` |
| SC1 | the six cross-slot rules hold, and the routing table is complete | `consistency` |
| C1 | every registry term is defined once, and a variant pair is flagged | `term` |
| C2 | no superseded form appears after a ruling | `ruling` |
| C3 | every count and every claim binds to a named artefact | `claim` |
| C4 | every section, id, artefact and anchor resolves | `reference` |
| C5 | every declared consistency pair agrees | `pair` |
| C6 | every criterion names an artefact and a checkable predicate | `criterion` |

The review lock adds the fault kind `review-lock`. The witness kind `attest` never gates. The kind set is closed at nine fault kinds, one witness kind and four refusal kinds.

## The consistency checks

A `run` with `--sources <file>` adds eight warning classes over the charter and its pinned structured sources. A warning renders as a `CHECK` line and never changes the exit code. The summary counts the checks.

| check | what it warns about |
|---|---|
| duplicate-membership | one shared surface appears in two disposition tables |
| coverage-completeness | a pinned census item lands in no stack row, residue row or exclusion |
| citation-resolution | a cited source does not resolve, or a required source is missing |
| disposition-uniqueness | one subject carries two dispositions or two owners |
| binding-resolution | a routing target contradicts its declared fill-table binding |
| tension-detection | one subject is fixed and deferred across sections |
| deviation-markers | the stack deviates from a pinned ordering without a recorded reason |
| self-consistent-evidence | a claimed pin or a non-goal citation names no declared source |

Findings sort by slot order, then class order, then line anchor. Two runs over one input produce byte-identical reports.

## Refusals

A refusal line names the kind, the input path and the reason. A refusal is a returned value, not a raised exception.

| kind | trigger | exit code |
|---|---|---|
| entry | no fill table, no declared class, an unknown class or an unreadable input | 2 |
| construct | an omission that no class names, or a row or line that does not parse | 1 |
| gate | a missing pin, a missing top-section declaration, an unresolvable record schema or an absent or stale record under `frozen` | 2 |
| run-level | the run did not complete | 3 |

The four refusal kinds mark the input boundary, not a fault in the document.

The stages rank in the order entry, pre-parse gate, construct, post-parse gate, run-level. The checker reports the first trigger reached.

## The review lock

The lock record holds at most one entry per fill row, sorted by slot id. A row is absent, recorded, reviewed or stale.

`check` reports an absent, stale or recorded fill as a `review-lock` fault and exits 0. `record` writes the changed fills as recorded. `review` names the token on one recorded fill. `frozen` writes nothing and exits 2 when the record would change.

## The instruments

The package provides three document instruments.

- `table_check` re-derives a charter's fill table, routing table and counts, and applies the SC0 parse to a document under test.
- `triad_check` runs the id census and the open-question matrix over a document, and the completeness check over a brief.
- `citation_check` resolves every `path:line` citation in a document against an explicit root.

```sh
dune exec -- maintenance/table_check_main.exe <grammar> <charter> self
dune exec -- maintenance/triad_check_main.exe doc <file>
dune exec -- maintenance/citation_check_main.exe <root> <doc> [<doc> ...]
```

The table check's `corpus` mode reads a class argument. The `self` mode checks the vendored charter's own tables and counts. Its pin check runs in the documentation project, because the pin targets live outside this package.

## Tests

```sh
./run_tests.sh
```

The runner builds the tree, regenerates the mutation cells in a scratch directory and compares them with the committed tree. It then runs the suite.

The suite re-derives the six corpus pins from their bytes and the git blob hash. It checks the SC0 clauses, the six SC1 rules, the eight classes, the report order, the command line and the review lock. It also runs the five corpus cells against their pinned baselines and replays the three instruments' captured verdicts.

The consistency cells replay five states of one measured charter. Each cell asserts the class-matched `CHECK` lines; the final state asserts zero lines. The fixtures sit under `tests/calibration` and the cells run with the suite.

## Modules

| module | role |
|---|---|
| `Cli` | the five verbs, the dispatch, the usage text and the exit codes |
| `Main` | the process entry and the process exit |
| `Config` | the declaration block and the registry from the grammar |
| `Parse` | the fill-table parse and the SC0 clauses |
| `Sc1` | the six cross-slot rules and C5 |
| `Classes` | the text classes C1 to C4 and C6 |
| `Kinds` | the closed kind set, the stage ranks and the exit codes |
| `Input` | the input boundary and the refusal stages |
| `Report` | the report lines, the order and the end marker |
| `Consistency` | the eight warning-class consistency and citation checks |
| `Lexicon` | the locked word classes the consistency checks read |
| `Lock` | the lock record and the four verbs |
| `Digest` | the digest layer and the git blob hash |
| `Corpus` | the corpus runner and the pinned baselines |
| `Version` | the library version |

A program can link the library, read the registry and run one stage.

The dune library name is `trace-charter`, and the module is `Trace_charter`.

```ocaml
open Trace_charter

let read path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let text = really_input_string ic n in
  close_in ic;
  text

let () =
  let registry = Config.registry (read "grammar.md") in
  let text = read "fixtures/conformant-dc1.md" in
  let result = Parse.sc0 "conformant-dc1.md" text registry "DC-1" in
  Printf.printf "faults %d, witnesses %d\n" result.Parse.sr_fault_count
    result.Parse.sr_witness_count
```

The program prints `faults 0, witnesses 6`.

## Licence

Trace Charter is licensed under AGPL-3.0-or-later. The full licence text is in [LICENSE](LICENSE).

## AI assistance

The code in this repository was written with the assistance of a large language model and reviewed by its maintainer.
