(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* sc1_cells - the P4 differential cells for Sc1 and C5.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: every expected line is captured from the reference tree, so the
   port proves agreement with the certified cross-slot and pair outcomes. *)

open Trace_charter

let fixtures = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname fixtures

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let doc_text rel = read_file (Filename.concat fixtures rel)
let grammar () = read_file (Filename.concat repo_root "grammar.md")
let registry () = Config.registry (grammar ())

let field line i =
  match List.nth_opt (String.split_on_char '\t' line) i with
  | Some s -> s
  | None -> ""

let doc_cases name =
  List.filter_map
    (fun line ->
      if field line 0 = "doc" then Some (field line 1, field line 2) else None)
    (Oracle_fixture.data name)

let emit out fields = out := String.concat "\t" fields :: !out

let finding_fields tag case (f : Report.finding) =
  [
    tag;
    case;
    Kinds.string_of_fault_kind f.Report.kind;
    f.Report.slot;
    f.Report.subkind;
    string_of_int f.Report.line;
    f.Report.message;
  ]

let build_sc1 () =
  let reg = registry () in
  let out = ref [] in
  List.iter
    (fun (name, rel) ->
      let text = doc_text rel in
      let r = Sc1.sc1 "cell.md" text reg "DC-1" in
      emit out [ "doc"; name; rel ];
      emit out
        [
          "report";
          name;
          string_of_int r.Sc1.s1_fault_count;
          string_of_int (List.length r.Sc1.s1_rows);
          r.Sc1.s1_class;
        ];
      List.iter
        (fun f -> emit out (finding_fields "finding" name f))
        r.Sc1.s1_findings)
    (doc_cases "sc1-cases.txt");
  List.rev !out

let pair_entries () =
  let text = doc_text "mutants/pair.lock.jdn" in
  match Config.parse_jdn text with
  | Some (Config.JList xs) ->
      List.filter_map
        (fun j ->
          match (Config.jfield j "slot", Config.jfield j "fill") with
          | Some a, Some b -> (
              match (Config.jstring a, Config.jstring b) with
              | Some slot, Some fill ->
                  Some { Sc1.ce_slot = slot; ce_fill = fill }
              | _ -> None)
          | _ -> None)
        xs
  | _ -> []

let build_pair () =
  let reg = registry () in
  let entries = pair_entries () in
  let out = ref [] in
  List.iter
    (fun (name, rel) ->
      let text = doc_text rel in
      let entries = if name = "empty" then [] else entries in
      let r = Sc1.c5 "cell.md" text reg entries in
      emit out [ "doc"; name; rel ];
      emit out
        [
          "c5";
          name;
          string_of_int r.Sc1.c5_fault_count;
          string_of_int r.Sc1.c5_pair_count;
          string_of_int r.Sc1.c5_refusal_count;
        ];
      List.iter
        (fun f -> emit out (finding_fields "finding" name f))
        r.Sc1.c5_findings)
    (doc_cases "pair-cases.txt");
  List.rev !out

let sc1_cell () =
  Oracle_fixture.check_golden "sc1-cases" (build_sc1 ())
    (Oracle_fixture.data "sc1-cases.txt")

let pair_cell () =
  Oracle_fixture.check_golden "pair-cases" (build_pair ())
    (Oracle_fixture.data "pair-cases.txt")

let determinism_cell () =
  let reg = registry () in
  let text = doc_text "conformant-dc1.md" in
  let a = Sc1.sc1 "cell.md" text reg "DC-1" in
  let b = Sc1.sc1 "cell.md" text reg "DC-1" in
  Alcotest.(check int)
    "two SC1 runs carry the same finding count" a.Sc1.s1_fault_count
    b.Sc1.s1_fault_count

let anchor_cell () =
  let reg = registry () in
  let text = doc_text "oracle/cases/rank-duplicate.md" in
  let r = Sc1.sc1 "cell.md" text reg "DC-1" in
  List.iter
    (fun (f : Report.finding) ->
      Alcotest.(check bool)
        "a consistency finding carries an anchor" true (f.Report.line > 0))
    r.Sc1.s1_findings

(* TBY-001 regression: grammar section 7.1 permits a positional value
   cell. The cross-slot S05 rule must read such a cell by registry axis
   order, not by literal label only. *)
let positional_value_cell () =
  let reg = registry () in
  let base = doc_text "vendor/charter.md" in
  let labelled =
    "domain: accept-iff total; node disposition: accept, entry-refuse, \
     construct-refuse; skip: forbidden."
  in
  let positional =
    "accept-iff total; accept, entry-refuse, construct-refuse; forbidden."
  in
  let partial =
    "accept-iff total; node disposition: accept, entry-refuse, \
     construct-refuse; forbidden."
  in
  let faults replacement =
    let text = Config.replace_all labelled replacement base in
    let r = Sc1.sc1 "cell.md" text reg "DC-1" in
    r.Sc1.s1_fault_count
  in
  Alcotest.(check int) "labelled control reports no fault" 0 (faults labelled);
  Alcotest.(check int) "positional cell reports no fault" 0 (faults positional);
  Alcotest.(check int) "partial label reports no fault" 0 (faults partial)

let suite =
  ( "sc1",
    [
      Alcotest.test_case "sc1-cases" `Quick sc1_cell;
      Alcotest.test_case "pair-cases" `Quick pair_cell;
      Alcotest.test_case "determinism" `Quick determinism_cell;
      Alcotest.test_case "anchor" `Quick anchor_cell;
      Alcotest.test_case "positional value cell" `Quick positional_value_cell;
    ] )
