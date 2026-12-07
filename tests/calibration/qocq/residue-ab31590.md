# The Qocq roadmap residue inventory

Status: inventory, written 2026-12-06 for the Qocq roadmap lane. The document
records the per-spec residue of the Qocq subset expansion. The gap survey at
commit `f258ba2` (charter pin P2) is the source of every item. The roadmap
charter cites this file from section 4 and pins it by digest (pin P7).

The inventory carries no rules. It records what each spec set wants, where the
survey measured it, and how the survey routes it. An edit here never touches
the charter's bytes.

## How to read the inventory

The shared stack is the seven capabilities of charter section 4. An item below
is a construct that one spec set wants and no shared capability carries.

The scalar residue row carries division, modulo, power, const, plain def, map
values, List and concat, payload variants and record-element sets. The
collection row carries union, filter, size, powerset, mapBy, fold, subseteq
and exclude. An item in either row is shared and stays out of this file.

Two classes appear in the tables.

- planned: the survey routes the item to a named capability or to an instrument
  repair. A future capability change request carries the item.
- deferred: charter section 3 routes the item to the owner with its attempts
  recorded. The item waits on an owner ruling.

Each row names its source files and its survey row. The counts measure
occurrence volume, as the survey states them. The class records the routing and
not a schedule.

### The survey findings cited here

The register defines each survey finding this file cites. Survey section 8
carries the full finding text.

- QGS-003: the temporal declarations.
- QGS-005: the assumption declarations.
- QGS-009: set algebra and combinators.
- QGS-010: map values.
- QGS-011: the match form.
- QGS-016: non-ASCII source bytes.

## 1. ChonkyBFT

The set is pinned at `5f571c4` (charter pin P3) and covers seven files (survey
section 6.1).

| item | evidence | source | class |
| --- | --- | --- | --- |
| the assumption declaration | 3 instances; QGS-005 | the ChonkyBFT declaration census, survey section 6.1; the fixture `assume.qnt` | planned |
| the set intersection operator | 3 `intersect` occurrences in 2 files; QGS-009 | the ChonkyBFT construct census, survey section 6.1 | planned |
| the set map operator | 10 `.map(` occurrences in 2 files; QGS-009 | the ChonkyBFT construct census, survey section 6.1 | planned |
| the inductive port | both files fail to parse under Quint 0.34.0; the deprecation note in section 5 records the cause | `simplified/inductive.qnt` and `simplified/n6f1b1_inductive.qnt`, survey section 5 | planned |
| the temporal operator `always` | 2 occurrences in 1 file; QGS-003 | the ChonkyBFT construct census, survey section 6.1 | deferred |
| the lemma bundle | 19 lemma predicates plus `shape_inv` and their witnesses under `ind_inv` | `simplified/inductive.qnt`, survey section 6.1 | deferred |

The lemma bundle is the per-spec strengthening of section 4. That work stays
with the spec's own authors.

## 2. Espresso HotShot

The set is pinned at `ed6af60` (charter pin P4) and covers eight files (survey
section 6.2).

| item | evidence | source | class |
| --- | --- | --- | --- |
| the set update operator `setBy` | 4 occurrences in 2 files; QGS-009 | the HotShot construct census, survey section 6.2 | planned |
| the set difference operator | 1 occurrence in 1 file; QGS-009 | the HotShot construct census, survey section 6.2 | planned |

The published properties need no residue row. The deadlock invariant is a set
comparison over a constant set. The run declarations are recorded and emit.

## 3. ZKsync Governance

The set is pinned at `24db0b5` (charter pin P5) and covers eleven files (survey
section 6.3).

| item | evidence | source | class |
| --- | --- | --- | --- |
| the temporal declarations | 3 instances; QGS-003 | `main.qnt`, survey section 6.3 | deferred |
| the temporal operator `always` | 1 occurrence in 1 file; QGS-003 | the ZKsync construct census, survey section 6.3 | deferred |
| the set update operator `setBy` | 5 occurrences in 2 files; QGS-009 | the ZKsync construct census, survey section 6.3 | planned |
| the invariant set | 52 `...Inv` declarations plus `emergencyUpgradeCannotBeReplayed` and `emergencyUpgradeMustBeExecutedOnce` | `main.qnt`, survey section 6.3 | deferred |

The invariant set is the per-spec strengthening of section 4.

## 4. Aztec Governance

The set is pinned at `6fee2e4` (charter pin P6) and covers twenty files (survey
section 6.4).

| item | evidence | source | class |
| --- | --- | --- | --- |
| the map key reader `keys()` | 5 occurrences in 1 file; QGS-010 | the Aztec construct census, survey section 6.4 | planned |
| the set flatten operator | 4 occurrences in 2 files; QGS-009 | the Aztec construct census, survey section 6.4 | planned |
| the temporal operator `always` | 3 occurrences in 3 files; QGS-003 | the Aztec construct census, survey section 6.4 | deferred |
| the invariant set | 29 named component invariants and 10 bundle definitions | `spec/invariant.qnt`, survey section 6.4 | deferred |

The instance declaration stays out. Charter section 4 carries instance in the
multi-module capability. The invariant set is the per-spec strengthening of
section 4.

## 5. The oddity and deprecation notes

| note | what it records | source | class |
| --- | --- | --- | --- |
| the map type and its values | the map type is admitted and every map value is refused, so a map-typed state variable has no admitted initial value; QGS-010 | survey sections 4 and 8; `map-var.qnt` | planned |
| the match code row | no code table row names `match`, and the probe returns `R-EXPR-COLLECTION` by behaviour; QGS-011 | survey sections 4 and 8; the probe `match.qnt` | planned |
| the non-ASCII entries | the README states that a refused entry writes a report line, and two Aztec files write none; QGS-016 | `invariant_model.qnt`, `slashing_proposer_machine.qnt` and `invariant.qnt` at byte 38041, survey section 5 | planned |
| the `generate` deprecation | Quint 0.34.0 removed the `generate` builtin, so both ChonkyBFT inductive files fail at line 295 and the corpus dropped them | survey section 5 | planned |

The following paragraph names the repair for each note. The match row lands
with the match capability. The non-ASCII repair is an instrument change. The
classifier writes a report line, or the README states the exception. The
`generate` repair is the inductive port of section 1.

## 6. The source

The survey pins are charter pins P2 to P6. The survey records one ranked code
per file, so every file in the four sets refuses before the construct layer.
The per-spec tables therefore rest on the declaration census and the construct
census, not on a per-construct classifier run (survey section 10). This file
repeats that limit; it does not claim a per-occurrence verdict.
