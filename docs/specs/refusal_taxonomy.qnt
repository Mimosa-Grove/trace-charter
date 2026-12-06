// Trace Charter checker Q2: the refusal taxonomy model.
//
// This module pins the checker's kind set (nine fault kinds, one witness
// kind, four refusal kinds), the eight check classes and their one-to-one
// fault kinds, the stage order and the kind rank function, the exit codes,
// and the refused-run report rule.
//
// The state machine is the checker's terminal report: a run collects its
// triggered refusals and its findings, selects the first-ranked refusal,
// and prints one refusal line alone. A run with findings and no refusal
// prints its findings and exits zero.
//
// Contract anchors: the eight classes (charter section 4), the refusal
// table and the stage order (charter section 6.2 and 6.3), D10, D14, and
// the class table's finding-kind column. The prose anchor is
// 01-contract.md C-2.
//
// AGPL-3.0-or-later.

module gotRefusalTaxonomy {

  // The nine fault kinds: one per class, plus the review lock's own kind.
  type FaultKind =
    KSlot | KConsistency | KTerm | KRuling |
    KClaim | KReference | KPair | KCriterion | KReviewLock

  // The witness kind never gates.
  type WitnessKind = WAttest | WNone

  // The four refusal kinds.
  type RefusalKind = REntry | RGate | RConstruct | RRunLevel

  // The run's stages, in their total order.
  type Stage = SEntry | SPreParseGate | SConstruct | SPostParseGate | SRunLevel

  // The eight check classes.
  type CheckClass = CSC0 | CSC1 | CC1 | CC2 | CC3 | CC4 | CC5 | CC6

  // The SC0 fault shapes. SC0 emits the slot kind for every one of them.
  // The duplicate-row and non-registry-row shapes joined the list with the
  // fill-round amendment.
  type SlotFaultShape = SFMissingRow | SFBadRow | SFDuplicateRow | SFNonRegistryRow

  pure def slotFaultShapes: Set[SlotFaultShape] =
    Set(SFMissingRow, SFBadRow, SFDuplicateRow, SFNonRegistryRow)

  pure def slotFaultKind(f: SlotFaultShape): FaultKind = KSlot

  // The property each class asserts.
  type Property =
    PropSlotCompleteness | PropSlotConsistency | PropTermRegistry |
    PropRulingPropagation | PropClaimBinding | PropReferenceIntegrity |
    PropConsistencyPair | PropCriterionShape

  // The run verdicts: not run, refused, or completed.
  type Outcome = NoOutcome | RefusedRun | CompletedRun

  pure def faultKinds: Set[FaultKind] =
    Set(KSlot, KConsistency, KTerm, KRuling, KClaim, KReference, KPair, KCriterion, KReviewLock)

  pure def witnessKinds: Set[WitnessKind] = Set(WAttest)

  pure def refusalKinds: Set[RefusalKind] =
    Set(REntry, RGate, RConstruct, RRunLevel)

  pure def classes: Set[CheckClass] =
    Set(CSC0, CSC1, CC1, CC2, CC3, CC4, CC5, CC6)

  // The class table's finding-kind column: one kind per class.
  pure def faultKindOf(c: CheckClass): FaultKind =
    if (c == CSC0) KSlot
    else if (c == CSC1) KConsistency
    else if (c == CC1) KTerm
    else if (c == CC2) KRuling
    else if (c == CC3) KClaim
    else if (c == CC4) KReference
    else if (c == CC5) KPair
    else KCriterion

  // The property each class asserts (charter section 4).
  pure def propertyOf(c: CheckClass): Property =
    if (c == CSC0) PropSlotCompleteness
    else if (c == CSC1) PropSlotConsistency
    else if (c == CC1) PropTermRegistry
    else if (c == CC2) PropRulingPropagation
    else if (c == CC3) PropClaimBinding
    else if (c == CC4) PropReferenceIntegrity
    else if (c == CC5) PropConsistencyPair
    else PropCriterionShape

  // The stage rank: the run's stage order.
  pure def stageRank(st: Stage): int =
    if (st == SEntry) 0
    else if (st == SPreParseGate) 1
    else if (st == SConstruct) 2
    else if (st == SPostParseGate) 3
    else 4

