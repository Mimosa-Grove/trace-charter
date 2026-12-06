(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* parse_cells - the P3 differential cells for Parse and Input.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: every expected line is captured from the reference tree, so the
   port proves agreement with the certified SC0 and construct outcomes. *)

open Trace_charter

let fixtures = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname fixtures

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let jstr j key =
  match Config.jfield j key with
  | Some v -> ( match Config.jstring v with Some s -> s | None -> "")
  | None -> ""

let cells =
  [
    ("conformant DC-1", "conformant-dc1.md", "DC-1");
    ("adopted DC-1", "itf-janet-requirements.md", "DC-1");
    ("adopted DC-2", "qocq-slot-table.md", "DC-2");
    ("pre-grammar itf-ocaml", "itf-ocaml-requirements.md", "none");
    ( "pre-grammar quint-check-trace",
      "quint-check-trace-requirements.md",
      "none" );
    ("mutant slot", "mutants/slot.md", "DC-1");
    ("mutant consistency", "mutants/consistency.md", "DC-1");
    ("mutant term", "mutants/term.md", "DC-1");
    ("mutant ruling", "mutants/ruling.md", "DC-1");
    ("mutant claim", "mutants/claim.md", "DC-1");
    ("mutant criterion", "mutants/criterion.md", "DC-1");
    ("mutant reference", "mutants/reference.md", "DC-1");
    ("mutant pair", "mutants/pair.md", "DC-1");
    ("mutant construct", "mutants/construct.md", "DC-1");
    ("mutant omitted-section", "mutants/omitted-section.md", "DC-1");
    ("mutant duplicate-row", "mutants/duplicate-row.md", "DC-1");
    ("mutant non-registry-row", "mutants/non-registry-row.md", "DC-1");
    ("mutant omitted-section-1", "mutants/omitted-section-1.md", "DC-1");
    ("mutant omitted-section-6", "mutants/omitted-section-6.md", "DC-1");
    ("mutant omitted-section-7", "mutants/omitted-section-7.md", "DC-1");
    ("mutant review-lock", "mutants/review-lock.md", "DC-1");
    ("mutant entry", "mutants/entry.md", "DC-1");
  ]

let construct_cells =
  [
    ("construct", "mutants/construct.md");
    ("omitted-section", "mutants/omitted-section.md");
    ("omitted-section-1", "mutants/omitted-section-1.md");
    ("omitted-section-6", "mutants/omitted-section-6.md");
    ("omitted-section-7", "mutants/omitted-section-7.md");
  ]

let build () =
  let grammar_path = Filename.concat repo_root "grammar.md" in
  let grammar = read_file grammar_path in
  let reg = Config.registry grammar in
  let lines = ref [] in
  let emit xs = lines := String.concat "\t" xs :: !lines in
  List.iter
    (fun (name, file, cls) ->
      let path = Filename.concat fixtures file in
      let source = "fixtures/" ^ file in
      let text = read_file path in
      match
        Input.entry_refusal path grammar_path (Some text) (Some grammar)
          (Some cls) (Some reg)
      with
      | Some e ->
          emit
            [
              "corpus";
              name;
              file;
              cls;
              "1";
              Kinds.string_of_refusal_kind e.Kinds.kind;
              "0";
              "0";
              string_of_int (Kinds.run_exit [ e ]);
              e.Kinds.reason;
            ]
      | None ->
          let r = Parse.sc0 source text reg cls in
          emit
            [
              "corpus";
              name;
              file;
              cls;
              "0";
              "none";
              string_of_int r.Parse.sr_fault_count;
              string_of_int r.Parse.sr_witness_count;
              "0";
              "";
            ];
          List.iter
            (fun f ->
              emit
                [
                  "fault";
                  file;
                  "slot";
                  f.Parse.sf_subkind;
                  f.Parse.sf_slot;
                  string_of_int f.Parse.sf_line;
                  f.Parse.sf_message;
                  f.Parse.sf_source;
                ])
            r.Parse.sr_faults;
          List.iter
            (fun w ->
              emit
                [
                  "witness";
                  file;
                  "attest";
                  w.Parse.sw_slot;
                  string_of_int w.Parse.sw_line;
                  w.Parse.sw_duty;
                  w.Parse.sw_source;
                ])
            r.Parse.sr_witnesses)
    cells;
  List.iter
    (fun (name, file) ->
      let text = read_file (Filename.concat fixtures file) in
      let refusal =
        if name = "construct" then Input.unparsed_row "cell.md" text
        else Input.omitted_section "cell.md" text reg (Some 9)
      in
      match refusal with
      | Some a ->
          emit
            [
              "construct";
              name;
              Kinds.string_of_refusal_kind a.Kinds.refusal.Kinds.kind;
              string_of_int a.Kinds.line;
              a.Kinds.refusal.Kinds.reason;
            ]
      | None -> emit [ "construct"; name; "none"; "-1"; "" ])
    construct_cells;
  let base = read_file (Filename.concat fixtures "conformant-dc1.md") in
  (match Input.omitted_section "cell.md" base reg (Some 9) with
  | Some a ->
      emit
        [
          "construct"; "conformant"; "construct"; string_of_int a.Kinds.line; "";
        ]
  | None -> emit [ "construct"; "conformant"; "none"; "-1"; "" ]);
  let pair_text =
    read_file (Filename.concat fixtures "mutants/pair.lock.jdn")
  in
  let entries =
    match Input.record_list (Config.parse_jdn pair_text) with
    | Some xs -> xs
    | None -> []
  in
  let entry =
    match entries with x :: _ -> x | [] -> failwith "parse_cells: no entry"
  in
  let slot = jstr entry "slot" in
  let row =
    List.find_opt
      (fun r -> r.Parse.fr_slot = slot)
      (Parse.fill_rows reg.Config.slots base)
  in
  emit
    [
      "digest-record-row"; slot; (match row with Some _ -> "1" | None -> "0");
    ];
  (match row with
  | Some r ->
      emit
        [
          "digest-record-fill";
          slot;
          Digest.fill_hash r.Parse.fr_value r.Parse.fr_status;
          jstr entry "fill";
        ]
  | None -> ());
  emit [ "digest-blob-base"; Digest.git_blob_hash base ];
  emit [ "digest-blob-probe"; Digest.git_blob_hash "probe" ];
  List.rev !lines

let cell () =
  Oracle_fixture.check_golden "parse-cases" (build ())
    (Oracle_fixture.data "parse-cases.txt")

let suite = ("parse", [ Alcotest.test_case "parse-cases" `Quick cell ])
