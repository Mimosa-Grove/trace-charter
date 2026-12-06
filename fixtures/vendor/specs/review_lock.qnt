// Trace Charter checker Q3: the review-lock state machine model.
//
// This module pins the lock record's four row states (absent, recorded,
// reviewed, stale), the three verbs (check, record, frozen), the
// transitions, the record's at-most-one-entry form, the two hash rules
// (the fill hash over the normalised fill, the revision hash over the raw
// revision bytes), and the frozen verb's refusal behaviour.
//
// The state machine is one fill row's lock record beside its charter.
// `entries` holds zero or one entry; the row state is derived from the
// entry against the current fill. The three verbs read or write the entry
// and set the verdict.
//
// Contract anchors: the review-lock check (charter section 5), the four
// states and the transitions (section 5.2), the three verbs (section 5.3),
// the record form and hashes (section 5.1), AC7 and AC8. The prose anchor
// is 01-contract.md C-3.
//
// AGPL-3.0-or-later.

module gotReviewLock {

  // The four row states. The record's entry stores the row's state; an
  // absent row carries no entry.
  type RowState = LAbsent | LRecorded | LReviewed | LStale

  // The fill text, as a small closed set. A whitespace run and the plain
  // text normalise to one form; the raw revisions differ.
  type Text = TEmpty | TPlain | TSpaces

  // The three verbs, plus the no-verb state.
  type Verb = VCheck | VRecord | VReview | VFrozen | VNoVerb

  // The verb verdicts.
  type Verdict = VNone | VPass | VReviewLockRefusal | VGateRefusal

  type Entry = {
    slot: int,
    fillHash: int,
    revisionHash: int,
    status: RowState,
    token: bool,
  }

  // The fill hash normalises first, then hashes once: two whitespace-
  // equivalent fills hash to one value.
  pure def normalise(t: Text): Text =
    if (t == TSpaces) TPlain else t

  pure def fillHashOf(t: Text): int =
    if (normalise(t) == TEmpty) 0 else 1

  // The revision hash is over the raw revision bytes: no normalisation.
  pure def revHashOf(t: Text): int =
    if (t == TEmpty) 0 else if (t == TPlain) 1 else 2

  pure def mkEntry(fill: Text, rev: Text, st: RowState, tok: bool): Entry = {
    slot: 1,
    fillHash: fillHashOf(fill),
    revisionHash: revHashOf(rev),
    status: st,
    token: tok,
  }

  type S = {
    currentFill: Text,
    currentRevision: Text,
    entries: Set[Entry],
    verdict: Verdict,
    exit: int,
    lastVerb: Verb,
    entryAtVerb: Set[Entry],
  }

  pure def mkS(fill: Text, rev: Text): S = {
    currentFill: fill,
    currentRevision: rev,
    entries: Set(),
    verdict: VNone,
    exit: 0,
    lastVerb: VNoVerb,
    entryAtVerb: Set(),
  }

  pure def theEntry(s: S): Entry = s.entries.fold(
    mkEntry(TEmpty, TEmpty, LAbsent, false),
    (acc, e) => e)

  pure def hasEntry(s: S): bool = s.entries.size() > 0

  // The row state: absent with no entry; stale when the recorded fill hash
  // differs from the current fill; reviewed when the entry carries a
  // token; recorded otherwise. The entry's stored status follows this
  // derivation.
  pure def rowState(s: S): RowState =
    if (not(hasEntry(s))) LAbsent
    else if (theEntry(s).fillHash != fillHashOf(s.currentFill)) LStale
    else if (theEntry(s).token) LReviewed
    else LRecorded

  // The status a current fill derives for an entry: stale when the
  // recorded hash differs, reviewed when a token is present, recorded
  // otherwise.
  pure def deriveStatus(e: Entry, t: Text): RowState =
    if (e.fillHash != fillHashOf(t)) LStale
    else if (e.token) LReviewed
    else LRecorded

  // A fill change within the charter revision. Every entry's stored status
  // is re-derived against the new fill, so a hash that returns to the
  // recorded value returns the row to its prior state.
  pure def afterChange(s: S, t: Text): S =
    s
      .with("currentFill", t)
      .with("entries", s.entries.map(e => e.with("status", deriveStatus(e, t))))
      .with("entryAtVerb", s.entries.map(e => e.with("status", deriveStatus(e, t))))
      .with("verdict", VNone)
      .with("exit", 0)
      .with("lastVerb", VNoVerb)

  // The record verb: write the changed fill as recorded. It writes the
  // current fill and the current revision and reports the change as a
  // witness line, exiting zero.
  pure def afterRecord(s: S): S =
    s
      .with("entries", Set(mkEntry(s.currentFill, s.currentRevision, LRecorded, false)))
      .with("verdict", VNone)
      .with("exit", 0)
      .with("lastVerb", VRecord)
      .with("entryAtVerb", Set(mkEntry(s.currentFill, s.currentRevision, LRecorded, false)))