  // The stages each refusal kind can be reported from. The gate kind has
  // two stages: the grammar pin and record schema check at the pre-parse
  // gate, and the corpus pins and frozen record check at the post-parse
  // gate.
  pure def stagesOf(k: RefusalKind): Set[Stage] =
    if (k == REntry) Set(SEntry)
    else if (k == RGate) Set(SPreParseGate, SPostParseGate)
    else if (k == RConstruct) Set(SConstruct)
    else Set(SRunLevel)

  // A kind's rank is the order of its earliest stage.
  pure def earliestStage(k: RefusalKind): Stage =
    if (k == REntry) SEntry
    else if (k == RGate) SPreParseGate
    else if (k == RConstruct) SConstruct
    else SRunLevel

  pure def kindRank(k: RefusalKind): int = stageRank(earliestStage(k))

  // The exit codes: a refused run exits one, two or three by kind; a
  // finding-only run exits zero.
  pure def exitOfKind(k: RefusalKind): int =
    if (k == REntry) 2
    else if (k == RGate) 2
    else if (k == RConstruct) 1
    else 3

  pure def exitOfFindings: int = 0

  // The first-ranked triggered refusal. The fold is order-independent
  // because the rank is a total order; an empty set is guarded by the
  // caller.
  pure def firstRanked(ks: Set[RefusalKind]): RefusalKind =
    ks.fold(RRunLevel, (acc, k) => if (kindRank(k) < kindRank(acc)) k else acc)

  // The report model: every finding kind the run raised, the refusals it
  // triggered, and the lines it printed.
  type Report = {
    triggered: Set[RefusalKind],
    findings: Set[FaultKind],
    witnesses: Set[WitnessKind],
    reported: RefusalKind,
    printedFaults: Set[FaultKind],
    printedWitnesses: Set[WitnessKind],
    printedRefusal: bool,
    outcome: Outcome,
    exit: int,
    lastVerb: int,
  }

  // lastVerb: 0 = no verb yet, 1 = the class run, 2 = the frozen verb.
  pure def mkReport(
    triggered: Set[RefusalKind],
    findings: Set[FaultKind],
    ws: Set[WitnessKind]
  ): Report = {
    triggered: triggered,
    findings: findings,
    witnesses: ws,
    reported: REntry,
    printedFaults: Set(),
    printedWitnesses: Set(),
    printedRefusal: false,
    outcome: NoOutcome,
    exit: 0,
    lastVerb: 0,
  }

  // A refused run reports its refusal line alone; the findings a refusal
  // preempts do not print.
  pure def reportRefusal(r: Report): Report =
    r
      .with("reported", firstRanked(r.triggered))
      .with("printedFaults", Set())
      .with("printedWitnesses", Set())
      .with("printedRefusal", true)
      .with("outcome", RefusedRun)
      .with("exit", if (r.triggered.size() == 0) 0 else exitOfKind(firstRanked(r.triggered)))

  // A completed run prints its findings and witness lines and exits zero.
  pure def reportFindings(r: Report): Report =
    r
      .with("printedFaults", r.findings)
      .with("printedWitnesses", r.witnesses)
      .with("printedRefusal", false)
      .with("outcome", CompletedRun)
      .with("exit", exitOfFindings)

  pure def afterVerb(r: Report): Report =
    if (r.triggered.size() > 0) reportRefusal(r) else reportFindings(r)

  pure def classRun(r: Report): Report =
    (afterVerb(r)).with("lastVerb", 1)

  pure def frozenRun(r: Report): Report =
    (afterVerb(r)).with("lastVerb", 2)

  var rep: Report

  action init = all {
    nondet ks = Set(
      Set(), Set(REntry), Set(RGate), Set(RConstruct), Set(RRunLevel),
      Set(REntry, RConstruct), Set(RGate, RConstruct), Set(RConstruct, RRunLevel),
      Set(RGate, RRunLevel), Set(REntry, RGate)).oneOf()
    all {
      nondet fs = Set(
        Set(), Set(KSlot), Set(KClaim), Set(KSlot, KClaim), Set(KReviewLock),
        Set(KTerm, KRuling)).oneOf()
      rep' = mkReport(ks, fs, Set())
    },
  }

