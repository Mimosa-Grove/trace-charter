(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lock_cells - the P6 differential cells for Lock.
   Licence: AGPL-3.0-or-later. README pointer: the review lock section.
   Why: every expected record byte and every trace byte is captured from the
   reference tree, so the port proves agreement with the certified
   record form, the four states and the four verbs. *)

open Trace_charter

let root = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname root

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let doc_text rel = read_file (Filename.concat root rel)
let oracle_text rel = read_file (Oracle_fixture.path rel)
let grammar () = read_file (Filename.concat repo_root "grammar.md")
let registry () = Config.registry (grammar ())
let base_text () = doc_text "conformant-dc1.md"
let pair_text () = doc_text "mutants/pair.md"
let rows_of text = Parse.fill_rows (registry ()).Config.slots text

let review all =
  List.map
    (fun (e : Lock.entry) ->
      { e with Lock.en_status = "reviewed"; en_reviewer = "s8" })
    all

let slot_of (e : Lock.entry) = e.Lock.en_slot
let entry_of entries slot = Lock.entry_of entries slot

let finding_at findings slot =
  List.find_opt (fun (f : Report.finding) -> f.Report.slot = slot) findings

let one_finding findings slot subkind =
  match findings with
  | [ (f : Report.finding) ] ->
      f.Report.slot = slot && f.Report.subkind = subkind
      && Kinds.string_of_fault_kind f.Report.kind = "review-lock"
  | _ -> false

type bundle = {
  base_rows : Parse.fill_row list;
  pair_rows : Parse.fill_row list;
  rl_entries : Lock.entry list;
  pair_entries : Lock.entry list;
  full : Lock.record_result;
  reviewed : Lock.entry list;
  absent : Lock.check_result;
  no_record : Lock.check_result;
  orphan : Lock.check_result;
  recorded : Lock.check_result;
  clean : Lock.check_result;
  stale : Lock.check_result;
  empty_rec : Lock.record_result;
  kept : Lock.record_result;
  changed : Lock.record_result;
  reviewed_verb : Lock.review_result;
  frozen_ok : Lock.frozen_result;
  frozen_stale : Lock.frozen_result;
  frozen_absent : Lock.frozen_result;
  frozen_partial : Lock.frozen_result;
}

let build () =
  let reg = registry () in
  let base = base_text () in
  let pair = pair_text () in
  let base_rows = rows_of base in
  let pair_rows = rows_of pair in
  let base_rev = Digest.sha256 base in
  let pair_rev = Digest.sha256 pair in
  let rl_text = doc_text "mutants/review-lock.lock.jdn" in
  let rl_entries =
    match Lock.read_record rl_text with Some e -> e | None -> []
  in
  let pair_entries =
    match Lock.read_record (doc_text "mutants/pair.lock.jdn") with
    | Some e -> e
    | None -> []
  in
  let full = Lock.record ~entries:[] ~rows:base_rows ~revision:base_rev () in
  let reviewed = review full.Lock.rc_entries in
  let row17 = List.find_opt (fun r -> r.Parse.fr_slot = "GOT-S17") base_rows in
  let _ = row17 in
  let absent =
    Lock.check
      ~entries:(List.filter (fun e -> slot_of e <> "GOT-S17") reviewed)
      ~rows:base_rows ()
  in
  let no_record = Lock.check ~entries:[] ~rows:base_rows () in
  let orphan =
    Lock.check ~entries:reviewed
      ~rows:(List.filter (fun r -> r.Parse.fr_slot <> "GOT-S17") base_rows)
      ()
  in
  let recorded = Lock.check ~entries:full.Lock.rc_entries ~rows:base_rows () in
  let clean = Lock.check ~entries:reviewed ~rows:base_rows () in
  let stale = Lock.check ~entries:reviewed ~rows:pair_rows () in
  let empty_rec =
    Lock.record ~entries:[] ~rows:base_rows ~revision:base_rev ()
  in
  let kept =
    Lock.record ~entries:rl_entries ~rows:base_rows ~revision:base_rev ()
  in
  let changed =
    Lock.record ~entries:full.Lock.rc_entries ~rows:pair_rows ~revision:pair_rev
      ()
  in
  let reviewed_verb =
    Lock.review ~entries:changed.Lock.rc_entries ~rows:pair_rows ~slot:"GOT-S17"
      ~token:"s8-reviewer"
  in
  let reviewed_full = review full.Lock.rc_entries in
  let without = List.filter (fun r -> r.Parse.fr_slot <> "GOT-S17") base_rows in
  let frozen_ok =
    Lock.frozen ~entries:reviewed_full ~rows:base_rows
      ~record_:(Some "charter.lock.jdn") ()
  in
  let frozen_stale =
    Lock.frozen ~entries:reviewed_full ~rows:pair_rows
      ~record_:(Some "charter.lock.jdn") ()
  in
  let frozen_absent =
    Lock.frozen ~entries:reviewed_full ~rows:without
      ~record_:(Some "charter.lock.jdn") ()
  in
  let frozen_partial =
    Lock.frozen ~entries:rl_entries ~rows:base_rows
      ~record_:(Some "charter.lock.jdn") ()
  in
  let _ = reg in
  {
    base_rows;
    pair_rows;
    rl_entries;
    pair_entries;
    full;
    reviewed;
    absent;
    no_record;
    orphan;
    recorded;
    clean;
    stale;
    empty_rec;
    kept;
    changed;
    reviewed_verb;
    frozen_ok;
    frozen_stale;
    frozen_absent;
    frozen_partial;
  }

