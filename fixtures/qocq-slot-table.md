# qocq specification: the Trace Charter grammar fill table (document class DC-2)

Written 2026-11-29. This is the fill table of the Trace Charter grammar for the qocq
specification document class (DC-2, grammar section 5). It is the specification
authoring session's decision list. The grammar is
`~/development/docs/projects/mimosa-grove/got/got-grammar.md`.

The table has one row per mandatory slot. The status column is FILLED, OPEN or
N/A. This document carries twenty-five FILLED rows, no OPEN row and no N/A row:
the charter decides every core slot, and each row cites the charter surface
that decides it. An OPEN row would carry exactly two readings and a routing
line, per the grammar's fill form.

| slot | value | evidence | status |
|---|---|---|---|
| GOT-S01 | domain: accept-iff total; node disposition: accept, entry-refuse, construct-refuse; skip: forbidden. The total domain is the nodes classification reaches, bounded by the construct-refused declaration stop. | charter section 5 opening; section 5.5; section 5.6; D-19; D-23; SP-6 | FILLED |
| GOT-S02a | assignment count: one per variable in every action body; a second update is `R-CONSTRUCT` rank 14. | charter section 5.1 duplicate-assignment paragraph; `test/refusals/duplicate-assignment.qnt`; SP-10 | FILLED |
| GOT-S02b | coverage: all; a body that assigns none or some is `R-CONSTRUCT`. | charter section 5.1 partial-assignment paragraph; SP-10 | FILLED |
| GOT-S02c | body form: init body conjunctive; non-init action body conjunctive; step declaration disjunctive over named actions; a nested disjunction inside a body is `R-CONSTRUCT`. | charter section 5.1; section 5.4; SP-9; SP-11 | FILLED |
| GOT-S02d | read: init no state read, non-init state read allowed. uniqueness: at most one init action, many actions. | charter section 5.1 init paragraphs (QNT101); SP-8; SP-12 | FILLED |
| GOT-S02e | typecheck boundary: classification refuses the five shapes; producer typecheck facts (QNT101, QNT200, QNT202) are recorded as parse-carried, not the deciding boundary. | charter section 5.1 parameterised, duplicate and init paragraphs; SP-13; SP-19 | FILLED |
| GOT-S03 | kind: entry, construct, gate; detail cell: named; unreachable code: marked (a fixture subject is named for every zero-count code). | charter section 5.5 tables; section 9.3 fixture paragraph; AC-7; SP-1; SP-2 | FILLED |
| GOT-S04 | order: total; selector: one deterministic rule (collect then minimum rank); rank statement: once (section 5.5 table). | charter section 5.5; section 9.2; D-8; SP-4; SP-5 | FILLED |
| GOT-S05 | disposition: entry-refuse, construct-refuse, gate-refuse; overstatement argument: required sentence present for every construct row. | charter section 5.6; D-3; D-4; D-13; SP-6; SP-18 | FILLED |
| GOT-S06 | order: ordered attempts (declaration kind, init check, shape A, shape B); each step: kernel fact; terminal fallback: obligation. | charter section 6.1; D-18; SP-26 | FILLED |
| GOT-S07 | claim: existential with reachability for observations; artifact pair: both named (state predicate Definition plus reachability lemma). | charter section 6.1 observation pair; D-17; SP-24 | FILLED |
| GOT-S08 | location: separate file (`SPEC.obligations.v`); naming: explicit token (`Abort` plus the report obligations field). | charter section 6.2; D-13; OQ-1; SP-28 | FILLED |
| GOT-S09 | condition: both lemmas close; fallback: continue route (shape A, shape B, obligation). | charter section 6.1 step 2; D-16; SP-27 | FILLED |
| GOT-S10 | covers: inputs and outputs (spec, companion, `.v`, obligations, pin, report); regeneration: byte-exact. | charter section 7.1; D-6; D-24; SP-31; SP-32 | FILLED |
| GOT-S11 | binding: one artifact per count; home: caption (section 9.3 caption) and report field (`obligations`). | charter section 9.3 caption; section 7.3; D-22; SP-25; SP-36 | FILLED |
| GOT-S12 | pin: normalised hash; missing pin: refusal (`PIN-MISSING`); regeneration: full (byte-exact). | charter section 7.1; section 7.2; D-7; D-22; SP-33; SP-34 | FILLED |
| GOT-S13 | pins: tool (meta and resolved prover), producer (emitter version), library (decoder commit); location: header, manifest, prose. | charter section 4.1; section 4.4; section 7.1 header; SP-32 | FILLED |
| GOT-S14 | oracle: external (charter text and corpus bytes); unit: bytes for digests and declarations for counts; independence: separate implementation (`scripts/census.janet` re-derives from bytes). | charter section 9.3; section 9.4; the specification set's own decisions; 01-contract.md section 8 | FILLED |
| GOT-S15 | subject: fixture and spec model; disposition: reachable. | charter AC-7; section 9.3 fixture paragraph; the seven models | FILLED |
| GOT-S16 | definition: first use (section 12 rule 1); synonyms: flagged (one term, one meaning). | charter section 12 rules 1 and 10; section 7.2 normalisation definition | FILLED |
| GOT-S17 | rulings: data (D register and section 11); sweep: mechanical where instrumented (census table and caption) and manual over prose. | charter section 10; section 11; section 12 rules 2, 3 and 10 | FILLED |
| GOT-S18 | form: two readings plus ruling target; status: settled (OQ-1 and OQ-2). | charter section 11; SP-28; SP-21 | FILLED |
| GOT-S19 | domain: shape-specific; domain sentence: present (per-shape table and the per-emitter determinism sentence). | charter section 6.1 first paragraph; section 6.5; D-18 | FILLED |
| GOT-S20 | refs: section, id and artifact; anchor uniqueness: unique; staleness: tree-pinned. | charter section 12 rule 7; the B5 anchor fix in the closure record; SP-2 | FILLED |
| GOT-S21 | scope: in scope, non-goal and deferred with owner; routing: named owner. | charter section 3; D-1 (post-MVP extraction); 00-scope.md section 3 | FILLED |

## Slot frictions

Seven slot frictions were found while filling. Each is a grammar finding
recorded in the outcome record with its slot identifier. The grammar is not
edited by this session; the findings route to the grammar lane.

1. GOT-S01 cannot carry a totality bounded by a traversal stop. The qocq
   accept-iff predicate is total over the nodes classification reaches, not
   over the whole typed IR.
2. GOT-S02c's body-form referent is ambiguous between the action body and the
   step declaration. The grammar's worked example fills "step form
   conjunctive", while the charter requires the step declaration to be a
   disjunction of named actions.
3. GOT-S02e's axis set has no value for a producer parse refusal that yields no
   tree (QNT101). That disposition is neither an entry refusal nor a typecheck
   refusal.
4. GOT-S03's run-level kind has no separate qocq analogue. The gate codes are
   family-separated from the per-entry report cell.
5. GOT-S10 cannot carry an artefact set that varies by verdict and by input
   presence. A refused entry writes the report alone; a strengthened entry adds
   a conditional companion artefact.
6. GOT-S12's pin axis is singular. Qocq pins four subjects: the statement, the
   document revision, the toolchain and the decoder commit.
7. GOT-S13's version axis has no value for one component pinned twice (the
   toolchain meta package and its resolved prover).
