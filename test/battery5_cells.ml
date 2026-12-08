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

(* The contraction families. The surface is a property of the FAMILY, so a
   spelled control is built with the same surface as the raw form it
   controls (QCK5S-002): the builder takes the family, never the lexeme.
   The copula-fused forms take a bare predicate, the do-support forms a
   bare verb, the perfect-auxiliary forms the participle. *)
let copula_fused = [ "isn't"; "aren't"; "wasn't"; "weren't"; "ain't" ]
let aux_have = [ "hasn't"; "haven't"; "hadn't" ]

(* The curly apostrophe glyph (U+2019). The QCK6-104 ruling makes the
   expansion match both marks, so the oracle carries a curly variant of
   every straight pair. The glyph transform is spelled here once. *)
let curly = "\xE2\x80\x99"
let is_curly c = Option.is_some (Config.find_sub curly c)
let curly_of c = String.concat curly (String.split_on_char '\'' c)

let straighten c =
  let b = Buffer.create (String.length c) in
  let n = String.length c in
  let i = ref 0 in
  while !i < n do
    if !i + 3 <= n && String.sub c !i 3 = curly then (
      Buffer.add_char b '\'';
      i := !i + 3)
    else (
      Buffer.add_char b c.[!i];
      incr i)
  done;
  Buffer.contents b

let family c =
  let c = straighten c in
  if List.mem c copula_fused then `copula_fused
  else if List.mem c aux_have then `aux_have
  else `do_support

let surface fam x =
  match fam with
  | `copula_fused -> x ^ " deferred"
  | `aux_have -> x ^ " been deferred"
  | `do_support -> x ^ " stay deferred"

