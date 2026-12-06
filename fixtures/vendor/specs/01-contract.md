# Trace Charter checker contract prose

This document states the contract items the three models cite. A consumer
or a test author cites these items by number. The models formalise them;
this document states them so each predicate has a prose anchor. The
clauses below are the authority for this set. The grammar's registry is
cited as data, never restated.

## Referenced identifiers

- C-1: the fill table's completeness, stated below.
- C-2: the refusal taxonomy and the report, stated below.
- C-3: the review lock, stated below.
- C-4: the model boundary, stated below.
- DC-1: the requirements charter class.
- DC-2: the specification document class.
- DC-3: the change request class.
- the registry: the grammar's slot registry. Its slot identifiers, axes
  and closed sets are data the checker reads.
- the mandatory set: the slots a document class requires. DC-1 and DC-2
  require twenty-seven rows; DC-3 requires twenty-nine.
- SC0, SC1, C1 to C6: the eight check classes.
- SHA-256: the digest algorithm the lock record uses.

## C-1. The fill table's completeness

A charter carries one fill table. The table has one row per mandatory slot
of the declared class. A mandatory slot without a row is an SC0 fault. A
second row for any slot is also an SC0 fault, and so is a fill row
whose slot id is outside the registry. The duplicate fault anchors at the
second row. The non-registry fault carries the row's own id. A row carries a
status, a value cell, an evidence cell and, when the row is
OPEN, two labelled lines.

The status is FILLED, OPEN or N/A. A value cell lists one entry per settled
axis. An axis name may precede its value with a colon. A semicolon
separates entries. The one-value rule: a single-valued axis records one
value token. A multi-valued axis records the set of applicable values, one
token per value and no token twice. An OPEN axis carries no value token.

Every token is a member of its axis's closed set. A token outside the set
is the unknown-axis-value fault. Only an OPEN row with no settled axis
leaves the value cell empty. Every candidate value of a closed axis is
valid on its own; the evidence decides which values apply.

An N/A row names the structural absence the fill rests on. The reason names
an absent subject or an out-of-class condition. An N/A row without a reason
is a fault, and so is a reason that names no structural absence.

An OPEN row carries a readings line and a routing line. Neither line is
empty. The readings line names exactly two candidate readings for every
affected axis. The carrier's line names each affected slot. An affected
slot's line states the readings the carrier's line names for that slot.
When the table carries more than one OPEN row, the labelled line pairs
follow the table in the OPEN rows' table order.

The evidence cell leads with an origin token. A cell without an origin
token is a fault. The four prompts after the origin are review work: the
checker emits a witness line for a missing answer and never scores it as a
fault.

A clean SC0 report holds exactly when the table covers its mandatory set,
no slot carries a second row, every row's slot id is in the registry and
every row passes every clause above. The report carries one named fault
per violating slot, one per missing mandatory slot, one per duplicated slot
and one per non-registry row. A table whose rows
are all valid and whose mandatory set is covered has no SC0 fault.

## C-2. The refusal taxonomy and the report

The kind set is closed. It holds nine fault kinds, one witness kind and
four refusal kinds. A fault kind names a finding the checker raises. The
nine are the slot kind, the consistency kind, the term kind, the ruling
kind, the claim kind, the reference kind, the pair kind, the criterion kind
and the review-lock kind. The witness kind is the attest kind, and it never
gates. The four refusal kinds are entry, gate, construct and run-level.

The eight check classes each assert one property and emit one fault kind.
SC0 asserts slot completeness and emits the slot kind. SC1 asserts
cross-slot consistency and emits the consistency kind. C1 asserts the term
registry and emits the term kind. C2 asserts ruling propagation and emits
the ruling kind. C3 asserts claim-evidence binding and emits the claim kind.
C4 asserts cross-reference integrity and emits the reference kind. C5
asserts the declared consistency pairs and emits the pair kind. C6 asserts
the acceptance-criterion shape and emits the criterion kind. The review
lock sits outside the eight classes and emits the review-lock kind.

The run has five stages in a total order: entry, pre-parse gate, construct,
post-parse gate and run level. The gate kind can be reported from either
gate stage. A kind's rank is the order of its earliest stage. The kind
ranks are entry, then gate, then construct, then run-level. The first
trigger reached is reported.

The construct refusal covers an omitted section. The document's declaration
block declares its top section. The mandatory prose-section set is every
top-level numbered section from 1 to the declared top, with no gap. The checker
refuses an absent top-section declaration at the pre-parse gate. The checker
refuses a gap below the declared top at the next present heading. The checker
refuses an empty tail beyond the declared top at the last present heading. A
section numbered above the declared top sits outside the set. The construct
kind also covers a fill row that does not parse.

The exit codes separate a finding from a refusal. A completed run with
findings exits zero. A construct refusal exits one. An entry or gate
refusal exits two. A run that did not complete exits three.

A refused run reports its refusal line alone. The findings a refusal
preempts do not print. The refusal line carries the kind, the input path
and the reason. A completed run prints its fault lines and its witness
lines, and no refusal line.

## C-3. The review lock

The review lock maintains a machine-readable record beside the charter. The
record carries at most one entry per fill row. Each entry names the slot,
the fill hash, the status, the reviewer token and the revision hash. The
entry's status is recorded, reviewed or stale. An absent row carries no
entry.

The fill hash is SHA-256 over the value cell and the status after runs of
whitespace collapse to one space. The revision hash is SHA-256 over the
charter's bytes at the recorded revision. The fill hash normalises first,
then hashes once. Two runs over one charter produce one byte-identical
record.

One fill row moves through four states. An absent row has no entry, and the
check verb refuses it. A recorded row carries the current fill, and no
review has happened. A reviewed row carries a reviewer token. A stale row's
recorded fill hash differs from the current fill, and the check verb
refuses it. A change to a reviewed fill makes the row stale.

The check verb is read-only. It refuses an absent, a stale and a recorded
fill as a review-lock fault, and the run exits zero. The record verb writes
the changed fills with the recorded status and exits zero. A review names
the token and writes the reviewed status. A reviewed fill carries a token,
and a reviewed fill never carries a stale hash.

The frozen verb is the CI form. It records nothing and fails wherever the
record would change. It refuses an absent or a stale record as a gate
refusal and exits two. A recorded or a reviewed current fill passes.

## C-4. The model boundary

The models pin the rules above over finite pools. The registry's per-slot
axis rosters, the corpus fixtures and the rendered report text are data at
the pinned input. A shape outside a pool is outside the model. The run
cells record one witnessed execution per contract shape, and the coverage
table names the planned test cell that mirrors each invariant.
