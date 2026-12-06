# The reference arm's derivation probe (throwaway)

This file is evidence for the Trace Charter grammar battery's closing reference arm,
2026-12-03. It is a throwaway DC-1 requirements charter. It never publishes.
It is the eleventh probe subject after the ten prior arms' choices. The
subject is `projects/mimosa-grove/got/got-fix9-cellcheck-throwaway.janet`, the
fix-9 round's closing-proof instrument. The charter is written strictly by the
grammar's slots and rules. Every point the grammar leaves guessing is recorded
in section 8.

## 1. Scope

The subject is a 247-line Janet script. It parses the grammar, the strong-9
probe and three outcome records. It re-derives the fix-9 round's four
landings. The charter governs the script's observed behaviour.

## 2. Requirements

R1. The script takes five arguments, all file paths. They are the grammar,
the strong-9 probe, the fix-7 record, the strong-8 record and the fix-9
record. A missing argument is an entry refusal. The runtime prints its type
error and the run exits non-zero.

R2. The script reads the five files. The grammar and the probe are read as
whitespace-normalised copies. The three records are read raw.

R3. Cell A re-derives the carrier definition. Ten checks read the landed
sentence, the superseded sentence's absence and the four family definitions.

R4. Cell B re-derives the readings-line agreement. Twelve checks read the
agreement rule, its position after the carrier's rule and the probe's two
OPEN rows.

R5. Cell C re-derives the register's self-description. Five checks parse the
seventeen entries. Each identifier is asserted defined once.

R6. Cell D re-derives the table census. Nine checks count the grammar's
sixteen tables and read the three records' counts.

R7. Cell E runs the class sweeps. Fifteen checks read the definition family
and the citation uses.

R8. Every check prints a PASS line with its tag, or a FAIL line with its tag
and its note. The run prints the summary line and the end marker. It exits
one when any check fails.

## 3. Terms

- Cell: one of the five check groups in R3 to R7.
- Check: one assertion the script evaluates.
- Tag: the label a check prints with its result.
- Record: one of the three outcome files the census reads.

## 4. The fill table


The table carries two OPEN rows: GOT-S12 then GOT-S13. Their labelled line
pairs follow the table in that order.

`readings:` GOT-S12: the missing-pin axis reads refusal or warning. The
regeneration axis reads full or partial.

`routing:` GOT-S12: the owner is the charter's author. The escalation
record is this probe's guess 2.

`readings:` GOT-S13: the pins axis reads tool or library. The location axis
reads header or prose.

`routing:` GOT-S13: the owner is the charter's author. The escalation
record is this probe's guess 3.

## 5. The routing table

| clause | slot | backend | coverage class | lowering artefact |
| --- | --- | --- | --- | --- |
| R1 | GOT-S01 | conformance config | checked-now | the usage sentences in section 2 |
| R2 | GOT-S04 | conformance config | checked-now | the read-order sentence in section 2 |
| R3 to R7 | GOT-S15 | conformance config | checked-now | the cell clauses in section 2 |
| R8 | GOT-S11 | pin and drift gate | checked-with-a-planned-instrument | N/A with the reason |
| R8 | GOT-S19 | conformance config | checked-now | the exit-code sentence in section 2 |
| the observation | GOT-S24 | none | deferred-with-evidence | N/A with the reason |

The counts are four checked-now, one checked-with-a-planned-instrument and
one deferred-with-evidence. The deferred row's reason: no machine backend
decides whether a grammar sentence is present. The recorded attempts are the
standard vocabulary, the farm's rule inventories and the external pattern
libraries. No rule exists.

## 6. The N/A reasons

Each N/A row names the structural absence. The five action-body slots name
the absent action bodies. GOT-S25 names the absent trace lane.

## 7. The exemption rows

GOT-S24 records the routing section as section 5. The one-value rule does
not apply to that row. The row records two backends and two coverage classes.
The lowering-artefact axis reads the routing table: some rows name present
artefacts, so the axis records present beside the prose. Guess 1 records the
derivation.

## 8. The guess points

1. The GOT-S24 lowering-artefact axis against the routing table's artefact
   column. Section 15 item 1 and the strong-6 probe's closed guess read the
   declaration as the machine form. The strong-9 probe recorded N/A with the
   reason while its routing rows named four present artefacts. The grammar
   states no rule reconciling the axis with the column. I derive present
   beside the prose.

2. The missing-pin readings' wording. The readings line names exactly two
   readings per affected axis. I write one closed-set pair per axis.

3. The GOT-S13 route. The strong-6 probe recorded N/A; the strong-8 and
   strong-9 probes recorded OPEN. The pins axis's subject exists: the script
   runs the Janet tool and the jennystats libraries. The evidence names no
   version, so the slot is an open question. I record OPEN. The route rests
   on the author's reading of the subject's existence.

4. The evidence cell's four prompts on an OPEN row. The rule binds every
   decision. I answer all four.

5. The evidence cell's four prompts on an N/A row. Section 5 calls N/A a
   decision. I answer all four.

6. The decision sentence's status on a FILLED row. GOS7-004 landed the
   optional sentence. I write one where a decision needs stating.

7. The routing row unit. Section 3 defines a clause as one decided element.
   The decomposition stays an authoring judgement.

8. The routing line's escalation record. The grammar names the owner and the
   record. It states no form. I name this probe's guess.

## 9. The reconciliation

Guess 1 closes on section 15 items 1 to 3: the axis records the artefact the
routing backends decide, so present follows any machine-backend row. The
strong-9 charter's contrary fill is slip-tally evidence in the outcome
record. Guess 2 closes on the two-readings rule. Guess 3 closes on the
open-slot definition, with the route criterion recorded. Guesses 4 and 5
close on the four-prompt rule and the N/A decision rule. Guess 6 closes on
the GOS7-004 optional sentence. Guess 7 closes on the clause definition.
Guess 8 closes on the review scope.
