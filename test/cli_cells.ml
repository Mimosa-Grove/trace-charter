(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* cli_cells - the P8 differential cells for Cli and Main.
   Licence: AGPL-3.0-or-later. README pointer: the using the checker section.
   Why: the reference main-cells instrument is a process-level family, so each
   cell drives the dispatch over the real fixtures and asserts the exit code,
   the report bytes and the record writes. *)

open Trace_charter

let root = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let write_file path text =
  let oc = open_out_bin path in
  output_string oc text;
  close_out oc

let doc_text rel = read_file (Filename.concat root rel)
let fixtures () = root
let grammar_path = Filename.concat (Filename.dirname root) "grammar.md"
let charter_text () = doc_text "vendor/charter.md"

let work_dir =
  lazy
    (let probe = Filename.temp_file "tc-cli-" "" in
     Sys.remove probe;
     Sys.mkdir probe 0o700;
     probe)

let work name = Filename.concat (Lazy.force work_dir) name

let dispatch args =
  let out = Buffer.create 1024 in
  let err = Buffer.create 1024 in
  let code =
    Cli.dispatch ~out:(Buffer.add_string out) ~err:(Buffer.add_string err) args
  in
  (code, Buffer.contents out, Buffer.contents err)

let has text needle =
  match Config.find_sub needle text with Some _ -> true | None -> false

let fault_count text =
  let rec loop from n =
    match Config.find_sub ~from "FAULT " text with
    | Some at -> loop (at + 6) (n + 1)
    | None -> n
  in
  loop 0 0

(* The refusal line carries the refusal kind after "REFUSAL ". *)
let refusal_kind text =
  match Config.find_sub "REFUSAL " text with
  | None -> ""
  | Some at ->
      let start = at + 8 in
      let rec scan i =
        if i >= String.length text then i
        else if text.[i] = ' ' then i
        else scan (i + 1)
      in
      let stop = scan start in
      String.sub text start (stop - start)

let has_marker text = Config.has_suffix "CHECKER END-MARKER\n" text

let temp_charter name text =
  let path = work name in
  write_file path text;
  path

let split_lines text = Config.split_on "\n" text

let drop_prefix prefix lines =
  List.filter (fun line -> not (Config.has_prefix prefix line)) lines

let replace_line prefix replacement lines =
  List.map
    (fun line -> if Config.has_prefix prefix line then replacement else line)
    lines

let join = String.concat "\n"

let entry_cell () =
  let code, out, _ =
    dispatch [ "run"; fixtures () ^ "/itf-ocaml-requirements.md"; grammar_path ]
  in
  Alcotest.(check int) "entry refusal exits two" 2 code;
  Alcotest.(check string) "entry refusal kind" "entry" (refusal_kind out);
  Alcotest.(check bool) "entry refusal carries the marker" true (has_marker out)

let class_run_cell () =
  let charter_path = fixtures () ^ "/vendor/charter.md" in
  let code, out, _ = dispatch [ "run"; charter_path; grammar_path ] in
  Alcotest.(check int) "run exits zero" 0 code;
  Alcotest.(check bool) "run report carries the marker" true (has_marker out);
  Alcotest.(check int) "run reports zero faults" 0 (fault_count out);
  Alcotest.(check bool)
    "run reports six witnesses" true
    (has out "SUMMARY attest=6 total=6");
  Alcotest.(check string)
    "the run report replays the captured bytes"
    (read_file (Oracle_fixture.path "cli/run-report.txt"))
    out;
  let _, again, _ = dispatch [ "run"; charter_path; grammar_path ] in
  Alcotest.(check string) "two runs are byte-identical" out again

let sources_cell () =
  let charter_path = fixtures () ^ "/vendor/charter.md" in
  let code, out, _ =
    dispatch
      [ "run"; charter_path; grammar_path; "--sources"; work "missing.jdn" ]
  in
  Alcotest.(check int) "a manifest that does not load exits two" 2 code;
  Alcotest.(check string) "the manifest refusal kind" "entry" (refusal_kind out);
  Alcotest.(check bool)
    "the manifest refusal names the path" true (has out "missing.jdn")

let construct_cell () =
  let lines = split_lines (charter_text ()) in
  let broken = join (replace_line "| GOT-S01 " "| GOT-S01 broken" lines) in
  let path = temp_charter "broken-charter.md" broken in
  let code, out, _ = dispatch [ "run"; path; grammar_path ] in
  Alcotest.(check int) "construct refusal exits one" 1 code;
  Alcotest.(check string)
    "construct refusal kind" "construct" (refusal_kind out)

