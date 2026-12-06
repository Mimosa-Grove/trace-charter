// Trace Charter checker Q1: the fill-table completeness model.
//
// This module states the slot-completeness rules (class SC0) and the
// readings-line rules of the Trace Charter checker as executable predicates over a
// finite pool of fill tables. The pool carries one table per SC0 fault
// shape and one conformant table. The state machine is the checker's own
// run: a table is loaded, the completeness scan runs, and the fault set is
// the SC0 finding set.
//
// The model exercises its rules over a four-slot sample class. The full
// document classes' mandatory sets are pinned as counts (DC-1 and DC-2
// carry 27 rows, DC-3 carries 29) and the coverage rule is class-parametric
// over the same mandatory-set function, so the sample narrows the row pool,
// never the rule.
//
// Contract anchors: the fill table (charter section 2), the eight classes
// (charter section 4), the SC1 readings rules (charter section 4.1 rules 4
// and 5), the count bindings (charter section 12). The prose anchor is
// 01-contract.md C-1.
//
// AGPL-3.0-or-later.

module gotFillCompleteness {

  // The registry's slot identifiers, in registry order. The two
  // change-request slots follow the core set.
  type Slot =
    S01 | S02a | S02b | S02c | S02d | S02e |
    S03 | S04 | S05 | S06 | S07 | S08 | S09 | S10 | S11 |
    S12 | S13 | S14 | S15 | S16 | S17 | S18 | S19 | S20 | S21 |
    S24 | S25 | S22 | S23

  // The three document classes, plus the four-slot sample class this model
  // runs its rule pool over.
  type DocClass = DC1 | DC2 | DC3 | Sample

  // The status axis, with the invalid value representable so a mutant can
  // carry it.
  type Status = Filled | Open | Na | BadStatus

  // The axes this model carries. The per-slot axis rosters are registry
  // data; the model pins the rules over one representative axis per
  // closed-set family.
  type Axis =
    ADomain | ANodeDisposition | ASkip | AKind | ADetailCell |
    AUnreachable | AOrder | ASelector | ARank | APins

  // Axis value tokens, one per closed-set member the model cites.
  type Tok =
    TDomainTotal | TDomainEnumerated |
    TAccept | TEntryRefuse | TConstructRefuse |
    TSkipForbidden | TSkipAllowed |
    TEntryKind | TConstructKind | TGateKind | TRunLevelKind |
    TNamed | TEmptyDetail |
    TNone | TRemoved | TMarked |
    TTotal | TPartial |
    TDeterministic | TCheckOrder |
    TOnce | TPerSection |
    TPinsTool | TPinsProducer

  // A reason token. Only the first two name a structural absence.
  type Reason = NoReason | AbsentSubject | OutOfClass | UnknownReason

  type AxisValue = { axis: Axis, tok: Tok }

  // One reading of an OPEN row's readings line: the axis it covers, the
  // number of candidate answers it names, and the slot the reading is
  // stated for.
  type Reading = { axis: Axis, candidates: int, target: Slot }

  type Row = {
    slot: Slot,
    axes: Set[Axis],
    status: Status,
    members: Set[AxisValue],
    openAxes: Set[Axis],
    reason: Reason,
    origin: bool,
    readings: Set[Reading],
    routingLine: bool,
    rowPos: int,
    pairPos: int,
  }

  // A carrier-to-affected link: the slot whose value leaves a sibling
  // axis without a decision, and the sibling.
  type Link = { carrier: Slot, affected: Slot }

  type Table = { cls: DocClass, rows: Set[Row], links: Set[Link],
                 dups: Set[Slot], foreign: int }

  // The registry's mandatory set per document class (charter section 12:
  // 27 rows in DC-1 and DC-2, 29 in DC-3). The sample class is the model's
  // four-slot rule pool.
  pure def mandatory(c: DocClass): Set[Slot] =
    if (c == DC3) Set(
      S01, S02a, S02b, S02c, S02d, S02e,
      S03, S04, S05, S06, S07, S08, S09, S10, S11,
      S12, S13, S14, S15, S16, S17, S18, S19, S20, S21,
      S24, S25, S22, S23)
    else if (c == Sample) Set(S01, S02a, S03, S04)
    else Set(
      S01, S02a, S02b, S02c, S02d, S02e,
      S03, S04, S05, S06, S07, S08, S09, S10, S11,
      S12, S13, S14, S15, S16, S17, S18, S19, S20, S21,
      S24, S25)

