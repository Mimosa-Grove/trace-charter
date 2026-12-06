# Trace Charter checker specification coverage

One row per contract clause. A row names the backend, the predicates that
formalise the clause, the module and the planned test cell that mirrors
the predicates. The backends are the Quint predicate and the conformance
config. Every row is checked-with-a-planned-instrument, because the
checker's instrument lands with the implementation. The coverage counts
are 0 checked-now, 34 checked-with-a-planned-instrument and 0
deferred-with-evidence.

## Referenced identifiers

- C-1: the fill table's completeness, stated in `01-contract.md`.
- C-2: the refusal taxonomy and the report, stated in `01-contract.md`.
- C-3: the review lock, stated in `01-contract.md`.
- C-4: the model boundary, stated in `01-contract.md`.

## Clause coverage

| # | clause | backend | predicates | module | planned test cell |
|---|---|---|---|---|---|
| 1 | C-1 mandatory coverage | Quint predicate | `i_sc0_exact`, `i_clean_iff_conformant`, `i_registry` | `fill_completeness.qnt` | the missing-row cell and the two conformant cells |
| 2 | C-1 status closed set | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the bad-status cell |
| 3 | C-1 value cell and open axis | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the empty-value and open-token cells |
| 4 | C-1 closed-set token | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the unknown-token cell |
| 5 | C-1 one-value rule | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the one-value cell |
| 6 | C-1 N/A reason audit | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the two N/A reason cells |
| 7 | C-1 OPEN lines and readings content | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the open-lines, readings-count and readings-axes cells |
| 8 | C-1 origin token | Quint predicate | `i_sc0_exact` | `fill_completeness.qnt` | the origin cell |
| 9 | C-1 affected-axis agreement | Quint predicate | `i_readings_agree` | `fill_completeness.qnt` | the agreeing and disagreeing link cells |
| 10 | C-1 multi-OPEN pair order | Quint predicate | `i_pair_order` | `fill_completeness.qnt` | the ordered and inverted pair cells |
| 11 | C-1 pool completeness | Quint predicate | `i_pool` | `fill_completeness.qnt` | the pool census cell |
| 12 | C-2 kind closure | Quint predicate | `i_closure` | `refusal_taxonomy.qnt` | the kind-set census cell |
| 13 | C-2 class to fault kind | Quint predicate | `i_class_kind` | `refusal_taxonomy.qnt` | the class-map cell |
| 14 | C-2 class properties | Quint predicate | `i_class_property` | `refusal_taxonomy.qnt` | the property-map cell |
| 15 | C-2 stage order | Quint predicate | `i_stage_order` | `refusal_taxonomy.qnt` | the stage-order cell |
| 16 | C-2 kind rank function | Quint predicate | `i_rank` | `refusal_taxonomy.qnt` | the rank-order cell |
| 17 | C-2 exit codes | Quint predicate | `i_exit` | `refusal_taxonomy.qnt` | the four exit cells |
| 18 | C-2 first-ranked refusal | Quint predicate | `i_one_refusal` | `refusal_taxonomy.qnt` | the entry, gate, construct and run-level cells |
| 19 | C-2 refused run reports alone | Quint predicate | `i_refused_alone` | `refusal_taxonomy.qnt` | the refusal-alone cells |
| 20 | C-2 completed run report | Quint predicate | `i_completed` | `refusal_taxonomy.qnt` | the findings-only cell |
| 21 | C-3 at most one entry | Quint predicate | `i_at_most_one` | `review_lock.qnt` | the record-form cell |
| 22 | C-3 status derivation | Quint predicate | `i_status_derived` | `review_lock.qnt` | the four-state cells |
| 23 | C-3 token laws | Quint predicate | `i_no_reviewed_without_token`, `i_token_laws` | `review_lock.qnt` | the review-token cells |
| 24 | C-3 stale law | Quint predicate | `i_no_reviewed_stale` | `review_lock.qnt` | the reviewed-then-stale cell |
| 25 | C-3 fill hash rule | Quint predicate | `i_hash_rules` | `review_lock.qnt` | the whitespace-equivalence cell |
| 26 | C-3 revision hash rule | Quint predicate | `i_revision_raw` | `review_lock.qnt` | the raw-revision cell |
| 27 | C-3 check verb | Quint predicate | `i_check_refuses` | `review_lock.qnt` | the absent, recorded and reviewed check cells |
| 28 | C-3 record verb | Quint predicate | `i_record_returns` | `review_lock.qnt` | the stale-then-record and idempotence cells |
| 29 | C-3 review verb | Quint predicate | `i_review_writes` | `review_lock.qnt` | the record-then-review cell |
| 30 | C-3 frozen verb | Quint predicate | `i_frozen_refuses`, `i_no_frozen_write` | `review_lock.qnt` | the frozen pass, frozen refusal and no-write cells |
| 31 | C-4 model boundary | conformance config | `i_pool` | `fill_completeness.qnt` | the pool census cell |
| 32 | C-1 duplicate row and non-registry row | Quint predicate | `i_sc0_exact`, `i_clean_iff_conformant` | `fill_completeness.qnt` | the duplicate-row and non-registry-row cells |
| 33 | C-2 SC0 fault shapes | Quint predicate | `i_slot_shapes` | `refusal_taxonomy.qnt` | the slot-shape cell |
| 34 | C-2 construct trigger extent | conformance config | none | the input contract | the section-removal cells |

