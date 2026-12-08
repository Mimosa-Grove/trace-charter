(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* battery5_cells - the round-5 flash arm's differential grid. Licence:
   AGPL-3.0-or-later. README pointer: the tests section.
   Why: the expansion equivalence is proven over the full contraction pair
   set in every position class the readers scan, the am copula is proven
   against the is control, and the fresh adversarial sentences pin the
   interactions the generator does not produce. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "battery5_cells: repository root not found"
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
  | None -> failwith "battery5_cells: the sources manifest did not load"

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
let temp_dir = Filename.temp_dir "trace-charter-battery5" ""

let write_temp dir name content =
  let p = Filename.concat dir name in
  let oc = open_out_bin p in
  output_string oc content;
  close_out oc;
  p

let synth_manifest dir tables documents =
  write_temp dir "sources.jdn"
    (Printf.sprintf "{:root \".\" :documents {%s} :tables [%s]}" documents
       tables)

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

let has checks class_ fragment =
  List.exists
    (fun (c : Report.check) ->
      c.Report.ch_class = class_
      && (Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot)))
    checks

(* The position-class surfaces. Each contraction family carries the
   grammatical surface the fix round's cells pinned: the copula-fused
   forms take a bare predicate, the do-support forms a bare verb, the
   perfect-auxiliary forms the participle. *)
let copula_fused = [ "isn't"; "aren't"; "wasn't"; "weren't"; "ain't" ]
let aux_have = [ "hasn't"; "haven't"; "hadn't" ]

let form c =
  if List.mem c copula_fused then Printf.sprintf "%s deferred" c
  else if List.mem c aux_have then Printf.sprintf "%s been deferred" c
  else Printf.sprintf "%s stay deferred" c

let clause_form c =
  if List.mem c copula_fused then Printf.sprintf "%s out of scope" c
  else if List.mem c aux_have then Printf.sprintf "%s been out of scope" c
  else Printf.sprintf "%s stay out of scope" c

let pin_charter value =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | none |\n\n\
   | GOT-S14 | oracle: external; unit: values. " ^ value
  ^ " | agent; section 13 | FILLED |\n\n\
     ## 13. Pins and sources\n\n\
     | pin | revision | blob or commit |\n\
     | --- | --- | --- |\n\
     | P1 the grammar | 0.1.0 | abc |\n"

let pin_dir = Filename.concat temp_dir "pin-matrix"

(* The widened differential: every contraction lexeme and its spelled form
   classify identically in every position class the readers scan. The
   spelled form is the control; a divergence is a mis-scan the raw form
   makes. *)
