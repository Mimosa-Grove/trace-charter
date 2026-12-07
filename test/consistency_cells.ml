(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* consistency_cells - the five-state calibration of the eight checks.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: the battery chain recorded findings at five qocq charter states. Each
   cell replays one state and asserts the class-matched CHECK lines. The
   settled state asserts zero CHECK lines, the precision leg. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "consistency_cells: repository root not found"
  else if Sys.file_exists (Filename.concat dir "fixtures") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let cal_dir =
  Filename.concat (find_root (Sys.getcwd ()) 8) "tests/calibration/qocq"

let read path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let grammar = read (Filename.concat cal_dir "grammar-0.1.0.md")
let registry = Config.registry grammar

let manifest =
  match Consistency.load_manifest (Filename.concat cal_dir "sources.jdn") with
  | Some m -> m
  | None -> failwith "consistency_cells: the sources manifest did not load"

let checks state =
  let charter = read (Filename.concat cal_dir ("charter-" ^ state ^ ".md")) in
  let residue = read (Filename.concat cal_dir ("residue-" ^ state ^ ".md")) in
  Consistency.run
    ~charter_name:("charter-" ^ state ^ ".md")
    ~charter
    ~residue_name:("residue-" ^ state ^ ".md")
    ~residue ~registry ~manifest

let has checks class_ fragment =
  List.exists
    (fun (c : Report.check) ->
      c.Report.ch_class = class_
      && (Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot)))
    checks

let assert_has state checks class_ fragment =
  Alcotest.(check bool)
    (Printf.sprintf "%s: %s: %s" state class_ fragment)
    true
    (has checks class_ fragment)

let ab31590 () =
  let c = checks "ab31590" in
  assert_has "ab31590" c "duplicate-membership" "QGS-010";
  assert_has "ab31590" c "coverage-completeness" "tuples";
  assert_has "ab31590" c "coverage-completeness" "get()";
  assert_has "ab31590" c "coverage-completeness" "Option[";
  assert_has "ab31590" c "citation-resolution" "QGS-014";
  assert_has "ab31590" c "citation-resolution" "the assume census";
  assert_has "ab31590" c "citation-resolution" "GOT-S02a";
  assert_has "ab31590" c "disposition-uniqueness" "the per-spec strengthening";
  assert_has "ab31590" c "binding-resolution" "GOT-S07";
  assert_has "ab31590" c "binding-resolution" "GOT-S06";
  assert_has "ab31590" c "binding-resolution" "GOT-S03";
  assert_has "ab31590" c "binding-resolution" "GOT-S09";
  assert_has "ab31590" c "binding-resolution" "GOT-S13";
  assert_has "ab31590" c "tension-detection" "the showcase order";
  assert_has "ab31590" c "deviation-markers" "nondeterministic draws";
  assert_has "ab31590" c "self-consistent-evidence" "D8"

let a988d98 () =
  let c = checks "a988d98" in
  assert_has "a988d98" c "disposition-uniqueness" "a temporal item is deferred";
  assert_has "a988d98" c "disposition-uniqueness" "no row carries the item";
  assert_has "a988d98" c "self-consistent-evidence" "claims a tool pin";
  assert_has "a988d98" c "citation-resolution" "carries ranking";
  assert_has "a988d98" c "coverage-completeness" "values()";
  assert_has "a988d98" c "binding-resolution" "empty reason cell"

let f63fa010 () =
  let c = checks "63fa010" in
  assert_has "63fa010" c "disposition-uniqueness" "no row carries the item";
  assert_has "63fa010" c "disposition-uniqueness" "names one owner";
  assert_has "63fa010" c "disposition-uniqueness"
    "scope axis names a deferred item";
  assert_has "63fa010" c "duplicate-membership" "QGS-010";
  assert_has "63fa010" c "citation-resolution" "completeness matrix";
  assert_has "63fa010" c "binding-resolution" "residue location decision"

let cba8ca8 () =
  let c = checks "cba8ca8" in
  assert_has "cba8ca8" c "coverage-completeness" "boundary sentence";
  assert_has "cba8ca8" c "citation-resolution" "one ranked code per file"

let settled () =
  let c = checks "059701d" in
  Alcotest.(check int)
    "the settled charter carries no CHECK line" 0 (List.length c)

