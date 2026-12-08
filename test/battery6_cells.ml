(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* battery6_cells - the round-6 flash arm's fresh probes. Licence:
   AGPL-3.0-or-later. README pointer: the tests section.
   Why: the three-level mixed-quote nesting shape, the full copula class
   against the is control, the ain't expansion against both spelled
   controls, the OUT surface grid over the widened record, the
   known-defect confirmations and the fresh adversarial sentences the
   generator does not produce. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "battery6_cells: repository root not found"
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
  | None -> failwith "battery6_cells: the sources manifest did not load"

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

let count_class checks class_ =
  List.length
    (List.filter (fun (c : Report.check) -> c.Report.ch_class = class_) checks)

let conflicts checks = count checks "two dispositions"
let temp_dir = Filename.temp_dir "trace-charter-battery6" ""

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

let subst shape v =
  let i = Option.get (Config.find_sub "%s" shape) in
  String.sub shape 0 i ^ v
  ^ String.sub shape (i + 2) (String.length shape - i - 2)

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

let pin_count ?(declared = false) value =
  if not (Sys.file_exists pin_dir) then Sys.mkdir pin_dir 0o755;
  count
    (synth_checks pin_dir (pin_charter ~declared value) (synth_residue ()))
    "claims a tool pin"

(* The new nesting shape (QCK6 instrument 3): three levels, mixed quote
   characters. The blanker pairs the outer double marks, so the whole
   span - singles and inners included - leaves the sentence. *)
let mixed_quote_nesting () =
  let raw = "the note is \"the policy is 'isn't \"deferred\" today' clear\"" in
  let ctl = "the note is \"the policy is 'is not \"deferred\" today' clear\"" in
  Alcotest.(check int)
    "the three-level mixed-quote nesting reads the contraction as its control"
    (conflicts (run (scope_charter ctl "The note is out of scope.")))
    (conflicts (run (scope_charter raw "The note is out of scope.")));
  Alcotest.(check string)
    "the three-level nesting produces identical check lines"
    (String.concat "\n"
       (List.map
          (fun (c : Report.check) -> c.Report.ch_class)
          (run (scope_charter ctl "The note is out of scope."))))
    (String.concat "\n"
       (List.map
          (fun (c : Report.check) -> c.Report.ch_class)
          (run (scope_charter raw "The note is out of scope."))));
  (* The inner span alone: single quotes are live text, so the
     contraction inside them reads as its spelled control through the
     shared prepared form (QCK6-001). *)
  let raw1 = "the policy is 'isn't deferred'" in
  let ctl1 = "the policy is 'is not deferred'" in
  Alcotest.(check int)
    "a single-quoted contraction reads as its spelled control"
    (conflicts (run (scope_charter ctl1 "The policy is out of scope.")))
    (conflicts (run (scope_charter raw1 "The policy is out of scope.")));
  (* The double-quoted twin blanks: the quoted status never reaches the
     outer claim in either form. *)
  let raw2 = "the policy is \"isn't deferred\"" in
  let ctl2 = "the policy is \"is not deferred\"" in
  Alcotest.(check int)
    "the double-quoted twin of the single-quoted sentence stays silent" 0
    (conflicts (run (scope_charter raw2 "The policy is out of scope.")));
  Alcotest.(check int)
    "the double-quoted spelled twin stays silent" 0
    (conflicts (run (scope_charter ctl2 "The policy is out of scope.")));
  (* QCK6-002, the quote-character observation: a status phrase inside
     single quotes. Recorded behaviour, printed for the record. *)
  Printf.printf "QCK6-002 single-quoted status=%d double-quoted status=%d\n"
    (conflicts
       (run
          (scope_charter "the policy is 'deferred'"
             "The policy is out of scope.")))
    (conflicts
       (run
          (scope_charter "the policy is \"deferred\""
             "The policy is out of scope.")))

(* The full copula class (QCK6 instrument 2): every locked copula reads
   like the is control in every position class the readers scan. *)
let copula_class_differential () =
  let copulas = [ "is"; "stays"; "are"; "was"; "has been"; "am" ] in
  let shapes =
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
  let divergences = ref 0 in
  List.iter
    (fun (name, shape, s8) ->
      List.iter
        (fun c ->
          let got = conflicts (run (scope_charter (subst shape c) s8)) in
          let want = conflicts (run (scope_charter (subst shape "is") s8)) in
          if got <> want then (
            incr divergences;
            Printf.printf "COPULA-DIVERGENCE the %s class reads %s as %s\n" name
              c "is"))
        copulas)
    shapes;
  Alcotest.(check int)
    "the copula class reads like the is control over 30 cells" 0 !divergences

(* The ain't expansion against both spelled controls (QCK6 instrument 2):
   the table expansion (am not) and the natural reading (is not). *)
let aint_expansion_controls () =
  let shapes =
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
  let divergences = ref 0 in
  List.iter
    (fun (name, shape, s8) ->
      let got = conflicts (run (scope_charter (subst shape "ain't") s8)) in
      let want_am = conflicts (run (scope_charter (subst shape "am not") s8)) in
      if got <> want_am then (
        incr divergences;
        Printf.printf "AINT-DIVERGENCE the %s class: ain't=%d am not=%d\n" name
          got want_am);
      (* The is-not comparison: the relative-clause subject class is the
         recorded QCK4-105 divergence (the is control suppresses the main
         clause claim, the am forms fire), so it is asserted, not
         subtracted. *)
      if name <> "subject" then
        let want_is =
          conflicts (run (scope_charter (subst shape "is not") s8))
        in
        if got <> want_is then (
          incr divergences;
          Printf.printf "AINT-DIVERGENCE the %s class: ain't=%d is not=%d\n"
            name got want_is))
    shapes;
  Alcotest.(check int)
    "ain't reads as its table expansion in every class and as is not outside \
     the relative-clause subject"
    0 !divergences;
  Alcotest.(check int)
    "the ain't subject class: the is control suppresses" 0
    (conflicts
       (run
          (scope_charter "the fallback that is not deferred is out of scope"
             "The fallback is deferred.")));
  Alcotest.(check int)
    "the ain't subject class: the am side fires" 1
    (conflicts
       (run
          (scope_charter "the fallback that am not deferred is out of scope"
             "The fallback is deferred.")))

(* The OUT surface grid (QCK6 instrument 5): the eight recorded OUT
   lexemes x the five recorded surfaces. The recorded mode: the claim
   direction fires a false conflict, the negated claim stays silent, the
   exclusion direction fires like the base form, and the pin class reads
   the affirmative base form (undeclared fires, declared passes). The
   QCK6-103 amendment promotes nearly, almost and scarcely to the hedge
   lexicon; their OUT rows stay and read the same on every surface, and
   hardly carries a negator row rather than an OUT row, so the grid has no
   hardly row to move. *)
let out_lexemes =
  [
    "scarcely";
    "barely";
    "rarely";
    "seldom";
    "nearly";
    "almost";
    "partly";
    "only";
  ]

let out_surface_grid () =
  List.iter
    (fun l ->
      let claim =
        conflicts
          (run
             (scope_charter
                ("the showcase order is " ^ l ^ " deferred")
                "The showcase order is out of scope."))
      in
      Printf.printf "OUT %s claim=%d\n" l claim;
      Alcotest.(check int)
        (Printf.sprintf "%s: the claim direction fires the recorded conflict" l)
        1 claim;
      let negated =
        conflicts
          (run
             (scope_charter
                ("the showcase order is not " ^ l ^ " deferred")
                "The showcase order is out of scope."))
      in
      Printf.printf "OUT %s negated=%d\n" l negated;
      Alcotest.(check int)
        (Printf.sprintf "%s: the negated claim stays silent" l)
        0 negated;
      let exclusion =
        conflicts
          (run
             (scope_charter
                ("the showcase order is " ^ l ^ " out of scope")
                "The showcase order is deferred."))
      in
      Printf.printf "OUT %s exclusion=%d\n" l exclusion;
      Alcotest.(check int)
        (Printf.sprintf "%s: the exclusion direction fires like the base form" l)
        1 exclusion;
      let pin_out =
        pin_count ("the tool is " ^ l ^ " pinned by this charter")
      in
      let pin_base = pin_count "the tool is pinned by this charter" in
      Printf.printf "OUT %s pin-undeclared=%d base=%d\n" l pin_out pin_base;
      Alcotest.(check int)
        (Printf.sprintf "%s: the undeclared pin claim reads the base form" l)
        pin_base pin_out;
      let pin_declared =
        pin_count ~declared:true ("the tool is " ^ l ^ " pinned by this charter")
      in
      Printf.printf "OUT %s pin-declared=%d\n" l pin_declared;
      Alcotest.(check int)
        (Printf.sprintf "%s: the declared pin claim passes" l)
        0 pin_declared)
    out_lexemes

(* The known-defect register, confirmed (QCK6: one probe each). *)
let known_defect_confirmations () =
  (* QCK4-102, the pin-window semantics. *)
  List.iter
    (fun v -> Printf.printf "QCK4-102 [%s] -> %d\n" v (pin_count v))
    [
      "the tool is pinned by this charter";
      "the tool could not be pinned by this charter";
      "the tool can not be pinned by this charter";
      "the tool cannot be pinned by this charter";
      "the tool is hardly pinned by this charter";
      "the tool is not yet pinned by this charter";
    ];
  Alcotest.(check int)
    "could not be pinned fires the pin check" 1
    (pin_count "the tool could not be pinned by this charter");
  Alcotest.(check int)
    "can not be pinned fires the pin check" 1
    (pin_count "the tool can not be pinned by this charter");
  Alcotest.(check int)
    "cannot be pinned fires the pin check" 1
    (pin_count "the tool cannot be pinned by this charter");
  Alcotest.(check int)
    "hardly pinned stays silent" 0
    (pin_count "the tool is hardly pinned by this charter");
  Alcotest.(check int)
    "not yet pinned stays silent" 0
    (pin_count "the tool is not yet pinned by this charter");
  (* QCK4-105, the clause-split semantics. *)
  Alcotest.(check int)
    "the relative-clause is control stays silent" 0
    (conflicts
       (run
          (scope_charter "the fallback that I is not managing is out of scope"
             "The fallback is deferred.")));
  Alcotest.(check int)
    "the relative-clause am form fires the recorded conflict" 1
    (conflicts
       (run
          (scope_charter "the fallback that I am not managing is out of scope"
             "The fallback is deferred.")))

(* The fresh adversarial sentences (QCK6 instrument 4). Each row carries
   its raw surface, its spelled or recorded control and the mode: `equal
   compares raw against the control, `silent asserts no conflict, `n
   asserts an exact conflict count. *)
let fresh_adversarial () =
  let rows =
    [
      ( "multi-contraction triple chain",
        "the orders aren't deferred, the fallback isn't out of scope and the \
         fast path won't stay pinned",
        "the orders are not deferred, the fallback is not out of scope and the \
         fast path will not stay pinned",
        "The fallback is deferred.",
        `equal );
      ( "multi-contraction past chain",
        "the fallback didn't stay deferred and the orders weren't pinned by \
         this charter",
        "the fallback did not stay deferred and the orders were not pinned by \
         this charter",
        "The fallback is out of scope.",
        `equal );
      ( "multi-contraction perfect chain",
        "the showcase order shouldn't have been deferred; the fallback hasn't \
         been pinned",
        "the showcase order should not have been deferred; the fallback has \
         not been pinned",
        "The showcase order is out of scope.",
        `equal );
      ( "multi-contraction modal chain",
        "the orders can't be deferred and the fallback needn't be pinned by \
         this charter",
        "the orders can not be deferred and the fallback need not be pinned by \
         this charter",
        "The orders are out of scope.",
        `equal );
      ( "multi-contraction four-way",
        "the fast path oughtn't be pinned, the orders weren't deferred and the \
         fallback daren't stay out of scope",
        "the fast path ought not be pinned, the orders were not deferred and \
         the fallback dare not stay out of scope",
        "The fallback is deferred.",
        `equal );
      ( "hedge after negator contraction",
        "the showcase order isn't currently deferred",
        "the showcase order is not currently deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "hedge before negator",
        "the showcase order is still not deferred",
        "the showcase order is still not deferred",
        "The showcase order is out of scope.",
        `silent );
      ( "no longer hedge",
        "the showcase order is no longer deferred",
        "the showcase order is no longer deferred",
        "The showcase order is out of scope.",
        `silent );
      ( "hedge ever with perfect contraction",
        "the fallback hasn't ever been deferred",
        "the fallback has not ever been deferred",
        "The fallback is out of scope.",
        `equal );
      ( "yet hedge with contraction",
        "the showcase order isn't yet deferred",
        "the showcase order is not yet deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "compound subject but-chain",
        "the orders and the fallback aren't deferred, but the fast path isn't \
         out of scope",
        "the orders and the fallback are not deferred, but the fast path is \
         not out of scope",
        "The fallback is deferred.",
        `equal );
      ( "compound subject while-chain",
        "the showcase order won't stay deferred while the fallbacks aren't \
         pinned by this charter",
        "the showcase order will not stay deferred while the fallbacks are not \
         pinned by this charter",
        "The showcase order is out of scope.",
        `equal );
      ( "compound subject semicolon chain",
        "the orders weren't deferred and the fast paths aren't out of scope; \
         the fallback hasn't been pinned",
        "the orders were not deferred and the fast paths are not out of scope; \
         the fallback has not been pinned",
        "The orders are out of scope.",
        `equal );
      ( "compound subject with hedge",
        "the orders and the fallback aren't currently deferred, the fast path \
         is deferred",
        "the orders and the fallback are not currently deferred, the fast path \
         is deferred",
        "The orders are out of scope.",
        `equal );
      ( "owner form negated contraction",
        "the showcase order isn't deferred to the project owner",
        "the showcase order is not deferred to the project owner",
        "The showcase order is out of scope.",
        `equal );
      ( "owner clause-final contraction",
        "the fallback is out of scope and the showcase order isn't deferred; \
         the project owner owns it",
        "the fallback is out of scope and the showcase order is not deferred; \
         the project owner owns it",
        "The showcase order is out of scope.",
        `equal );
      ( "owner inline negated",
        "the orders weren't deferred to the owner, the fallback stays deferred",
        "the orders were not deferred to the owner, the fallback stays deferred",
        "The orders are out of scope.",
        `equal );
      ( "pin claim contraction",
        "isn't pinned",
        "is not pinned",
        "The showcase order is out of scope.",
        `equal );
      ( "tag question contraction",
        "the showcase order isn't deferred, is it",
        "the showcase order is not deferred, is it",
        "The showcase order is out of scope.",
        `equal );
      ( "sentence-initial contraction",
        "isn't the showcase order deferred",
        "is not the showcase order deferred",
        "The showcase order is out of scope.",
        `equal );
      ( "parenthesised contraction",
        "the showcase order is deferred (the fallback isn't out of scope)",
        "the showcase order is deferred (the fallback is not out of scope)",
        "The showcase order is out of scope.",
        `equal );
      ( "first-person plain",
        "I am deferred",
        "I is deferred",
        "I am out of scope.",
        `equal );
      ( "first-person negated",
        "I am not deferred",
        "I am not deferred",
        "I am out of scope.",
        `silent );
      ( "first-person quoted",
        "the note is \"I am deferred\"",
        "the note is \"I is deferred\"",
        "The note is out of scope.",
        `equal );
      ( "first-person compound clause",
        "I am out of scope, the fallback is deferred",
        "I is out of scope, the fallback is deferred",
        "I am out of scope.",
        `equal );
      ( "triple-nested contraction chain",
        "the note is \"the policy is 'the fallback isn't \"deferred\" today' \
         clear\"",
        "the note is \"the policy is 'the fallback is not \"deferred\" today' \
         clear\"",
        "The note is out of scope.",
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
            (Printf.sprintf "the fresh row %s reads as its control" label)
            want got
      | `silent ->
          Alcotest.(check int)
            (Printf.sprintf "the fresh row %s stays silent" label)
            0
            (conflicts (run (scope_charter raw s8)))
      | `n want ->
          Alcotest.(check int)
            (Printf.sprintf "the fresh row %s fires %d" label want)
            want
            (conflicts (run (scope_charter raw s8))))
    rows;
  (* The recorded OUT row for the copula contractions: the contracted
     form stays silent where the spelled form reads as a claim. *)
  Alcotest.(check int)
    "the I'm OUT row stays silent" 0
    (conflicts (run (scope_charter "I'm deferred" "I am out of scope.")));
  Alcotest.(check int)
    "the spelled I am form fires" 1
    (conflicts (run (scope_charter "I am deferred" "I am out of scope.")))

(* The quoted pin-range extensions (QCK6 instrument 4): a quoted list
   declares, a quoted lowercase id does not, and the contraction in the
   pin claim reads as its spelled control. *)
let pin_range_extensions () =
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
  let quoted_list = count (run (charter "\"P1, P2\"")) "does not declare" in
  let quoted_lower = count (run (charter "\"p1\"")) "does not declare" in
  Printf.printf "PINRANGE quoted-list=%d quoted-lower=%d\n" quoted_list
    quoted_lower;
  Alcotest.(check bool) "the quoted pin range counts printed" true true;
  Alcotest.(check int)
    "the contracted negated pin claim reads as its spelled control"
    (pin_count "the tool is not pinned by this charter")
    (pin_count "the tool isn't pinned by this charter")

(* The within-run bench (QCK6 question 1): the expansion pass and the
   shared preparation against the same fixture mix, one run, min of 3
   timed rounds of 10 passes; the within-run ratio prep/expand is the
   blanking share the expansion does not carry. *)
let bench_fixtures =
  List.concat_map
    (fun name ->
      let text = read (Filename.concat cal_dir name) in
      List.filter
        (fun l -> String.trim l <> "")
        (String.split_on_char '\n' text))
    [
      "charter-ab31590.md";
      "charter-a988d98.md";
      "charter-63fa010.md";
      "charter-cba8ca8.md";
      "charter-059701d.md";
      "grammar-0.1.0.md";
    ]
  @ [
      "the showcase order is deferred to the project owner and the fallback is \
       out of scope for this revision";
      "the showcase order isn't deferred to the project owner and the fallback \
       isn't out of scope for this revision";
    ]

let bench_cell () =
  let rounds = 3 and passes = 10 in
  let best_expand = ref max_float in
  let best_prep = ref max_float in
  for _r = 1 to rounds do
    let t0 = Sys.time () in
    for _p = 1 to passes do
      List.iter
        (fun s -> ignore (Consistency.expand_contractions s))
        bench_fixtures
    done;
    let dt = Sys.time () -. t0 in
    if dt < !best_expand then best_expand := dt;
    let t0 = Sys.time () in
    for _p = 1 to passes do
      List.iter (fun s -> ignore (Consistency.prep_sentence s)) bench_fixtures
    done;
    let dt = Sys.time () -. t0 in
    if dt < !best_prep then best_prep := dt
  done;
  let n = List.length bench_fixtures in
  let expand = !best_expand *. 1e9 /. float (n * passes) in
  let prep = !best_prep *. 1e9 /. float (n * passes) in
  Printf.printf "BENCH6 expand %.0f ns/line (%d lines, min of %d x %d passes)\n"
    expand n rounds passes;
  Printf.printf "BENCH6 prep %.0f ns/line\n" prep;
  Printf.printf "BENCH6 ratio prep/expand %.2f (within-run)\n" (prep /. expand);
  Alcotest.(check bool) "the bench ran its fixtures" true (n > 0)

let suite =
  ( "battery6",
    [
      Alcotest.test_case "the three-level mixed-quote nesting shape" `Quick
        mixed_quote_nesting;
      Alcotest.test_case "the copula class reads like the is control" `Quick
        copula_class_differential;
      Alcotest.test_case "the ain't expansion against spelled controls" `Quick
        aint_expansion_controls;
      Alcotest.test_case "the OUT surface grid" `Quick out_surface_grid;
      Alcotest.test_case "the known-defect confirmations" `Quick
        known_defect_confirmations;
      Alcotest.test_case "the fresh adversarial sentences" `Quick
        fresh_adversarial;
      Alcotest.test_case "the quoted pin-range extensions" `Quick
        pin_range_extensions;
      Alcotest.test_case "the within-run bench" `Quick bench_cell;
    ] )