  // The closed set of each axis. A token outside its axis's set is the
  // unknown-axis-value fault.
  pure def closed(a: Axis): Set[Tok] =
    if (a == ADomain) Set(TDomainTotal, TDomainEnumerated)
    else if (a == ANodeDisposition) Set(TAccept, TEntryRefuse, TConstructRefuse)
    else if (a == ASkip) Set(TSkipForbidden, TSkipAllowed)
    else if (a == AKind) Set(TEntryKind, TConstructKind, TGateKind, TRunLevelKind)
    else if (a == ADetailCell) Set(TNamed, TEmptyDetail)
    else if (a == AUnreachable) Set(TNone, TRemoved, TMarked)
    else if (a == AOrder) Set(TTotal, TPartial)
    else if (a == ASelector) Set(TDeterministic, TCheckOrder)
    else if (a == APins) Set(TPinsTool, TPinsProducer)
    else Set(TOnce, TPerSection)

  // An axis is single-valued unless its evidence settles several values:
  // the disposition, kind and pins families record a set (the one-value
  // rule; charter section 2).
  pure def singleValued(a: Axis): bool =
    not(a == ANodeDisposition or a == AKind or a == APins)

  pure def membersOf(r: Row, a: Axis): Set[AxisValue] =
    r.members.filter(m => m.axis == a)

  // Clause 1: the status is in the closed set.
  pure def statusOK(r: Row): bool =
    or { r.status == Filled, r.status == Open, r.status == Na }

  // Clause 2: only an OPEN row may carry an empty value cell.
  pure def emptyOK(r: Row): bool =
    not(r.members.size() == 0) or r.status == Open

  // Clause 3: every settled axis carries a token, unless it is open.
  pure def axesCovered(r: Row): bool =
    r.axes.forall(a => r.openAxes.contains(a) or membersOf(r, a).size() > 0)

  // Clause 4: a member names an axis the row declares.
  pure def axisDeclared(r: Row): bool =
    r.members.forall(m => r.axes.contains(m.axis))

  // Clause 5: the open axis takes no value token.
  pure def openAxisEmpty(r: Row): bool =
    r.members.forall(m => not(r.openAxes.contains(m.axis)))

  // Clause 6: every token is in its axis's closed set.
  pure def closedValues(r: Row): bool =
    r.members.forall(m => closed(m.axis).contains(m.tok))

  // Clause 7: a single-valued axis carries at most one token.
  pure def oneValue(r: Row): bool =
    r.axes.forall(a => or { not(singleValued(a)), membersOf(r, a).size() <= 1 })

  // Clause 8: an N/A row's reason names a structural absence.
  pure def naReasonOK(r: Row): bool =
    not(r.status == Na) or (r.reason == AbsentSubject or r.reason == OutOfClass)

  // Clause 9: an OPEN row carries both labelled lines.
  pure def openLinesOK(r: Row): bool =
    not(r.status == Open) or (r.readings.size() > 0 and r.routingLine)

  // Clause 10: a readings line names exactly two readings per axis.
  pure def readingsTwo(r: Row): bool =
    r.readings.forall(x => x.candidates == 2)

  // Clause 11: the readings line names every open axis, and no other.
  pure def readingsAxesOK(r: Row): bool =
    not(r.status == Open) or
      r.readings.filter(x => x.target == r.slot).map(x => x.axis) == r.openAxes

  // Clause 12: the evidence cell leads with an origin token.
  pure def originOK(r: Row): bool =
    r.origin

  pure def rowOK(r: Row): bool = and {
    statusOK(r),
    emptyOK(r),
    axesCovered(r),
    axisDeclared(r),
    openAxisEmpty(r),
    closedValues(r),
    oneValue(r),
    naReasonOK(r),
    openLinesOK(r),
    readingsTwo(r),
    readingsAxesOK(r),
    originOK(r),
  }

