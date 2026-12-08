(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* battery6fix3_cells - the round-6 fix session's cells.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the verify arm's QCKV-001..003 and the ruled QCK6-103 amendment,
   red-first. The possession boundary, the negator-class exclusion, the
   copula match surface and the degree-adverb family each get their own
   case. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "battery6fix3_cells: repository root not found"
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
  | None -> failwith "battery6fix3_cells: the sources manifest did not load"

let scope_charter scope s8 =
  Printf.sprintf
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: %s | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     %s\n"
    scope s8

let run charter =
  Consistency.run ~charter_name:"synthetic-charter.md" ~charter
    ~residue_name:"synthetic-residue.md" ~residue:"" ~registry ~manifest

let count checks fragment =
  List.length
    (List.filter
       (fun (c : Report.check) ->
         Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot))
       checks)

let conflicts checks = count checks "two dispositions"
let status_count scope s8 = conflicts (run (scope_charter scope s8))

(* The pin helper, the battery6 shape (QCK4-101's reader). *)
let temp_dir = Filename.temp_dir "trace-charter-battery6fix3" ""

let write_temp dir name content =
  let p = Filename.concat dir name in
  let oc = open_out_bin p in
  output_string oc content;
  close_out oc;
  p

let synth_checks dir charter residue =
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    write_temp dir "sources.jdn"
      "{:root \".\" :documents {} :tables [{:name \"findings\" :path \
       \"findings.tsv\" :columns [\"id\" \"surface\" \"disposition\" \
       \"constructs\"]}]}"
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the synthetic manifest did not load"
  in
  Consistency.run ~charter_name:"synthetic-charter.md" ~charter
    ~residue_name:"synthetic-residue.md" ~residue ~registry ~manifest

let pin_dir = Filename.concat temp_dir "pin-matrix"

let pin_charter ?(declared = false) value =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | none |\n\n\
   | GOT-S13 | pins: " ^ value
  ^ " | agent; section 13 | FILLED |\n\n\
     ## 13. Pins and sources\n\n\
     | pin | revision | blob or commit |\n\
     | --- | --- | --- |\n\
     | P1 the grammar | 0.1.0 | abc |\n"
  ^ if declared then "| P2 the tool | 1.0 | abc |\n" else ""

let pin_residue () =
  "## 1. The residue\n\n\
   | item | a | b | status |\n\
   | --- | --- | --- | --- |\n\
   | always | x | y | deferred |\n"

let pin_count ?(declared = false) value =
  if not (Sys.file_exists pin_dir) then Sys.mkdir pin_dir 0o755;
  count
    (synth_checks pin_dir (pin_charter ~declared value) (pin_residue ()))
    "claims a tool pin"

(* QCKV-001: the possession boundary. A token-final apostrophe after the
   plural -s or -z is a possessive, not a quote mark, so it neither opens
   a span nor closes one. The live claim between two possessives stays
   live, a quoted span that carries a possessive still blanks whole, and
   the apostrophe-free control is unchanged. *)
let possession_boundary () =
  Alcotest.(check int)
    "two possessives leave the live claim between them live" 1
    (status_count
       "the owners' work is clear and the fallback is deferred and the \
        authors' note is clear"
       "The fallback is out of scope.");
  Alcotest.(check int)
    "the apostrophe-free control fires the same claim" 1
    (status_count
       "the owners work is clear and the fallback is deferred and the authors \
        note is clear"
       "The fallback is out of scope.");
  Alcotest.(check int)
    "a teams' and managers' pair leaves its live claim live" 1
    (status_count
       "the teams' work is clear and the fallback is deferred and the \
        managers' note is clear"
       "The fallback is out of scope.");
  Alcotest.(check int)
    "a possessive inside a quoted span does not steal the span" 0
    (status_count "the policy is 'the owners' call is deferred'"
       "The policy is out of scope.");
  Alcotest.(check int)
    "a curly possessive inside a curly span does not close it early" 0
    (status_count
       "the policy is \xE2\x80\x98the owners\xE2\x80\x99 call is \
        deferred\xE2\x80\x99"
       "The policy is out of scope.");
  Alcotest.(check int)
    "a quoted status with a possessive still reads silent" 0
    (status_count "the policy is 'the owners' deferred note'"
       "The policy is out of scope.")

(* QCKV-002: the exclusion shortcut triggers on the locked negator class,
   not the word not. Every negator spelling writes the exclusion. *)
let negation_class_exclusion () =
  List.iter
    (fun l ->
      Alcotest.(check int)
        (Printf.sprintf "%s in scope reads as an exclusion" l)
        1
        (status_count
           ("the policy is " ^ l ^ " in scope")
           "The policy is deferred."))
    [ "not"; "never"; "no longer"; "hardly"; "nowhere"; "neither" ];
  Alcotest.(check int)
    "the contracted exclusion reads as its spelled form" 1
    (status_count "the policy isn't in scope" "The policy is deferred.");
  Alcotest.(check int)
    "the positive in scope reads no exclusion" 0
    (status_count "the policy is in scope" "The policy is deferred.");
  Alcotest.(check int)
    "the out of scope spelling still reads excluded" 1
    (status_count "the policy is out of scope" "The policy is deferred.")

(* QCKV-003: the copula needle normalises case, punctuation beside the
   copula and runs of whitespace before the match. *)
let copula_surface () =
  List.iter
    (fun (name, sentence) ->
      Alcotest.(check int)
        (Printf.sprintf "the copula reads through %s" name)
        1
        (status_count sentence "The policy is out of scope."))
    [
      ("upper case", "the policy IS deferred");
      ("title case", "the policy Is deferred");
      ("a colon", "the policy is: deferred");
      ("an appositive", "the policy is, in effect, deferred");
      ("tab separators", "the policy\tis\tdeferred");
      ("a double space", "the policy is  deferred");
      ("the plain control", "the policy is deferred");
    ];
  Alcotest.(check int)
    "the upper-case copula carries the exclusion direction" 1
    (status_count "the policy IS out of scope" "The policy is deferred.")

(* QCK6-103: the degree-adverb family is transparent under negation. The
   pin reader is the red surface: not [adverb] pinned fires the false
   warning before the amendment and reads silent after. The scope reader
   already reads the family, so the cells pin it stays so. *)
let degree_adverbs =
  [
    "quite";
    "nearly";
    "almost";
    "virtually";
    "practically";
    "hardly";
    "scarcely";
  ]

let degree_adverb_family () =
  List.iter
    (fun l ->
      Alcotest.(check int)
        (Printf.sprintf "not %s pinned reads silent" l)
        0
        (pin_count ("the tool is not " ^ l ^ " pinned by this charter"));
      Alcotest.(check int)
        (Printf.sprintf "a clause lead before not %s pinned reads silent" l)
        0
        (pin_count
           ("the note is clear and the tool is not " ^ l
          ^ " pinned by this charter"));
      Alcotest.(check int)
        (Printf.sprintf "not %s deferred reads silent" l)
        0
        (status_count
           ("the policy is not " ^ l ^ " deferred")
           "The policy is out of scope."))
    degree_adverbs;
  Alcotest.(check int)
    "the affirmative quite form still claims the pin" 1
    (pin_count "the tool is quite pinned by this charter");
  Alcotest.(check int)
    "hardly keeps its negator reading on the pin surface" 0
    (pin_count "the tool is hardly pinned by this charter");
  Alcotest.(check int)
    "the not quite in scope family writes the exclusion" 1
    (status_count "the policy is not quite in scope" "The policy is deferred.")

let suite =
  ( "battery6fix3",
    [
      Alcotest.test_case "the possession boundary" `Quick possession_boundary;
      Alcotest.test_case "the negator-class exclusion" `Quick
        negation_class_exclusion;
      Alcotest.test_case "the copula match surface" `Quick copula_surface;
      Alcotest.test_case "the degree-adverb family" `Quick degree_adverb_family;
    ] )