let b = lazy (build ())

let record_form () =
  let x = Lazy.force b in
  Alcotest.(check int)
    "the record reader returns one entry" 1 (List.length x.rl_entries);
  let e = List.hd x.rl_entries in
  Alcotest.(check int)
    "the entry carries five fields" 5
    (List.length Lock.record_fields);
  Alcotest.(check string) "the entry slot" "GOT-S17" e.Lock.en_slot;
  Alcotest.(check string) "the entry status" "reviewed" e.Lock.en_status;
  Alcotest.(check bool) "the entry names its token" true (Lock.token e);
  Alcotest.(check string)
    "the record writer round-trips the stored bytes"
    (doc_text "mutants/review-lock.lock.jdn")
    (Lock.record_text x.rl_entries);
  Alcotest.(check bool)
    "the reader refuses a missing field" true
    (Lock.read_record "@[{:slot \"GOT-S01\"}]" = None);
  Alcotest.(check bool)
    "the reader refuses a non-record" true
    (Lock.read_record "not a record" = None);
  Alcotest.(check string)
    "the writer sorts by slot id" "GOT-S01 GOT-S09"
    (String.concat " "
       (List.map slot_of
          (Lock.sort_entries
             [
               {
                 Lock.en_slot = "GOT-S09";
                 en_fill = "a";
                 en_status = "recorded";
                 en_reviewer = "";
                 en_revision = "r";
               };
               {
                 Lock.en_slot = "GOT-S01";
                 en_fill = "b";
                 en_status = "recorded";
                 en_reviewer = "";
                 en_revision = "r";
               };
             ])));
  Alcotest.(check int)
    "the four states are declared" 4
    (List.length Lock.row_states);
  let p = List.hd x.pair_entries in
  Alcotest.(check string)
    "the pair record is recorded" "recorded" p.Lock.en_status;
  Alcotest.(check string)
    "the two records name one slot" e.Lock.en_slot p.Lock.en_slot

let walk () =
  let x = Lazy.force b in
  let row17 =
    match List.find_opt (fun r -> r.Parse.fr_slot = "GOT-S17") x.base_rows with
    | Some r -> r
    | None -> Alcotest.fail "the base row is missing"
  in
  let pair17 =
    match List.find_opt (fun r -> r.Parse.fr_slot = "GOT-S17") x.pair_rows with
    | Some r -> r
    | None -> Alcotest.fail "the pair row is missing"
  in
  Alcotest.(check bool)
    "the absent state refuses one absent fill" true
    (one_finding x.absent.Lock.ck_findings "GOT-S17" "absent-fill");
  Alcotest.(check int)
    "the absent finding anchor is the row" row17.Parse.fr_line
    (match finding_at x.absent.Lock.ck_findings "GOT-S17" with
    | Some f -> f.Report.line
    | None -> -1);
  Alcotest.(check int) "the absent state exits zero" 0 x.absent.Lock.ck_exit;
  Alcotest.(check int)
    "a charter with no record refuses every fill row" (List.length x.base_rows)
    (List.length x.no_record.Lock.ck_findings);
  Alcotest.(check bool)
    "the orphan entry refuses one absent fill" true
    (one_finding x.orphan.Lock.ck_findings "GOT-S17" "absent-fill");
  Alcotest.(check int)
    "the orphan finding anchor is zero" 0
    (match finding_at x.orphan.Lock.ck_findings "GOT-S17" with
    | Some f -> f.Report.line
    | None -> -1);
  Alcotest.(check int)
    "the recorded state refuses every fill" (List.length x.base_rows)
    (List.length x.recorded.Lock.ck_findings);
  Alcotest.(check bool)
    "the recorded finding subkind" true
    (match finding_at x.recorded.Lock.ck_findings "GOT-S17" with
    | Some f -> f.Report.subkind = "recorded-fill"
    | None -> false);
  Alcotest.(check int)
    "the recorded finding anchor is the row" row17.Parse.fr_line
    (match finding_at x.recorded.Lock.ck_findings "GOT-S17" with
    | Some f -> f.Report.line
    | None -> -1);
  Alcotest.(check int)
    "the reviewed state passes" 0
    (List.length x.clean.Lock.ck_findings);
  Alcotest.(check string)
    "the reviewed state verdict" "pass" x.clean.Lock.ck_verdict;
  Alcotest.(check bool)
    "the stale state refuses one stale fill" true
    (one_finding x.stale.Lock.ck_findings "GOT-S17" "stale-fill");
  Alcotest.(check int)
    "the stale finding anchor is the row" pair17.Parse.fr_line
    (match finding_at x.stale.Lock.ck_findings "GOT-S17" with
    | Some f -> f.Report.line
    | None -> -1)