  // A review names the token and writes the reviewed status.
  pure def afterReview(s: S): S =
    s
      .with("entries", Set(theEntry(s).with("status", LReviewed).with("token", true)))
      .with("verdict", VNone)
      .with("exit", 0)
      .with("lastVerb", VReview)
      .with("entryAtVerb", Set(theEntry(s).with("status", LReviewed).with("token", true)))

  // The check verb is read-only. It refuses an absent, a stale and a
  // recorded fill as a review-lock fault, and the run exits zero.
  pure def checkVerdict(s: S): Verdict =
    if (rowState(s) == LReviewed) VPass else VReviewLockRefusal

  pure def afterCheck(s: S): S =
    s
      .with("verdict", checkVerdict(s))
      .with("exit", 0)
      .with("lastVerb", VCheck)
      .with("entryAtVerb", s.entries)

  // The frozen verb is the CI form. It records nothing and fails wherever
  // the record would change: it refuses an absent and a stale fill as a
  // gate refusal and exits two.
  pure def frozenVerdict(s: S): Verdict =
    if (rowState(s) == LAbsent or rowState(s) == LStale) VGateRefusal else VPass

  pure def afterFrozen(s: S): S =
    s
      .with("verdict", frozenVerdict(s))
      .with("exit", if (frozenVerdict(s) == VGateRefusal) 2 else 0)
      .with("lastVerb", VFrozen)
      .with("entryAtVerb", s.entries)

  var s: S

  action init = all {
    nondet f = Set(TEmpty, TPlain, TSpaces).oneOf()
    all {
      nondet r = Set(TEmpty, TPlain, TSpaces).oneOf()
      s' = mkS(f, r)
    },
  }