  // The same clauses, stated as a rejection list. The exactness invariant
  // compares the two encodings, so a clause missing from either fails.
  pure def rowViolates(r: Row): bool = or {
    not(statusOK(r)),
    not(emptyOK(r)),
    not(axesCovered(r)),
    not(axisDeclared(r)),
    not(openAxisEmpty(r)),
    not(closedValues(r)),
    not(oneValue(r)),
    not(naReasonOK(r)),
    not(openLinesOK(r)),
    not(readingsTwo(r)),
    not(readingsAxesOK(r)),
    not(originOK(r)),
  }

  pure def missingSlots(t: Table): Set[Slot] =
    mandatory(t.cls).filter(sl => not(t.rows.exists(r => r.slot == sl)))

  // The slots a table carries more than one row for. A duplicate slot is an
  // SC0 fault, modelled by the slot set the second row names.
  pure def duplicateSlots(t: Table): Set[Slot] = t.dups

  // The count of fill rows whose slot identifier is outside the registry.
  pure def foreignCount(t: Table): int = t.foreign

  // The checker's SC0 fault set: one named row fault per violating slot,
  // one fault per missing mandatory slot, one per duplicated slot and one
  // per non-registry row.
  pure def faultSlots(t: Table): Set[Slot] =
    t.rows.filter(r => not(rowOK(r))).map(r => r.slot)
      .union(missingSlots(t)).union(duplicateSlots(t))

  pure def clauseViolationSlots(t: Table): Set[Slot] =
    t.rows.filter(r => rowViolates(r)).map(r => r.slot)
      .union(missingSlots(t)).union(duplicateSlots(t))

  // SC0 conformance: the mandatory set is covered, every row passes every
  // clause, no slot carries a second row and no row sits outside the registry.
  pure def sc0Conformant(t: Table): bool = and {
    missingSlots(t).size() == 0,
    duplicateSlots(t).size() == 0,
    foreignCount(t) == 0,
    t.rows.forall(r => rowOK(r)),
  }

  // The readings agreement rule: an affected slot's readings line states
  // the readings its carrier's line names for that slot.
  pure def readingsFor(t: Table, sl: Slot, target: Slot): Set[Reading] =
    t.rows.filter(r => r.slot == sl).fold(
      Set(),
      (acc, r) => acc.union(r.readings.filter(x => x.target == target)))

  pure def linkAgrees(t: Table, l: Link): bool =
    readingsFor(t, l.carrier, l.affected) == readingsFor(t, l.affected, l.affected)

  pure def disagreeingLinks(t: Table): Set[Link] =
    t.links.filter(l => not(linkAgrees(t, l)))

  // The multi-OPEN pair order: the labelled line pairs follow the table in
  // the OPEN rows' table order.
  pure def openRows(t: Table): Set[Row] =
    t.rows.filter(r => r.status == Open)

  pure def pairOrderOK(t: Table): bool =
    openRows(t).forall(a => openRows(t).forall(b =>
      implies(
        not(a == b),
        (a.rowPos < b.rowPos) == (a.pairPos < b.pairPos))))

  pure def pairNumbersOK(t: Table): bool =
    openRows(t).forall(a => openRows(t).forall(b =>
      implies(not(a == b), not(a.pairPos == b.pairPos))))

  // ---- The pool ------------------------------------------------------

  pure def filledRow(sl: Slot): Row = {
    slot: sl,
    axes: Set(ADomain, ANodeDisposition, ASkip),
    status: Filled,
    members: Set(
      { axis: ADomain, tok: TDomainTotal },
      { axis: ANodeDisposition, tok: TAccept },
      { axis: ASkip, tok: TSkipForbidden }),
    openAxes: Set(),
    reason: NoReason,
    origin: true,
    readings: Set(),
    routingLine: true,
    rowPos: 0,
    pairPos: 0,
  }