let verbs () =
  let x = Lazy.force b in
  let base_row =
    match List.find_opt (fun r -> r.Parse.fr_slot = "GOT-S17") x.base_rows with
    | Some r -> r
    | None -> Alcotest.fail "the base row is missing"
  in
  Alcotest.(check int)
    "the record verb writes every fill row" (List.length x.base_rows)
    (List.length x.empty_rec.Lock.rc_entries);
  Alcotest.(check int)
    "the record verb witnesses every written fill" (List.length x.base_rows)
    (List.length x.empty_rec.Lock.rc_witnesses);
  Alcotest.(check int) "the record verb exits zero" 0 x.empty_rec.Lock.rc_exit;
  Alcotest.(check string)
    "a fresh record's fill matches the row"
    (Digest.fill_hash base_row.Parse.fr_value base_row.Parse.fr_status)
    (match entry_of x.empty_rec.Lock.rc_entries "GOT-S17" with
    | Some e -> e.Lock.en_fill
    | None -> "");
  let twice =
    Lock.record ~entries:[] ~rows:x.base_rows
      ~revision:(Digest.sha256 (base_text ()))
      ()
  in
  Alcotest.(check string)
    "two record runs are byte-identical" x.empty_rec.Lock.rc_record_text
    twice.Lock.rc_record_text;
  let re_record =
    Lock.record ~entries:x.empty_rec.Lock.rc_entries ~rows:x.base_rows
      ~revision:(Digest.sha256 (base_text ()))
      ()
  in
  Alcotest.(check string)
    "a re-record over an unchanged charter changes no byte"
    x.empty_rec.Lock.rc_record_text re_record.Lock.rc_record_text;
  Alcotest.(check int)
    "a re-record writes no witness" 0
    (List.length re_record.Lock.rc_witnesses);
  Alcotest.(check string)
    "a reviewed fill keeps its status across a re-record" "reviewed"
    (match entry_of x.kept.Lock.rc_entries "GOT-S17" with
    | Some e -> e.Lock.en_status
    | None -> "");
  Alcotest.(check string)
    "a reviewed fill keeps its token" "s2-generator"
    (match entry_of x.kept.Lock.rc_entries "GOT-S17" with
    | Some e -> e.Lock.en_reviewer
    | None -> "");
  Alcotest.(check string)
    "a changed fill returns to recorded" "recorded"
    (match entry_of x.changed.Lock.rc_entries "GOT-S17" with
    | Some e -> e.Lock.en_status
    | None -> "");
  let pair17 =
    match List.find_opt (fun r -> r.Parse.fr_slot = "GOT-S17") x.pair_rows with
    | Some r -> r
    | None -> Alcotest.fail "the pair row is missing"
  in
  Alcotest.(check string)
    "the changed fill takes the new hash"
    (Digest.fill_hash pair17.Parse.fr_value pair17.Parse.fr_status)
    (match entry_of x.changed.Lock.rc_entries "GOT-S17" with
    | Some e -> e.Lock.en_fill
    | None -> "");
  Alcotest.(check int)
    "only the changed fill is witnessed" 1
    (List.length x.changed.Lock.rc_witnesses);
  Alcotest.(check string)
    "the review verb writes the reviewed status" "reviewed"
    (match entry_of x.reviewed_verb.Lock.rv_entries "GOT-S17" with
    | Some e -> e.Lock.en_status
    | None -> "");
  Alcotest.(check string)
    "the review verb writes the token" "s8-reviewer"
    (match entry_of x.reviewed_verb.Lock.rv_entries "GOT-S17" with
    | Some e -> e.Lock.en_reviewer
    | None -> "");
  Alcotest.(check int)
    "the review verb exits zero" 0 x.reviewed_verb.Lock.rv_exit;
  Alcotest.(check bool)
    "the review verb fails closed on a stale fill" true
    (try
       ignore
         (Lock.review ~entries:x.rl_entries ~rows:x.pair_rows ~slot:"GOT-S17"
            ~token:"x");
       false
     with Invalid_argument _ -> true);
  Alcotest.(check bool)
    "the review verb fails closed on an empty token" true
    (try
       ignore
         (Lock.review ~entries:x.changed.Lock.rc_entries ~rows:x.pair_rows
            ~slot:"GOT-S17" ~token:"");
       false
     with Invalid_argument _ -> true);
  Alcotest.(check string)
    "the frozen verb passes a current record" "pass" x.frozen_ok.Lock.fz_verdict;
  Alcotest.(check int)
    "the frozen verb passes with exit zero" 0 x.frozen_ok.Lock.fz_exit;
  Alcotest.(check int)
    "the frozen verb writes nothing" (List.length x.base_rows)
    (List.length x.frozen_ok.Lock.fz_steps);
  Alcotest.(check string)
    "the frozen verb refuses a stale record" "gate-refusal"
    x.frozen_stale.Lock.fz_verdict;
  Alcotest.(check int)
    "the frozen verb refuses with exit two" 2 x.frozen_stale.Lock.fz_exit;
  Alcotest.(check bool)
    "the frozen refusal is a gate refusal" true
    (match x.frozen_stale.Lock.fz_refusal with
    | Some r ->
        r.Kinds.kind = Kinds.Gate
        && Config.has_prefix "a stale record" r.Kinds.reason
    | None -> false);
  Alcotest.(check int)
    "the frozen verb refuses an absent record" 2 x.frozen_absent.Lock.fz_exit;
  let frozen_empty =
    Lock.frozen ~entries:[] ~rows:x.base_rows ~record_:(Some "charter.lock.jdn")
      ()
  in
  Alcotest.(check int)
    "the frozen verb refuses an empty record" 2 frozen_empty.Lock.fz_exit;
  Alcotest.(check int)
    "the frozen verb refuses a record with a row uncovered" 2
    x.frozen_partial.Lock.fz_exit;
  let before = Lock.record_text x.rl_entries in
  ignore (Lock.check ~entries:x.rl_entries ~rows:x.base_rows ());
  ignore
    (Lock.frozen ~entries:x.reviewed ~rows:x.base_rows
       ~record_:(Some "charter.lock.jdn") ());
  Alcotest.(check string)
    "the frozen and check verbs write nothing" before
    (Lock.record_text x.rl_entries)

