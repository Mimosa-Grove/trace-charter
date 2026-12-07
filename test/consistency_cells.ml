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
    ] )