let class_sweep () =
  let classes =
    List.concat_map
      (fun state ->
        List.map (fun (c : Report.check) -> c.Report.ch_class) (checks state))
      [ "ab31590"; "a988d98"; "63fa010"; "cba8ca8" ]
  in
  let expected =
    [
      "duplicate-membership";
      "coverage-completeness";
      "citation-resolution";
      "disposition-uniqueness";
      "binding-resolution";
      "tension-detection";
      "deviation-markers";
      "self-consistent-evidence";
    ]
  in
  List.iter
    (fun class_ ->
      Alcotest.(check bool)
        (class_ ^ " reproduces at least one recorded finding")
        true (List.mem class_ classes))
    expected

(* ---------- synthetic-edge cells ---------- *)

let temp_dir = Filename.temp_dir "trace-charter-consistency" ""

let write_temp dir name content =
  let p = Filename.concat dir name in
  let oc = open_out_bin p in
  output_string oc content;
  close_out oc;
  p

let check_count checks fragment =
  List.length
    (List.filter
       (fun (c : Report.check) ->
         Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot))
       checks)

let synth_manifest dir tables documents =
  write_temp dir "sources.jdn"
    (Printf.sprintf "{:root \".\" :documents {%s} :tables [%s]}" documents
       tables)

let synth_charter () =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | QGS-999 |\n\
   | cap b | text | QGS-999 |\n\n\
   ## 8. The exclusions\n\n\
   The temporal layer is not a non-goal. The Y layer is a non-goal.\n"

let synth_residue () =
  "## 1. The residue\n\n\
   | item | a | b | status |\n\
   | --- | --- | --- | --- |\n\
   | always | x | y | deferred |\n"

let synth_setup dir =
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  ()

let synth_checks dir charter residue =
  synth_setup dir;
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the synthetic manifest did not load"
  in
  Consistency.run ~charter_name:"synthetic-charter.md" ~charter
    ~residue_name:"synthetic-residue.md" ~residue ~registry ~manifest

(* One capability table carries the decision register the pin guard reads. *)
let synth_charter_pins () =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | QGS-999 |\n\n\
   ## 13. The pins\n\n\
   | id | decision | axis | criterion | verdict | citation |\n\
   | --- | --- | --- | --- | --- | --- |\n\
   | D1 | the layer is a non-goal | x | none | none | P15 |\n"

let edges () =
  let dir = Filename.concat temp_dir "edges" in
  Sys.mkdir dir 0o755;
  let c = synth_checks dir (synth_charter ()) (synth_residue ()) in
  Alcotest.(check int)
    "the unknown id resolves once" 1 (check_count c "QGS-999")

let truncation () =
  let dir = Filename.concat temp_dir "truncation" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-123\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | QGS-1234 |\n"
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the truncation manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"synthetic-residue.md" ~residue:"" ~registry ~manifest
  in
  Alcotest.(check int)
    "the long id fails to resolve instead of crediting its prefix" 1
    (check_count c "QGS-1234")

let pin_guard () =
  let dir = Filename.concat temp_dir "pin-guard" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the pin-guard manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md"
      ~charter:(synth_charter_pins ()) ~residue_name:"synthetic-residue.md"
      ~residue:"" ~registry ~manifest
  in
  Alcotest.(check bool)
    "a two-digit pin form names no declared pin" true
    (has c "self-consistent-evidence" "does not declare")

let negation () =
  let dir = Filename.concat temp_dir "negation" in
  Sys.mkdir dir 0o755;
  let c = synth_checks dir (synth_charter ()) (synth_residue ()) in
  Alcotest.(check bool)
    "not a non-goal is not read as an exclusion" false
    (has c "disposition-uniqueness" "a temporal item is deferred")

let load_problems () =
  let dir = Filename.concat temp_dir "load-problems" in
  Sys.mkdir dir 0o755;
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings-GONE.tsv\" :columns [\"id\"]}" ""
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the load-problems manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md"
      ~charter:(synth_charter ()) ~residue_name:"synthetic-residue.md"
      ~residue:"" ~registry ~manifest
  in
  Alcotest.(check bool)
    "a vanished table file is named" true
    (has c "citation-resolution" "findings-GONE.tsv");
  Alcotest.(check bool)
    "a missing residue document is named" true
    (has c "citation-resolution" "names no residue document");
  Alcotest.(check bool)
    "the empty findings table fires no resolution cascade" false
    (has c "citation-resolution" "does not resolve")

(* The negation-family cell: a negated scope phrase is no claim, so a
   section 8 exclusion makes no false conflict. Probe N1. *)