  pure def openRow(sl: Slot): Row = {
    slot: sl,
    axes: Set(ADomain, ASkip),
    status: Open,
    members: Set({ axis: ADomain, tok: TDomainTotal }),
    openAxes: Set(ASkip),
    reason: NoReason,
    origin: true,
    readings: Set({ axis: ASkip, candidates: 2, target: sl }),
    routingLine: true,
    rowPos: 0,
    pairPos: 0,
  }

  pure def filledTable(c: DocClass): Table = {
    cls: c,
    rows: mandatory(c).map(sl => filledRow(sl)),
    links: Set(),
    dups: Set(),
    foreign: 0,
  }

  // The two input-boundary faults: a second row for one slot and a row whose
  // slot identifier is outside the registry.
  pure def duplicateTable: Table =
    filledTable(Sample).with("dups", Set(S01))

  pure def foreignTable: Table =
    filledTable(Sample).with("foreign", 1)

  // The SC0 fault shapes. Each mutant is one row of an otherwise
  // conformant table.
  type Defect =
    DStatus | DEmpty | DOpenToken | DUnknownToken | DOneValue |
    DOpenLines | DNaReason | DNaAbsence | DOrigin |
    DReadingsCount | DReadingsAxes | DMissing | DDuplicate | DForeign

  pure def mutantRow(sl: Slot, d: Defect): Row =
    if (d == DStatus) filledRow(sl).with("status", BadStatus)
    else if (d == DEmpty) filledRow(sl).with("members", Set())
    else if (d == DOpenToken) openRow(sl)
      .with("members", Set(
        { axis: ADomain, tok: TDomainTotal },
        { axis: ASkip, tok: TSkipForbidden }))
    else if (d == DUnknownToken) filledRow(sl)
      .with("members", Set(
        { axis: ADomain, tok: TRemoved },
        { axis: ANodeDisposition, tok: TAccept },
        { axis: ASkip, tok: TSkipForbidden }))
    else if (d == DOneValue) filledRow(sl)
      .with("members", Set(
        { axis: ADomain, tok: TDomainTotal },
        { axis: ADomain, tok: TDomainEnumerated },
        { axis: ANodeDisposition, tok: TAccept },
        { axis: ASkip, tok: TSkipForbidden }))
    else if (d == DOpenLines) openRow(sl).with("routingLine", false)
    else if (d == DNaReason) filledRow(sl)
      .with("status", Na).with("reason", NoReason)
    else if (d == DNaAbsence) filledRow(sl)
      .with("status", Na).with("reason", UnknownReason)
    else if (d == DOrigin) filledRow(sl).with("origin", false)
    else if (d == DReadingsCount) openRow(sl)
      .with("readings", Set({ axis: ASkip, candidates: 1, target: sl }))
    else if (d == DReadingsAxes) openRow(sl)
      .with("axes", Set(ADomain, ASkip, AOrder))
      .with("openAxes", Set(ASkip, AOrder))
    else filledRow(sl)

  pure def defectTable(c: DocClass, sl: Slot, d: Defect): Table = {
    cls: c,
    rows: mandatory(c)
      .filter(s0 => not(d == DMissing and s0 == sl))
      .map(s0 => if (s0 == sl) mutantRow(s0, d) else filledRow(s0)),
    links: Set(),
    dups: if (d == DDuplicate) Set(sl) else Set(),
    foreign: if (d == DForeign) 1 else 0,
  }

  pure def openAt(sl: Slot, rp: int, pp: int): Row =
    openRow(sl).with("rowPos", rp).with("pairPos", pp)

  // Two OPEN rows whose pair positions either follow the table order or
  // invert it.
  pure def pairTable(inOrder: bool): Table = {
    cls: Sample,
    links: Set(),
    dups: Set(),
    foreign: 0,
    rows: mandatory(Sample).map(sl =>
      if (sl == S03) openAt(S03, 1, if (inOrder) 1 else 2)
      else if (sl == S04) openAt(S04, 2, if (inOrder) 2 else 1)
      else filledRow(sl)),
  }