let nsurface fam x =
  match fam with
  | `copula_fused -> x ^ " out of scope"
  | `aux_have -> x ^ " been out of scope"
  | `do_support -> x ^ " stay out of scope"

let check_lines checks =
  List.map
    (fun (c : Report.check) ->
      Printf.sprintf "%s|%s|%s" c.Report.ch_class c.Report.ch_slot
        c.Report.ch_message)
    checks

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

(* The independent spelling oracle (QCK5S-001). The differential's controls
   derive from this table, never from lexicons/contractions.txt: the table
   under test cannot be its own oracle. The pairs are transcribed from the
   round-5 strong arm's record (the 22-row contraction table) and are
   cross-checked against the locked lexicon at test time; a mismatch fails
   the suite loudly. *)
let spelled_table =
  [
    ("isn't", "is not");
    ("aren't", "are not");
    ("wasn't", "was not");
    ("weren't", "were not");
    ("don't", "do not");
    ("doesn't", "does not");
    ("didn't", "did not");
    ("can't", "can not");
    ("won't", "will not");
    ("shouldn't", "should not");
    ("wouldn't", "would not");
    ("couldn't", "could not");
    ("mustn't", "must not");
    ("hasn't", "has not");
    ("haven't", "have not");
    ("hadn't", "had not");
    ("needn't", "need not");
    ("mightn't", "might not");
    ("oughtn't", "ought not");
    ("daren't", "dare not");
    ("shan't", "shall not");
    ("ain't", "am not");
    (* The curly-apostrophe variants, added under the QCK6-104 ruling
       (owner, 2026-12-08): the expansion matches both marks. *)
    ("isn\xE2\x80\x99t", "is not");
    ("aren\xE2\x80\x99t", "are not");
    ("wasn\xE2\x80\x99t", "was not");
    ("weren\xE2\x80\x99t", "were not");
    ("don\xE2\x80\x99t", "do not");
    ("doesn\xE2\x80\x99t", "does not");
    ("didn\xE2\x80\x99t", "did not");
    ("can\xE2\x80\x99t", "can not");
    ("won\xE2\x80\x99t", "will not");
    ("shouldn\xE2\x80\x99t", "should not");
    ("wouldn\xE2\x80\x99t", "would not");
    ("couldn\xE2\x80\x99t", "could not");
    ("mustn\xE2\x80\x99t", "must not");
    ("hasn\xE2\x80\x99t", "has not");
    ("haven\xE2\x80\x99t", "have not");
    ("hadn\xE2\x80\x99t", "had not");
    ("needn\xE2\x80\x99t", "need not");
    ("mightn\xE2\x80\x99t", "might not");
    ("oughtn\xE2\x80\x99t", "ought not");
    ("daren\xE2\x80\x99t", "dare not");
    ("shan\xE2\x80\x99t", "shall not");
    ("ain\xE2\x80\x99t", "am not");
  ]

let spelled_oracle () =
  let straight_rows =
    List.filter (fun (c, _) -> not (is_curly c)) spelled_table
  in
  let curly_rows = List.filter (fun (c, _) -> is_curly c) spelled_table in
  Alcotest.(check int)
    "the independent spelling table carries 22 straight rows" 22
    (List.length straight_rows);
  Alcotest.(check int)
    "the independent spelling table carries 22 curly variants" 22
    (List.length curly_rows);
  Alcotest.(check int)
    "the independent spelling table carries 44 rows" 44
    (List.length spelled_table);
  Alcotest.(check bool)
    "the straight rows match the locked lexicon" true
    (List.length straight_rows = List.length Lexicon.contractions
    && List.for_all2
         (fun (c1, s1) (c2, s2) -> c1 = c2 && s1 = s2)
         straight_rows Lexicon.contractions);
  Alcotest.(check bool)
    "each curly variant is its straight pair with the curly mark" true
    (List.length curly_rows = List.length straight_rows
    && List.for_all2
         (fun (c1, s1) (c2, s2) -> c2 = curly_of c1 && s1 = s2)
         straight_rows curly_rows)

let ensure_pin_dir () =
  if not (Sys.file_exists pin_dir) then Sys.mkdir pin_dir 0o755

(* The corrected differential (QCK5S-001, QCK5S-002). For every row of the
   independent table the raw surface and its spelled control - the raw
   surface with the contraction token replaced by the spelled form - must
   classify identically in every position class: the window, the clause
   lead, the clause tail, the subject, the quoted span, the hedge window
   and the owner clause on the check lines, the pin claim through the
   synthetic manifest harness. Returns the number of diverging cells over
   22 rows x 8 classes; the empty pair list is refused, so an emptied
   table can never read as a vacuous pass. *)
let differential rows =
  if rows = [] then
    failwith "the contraction differential ran on an empty pair list";
  ensure_pin_dir ();
  let divergences = ref 0 in
  let scope_classes =
    [
      ( "window",
        fun fam x ->
          scope_charter
            ("the showcase order " ^ surface fam x)
            "The showcase order is out of scope." );
      ( "clause lead",
        fun fam x ->
          scope_charter
            ("the fallback " ^ nsurface fam x)
            "The fallback is deferred." );
      ( "clause tail",
        fun fam x ->
          scope_charter
            ("the showcase order is deferred, the fallback " ^ nsurface fam x)
            "The fallback is out of scope." );
      ( "subject",
        fun fam x ->
          scope_charter
            ("the fallback that " ^ surface fam x ^ " is out of scope")
            "The fallback is deferred." );
      ( "quoted span",
        fun fam x ->
          scope_charter
            ("the note is \"" ^ surface fam x ^ "\"")
            "The note is out of scope." );
      ( "hedge window",
        fun _fam x ->
          scope_charter
            ("the showcase order " ^ x ^ " currently deferred")
            "The showcase order is out of scope." );
      ( "owner clause",
        fun fam x ->
          scope_charter
            ("the showcase order " ^ surface fam x ^ " - the project owner")
            "The showcase order is out of scope." );
    ]
  in
  List.iter
    (fun (name, make) ->
      List.iter
        (fun (c, spelled) ->
          let raw = check_lines (run (make (family c) c)) in
          let ctl = check_lines (run (make (family c) spelled)) in
          if raw <> ctl then (
            incr divergences;
            Printf.printf "DIVERGENCE the %s reads %s as %s\n" name c spelled))
        rows)
    scope_classes;
  List.iter
    (fun (c, spelled) ->
      let pin v =
        check_lines
          (synth_checks pin_dir
             (pin_charter
                (Printf.sprintf "the tool %s pinned by this charter" v))
             (synth_residue ()))
      in
      let raw = pin c and ctl = pin spelled in
      if raw <> ctl then (
        incr divergences;
        Printf.printf "DIVERGENCE the pin claim class reads %s as %s\n" c
          spelled))
    rows;
  !divergences

let contraction_differential () =
  Alcotest.(check int)
    "the contraction differential reports 0 divergences over 352 cells" 0
    (differential spelled_table)

(* The mutant cells (QCK5S-001). The strong arm's evidence: the landed
   matrix stayed green under the aren't -> are mutation while its control
   came from the same row. The corrected differential reads the mutation
   red: the corrupted expectation diverges from the raw surface's run, and
   an emptied pair list is refused instead of passing zero cells. *)
let differential_mutants () =
  Alcotest.(check bool)
    "the aren't -> are mutation turns the differential red" true
    (differential [ ("aren't", "are") ] > 0);
  let emptied =
    match try Ok (differential []) with Failure _ -> Error () with
    | Error _ -> true
    | Ok _ -> false
  in
  Alcotest.(check bool)
    "the emptied-table case fails the differential loudly" true emptied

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

(* The dual-mark apostrophe expansion (QCK6-104 ruling): a curly
   contraction reads as its spelled control and as its straight twin. *)
let pin_count value =
  ensure_pin_dir ();
  count
    (synth_checks pin_dir
       (pin_charter ("the tool " ^ value ^ " pinned by this charter"))
       (synth_residue ()))
    "claims a tool pin"

let dual_mark_expansion () =
  Alcotest.(check int)
    "a curly-apostrophe contraction reads as its spelled control"
    (pin_count "is not")
    (pin_count "isn\xE2\x80\x99t");
  Alcotest.(check int)
    "the straight and curly marks read the same pin claim" (pin_count "isn't")
    (pin_count "isn\xE2\x80\x99t");
  Alcotest.(check int)
    "the curly contraction reads as its spelled control in the window"
    (conflicts
       (run
          (scope_charter "the showcase order is not deferred"
             "The showcase order is out of scope.")))
    (conflicts
       (run
          (scope_charter "the showcase order isn\xE2\x80\x99t deferred"
             "The showcase order is out of scope.")))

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
      Alcotest.test_case "the independent spelling oracle" `Quick spelled_oracle;
      Alcotest.test_case "the contraction differential" `Quick
        contraction_differential;
      Alcotest.test_case "the differential's mutant cells" `Quick
        differential_mutants;
      Alcotest.test_case "the am copula reads like is in every class" `Quick
        am_copula_positions;
      Alcotest.test_case "the fresh adversarial sentences" `Quick adversarial;
      Alcotest.test_case "the clause-final owner forms" `Quick adversarial_owner;
      Alcotest.test_case "the quoted pin ranges" `Quick pin_range_quoted;
      Alcotest.test_case "the dual-mark apostrophe expansion" `Quick
        dual_mark_expansion;
      Alcotest.test_case "the am subject positions" `Quick am_subject_positions;
    ] )