let lock_cells () =
  let text = charter_text () in
  let path = temp_charter "charter.md" text in
  let record_path = work "got-charter-lock.jdn" in
  let r1, _, _ = dispatch [ "record"; path; grammar_path ] in
  Alcotest.(check int) "record exits zero" 0 r1;
  let rec_1 = read_file record_path in
  let r2, _, _ = dispatch [ "record"; path; grammar_path ] in
  Alcotest.(check int) "the second record exits zero" 0 r2;
  Alcotest.(check string)
    "the re-record changes no byte" rec_1 (read_file record_path);
  let check_code, check_out, _ = dispatch [ "check"; path; grammar_path ] in
  Alcotest.(check int) "check exits zero" 0 check_code;
  Alcotest.(check bool)
    "check refuses the recorded fills" true
    (has check_out "FAULT review-lock");
  let frozen_code, _, _ = dispatch [ "frozen"; path; grammar_path ] in
  Alcotest.(check int) "frozen passes a current record" 0 frozen_code;
  let stale =
    temp_charter "stale-charter.md"
      (Config.replace_all "accept-iff total" "accept-iff totals" text)
  in
  let stale_code, stale_out, _ = dispatch [ "frozen"; stale; grammar_path ] in
  Alcotest.(check int) "frozen refuses a stale record" 2 stale_code;
  Alcotest.(check string)
    "stale frozen refusal kind" "gate" (refusal_kind stale_out);
  let pair_code, pair_out, _ = dispatch [ "check"; stale; grammar_path ] in
  Alcotest.(check int) "the check verb exits zero on a changed fill" 0 pair_code;
  Alcotest.(check bool)
    "the check verb reports the pair class" true
    (has pair_out "FAULT pair ");
  Alcotest.(check bool)
    "the pair fault names the changed slot" true
    (has pair_out "a disagreeing pair: GOT-S01");
  let review_code, _, _ =
    dispatch [ "review"; path; grammar_path; "GOT-S01"; "rev-token-1" ]
  in
  Alcotest.(check int) "review exits zero" 0 review_code;
  Alcotest.(check bool)
    "review writes the token" true
    (has (read_file record_path) "reviewed");
  let second, _, _ =
    dispatch [ "review"; path; grammar_path; "GOT-S01"; "rev-token-2" ]
  in
  Alcotest.(check int) "a second review fails closed" 2 second

let absent_cells () =
  let dir = work "absent" in
  if not (Sys.file_exists dir) then Sys.mkdir dir 0o700;
  let path = Filename.concat dir "charter.md" in
  write_file path (charter_text ());
  let code, out, _ = dispatch [ "check"; path; grammar_path ] in
  Alcotest.(check int) "check with no record exits zero" 0 code;
  Alcotest.(check int)
    "check with no record refuses every fill row" 27 (fault_count out);
  Alcotest.(check bool)
    "check with no record names the absent fill" true
    (has out "refuses an absent fill");
  let frozen, _, _ = dispatch [ "frozen"; path; grammar_path ] in
  Alcotest.(check int) "frozen with no record exits two" 2 frozen

let corrupt_cells () =
  let dir = work "corrupt" in
  if not (Sys.file_exists dir) then Sys.mkdir dir 0o700;
  let path = Filename.concat dir "charter.md" in
  write_file path (charter_text ());
  let record = Filename.concat dir "got-charter-lock.jdn" in
  write_file record "this is not jdn\n";
  let check code out =
    Alcotest.(check int) "the verb refuses an unresolvable record" 2 code;
    Alcotest.(check bool)
      "the refusal names the schema reason" true
      (has out "unresolvable record schema")
  in
  let c, o, _ = dispatch [ "check"; path; grammar_path ] in
  check c o;
  let f, fo, _ = dispatch [ "frozen"; path; grammar_path ] in
  check f fo;
  Alcotest.(check bool)
    "frozen does not call it an absent record" true
    (not (has fo "an absent record"));
  let rv, ro, _ = dispatch [ "review"; path; grammar_path; "GOT-S01"; "tok" ] in
  check rv ro;
  let rc, _, _ = dispatch [ "record"; path; grammar_path ] in
  Alcotest.(check int) "record refuses an unresolvable record" 2 rc;
  Alcotest.(check string)
    "record leaves the unresolvable bytes unchanged" "this is not jdn\n"
    (read_file record)

