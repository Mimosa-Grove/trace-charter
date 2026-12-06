(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* classes_cells - the P5 differential cells for Classes and the citation
   differential. Licence: AGPL-3.0-or-later. README pointer: the what it checks
   section.
   Why: every expected line is captured from the reference tree, so the
   port proves agreement with the certified class and citation outcomes. *)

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

let finding_fields cls case (f : Report.finding) =
  [
    "finding";
    case;
    cls;
    Kinds.string_of_fault_kind f.Report.kind;
    f.Report.slot;
    f.Report.subkind;
    string_of_int f.Report.line;
    f.Report.message;
  ]

let refusal_fields cls case (r : Kinds.refusal) =
  [
    "refusal";
    case;
    cls;
    Kinds.string_of_refusal_kind r.Kinds.kind;
    Kinds.string_of_stage r.Kinds.stage;
    r.Kinds.path;
    r.Kinds.reason;
  ]

let charter_pairs () =
  let cfg =
    Config.document_config (doc_text "vendor/charter.md") (grammar ())
  in
  cfg.Config.dc_pairs

let build_classes () =
  let pairs = charter_pairs () in
  let grammar = grammar () in
  let out = ref [] in
  List.iter
    (fun (name, rel) ->
      let text = doc_text rel in
      let conf = Config.document_config text grammar in
      let conf_pairs = { conf with Config.dc_pairs = pairs } in
      emit out [ "doc"; name; rel ];
      let c1 = Classes.c1 "cell.md" conf in
      emit out [ "report"; name; "c1"; string_of_int c1.Classes.c1_fault_count ];
      List.iter
        (fun f -> emit out (finding_fields "c1" name f))
        c1.Classes.c1_findings;
      let c2own = Classes.c2 "cell.md" text conf in
      emit out
        [ "report"; name; "c2own"; string_of_int c2own.Classes.c2_fault_count ];
      List.iter
        (fun f -> emit out (finding_fields "c2own" name f))
        c2own.Classes.c2_findings;
      (match c2own.Classes.c2_refusal with
      | Some r -> emit out (refusal_fields "c2own" name r)
      | None -> ());
      let c2ch = Classes.c2 "cell.md" text conf_pairs in
      emit out
        [
          "report"; name; "c2charter"; string_of_int c2ch.Classes.c2_fault_count;
        ];
      List.iter
        (fun f -> emit out (finding_fields "c2charter" name f))
        c2ch.Classes.c2_findings;
      (match c2ch.Classes.c2_refusal with
      | Some r -> emit out (refusal_fields "c2charter" name r)
      | None -> ());
      let c3 = Classes.c3 "cell.md" text conf in
      emit out [ "report"; name; "c3"; string_of_int c3.Classes.c3_fault_count ];
      List.iter
        (fun f -> emit out (finding_fields "c3" name f))
        c3.Classes.c3_findings;
      let c4 = Classes.c4 "cell.md" text conf in
      emit out [ "report"; name; "c4"; string_of_int c4.Classes.c4_fault_count ];
      List.iter
        (fun f -> emit out (finding_fields "c4" name f))
        c4.Classes.c4_findings;
      let c6 = Classes.c6 "cell.md" text conf in
      emit out [ "report"; name; "c6"; string_of_int c6.Classes.c6_fault_count ];
      List.iter
        (fun f -> emit out (finding_fields "c6" name f))
        c6.Classes.c6_findings)
    (doc_cases "classes-cases.txt");
  List.rev !out

let build_citation () =
  let grammar = grammar () in
  let out = ref [] in
  List.iter
    (fun (name, rel) ->
      let text = doc_text rel in
      let conf = Config.document_config text grammar in
      let c4 = Classes.c4 "cell.md" text conf in
      emit out [ "doc"; name; rel ];
      emit out [ "c4"; name; string_of_int c4.Classes.c4_fault_count ];
      List.iter
        (fun f -> emit out (finding_fields "c4" name f))
        c4.Classes.c4_findings)
    (doc_cases "citation-cases.txt");
  List.rev !out

let citation_expected () =
  List.filter
    (fun line ->
      match field line 0 with "doc" | "c4" | "finding" -> true | _ -> false)
    (Oracle_fixture.data "citation-cases.txt")

let classes_cell () =
  Oracle_fixture.check_golden "classes-cases" (build_classes ())
    (Oracle_fixture.data "classes-cases.txt")

let citation_cell () =
  Oracle_fixture.check_golden "citation-cases" (build_citation ())
    (citation_expected ())

let findings_for name =
  List.concat_map
    (fun (case, rel) ->
      if case <> name then []
      else
        let text = doc_text rel in
        let conf = Config.document_config text (grammar ()) in
        (Classes.c4 "cell.md" text conf).Classes.c4_findings)
    (doc_cases "citation-cases.txt")

let issue_cell () =
  let issues =
    List.filter_map
      (fun line ->
        if field line 0 = "issue" then
          Some (field line 1, int_of_string (field line 2), field line 4)
        else None)
      (Oracle_fixture.data "citation-cases.txt")
  in
  List.iter
    (fun (name, line, target) ->
      let covering =
        List.filter
          (fun (f : Report.finding) ->
            f.Report.line = line
            && Option.is_some (Config.find_sub target f.Report.message))
          (findings_for name)
      in
      Alcotest.(check bool)
        (Printf.sprintf "the instrument issue at %s:%d has a C4 finding" name
           line)
        true (covering <> []))
    issues

let reference_differential_cell () =
  let base = findings_for "base" in
  let reference = findings_for "reference" in
  let at_anchor =
    List.filter (fun (f : Report.finding) -> f.Report.line = 47) reference
  in
  Alcotest.(check int)
    "the reference cell carries one finding at its anchor" 1
    (List.length at_anchor);
  (match at_anchor with
  | [ f ] ->
      Alcotest.(check string)
        "the reference message" "an unresolved citation: section 12"
        f.Report.message
  | _ -> ());
  let inherited =
    List.filter (fun (f : Report.finding) -> f.Report.line <> 47) reference
    |> List.map (fun (f : Report.finding) -> f.Report.line)
    |> List.sort compare
  in
  let from_base =
    List.map (fun (f : Report.finding) -> f.Report.line + 1) base
    |> List.sort compare
  in
  Alcotest.(check (list int))
    "the inherited findings are the base's, shifted by the inserted line"
    from_base inherited

let composed_cell () =
  let text = doc_text "mutants/term.md" in
  let conf = Config.document_config text (grammar ()) in
  let c1 = Classes.c1 "cell.md" conf in
  let c2 = Classes.c2 "cell.md" text conf in
  Alcotest.(check int)
    "classes composes C1 and C2"
    (c1.Classes.c1_fault_count + c2.Classes.c2_fault_count)
    (List.length (Classes.classes "cell.md" text conf))

let suite =
  ( "classes",
    [
      Alcotest.test_case "classes-cases" `Quick classes_cell;
      Alcotest.test_case "citation-cases" `Quick citation_cell;
      Alcotest.test_case "citation-issues" `Quick issue_cell;
      Alcotest.test_case "reference-differential" `Quick
        reference_differential_cell;
      Alcotest.test_case "composed" `Quick composed_cell;
    ] )