  pure def carrierRow(sl: Slot, target: Slot, cands: int): Row =
    openRow(sl)
      .with("openAxes", Set(ASkip))
      .with("rowPos", 1)
      .with("pairPos", 1)
      .with("readings", Set(
        { axis: ASkip, candidates: 2, target: sl },
        { axis: ASkip, candidates: cands, target: target }))

  pure def affectedRow(sl: Slot, target: Slot, a: Axis, cands: int): Row =
    openRow(sl)
      .with("axes", Set(ADomain, a))
      .with("openAxes", Set(a))
      .with("rowPos", 2)
      .with("pairPos", 2)
      .with("readings", Set({ axis: a, candidates: cands, target: target }))

  pure def agreeTable(agrees: bool): Table = {
    cls: Sample,
    links: Set({ carrier: S01, affected: S02a }),
    dups: Set(),
    foreign: 0,
    rows: mandatory(Sample).map(sl =>
      if (sl == S01) carrierRow(S01, S02a, 2)
      else if (sl == S02a) affectedRow(S02a, S02a, if (agrees) ASkip else ARank, 2)
      else filledRow(sl)),
  }

  // A two-valued axis from the pins family: the evidence settles both
  // values, so the one-value rule does not apply (charter section 2).
  pure def pinsRow(sl: Slot): Row = {
    slot: sl,
    axes: Set(ADomain, APins),
    status: Filled,
    members: Set(
      { axis: ADomain, tok: TDomainTotal },
      { axis: APins, tok: TPinsTool },
      { axis: APins, tok: TPinsProducer }),
    openAxes: Set(),
    reason: NoReason,
    origin: true,
    readings: Set(),
    routingLine: true,
    rowPos: 0,
    pairPos: 0,
  }

  pure def pinsTable: Table = {
    cls: Sample,
    links: Set(),
    dups: Set(),
    foreign: 0,
    rows: mandatory(Sample).map(sl =>
      if (sl == S02a) pinsRow(S02a) else filledRow(sl)),
  }

  pure def Tables: Set[Table] = Set(
    filledTable(Sample),
    defectTable(Sample, S01, DStatus),
    defectTable(Sample, S03, DOpenToken),
    defectTable(Sample, S04, DMissing),
    pairTable(false),
    agreeTable(false),
    duplicateTable,
    foreignTable,
  )

  // ---- The checker run ----------------------------------------------

  // The six pool tables the invariants quantify over. The run cells cover
  // the remaining SC0 shapes through the pure fault function, so the
  // symbolic state stays small and the fault rules stay fully witnessed.
  pure def poolAt(i: int): Table =
    if (i == 0) filledTable(Sample)
    else if (i == 1) defectTable(Sample, S01, DStatus)
    else if (i == 2) defectTable(Sample, S03, DOpenToken)
    else if (i == 3) defectTable(Sample, S04, DMissing)
    else if (i == 4) pairTable(false)
    else if (i == 5) agreeTable(false)
    else if (i == 6) duplicateTable
    else foreignTable

  type Phase = Unchecked | Checked

  type S = {
    idx: int,
    faults: Set[Slot],
    foreignFaults: int,
    consistency: Set[Link],
    pairsOK: bool,
    phase: Phase,
  }

  pure def mkS(i: int): S = {
    idx: i,
    faults: Set(),
    foreignFaults: 0,
    consistency: Set(),
    pairsOK: pairOrderOK(poolAt(i)),
    phase: Unchecked,
  }

  pure def checkedAfter(s: S): S = s
    .with("faults", faultSlots(poolAt(s.idx)))
    .with("foreignFaults", poolAt(s.idx).foreign)
    .with("consistency", disagreeingLinks(poolAt(s.idx)))
    .with("pairsOK", pairOrderOK(poolAt(s.idx)))
    .with("phase", Checked)

  var s: S

  action init = all {
    nondet i = 0.to(7).oneOf()
    s' = mkS(i),
  }

  action check = all {
    s' = checkedAfter(s),
  }

  action loadIdx(i: int): bool = all {
    s' = mkS(i),
  }