let boundary_cells () =
  let absent = work "absent-input.md" in
  List.iter
    (fun verb ->
      let code, out, _ = dispatch [ verb; absent; grammar_path ] in
      Alcotest.(check int)
        ("the " ^ verb ^ " verb refuses an unreadable charter")
        2 code;
      Alcotest.(check string)
        ("the " ^ verb ^ " unreadable refusal kind")
        "entry" (refusal_kind out);
      Alcotest.(check bool)
        ("the " ^ verb ^ " unreadable refusal carries the marker")
        true (has_marker out))
    [ "check"; "frozen"; "record" ];
  let rv, ro, _ =
    dispatch [ "review"; absent; grammar_path; "GOT-S01"; "tok" ]
  in
  Alcotest.(check int) "the review verb refuses an unreadable charter" 2 rv;
  Alcotest.(check string)
    "the review unreadable refusal kind" "entry" (refusal_kind ro);
  let bad_grammar = work "absent-grammar.md" in
  List.iter
    (fun verb ->
      let code, out, _ =
        dispatch [ verb; fixtures () ^ "/vendor/charter.md"; bad_grammar ]
      in
      Alcotest.(check int)
        ("the " ^ verb ^ " verb refuses an unreadable grammar")
        2 code;
      Alcotest.(check string)
        ("the " ^ verb ^ " unreadable-grammar refusal kind")
        "entry" (refusal_kind out);
      Alcotest.(check bool)
        ("the " ^ verb ^ " unreadable-grammar refusal carries the marker")
        true (has_marker out))
    [ "check"; "frozen"; "record"; "run" ];
  let gv, go, _ =
    dispatch
      [
        "review";
        fixtures () ^ "/vendor/charter.md";
        bad_grammar;
        "GOT-S01";
        "tok";
      ]
  in
  Alcotest.(check int) "the review verb refuses an unreadable grammar" 2 gv;
  Alcotest.(check string)
    "the review unreadable-grammar refusal kind" "entry" (refusal_kind go)

let gate_cells () =
  let badpin =
    temp_charter "badpin-charter.md"
      (Config.replace_all "44e603b77e8dd2458a8f3e45a4f77de2ab2e0385"
         "0000000000000000000000000000000000000000" (charter_text ()))
  in
  List.iter
    (fun verb ->
      let code, out, _ = dispatch [ verb; badpin; grammar_path ] in
      Alcotest.(check int)
        ("the " ^ verb ^ " verb refuses a bad grammar pin")
        2 code;
      Alcotest.(check string)
        ("the " ^ verb ^ " bad-pin refusal kind")
        "gate" (refusal_kind out);
      Alcotest.(check bool)
        ("the " ^ verb ^ " bad-pin refusal names the pin")
        true
        (has out "the grammar pin does not re-derive"))
    [ "check"; "frozen"; "record" ];
  let noclass =
    temp_charter "noclass-charter.md"
      (join (drop_prefix "| document class |" (split_lines (charter_text ()))))
  in
  List.iter
    (fun verb ->
      let code, out, _ = dispatch [ verb; noclass; grammar_path ] in
      Alcotest.(check int)
        ("the " ^ verb ^ " verb refuses a missing class")
        2 code;
      Alcotest.(check string)
        ("the " ^ verb ^ " missing-class refusal kind")
        "entry" (refusal_kind out))
    [ "check"; "record" ];
  let nolock =
    temp_charter "nolock-charter.md"
      (join (drop_prefix "| lock record |" (split_lines (charter_text ()))))
  in
  List.iter
    (fun verb ->
      let code, out, _ = dispatch [ verb; nolock; grammar_path ] in
      Alcotest.(check int)
        ("the " ^ verb ^ " verb refuses a missing lock record declaration")
        2 code;
      Alcotest.(check string)
        ("the " ^ verb ^ " missing-declaration refusal kind")
        "gate" (refusal_kind out);
      Alcotest.(check bool)
        ("the " ^ verb ^ " missing-declaration refusal carries the marker")
        true (has_marker out))
    [ "record"; "frozen" ];
  let rv, ro, _ =
    dispatch [ "review"; nolock; grammar_path; "GOT-S01"; "tok" ]
  in
  Alcotest.(check int)
    "the review verb refuses a missing lock record declaration" 2 rv;
  Alcotest.(check string)
    "the review missing-declaration refusal kind" "gate" (refusal_kind ro);
  Alcotest.(check bool)
    "the review missing-declaration refusal carries the marker" true
    (has_marker ro);
  Alcotest.(check bool)
    "the review missing-declaration refusal names the declaration" true
    (has ro "declares no lock record")

let usage_cell () =
  let code, out, err = dispatch [] in
  Alcotest.(check int) "the usage refusal exits two" 2 code;
  Alcotest.(check string) "the usage text is exact" Cli.usage err;
  Alcotest.(check string) "the usage writes no report" "" out

let suite =
  ( "cli",
    [
      Alcotest.test_case "usage" `Quick usage_cell;
      Alcotest.test_case "class-run" `Quick class_run_cell;
      Alcotest.test_case "sources-refusal" `Quick sources_cell;
      Alcotest.test_case "entry" `Quick entry_cell;
      Alcotest.test_case "construct" `Quick construct_cell;
      Alcotest.test_case "lock" `Quick lock_cells;
      Alcotest.test_case "absent" `Quick absent_cells;
      Alcotest.test_case "corrupt" `Quick corrupt_cells;
      Alcotest.test_case "boundary" `Quick boundary_cells;
      Alcotest.test_case "gate" `Quick gate_cells;
    ] )