  action classRunAction = all { rep' = classRun(rep) }

  action frozenAction = all { rep' = frozenRun(rep) }

  action idle = all { rep' = rep }

  action step = any { classRunAction, frozenAction, idle }

  // I-CLOSURE: the kind set is exactly nine fault, one witness and four
  // refusal kinds, and the two fault-bearing sets do not overlap.
  val i_closure = and {
    faultKinds.size() == 9,
    witnessKinds.size() == 1,
    refusalKinds.size() == 4,
    classes.size() == 8,
    rep.printedFaults.forall(k => k.in(faultKinds)),
  }
  // I-CLASS-KIND: the eight classes carry one fault kind each, the map is
  // injective, and the review-lock kind sits outside the eight classes
  // (D14).
  val i_class_kind = and {
    rep.findings.forall(k =>
      k.in(classes.map(c => faultKindOf(c)).union(Set(KReviewLock)))),
    classes.forall(c => faultKindOf(c).in(faultKinds)),
    classes.forall(c1 => classes.forall(c2 =>
      implies(faultKindOf(c1) == faultKindOf(c2), c1 == c2))),
    not(KReviewLock.in(classes.map(c => faultKindOf(c)))),
  }

  // I-CLASS-PROPERTY: each class carries one property, and the map is
  // injective over the eight classes.
  val i_class_property = and {
    rep.findings.forall(k => k == KReviewLock or
      classes.exists(c => faultKindOf(c) == k)),
    classes.forall(c => propertyOf(c).in(Set(
      PropSlotCompleteness, PropSlotConsistency, PropTermRegistry,
      PropRulingPropagation, PropClaimBinding, PropReferenceIntegrity,
      PropConsistencyPair, PropCriterionShape))),
    classes.forall(c1 => classes.forall(c2 =>
      implies(propertyOf(c1) == propertyOf(c2), c1 == c2))),
  }

  // I-SLOT-SHAPES: the four SC0 fault shapes all report the slot kind, SC0
  // maps to the slot kind, and any reported slot fault is a shape's kind.
  val i_slot_shapes = and {
    slotFaultShapes.size() == 4,
    slotFaultShapes.forall(f => slotFaultKind(f) == KSlot),
    faultKindOf(CSC0) == KSlot,
    rep.findings.forall(k =>
      k == KSlot implies slotFaultShapes.exists(f => slotFaultKind(f) == k)),
  }

  // I-RANK: a kind's rank is its earliest stage's rank, and the kind ranks
  // follow the stage order entry, gate, construct, run-level.
  val i_rank = and {
    rep.exit >= 0,
    refusalKinds.forall(k => kindRank(k) == stageRank(earliestStage(k))),
    refusalKinds.forall(k => stagesOf(k).forall(st =>
      stageRank(earliestStage(k)) <= stageRank(st))),
    kindRank(REntry) < kindRank(RGate),
    kindRank(RGate) < kindRank(RConstruct),
    kindRank(RConstruct) < kindRank(RRunLevel),
  }

  // I-STAGE-ORDER: the five stages are totally ordered and every refusal
  // kind's stage lies in the order.
  val i_stage_order = and {
    rep.exit >= 0,
    stageRank(SEntry) < stageRank(SPreParseGate),
    stageRank(SPreParseGate) < stageRank(SConstruct),
    stageRank(SConstruct) < stageRank(SPostParseGate),
    stageRank(SPostParseGate) < stageRank(SRunLevel),
    refusalKinds.forall(k => stagesOf(k).forall(st => st.in(Set(
      SEntry, SPreParseGate, SConstruct, SPostParseGate, SRunLevel)))),
  }

  // I-EXIT: the exit codes follow D10: findings zero, construct one,
  // entry and gate two, run-level three.
  val i_exit = and {
    exitOfFindings == 0,
    exitOfKind(REntry) == 2,
    exitOfKind(RGate) == 2,
    exitOfKind(RConstruct) == 1,
    exitOfKind(RRunLevel) == 3,
    rep.outcome == CompletedRun implies rep.exit == exitOfFindings,
    rep.outcome == RefusedRun implies rep.exit == exitOfKind(rep.reported),
  }

  // I-ONE-REFUSAL: the first-ranked triggered refusal is reported, one
  // line only, and an entry refusal preempts every other kind.
  val i_one_refusal = and {
    rep.outcome == RefusedRun implies rep.triggered.size() > 0,
    rep.outcome == RefusedRun implies rep.reported.in(rep.triggered),
    rep.outcome == RefusedRun implies rep.triggered.forall(k =>
      kindRank(rep.reported) <= kindRank(k)),
    rep.triggered.contains(REntry) implies rep.reported == REntry,
  }

  // I-REFUSED-ALONE: a refused run prints its refusal line alone. The
  // findings a refusal preempts do not print.
  val i_refused_alone = and {
    rep.outcome == RefusedRun implies rep.printedFaults.size() == 0,
    rep.outcome == RefusedRun implies rep.printedWitnesses.size() == 0,
    rep.outcome == RefusedRun implies rep.printedRefusal,
  }

  // I-COMPLETED: a completed run printed its findings and witness lines
  // and no refusal line.
  val i_completed = and {
    rep.outcome == CompletedRun implies rep.printedFaults == rep.findings,
    rep.outcome == CompletedRun implies rep.printedWitnesses == rep.witnesses,
    rep.outcome == CompletedRun implies not(rep.printedRefusal),
  }

  // ---- Run cells (non-vacuity witnesses) -----------------------------

  run r_entry_preempts = init
    .then(all { rep' = mkReport(Set(REntry, RConstruct, RRunLevel), Set(KSlot), Set()) })
    .then(classRunAction)
    .expect(and {
      rep.reported == REntry,
      rep.exit == 2,
      rep.outcome == RefusedRun,
      rep.printedFaults.size() == 0,
    })

  run r_gate_preempts_construct = init
    .then(all { rep' = mkReport(Set(RGate, RConstruct), Set(KSlot), Set()) })
    .then(classRunAction)
    .expect(and { rep.reported == RGate, rep.exit == 2 })

  run r_construct_ranks_second = init
    .then(all { rep' = mkReport(Set(RConstruct, RRunLevel), Set(KClaim), Set()) })
    .then(classRunAction)
    .expect(and { rep.reported == RConstruct, rep.exit == 1 })

  run r_run_level = init
    .then(all { rep' = mkReport(Set(RRunLevel), Set(), Set()) })
    .then(classRunAction)
    .expect(and { rep.reported == RRunLevel, rep.exit == 3 })

  run r_findings_only = init
    .then(all { rep' = mkReport(Set(), Set(KSlot, KClaim), Set(WAttest)) })
    .then(classRunAction)
    .expect(and {
      rep.outcome == CompletedRun,
      rep.exit == 0,
      rep.printedFaults == Set(KSlot, KClaim),
      rep.printedWitnesses == Set(WAttest),
      not(rep.printedRefusal),
    })

  run r_refusal_alone = init
    .then(all { rep' = mkReport(Set(RGate), Set(KSlot, KPair), Set(WAttest)) })
    .then(classRunAction)
    .expect(and {
      rep.outcome == RefusedRun,
      rep.printedFaults.size() == 0,
      rep.printedWitnesses.size() == 0,
      rep.printedRefusal,
    })

  run r_frozen_refusal = init
    .then(all { rep' = mkReport(Set(RGate), Set(), Set()) })
    .then(frozenAction)
    .expect(and { rep.lastVerb == 2, rep.outcome == RefusedRun, rep.exit == 2 })

  run r_rank_order = init
    .then(classRunAction)
    .expect(and {
      kindRank(REntry) == 0,
      kindRank(RGate) == 1,
      kindRank(RConstruct) == 2,
      kindRank(RRunLevel) == 4,
      stageRank(SRunLevel) == 4,
    })

  // The class-to-kind map: every class carries one kind, the map is
  // injective, and the review-lock kind sits outside it.
  run r_class_kind_map = init
    .then(classRunAction)
    .expect(and {
      classes.forall(c => faultKindOf(c).in(faultKinds)),
      classes.forall(c1 => classes.forall(c2 =>
        implies(faultKindOf(c1) == faultKindOf(c2), c1 == c2))),
      not(KReviewLock.in(classes.map(c => faultKindOf(c)))),
    })

  // The class-to-property map: every class asserts one property, and the
  // map is injective over the eight classes.
  run r_class_property_map = init
    .then(classRunAction)
    .expect(and {
      classes.forall(c => propertyOf(c).in(Set(
        PropSlotCompleteness, PropSlotConsistency, PropTermRegistry,
        PropRulingPropagation, PropClaimBinding, PropReferenceIntegrity,
        PropConsistencyPair, PropCriterionShape))),
      classes.forall(c1 => classes.forall(c2 =>
        implies(propertyOf(c1) == propertyOf(c2), c1 == c2))),
    })

  // The SC0 fault shapes: the two input-boundary shapes join the slot kind.
  run r_slot_shapes = init
    .then(classRunAction)
    .expect(and {
      slotFaultShapes.size() == 4,
      slotFaultShapes.forall(f => slotFaultKind(f) == KSlot),
      faultKindOf(CSC0) == KSlot,
    })
}