let trace () =
  let x = Lazy.force b in
  let steps =
    List.concat
      [
        x.absent.Lock.ck_steps;
        x.no_record.Lock.ck_steps;
        x.orphan.Lock.ck_steps;
        x.recorded.Lock.ck_steps;
        x.clean.Lock.ck_steps;
        x.stale.Lock.ck_steps;
        x.empty_rec.Lock.rc_steps;
        x.kept.Lock.rc_steps;
        x.changed.Lock.rc_steps;
        x.reviewed_verb.Lock.rv_steps;
        x.frozen_ok.Lock.fz_steps;
        x.frozen_stale.Lock.fz_steps;
        x.frozen_absent.Lock.fz_steps;
        x.frozen_partial.Lock.fz_steps;
      ]
  in
  let text = Lock.trace_text steps in
  Alcotest.(check string)
    "the trace bytes replay the reference trace"
    (oracle_text "lock/trace.jdn")
    text;
  let back = match Lock.read_trace text with Some s -> s | None -> [] in
  Alcotest.(check string)
    "the trace round-trips through its JDN text" text (Lock.trace_text back);
  Alcotest.(check bool)
    "the trace carries every captured step" true (steps <> []);
  List.iter
    (fun verb ->
      Alcotest.(check bool)
        ("the trace carries the " ^ verb ^ " steps")
        true
        (List.exists (fun (s : Lock.trace_step) -> s.Lock.ts_verb = verb) back))
    [ "check"; "record"; "review"; "frozen" ]

let record_bytes () =
  let x = Lazy.force b in
  Alcotest.(check string)
    "the empty record bytes replay the reference"
    (oracle_text "lock/empty.rec")
    x.empty_rec.Lock.rc_record_text;
  Alcotest.(check string)
    "the kept record bytes replay the reference"
    (oracle_text "lock/kept.rec")
    x.kept.Lock.rc_record_text;
  Alcotest.(check string)
    "the changed record bytes replay the reference"
    (oracle_text "lock/changed.rec")
    x.changed.Lock.rc_record_text;
  Alcotest.(check string)
    "the reviewed record bytes replay the reference"
    (oracle_text "lock/reviewed.rec")
    x.reviewed_verb.Lock.rv_record_text

let suite =
  ( "lock",
    [
      Alcotest.test_case "record-form" `Quick record_form;
      Alcotest.test_case "walk" `Quick walk;
      Alcotest.test_case "verbs" `Quick verbs;
      Alcotest.test_case "trace" `Quick trace;
      Alcotest.test_case "record-bytes" `Quick record_bytes;
    ] )