  action loadAny = all {
    nondet i = 0.to(7).oneOf()
    all { s' = mkS(i) },
  }

  action idle = all { s' = s }

  action step = any { check, loadAny, loadIdx(0), idle }

  // I-SC0-EXACT: the reported fault set is the SC0 fault set. The two
  // encodings of the clause list must agree on the checked table.
  val i_sc0_exact = and {
    s.phase == Checked implies s.faults == faultSlots(poolAt(s.idx)),
    s.phase == Checked implies s.faults == clauseViolationSlots(poolAt(s.idx)),
    s.phase == Checked implies s.foreignFaults == poolAt(s.idx).foreign,
  }

  // I-CLEAN-IFF: a clean SC0 report holds exactly when the table is
  // conformant. A fault names a slot with no passing row, or a duplicated
  // slot whose rows all pass and therefore carry the second-row fault.
  val i_clean_iff_conformant = and {
    s.phase == Checked implies
      (((s.faults.size() == 0 and s.foreignFaults == 0)) ==
        sc0Conformant(poolAt(s.idx))),
    s.phase == Checked implies s.faults.forall(sl =>
      not(poolAt(s.idx).rows.exists(r => r.slot == sl and rowOK(r))) or
      poolAt(s.idx).dups.contains(sl)),
  }

  // I-READINGS-AGREE: the consistency report is empty exactly when every
  // declared link agrees.
  val i_readings_agree = and {
    s.phase == Checked implies
      ((s.consistency.size() == 0) ==
        poolAt(s.idx).links.forall(l => linkAgrees(poolAt(s.idx), l))),
    s.phase == Checked implies s.consistency == disagreeingLinks(poolAt(s.idx)),
  }

  // I-PAIR-ORDER: the pair order verdict matches the multi-OPEN rule, and
  // a clean verdict implies distinct pair positions that follow table
  // order.
  val i_pair_order = and {
    s.phase == Checked implies (s.pairsOK == pairOrderOK(poolAt(s.idx))),
    s.pairsOK implies and {
      pairOrderOK(poolAt(s.idx)),
      pairNumbersOK(poolAt(s.idx)),
    },
  }

  // I-REGISTRY: the mandatory sets carry the charter's counts (27, 27, 29)
  // and the sample class carries four. The registry contents are data; the
  // counts are the charter's count bindings.
  val i_registry = and {
    mandatory(DC1).size() == 27,
    mandatory(DC2).size() == 27,
    mandatory(DC3).size() == 29,
    mandatory(Sample).size() == 4,
    poolAt(s.idx).cls.in(Set(DC1, DC2, DC3, Sample)),
  }

  // I-POOL: the pool keeps a representative per invariant surface: a
  // conformant table, three SC0 fault shapes, one pair-order fault and one
  // agreement fault. Each shape is asserted, so a pool removal narrows the
  // model loudly.
  val i_pool = and {
    s.idx.in(0.to(7)),
    poolAt(s.idx).rows.forall(r => r.slot.in(mandatory(poolAt(s.idx).cls))),
    sc0Conformant(poolAt(0)),
    faultSlots(poolAt(1)) == Set(S01),
    faultSlots(poolAt(2)) == Set(S03),
    faultSlots(poolAt(3)) == Set(S04),
    not(pairOrderOK(poolAt(4))),
    disagreeingLinks(poolAt(5)) == Set({ carrier: S01, affected: S02a }),
    duplicateSlots(poolAt(6)) == Set(S01),
    foreignCount(poolAt(7)) == 1,
  }

  // ---- Run cells (non-vacuity witnesses) -----------------------------

  run r_conformant_pool = init
    .then(loadIdx(0))
    .then(check)
    .expect(and { s.faults.size() == 0, s.phase == Checked })

  run r_conformant_dc1 = init
    .then(check)
    .expect(and {
      faultSlots(filledTable(DC1)).size() == 0,
      sc0Conformant(filledTable(DC1)),
    })

  run r_conformant_dc3 = init
    .then(check)
    .expect(and {
      faultSlots(filledTable(DC3)).size() == 0,
      mandatory(DC3).size() == 29,
    })

  run r_missing_row = init
    .then(loadIdx(3))
    .then(check)
    .expect(s.faults == Set(S04))

  run r_bad_status = init
    .then(loadIdx(1))
    .then(check)
    .expect(s.faults == Set(S01))

  run r_open_token = init
    .then(loadIdx(2))
    .then(check)
    .expect(s.faults == Set(S03))

  run r_empty_value = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S02a, DEmpty)) == Set(S02a))

  run r_unknown_token = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S04, DUnknownToken)) == Set(S04))

  run r_one_value = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S01, DOneValue)) == Set(S01))

  run r_open_lines = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S02a, DOpenLines)) == Set(S02a))

  run r_na_reason = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S03, DNaReason)) == Set(S03))

  run r_na_absence = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S04, DNaAbsence)) == Set(S04))

  run r_origin = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S01, DOrigin)) == Set(S01))

  run r_readings_count = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S02a, DReadingsCount)) == Set(S02a))

  run r_readings_axes = init
    .then(check)
    .expect(faultSlots(defectTable(Sample, S03, DReadingsAxes)) == Set(S03))

  run r_pair_order_ok = init
    .then(check)
    .expect(and {
      pairOrderOK(pairTable(true)),
      faultSlots(pairTable(true)).size() == 0,
    })

  run r_pair_order_bad = init
    .then(loadIdx(4))
    .then(check)
    .expect(and { not(s.pairsOK), not(pairOrderOK(poolAt(s.idx))) })

  run r_link_agrees = init
    .then(check)
    .expect(disagreeingLinks(agreeTable(true)).size() == 0)

  run r_link_disagrees = init
    .then(loadIdx(5))
    .then(check)
    .expect(s.consistency == Set({ carrier: S01, affected: S02a }))

  // A disagreeing link is a consistency finding, not an SC0 fault.
  run r_disagreement_is_not_sc0 = init
    .then(loadIdx(5))
    .then(check)
    .expect(and { s.faults.size() == 0, s.consistency.size() > 0 })

  // A two-valued pins axis is one fill with two tokens, not a fault.
  run r_multi_valued_ok = init
    .then(check)
    .expect(faultSlots(pinsTable).size() == 0)

  // The pool census: each representative keeps the shape i_pool asserts.
  run r_pool_census = init
    .then(check)
    .expect(and {
      sc0Conformant(poolAt(0)),
      faultSlots(poolAt(1)) == Set(S01),
      faultSlots(poolAt(2)) == Set(S03),
      faultSlots(poolAt(3)) == Set(S04),
      not(pairOrderOK(poolAt(4))),
      disagreeingLinks(poolAt(5)).size() == 1,
      duplicateSlots(poolAt(6)) == Set(S01),
      foreignCount(poolAt(7)) == 1,
    })

  // The duplicate-row fault: a second row for one slot is one SC0 fault on
  // that slot, and the table is not conformant.
  run r_duplicate_row = init
    .then(check)
    .expect(and {
      faultSlots(defectTable(Sample, S01, DDuplicate)) == Set(S01),
      duplicateSlots(defectTable(Sample, S01, DDuplicate)) == Set(S01),
      not(sc0Conformant(defectTable(Sample, S01, DDuplicate))),
    })

  // The non-registry-row fault: a row outside the registry is one SC0 fault
  // that names no registry slot, so the registry fault set stays empty.
  run r_foreign_row = init
    .then(check)
    .expect(and {
      foreignCount(defectTable(Sample, S01, DForeign)) == 1,
      faultSlots(defectTable(Sample, S01, DForeign)).size() == 0,
      not(sc0Conformant(defectTable(Sample, S01, DForeign))),
    })

  // The two SC0 encodings agree on a faulty table and a conformant one.
  run r_sc0_two_encodings = init
    .then(check)
    .expect(and {
      faultSlots(defectTable(Sample, S01, DUnknownToken)) ==
        clauseViolationSlots(defectTable(Sample, S01, DUnknownToken)),
      faultSlots(defectTable(Sample, S02a, DEmpty)) ==
        clauseViolationSlots(defectTable(Sample, S02a, DEmpty)),
      faultSlots(pairTable(true)) == clauseViolationSlots(pairTable(true)),
    })
}