let contraction_position_matrix () =
  Sys.mkdir pin_dir 0o755;
  List.iter
    (fun (c, spelled) ->
      let window s =
        conflicts
          (run
             (scope_charter
                ("the showcase order " ^ s)
                "The showcase order is out of scope."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the window class reads %s as %s" c spelled)
        (window (form spelled))
        (window (form c));
      let subject s =
        conflicts
          (run
             (scope_charter
                ("the fallback that " ^ s ^ " is out of scope")
                "The fallback is deferred."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the subject class reads %s as %s" c spelled)
        (subject (form spelled))
        (subject (form c));
      let clause s =
        conflicts
          (run
             (scope_charter
                ("the fallback " ^ s ^ ", the showcase order is deferred")
                "The fallback is out of scope."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the clause class reads %s as %s" c spelled)
        (clause (clause_form spelled))
        (clause (clause_form c));
      let quoted s =
        conflicts
          (run
             (scope_charter
                (Printf.sprintf "the note is \"%s\"" s)
                "The note is out of scope."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the quoted class reads %s as %s" c spelled)
        (quoted (form spelled))
        (quoted (form c));
      let pin v =
        has
          (synth_checks pin_dir (pin_charter v) (synth_residue ()))
          "self-consistent-evidence" "claims a tool pin"
      in
      Alcotest.(check bool)
        (Printf.sprintf "the pin class reads %s as %s" c spelled)
        (pin (Printf.sprintf "the tool %s pinned by this charter" spelled))
        (pin (Printf.sprintf "the tool %s pinned by this charter" c)))
    Lexicon.contractions

(* The am copula differential: am scans like the is control in every
   position class, and the ain't expansion (am not) is the matrix's
   spelled control for the ain't row. *)
let am_copula_positions () =
  let forms =
    [
      ( "claim",
        "the showcase order %s deferred",
        "The showcase order is out of scope." );
      ( "negated",
        "the showcase order %s not deferred",
        "The showcase order is out of scope." );
      ("quoted", "the note is \"%s deferred\"", "The note is out of scope.");
      ( "subject",
        "the fallback that %s deferred is out of scope",
        "The fallback is deferred." );
      ( "clause",
        "the fallback %s out of scope, the showcase order is deferred",
        "The fallback is out of scope." );
    ]
  in
  let fill shape v =
    let i = Option.get (Config.find_sub "%s" shape) in
    String.sub shape 0 i ^ v
    ^ String.sub shape (i + 2) (String.length shape - i - 2)
  in
  List.iter
    (fun (name, shape, s8) ->
      let got = conflicts (run (scope_charter (fill shape "am") s8)) in
      let want = conflicts (run (scope_charter (fill shape "is") s8)) in
      Alcotest.(check int)
        (Printf.sprintf "the am copula reads like is in the %s class" name)
        want got)
    forms

(* The fresh adversarial sentences. Each row carries its raw scope value,
   its spelled control and the mode: `equal compares the raw form against
   the control, `silent asserts no conflict for either form. *)
let adversarial () =
  let rows =
    [
      ( "multi-contraction exclusion",
        "the fallback isn't out of scope and the showcase order isn't deferred",
        "the fallback is not out of scope and the showcase order is not \
         deferred",
        "The fallback is out of scope.",
        `equal );
      ( "multi-contraction chain",
        "the showcase order won't stay deferred and the fallback isn't out of \
         scope",
        "the showcase order will not stay deferred and the fallback is not out \
         of scope",
        "The fallback is deferred.",
        `equal );
      ( "multi-contraction perfect",
        "the fallback hasn't been pinned and the showcase order wasn't deferred",
        "the fallback has not been pinned and the showcase order was not \
         deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "multi-contraction triple",
        "the fast path can't be pinned, the showcase order won't stay deferred \
         and the fallback isn't out of scope",
        "the fast path can not be pinned, the showcase order will not stay \
         deferred and the fallback is not out of scope",
        "The fallback is deferred.",
        `equal );
      ( "nested quoted contraction",
        "the note is \"the policy is \"isn't deferred\"\"",
        "the note is \"the policy is \"is not deferred\"\"",
        "The note is out of scope.",
        `equal );
      ( "quoted claim inside a negated exclusion",
        "the fallback is not \"the showcase order is deferred\"",
        "the fallback is not \"the showcase order is deferred\"",
        "The fallback is out of scope.",
        `silent );
      ( "contraction inside an inner quote",
        "the policy is \"isn't deferred\"",
        "the policy is \"is not deferred\"",
        "The policy is out of scope.",
        `equal );
      ( "possessive inside a quote",
        "the note is \"the policy's scope\"",
        "the note is \"the policy's scope\"",
        "The note is out of scope.",
        `silent );
      ( "hedge after negator",
        "the showcase order is not possibly deferred",
        "the showcase order is not possibly deferred",
        "The showcase order is out of scope.",
        `silent );
      ( "contraction with hedge after negator",
        "the showcase order isn't possibly deferred",
        "the showcase order is not possibly deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "hedge before negator",
        "the showcase order is possibly not deferred",
        "the showcase order is not deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "second hedge after negator",
        "the showcase order is not possibly certainly deferred",
        "the showcase order is not possibly certainly deferred",
        "The showcase order is out of scope.",
        `silent );
      ( "compound subject contraction chain",
        "the showcase order and the fast path aren't deferred, the fallback is \
         deferred",
        "the showcase order and the fast path are not deferred, the fallback \
         is deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "compound subject with perfect contraction",
        "the showcase order and the fast path are not deferred; the fallback \
         hasn't been pinned",
        "the showcase order and the fast path are not deferred; the fallback \
         has not been pinned",
        "The showcase order is out of scope.",
        `equal );
      ( "three-member compound negated exclusion",
        "the showcase order, the fast path and the fallback aren't out of scope",
        "the showcase order, the fast path and the fallback are not out of \
         scope",
        "The showcase order is out of scope.",
        `equal );
      ( "compound subject do-support chain",
        "the showcase order and the fast path won't stay deferred, the \
         fallback is deferred",
        "the showcase order and the fast path will not stay deferred, the \
         fallback is deferred",
        "The showcase order is out of scope.",
        `equal );
    ]
  in
  List.iter
    (fun (label, raw, control, s8, mode) ->
      match mode with
      | `equal ->
          let got = conflicts (run (scope_charter raw s8)) in
          let want = conflicts (run (scope_charter control s8)) in
          Alcotest.(check int)
            (Printf.sprintf "the adversarial row %s reads as its control" label)
            want got
      | `silent ->
          Alcotest.(check int)
            (Printf.sprintf "the adversarial row %s stays silent" label)
            0
            (conflicts (run (scope_charter raw s8))))
    rows

let adversarial_owner () =
  let owners scope =
    count
      (run (scope_charter scope "The showcase order is out of scope."))
      "no sentence names its owner"
  in
  Alcotest.(check int)
    "the clause-final dash owner fires no owner check" 0
    (owners "the showcase order is deferred - the project owner");
  Alcotest.(check int)
    "the clause-final semicolon owner fires no owner check" 0
    (owners "the showcase order is deferred; the project owner owns it");
  Alcotest.(check int)
    "the contraction owner clause reads as its spelled control"
    (owners "the showcase order is not deferred - the project owner owns it")
    (owners "the showcase order isn't deferred - the project owner owns it");
  Alcotest.(check int)
    "the axis list with no owner prose stays flagged" 1
    (owners "the showcase order is deferred with owner; routing: named owner.")

let pin_range_quoted () =
  let charter citation =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     ## 13. The pins\n\n\
     | id | decision | axis | criterion | verdict | citation |\n\
     | --- | --- | --- | --- | --- | --- |\n\
     | D1 | the layer is a non-goal | x | none | none | " ^ citation ^ " |\n"
  in
  Alcotest.(check int)
    "a quoted pin range declares its pins like the plain range" 0
    (count (run (charter "P1-P5")) "does not declare");
  Alcotest.(check int)
    "a quoted single pin declares like the plain pin" 0
    (count (run (charter "\"P1\"")) "does not declare");
  let decision decision =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     ## 13. The pins\n\n\
     | id | decision | axis | criterion | verdict | citation |\n\
     | --- | --- | --- | --- | --- | --- |\n\
     | D1 | " ^ decision ^ " | x | none | none | P1-P5 |\n"
  in
  Alcotest.(check int)
    "a contraction in the pin decision reads as its spelled control"
    (count (run (decision "the layer is not a non-goal")) "does not declare")
    (count (run (decision "the layer isn't a non-goal")) "does not declare")

(* The am copula in first-person subject position: the plain, negated and
   quoted classes read like the is control. The relative-clause class
   diverges (am fires where is stays silent); the divergence routes with
   the clause-split semantics ruling (QCK4-105) and is not pinned here. *)
let am_subject_positions () =
  Alcotest.(check int)
    "the first-person am subject reads like the is control"
    (conflicts (run (scope_charter "I is deferred" "I is out of scope.")))
    (conflicts (run (scope_charter "I am deferred" "I am out of scope.")));
  Alcotest.(check int)
    "the first-person negated am subject carries no conflict" 0
    (conflicts (run (scope_charter "I am not deferred" "I am out of scope.")));
  Alcotest.(check int)
    "the quoted first-person am reads like the is control"
    (conflicts
       (run
          (scope_charter "the note is \"I is deferred\""
             "The note is out of scope.")))
    (conflicts
       (run
          (scope_charter "the note is \"I am deferred\""
             "The note is out of scope.")))

let suite =
  ( "battery5",
    [
      Alcotest.test_case "the contraction position matrix" `Quick
        contraction_position_matrix;
      Alcotest.test_case "the am copula reads like is in every class" `Quick
        am_copula_positions;
      Alcotest.test_case "the fresh adversarial sentences" `Quick adversarial;
      Alcotest.test_case "the clause-final owner forms" `Quick adversarial_owner;
      Alcotest.test_case "the quoted pin ranges" `Quick pin_range_quoted;
      Alcotest.test_case "the am subject positions" `Quick am_subject_positions;
    ] )