let negation_family () =
  let dir = Filename.concat temp_dir "negation-family" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: the showcase order is not deferred, and the per-spec \
     strengthening is never in scope | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     The showcase order is out of scope. The per-spec strengthening is a \
     non-goal.\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "a negated scope phrase makes no false conflict" false
    (has c "disposition-uniqueness" "two dispositions")

(* The malformed-entry cell: a table entry with no name records one
   problem line and degrades without a flood. Probe N2. *)
let malformed_entry () =
  let dir = Filename.concat temp_dir "malformed-entry" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ = write_temp dir "residue.md" "## 1. The residue\n" in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | QGS-001 |\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\"]}"
      ":residue \"residue.md\""
  in
  let good =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the good manifest did not load"
  in
  let g =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest:good
  in
  Alcotest.(check bool)
    "the good manifest carries no problem line" false
    (has g "citation-resolution" "the manifest");
  let _ =
    synth_manifest dir "{:path \"findings.tsv\" :columns [\"id\"]}"
      ":residue \"residue.md\""
  in
  let bad =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the malformed manifest did not load"
  in
  let b =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest:bad
  in
  Alcotest.(check int)
    "the malformed entry names one problem line" 1
    (check_count b "carries no name");
  Alcotest.(check int)
    "the malformed entry degrades without a flood" 1
    (check_count b "does not resolve");
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\"]}"
      ":residue 5"
  in
  let docbad =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the document-value manifest did not load"
  in
  let d =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest:docbad
  in
  Alcotest.(check int)
    "a document entry that is not a path names one problem line" 1
    (check_count d "is not a path")

(* The duplicate-count cell: two mentions of one id in one row count as
   one residue row. Probe N3. *)
let duplicate_row_count () =
  let dir = Filename.concat temp_dir "duplicate-rows" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | the shared capability | text | none |\n\n\
     - QGS-001: the shared capability\n"
  in
  let residue =
    "## 1. The residue\n\n\
     | item | a | b | status |\n\
     | --- | --- | --- | --- |\n\
     | row one | QGS-001 | QGS-001 | none |\n"
  in
  let c = synth_checks dir charter residue in
  Alcotest.(check bool)
    "two mentions in one row count as one row" true
    (has c "duplicate-membership" "appears on 1 residue row(s)");
  Alcotest.(check bool)
    "the row count is not the mention count" false
    (has c "duplicate-membership" "appears on 2 residue row(s)")

let render () =
  let check =
    {
      Report.ch_class = "coverage-completeness";
      ch_slot = "tuples";
      ch_source = "charter.md";
      ch_line = 7;
      ch_message = "a census item is not carried";
    }
  in
  let text =
    Report.report_text_checks
      { Report.slots = []; findings = []; witnesses = []; refusal = None }
      [ check ]
  in
  Alcotest.(check bool)
    "the check line renders" true
    (Option.is_some
       (Config.find_sub "CHECK coverage-completeness charter.md:7" text));
  Alcotest.(check bool)
    "the summary counts checks" true
    (Option.is_some (Config.find_sub "check=1" text));
  Alcotest.(check bool)
    "the summary is not doubled" false
    (Option.is_some (Config.find_sub "SUMMARY SUMMARY" text))

let suite =
  ( "consistency",
    [
      Alcotest.test_case "ab31590, the nine catchable TCA findings" `Quick
        ab31590;
      Alcotest.test_case "a988d98, the TCB findings" `Quick a988d98;
      Alcotest.test_case "63fa010, the TCC findings" `Quick f63fa010;
      Alcotest.test_case "cba8ca8, the TCD findings" `Quick cba8ca8;
      Alcotest.test_case "059701d, the precision leg" `Quick settled;
      Alcotest.test_case "every class reproduces a recorded finding" `Quick
        class_sweep;
      Alcotest.test_case "the CHECK line and the summary" `Quick render;
      Alcotest.test_case "an unknown id cited twice resolves once" `Quick edges;
      Alcotest.test_case "a long id is not credited to its prefix" `Quick
        truncation;
      Alcotest.test_case "a two-digit pin form names no declared pin" `Quick
        pin_guard;
      Alcotest.test_case "not a non-goal is not an exclusion" `Quick negation;
      Alcotest.test_case "vanished sources are named" `Quick load_problems;
      Alcotest.test_case "the negated scope forms make no conflict" `Quick
        negation_family;
      Alcotest.test_case "a malformed table entry names one problem line" `Quick
        malformed_entry;
      Alcotest.test_case "two mentions in one row count as one row" `Quick
        duplicate_row_count;
    ] )
