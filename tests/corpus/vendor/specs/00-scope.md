# Trace Charter checker specification scope

This document states what the specification set models, what stays prose
and what belongs to the implementation. The shipped contract is
`01-contract.md` and the three modules beside it. `coverage.md` carries the
clause-level routing and the invariant-to-test map.

## The modelled surface

The set models the checker's decision-slot layer as three bounded models.
Each model is a small state machine over a finite pool of representatives.
A pool carries one entry per contract shape. The invariants quantify over
the current state and the pool, and the run cells pin the documented
behaviours.

| file | models | contract clauses |
|---|---|---|
| `fill_completeness.qnt` | the slot registry's mandatory set, the fourteen slot-completeness clauses, the duplicate-row and non-registry-row faults, the empty-value rule, the closed-set value check, the one-value rule, the N/A reason audit, the readings-line pair, the affected-axis agreement rule and the multi-OPEN pair order | C-1 |
| `refusal_taxonomy.qnt` | the nine fault kinds, the four SC0 fault shapes, the witness kind, the four refusal kinds, the eight classes and their properties, the kind rank function, the stage order, the exit codes and the refused-run report rule | C-2 |
| `review_lock.qnt` | the four row states, the three verbs, the transitions, the record's at-most-one-entry form, the fill and revision hash rules and the frozen verb's refusal behaviour | C-3 |

The model abstracts some registry data. The per-slot axis rosters are data
the checker reads from the registry, not rules the model states. The model
carries one representative axis per closed-set family and pins the rules
over those axes. The mandatory sets carry the real counts: twenty-seven
rows for DC-1 and DC-2, twenty-nine for DC-3. The rule pool runs over a
four-slot sample class, so the row pool stays small while the rule stays
class-parametric.

## What stays prose

Three surfaces stay in the contract prose because a finite descriptor model
carries them worse than the prose does.

- The corpus cells, their pins and their pinned reports. The set models the
  binding rule and the count, never the fixture bytes.
- The attestation duties. A review argument is not a machine property. The
  set models the witness kind and its never-gating rule, never an
  argument's quality.
- The report's prose text and its line anchors. The set models the line
  classes, the order and the determinism claim, never a rendered string.

## What is implementation-time

- The parser for the fill table, the routing table and the declaration
  block.
- The report renderer and the byte-identity check.
- The lock record's file form and its hash computation.
- The corpus run and the mutant set.
- The omitted-section trigger's prose-section extent: the document's top-level numbered section set.
- The test cells that execute each invariant against the checker.

## Referenced identifiers

- C-1: the fill table's completeness, stated in `01-contract.md`.
- C-2: the refusal taxonomy and the report, stated in `01-contract.md`.
- C-3: the review lock, stated in `01-contract.md`.
- DC-1: the requirements charter class.
- DC-2: the specification document class.
- DC-3: the change request class.
- SC0, SC1 and C1 to C6: the eight check classes.
- SHA-256: the digest algorithm the lock record uses.
- AC1 to AC10: the acceptance criteria in `ac-traceability.md`.

## Verification posture

Each module passed `quint verify` over its full invariant set in a fresh
process, with the TLC backend and a bounded step count, and the
`quint-audit` lint with no unnamed warning. The run cells execute under
`quint test` with an explicit selector that covers every run name.

A shape outside a pool is outside the model. The witness invariants fail if
a pool loses the representative a clause needs, which guards against silent
narrowing. The run cells record one witnessed execution per contract shape.