## The invariant-to-test map

Each invariant names the implementation test cell that mirrors it. The
cells land with the implementation. The invariants and the cells execute
the same property: the model checks it over the abstract state, and the
cell checks it over the checker's output.

| invariant | module | implementation cell |
|---|---|---|
| `i_sc0_exact` | `fill_completeness.qnt` | S0: SC0 fault set equals the clause derivation on the corpus table |
| `i_clean_iff_conformant` | `fill_completeness.qnt` | S0: a clean report holds exactly on a conformant table |
| `i_readings_agree` | `fill_completeness.qnt` | S2: a declared pair agrees or reports a consistency finding |
| `i_pair_order` | `fill_completeness.qnt` | S2: multi-OPEN pair order and distinct pair positions |
| `i_registry` | `fill_completeness.qnt` | S0: mandatory set counts per class |
| `i_pool` | `fill_completeness.qnt` | S0: pool census, one table per SC0 shape |
| `i_closure` | `refusal_taxonomy.qnt` | S4: kind set closure |
| `i_class_kind` | `refusal_taxonomy.qnt` | S4: class-to-kind map |
| `i_class_property` | `refusal_taxonomy.qnt` | S4: class-to-property map |
| `i_slot_shapes` | `refusal_taxonomy.qnt` | S0: the four SC0 fault shapes emit the slot kind |
| `i_rank` | `refusal_taxonomy.qnt` | S1: kind rank follows the earliest stage |
| `i_stage_order` | `refusal_taxonomy.qnt` | S1: five-stage total order |
| `i_exit` | `refusal_taxonomy.qnt` | S7: the four exit-code cells |
| `i_one_refusal` | `refusal_taxonomy.qnt` | S1: first-ranked trigger reported |
| `i_refused_alone` | `refusal_taxonomy.qnt` | S7: refusal line alone |
| `i_completed` | `refusal_taxonomy.qnt` | S7: completed report content |
| `i_at_most_one` | `review_lock.qnt` | S8: one entry per fill row |
| `i_status_derived` | `review_lock.qnt` | S8: stored status matches the derived state |
| `i_no_reviewed_without_token` | `review_lock.qnt` | S8: reviewed fill carries a token |
| `i_token_laws` | `review_lock.qnt` | S8: token only on a reviewed fill, never on a recorded fill |
| `i_no_reviewed_stale` | `review_lock.qnt` | S8: reviewed fill never stale |
| `i_revision_raw` | `review_lock.qnt` | S8: revision hash over raw bytes |
| `i_hash_rules` | `review_lock.qnt` | S8: fill normalisation, revision difference |
| `i_no_frozen_write` | `review_lock.qnt` | S8: frozen and check verbs write nothing |
| `i_check_refuses` | `review_lock.qnt` | S8: check verb verdicts and exit |
| `i_frozen_refuses` | `review_lock.qnt` | S8: frozen verb verdicts and exit |
| `i_record_returns` | `review_lock.qnt` | S8: record verb returns the row to recorded |
| `i_review_writes` | `review_lock.qnt` | S8: review verb writes the token and status |
