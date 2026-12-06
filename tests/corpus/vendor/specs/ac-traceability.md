# Trace Charter checker acceptance-criterion traceability

One row per acceptance criterion. A row names the model artefact in this
specification set or the implementation-time routing. The coverage table
in `coverage.md` is the clause-level record; this document is the
criterion-level record.

| criterion | contract clause | artefact or routing |
|---|---|---|
| AC1, the conformant cell | C-1: a clean SC0 report holds exactly when the table covers its mandatory set and every row passes | `fill_completeness.qnt`: `i_sc0_exact`, `i_clean_iff_conformant`, `r_conformant_dc1`, `r_conformant_dc3`. The cell's six witness lines are implementation-time |
| AC2, the adopted DC-1 cell | C-1: one fault per violating slot, one per missing slot | `fill_completeness.qnt`: `i_clean_iff_conformant`, `i_registry`; the pinned counts and the corpus run are implementation-time |
| AC3, the adopted DC-2 cell | C-1: the same rule over the DC-2 mandatory set | `fill_completeness.qnt`: `i_registry`, `i_clean_iff_conformant`; the pinned counts and the corpus run are implementation-time |
| AC4, the two pre-grammar cells | C-2: an entry refusal exits two and reports one refusal line | `refusal_taxonomy.qnt`: `i_exit`, `i_one_refusal`, `i_refused_alone`, `r_entry_preempts`. The two files are implementation-time |
| AC5, the mutant set | C-1 and C-2: every fault kind and every fixtured refusal kind has a cell | `fill_completeness.qnt`: the fourteen clause cells; `refusal_taxonomy.qnt`: `i_closure`, `i_class_kind`, `i_slot_shapes`; the mutant files are implementation-time |
| AC6, byte identity | C-2: a completed run prints its fault and witness lines in one order | `refusal_taxonomy.qnt`: `i_completed`; the byte-identity run and the shuffled-row run are implementation-time |
| AC7, the three verbs | C-3: the check, record and frozen behaviours | `review_lock.qnt`: `i_check_refuses`, `i_frozen_refuses`, `i_no_frozen_write`, `i_record_returns`; the run cells `r_absent_check`, `r_absent_frozen`, `r_record_then_check`, `r_frozen_passes_current` |
| AC8, the record round-trip | C-3: one byte-identical record from two runs | `review_lock.qnt`: `i_hash_rules`, `i_no_reviewed_stale`, `r_record_idempotent`, `r_fill_hash_normalises`; the file comparison is implementation-time |
| AC9, the specification gate | C-4: the models pass verify and lint, and every invariant has a mirror | this specification set: three modules, all verified and lint-clean; the mirror map in `coverage.md`. The trace replay is implementation-time |
| AC10, the checker's own C6 run | C-2: C6 emits the criterion kind | `refusal_taxonomy.qnt`: `i_class_kind`, `i_class_property`; the run over the charter is implementation-time |

## Referenced identifiers

- AC1 to AC10: the acceptance criteria in the table above.
- C-1: the fill table's completeness, stated in `01-contract.md`.
- C-2: the refusal taxonomy and the report, stated in `01-contract.md`.
- C-3: the review lock, stated in `01-contract.md`.
- C-4: the model boundary, stated in `01-contract.md`.
- DC-1: the requirements charter class.
- DC-2: the specification document class.
