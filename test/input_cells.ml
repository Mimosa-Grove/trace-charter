(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* input_cells - the P3 differential cells for the input boundary.
   Licence: AGPL-3.0-or-later. README pointer: the refusals section.
   Why: every expected line is captured from the reference tree, so the
   port proves agreement with the certified refusal outcomes. *)

open Trace_charter

let fixtures = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname fixtures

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

let ensure_dir path = if not (Sys.file_exists path) then Sys.mkdir path 0o755

let corpus_files =
  [
    "conformant-dc1.md";
    "itf-janet-requirements.md";
    "itf-ocaml-requirements.md";
    "pins.jdn";
    "qocq-slot-table.md";
    "quint-check-trace-requirements.md";
  ]

let row_prefix prefixes t =
  List.exists (fun p -> Config.has_prefix p t) prefixes

let drop_rows text prefixes =
  String.concat "\n"
    (List.filter
       (fun line -> not (row_prefix prefixes (Config.trim line)))
       (String.split_on_char '\n' text))

let build () =
  let grammar_path = Filename.concat repo_root "grammar.md" in
  let charter_path = Filename.concat fixtures "vendor/charter.md" in
  let charter = read_file charter_path in
  let pins = Config.cell_table (Filename.concat fixtures "pins.jdn") in
  let work = "/tmp/tc-port2-ocaml-input" in
  ensure_dir work;
  let write_cell name text =
    let path = Filename.concat work (name ^ ".md") in
    write_file path text;
    path
  in
  let no_fill =
    write_cell "no-fill-table"
      (drop_rows charter [ "| slot | value | evidence | status |"; "| GOT-" ])
  in
  let no_class =
    write_cell "no-declared-class" (drop_rows charter [ "| document class |" ])
  in
  let bad_class =
    write_cell "unknown-class"
      (Config.replace_all "| document class | DC-1 |"
         "| document class | DC-9 |" charter)
  in
  let no_top =
    write_cell "no-top-section" (drop_rows charter [ "| top section |" ])
  in
  let no_pin =
    write_cell "no-grammar-pin" (drop_rows charter [ "| grammar pin |" ])
  in
  let bad_record = Filename.concat work "record-bad.jdn" in
  write_file bad_record "{:entries @[{:slot \"GOT-S01\"}]}\n";
  let absent = Filename.concat work "absent.md" in
  let p3 =
    match
      List.find_opt
        (fun r ->
          match Config.jfield r "id" with
          | Some v -> Config.jstring v = Some "P3"
          | None -> false)
        (match Config.jfield pins "pins" with
        | Some (Config.JList xs) -> xs
        | _ -> [])
    with
    | Some r -> r
    | None -> failwith "input_cells: no P3 pin"
  in
  let missing_blob =
    match Config.jfield p3 "file" with
    | Some v -> ( match Config.jstring v with Some s -> s | None -> "")
    | None -> ""
  in
  let corpus_copy = Filename.concat work "corpus" in
  ensure_dir corpus_copy;
  let stale = Filename.concat corpus_copy missing_blob in
  if Sys.file_exists stale then Sys.remove stale;
  List.iter
    (fun name ->
      if name <> missing_blob then
        write_file
          (Filename.concat corpus_copy name)
          (read_file (Filename.concat fixtures name)))
    corpus_files;
  let opts ?class_ ?lock ?pins ?corpus_dir charter =
    {
      Input.charter;
      grammar = grammar_path;
      class_;
      lock;
      pins;
      corpus_dir;
      extra_refusals = [];
    }
  in
  let lines = ref [] in
  let emit xs = lines := String.concat "\t" xs :: !lines in
  let emit_refusal tag g =
    match g.Input.refusal with
    | Some fr ->
        emit
          [
            "refusal-cell";
            tag;
            (if g.Input.ok then "1" else "0");
            string_of_int g.Input.exit;
            string_of_int (List.length g.Input.refusals);
            Kinds.string_of_refusal_kind fr.Kinds.kind;
            Kinds.string_of_stage fr.Kinds.stage;
            fr.Kinds.reason;
            Filename.basename fr.Kinds.path;
            "0";
          ]
    | None ->
        emit
          [
            "refusal-cell";
            tag;
            (if g.Input.ok then "1" else "0");
            string_of_int g.Input.exit;
            string_of_int (List.length g.Input.refusals);
            "none";
            "none";
            "";
            "";
            "0";
          ]
  in
  emit_refusal "control" (Input.guard (opts charter_path));
  emit_refusal "entry no fill table" (Input.guard (opts no_fill));
  emit_refusal "entry no declared class" (Input.guard (opts no_class));
  emit_refusal "entry unknown class" (Input.guard (opts bad_class));
  emit_refusal "entry unreadable input" (Input.guard (opts absent));
  emit_refusal "gate missing grammar pin" (Input.guard (opts no_pin));
  emit_refusal "gate missing top-section declaration"
    (Input.guard (opts no_top));
  emit_refusal "gate unresolvable record schema"
    (Input.guard (opts ~lock:bad_record charter_path));
  emit_refusal "gate missing corpus pin"
    (Input.guard (opts ~pins ~corpus_dir:corpus_copy charter_path));
  emit [ "corpus-missing"; missing_blob ];
  List.rev !lines

let cell () =
  Oracle_fixture.check_golden "input-cases" (build ())
    (Oracle_fixture.data "input-cases.txt")

let empty_grammar_cell () =
  let work = "/tmp/tc-port2-ocaml-input" in
  ensure_dir work;
  let empty_grammar = Filename.concat work "empty-grammar.md" in
  write_file empty_grammar "";
  let charter_path = Filename.concat fixtures "vendor/charter.md" in
  let opts =
    {
      Input.charter = charter_path;
      grammar = empty_grammar;
      class_ = None;
      lock = None;
      pins = None;
      corpus_dir = None;
      extra_refusals = [];
    }
  in
  let g = Input.guard opts in
  match g.Input.refusal with
  | Some r ->
      Alcotest.(check string)
        "the refusal kind" "entry"
        (Kinds.string_of_refusal_kind r.Kinds.kind);
      Alcotest.(check string)
        "the refusal reason" "unreadable input" r.Kinds.reason;
      Alcotest.(check string)
        "the refusal path names the grammar" empty_grammar r.Kinds.path
  | None -> Alcotest.fail "the empty grammar was accepted"

let suite =
  ( "input",
    [
      Alcotest.test_case "input-cases" `Quick cell;
      Alcotest.test_case "empty-grammar" `Quick empty_grammar_cell;
    ] )