  action change(t: Text): bool = all { s' = afterChange(s, t) }

  action changeAny = all {
    nondet t = Set(TEmpty, TPlain, TSpaces).oneOf()
    all { s' = afterChange(s, t) },
  }

  action record = all { s' = afterRecord(s) }

  action review = all {
    rowState(s) == LRecorded,
    s' = afterReview(s),
  }

  action check = all { s' = afterCheck(s) }

  action frozen = all { s' = afterFrozen(s) }

  action idle = all { s' = s }

  action load(f: Text, r: Text): bool = all { s' = mkS(f, r) }

  action step = any {
    changeAny,
    change(TPlain),
    record,
    review,
    check,
    frozen,
    load(TEmpty, TEmpty),
    idle,
  }

  // I-AT-MOST-ONE: the record carries at most one entry per fill row.
  val i_at_most_one = s.entries.size() <= 1

  // I-STATUS-DERIVED: the entry's stored status is the row state the
  // current fill derives.
  val i_status_derived = s.entries.forall(e => e.status == rowState(s))

  // I-NO-REVIEWED-WITHOUT-TOKEN: a reviewed fill carries its review token.
  val i_no_reviewed_without_token = s.entries.forall(e =>
    implies(e.status == LReviewed, e.token))

  // I-TOKEN-LAWS: only a reviewed fill carries a token and a recorded fill
  // never does. A stale entry may keep the token it carried, because the
  // token records who reviewed the fill, not the row's current state.
  val i_token_laws = and {
    s.entries.forall(e => implies(e.status == LReviewed, e.token)),
    s.entries.forall(e => implies(e.status == LRecorded, not(e.token))),
  }

  // I-NO-REVIEWED-STALE: a reviewed fill never carries a stale hash. A
  // recorded fill's hash is current; a stale entry's hash differs.
  val i_no_reviewed_stale = and {
    s.entries.forall(e => implies(
      e.status == LReviewed, e.fillHash == fillHashOf(s.currentFill))),
    s.entries.forall(e => implies(
      e.status == LStale, not(e.fillHash == fillHashOf(s.currentFill)))),
    s.entries.forall(e => implies(
      e.status == LRecorded, e.fillHash == fillHashOf(s.currentFill))),
  }

  // I-REVISION-RAW: a current entry's revision hash is the hash of the
  // raw revision the record pins; the hash is not normalised, so a
  // whitespace-only fill change leaves the revision hash in place.
  val i_revision_raw = s.entries.forall(e => implies(
    not(e.status == LStale), e.revisionHash == revHashOf(s.currentRevision)))

  // I-HASH-RULES: the normalisation is idempotent, two whitespace-
  // equivalent fills share a fill hash, and their revision hashes differ
  // (the fill hash normalises, the revision hash does not).
  val i_hash_rules = and {
    normalise(normalise(TSpaces)) == normalise(TSpaces),
    fillHashOf(TSpaces) == fillHashOf(TPlain),
    revHashOf(TSpaces) != revHashOf(TPlain),
    s.verdict.in(Set(VNone, VPass, VReviewLockRefusal, VGateRefusal)),
  }

  // I-NO-FROZEN-WRITE: the frozen verb and the check verb record nothing;
  // the entry after the verb equals the entry before it.
  val i_no_frozen_write = and {
    s.lastVerb == VFrozen implies s.entries == s.entryAtVerb,
    s.lastVerb == VCheck implies s.entries == s.entryAtVerb,
  }

  // I-CHECK-REFUSES: the check verb passes only a reviewed fill, refuses
  // the other three as a review-lock fault, and exits zero either way.
  val i_check_refuses = and {
    s.lastVerb == VCheck implies
      (s.verdict == VPass) == (rowState(s) == LReviewed),
    s.lastVerb == VCheck implies s.verdict.in(Set(VPass, VReviewLockRefusal)),
    s.lastVerb == VCheck implies s.exit == 0,
  }

  // I-FROZEN-REFUSES: the frozen verb refuses exactly an absent or a stale
  // record as a gate refusal, and exits two when it refuses.
  val i_frozen_refuses = and {
    s.lastVerb == VFrozen implies
      (s.verdict == VGateRefusal) == (rowState(s) == LAbsent or rowState(s) == LStale),
    s.lastVerb == VFrozen implies (s.verdict == VGateRefusal) == (s.exit == 2),
  }

  // I-RECORD-RETURNS: the record verb leaves the row recorded and exits
  // zero.
  val i_record_returns = s.lastVerb == VRecord implies and {
    rowState(s) == LRecorded,
    s.exit == 0,
  }

  // I-REVIEW-WRITES: the review verb leaves the row reviewed with a token.
  val i_review_writes = s.lastVerb == VReview implies and {
    rowState(s) == LReviewed,
    hasEntry(s),
    theEntry(s).token,
  }

  // ---- Run cells (non-vacuity witnesses) -----------------------------

  run r_absent_check = init
    .then(load(TEmpty, TEmpty))
    .then(check)
    .expect(and {
      s.verdict == VReviewLockRefusal,
      rowState(s) == LAbsent,
      s.exit == 0,
    })

  run r_absent_frozen = init
    .then(load(TEmpty, TEmpty))
    .then(frozen)
    .expect(and { s.verdict == VGateRefusal, s.exit == 2 })

  run r_record_then_check = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(check)
    .expect(and {
      rowState(s) == LRecorded,
      s.verdict == VReviewLockRefusal,
      s.exit == 0,
    })

  run r_record_then_review = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(review)
    .then(check)
    .expect(and {
      rowState(s) == LReviewed,
      theEntry(s).token,
      s.verdict == VPass,
      s.exit == 0,
    })

  run r_reviewed_then_stale = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(review)
    .then(change(TEmpty))
    .then(check)
    .expect(and {
      rowState(s) == LStale,
      s.verdict == VReviewLockRefusal,
      s.exit == 0,
    })

  run r_stale_frozen_refuses = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(review)
    .then(change(TEmpty))
    .then(frozen)
    .expect(and { s.verdict == VGateRefusal, s.exit == 2 })

  run r_stale_then_record = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(review)
    .then(change(TEmpty))
    .then(record)
    .expect(and {
      rowState(s) == LRecorded,
      theEntry(s).fillHash == fillHashOf(TEmpty),
      s.exit == 0,
    })

  run r_frozen_passes_current = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(review)
    .then(frozen)
    .expect(and {
      s.verdict == VPass,
      s.exit == 0,
      s.entries == s.entryAtVerb,
    })

  run r_frozen_writes_nothing = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(frozen)
    .expect(and {
      rowState(s) == LRecorded,
      s.entries == s.entryAtVerb,
      s.verdict == VPass,
    })

  run r_record_idempotent = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(all { s' = afterRecord(s) })
    .expect(s.entries == Set(mkEntry(TPlain, TPlain, LRecorded, false)))

  // A whitespace-only fill change keeps the normalised fill hash, so a
  // reviewed row stays reviewed.
  run r_whitespace_change_keeps_reviewed = init
    .then(load(TPlain, TPlain))
    .then(record)
    .then(review)
    .then(change(TSpaces))
    .then(check)
    .expect(and { rowState(s) == LReviewed, s.verdict == VPass })

  run r_fill_hash_normalises = init
    .then(load(TSpaces, TSpaces))
    .then(record)
    .expect(and {
      theEntry(s).fillHash == fillHashOf(TPlain),
      theEntry(s).revisionHash == revHashOf(TSpaces),
      not(revHashOf(TSpaces) == revHashOf(TPlain)),
    })
}
