(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* config_cells - the P2 differential cells for Config.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: every expected line is captured from the reference tree, so the
   port proves agreement with the certified implementation line for line. *)

open Trace_charter

let fixtures = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname fixtures

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let os = function None -> "<nil>" | Some s -> s
let osi = function None -> "<nil>" | Some n -> string_of_int n

let jstr j key =
  match Config.jfield j key with
  | Some v -> ( match Config.jstring v with Some s -> s | None -> "")
  | None -> ""

let jnum j key =
  match Config.jfield j key with
  | Some v -> (
      match Config.jint v with Some n -> string_of_int n | None -> "")
  | None -> ""

let list_of_field j key =
  match Config.jfield j key with Some (Config.JList xs) -> xs | _ -> []

let build () =
  let grammar_path = Filename.concat repo_root "grammar.md" in
  let charter_path = Filename.concat fixtures "vendor/charter.md" in
  let grammar = read_file grammar_path in
  let charter = read_file charter_path in
  let reg = Config.registry grammar in
  let lines = ref [] in
  let emit xs = lines := String.concat "\t" xs :: !lines in
  List.iter (fun s -> emit [ "slots"; s ]) reg.Config.slots;
  List.iter
    (fun s ->
      emit [ "decision"; s; os (List.assoc_opt s reg.Config.decisions) ])
    reg.Config.slots;
  List.iter
    (fun s ->
      let checks =
        match List.assoc_opt s reg.Config.checks with Some c -> c | None -> []
      in
      List.iter (fun c -> emit [ "check"; s; c ]) checks)
    reg.Config.slots;
  List.iter
    (fun s ->
      let axes =
        match List.assoc_opt s reg.Config.axes with Some a -> a | None -> []
      in
      List.iter
        (fun ax ->
          emit
            [
              "axis";
              s;
              ax.Config.ax_name;
              (if ax.Config.ax_multi then "1" else "0");
            ];
          List.iter
            (fun tok -> emit [ "token"; s; ax.Config.ax_name; tok ])
            ax.Config.ax_tokens)
        axes)
    reg.Config.slots;
  List.iteri
    (fun i set ->
      List.iter (fun tok -> emit [ "familyset"; string_of_int i; tok ]) set)
    reg.Config.family_sets;
  List.iter
    (fun cls ->
      let ids =
        match List.assoc_opt cls reg.Config.mandatory with
        | Some ids -> ids
        | None -> []
      in
      List.iter (fun id -> emit [ "mandatory"; cls; id ]) ids)
    (List.sort compare (List.map fst reg.Config.mandatory));
  List.iter (fun id -> emit [ "classid"; id ]) reg.Config.class_ids;
  List.iter (fun id -> emit [ "attestation"; id ]) reg.Config.attestation;
  List.iter
    (fun (k, v) -> emit [ "declblock"; k; v ])
    (Config.declarations charter);
  List.iter
    (fun k -> emit [ "declaration"; k; os (Config.declaration charter k) ])
    [
      "document class";
      "grammar pin";
      "top section";
      "lock record";
      "corpus pins";
      "term registry";
      "supersession list";
    ];
  emit [ "top"; osi (Config.top_section charter) ];
  (match Config.grammar_pin charter with
  | Some p -> emit [ "grammarpin"; p.Config.pin_revision; p.Config.pin_blob ]
  | None -> ());
  (match Config.pin_row charter "P1" with
  | Some p -> emit [ "pinrow"; "P1"; p.Config.pin_revision; p.Config.pin_blob ]
  | None -> ());
  List.iter
    (fun v ->
      List.iter
        (fun id -> emit [ "declaredids"; v; id ])
        (Config.declared_pin_ids (Some v)))
    [ "P1"; "P2 to P4"; "P1, P3 to P5"; "P5 to P2"; "P1 P2 P6" ];
  List.iter
    (fun (v, ids) ->
      let joined = String.concat "," ids in
      List.iter
        (fun id -> emit [ "expandpin"; v; joined; id ])
        (Config.expand_pin_range v ids))
    [ ("P2 to P4", []); ("P2 to P4", [ "P5" ]); ("P1", [ "P1" ]) ];
  List.iter
    (fun s -> emit [ "strip"; s; Config.strip_ticks s ])
    [ "`P1`"; "a`b`c"; "P2" ];
  List.iter
    (fun s -> emit [ "slotprefix"; s; Config.slot_prefix s ])
    [ "GOT-S01"; "DC-1"; "X9"; "abc" ];
  List.iter
    (fun (p, t) ->
      List.iter (fun id -> emit [ "allids"; p; t; id ]) (Config.all_ids p t))
    [
      ("GOT-S", "GOT-S01 and GOT-S10 x"); ("S", "S1 S22"); ("P", "P1 P2 to P4");
    ];
  List.iter
    (fun v -> emit [ "sectionnum"; v; osi (Config.section_number v) ])
    [ "section 11"; "sections 3, 4"; "section 0"; "no" ];
  List.iter
    (fun n ->
      match Config.section_range charter n with
      | Some (s, e) ->
          emit
            [
              "sectionrange"; string_of_int n; string_of_int s; string_of_int e;
            ]
      | None -> emit [ "sectionrange"; string_of_int n; "-1"; "-1" ])
    [ 1; 2; 3; 13; 14; 99 ];
  List.iter
    (fun needle ->
      emit
        [
          "headingnum";
          needle;
          osi (Config.heading_section_number charter needle);
        ])
    [ "term"; "glossary"; "pins" ];
  List.iter
    (fun n ->
      emit
        [
          "sectiontext";
          string_of_int n;
          Digest.sha256 (Config.section_text charter n);
        ])
    [ 1; 2; 3; 11; 13 ];
  (match Config.glossary_range charter with
  | Some (s, e) -> emit [ "glossary"; string_of_int s; string_of_int e ]
  | None -> emit [ "glossary"; "-1"; "-1" ]);
  List.iter
    (fun e ->
      emit
        [
          "term";
          e.Config.te_term;
          e.Config.te_definition;
          string_of_int e.Config.te_line;
        ])
    (Config.glossary_term_entries charter);
  let sup = Config.supersession_status charter in
  List.iter
    (fun (from_, to_) -> emit [ "supersession"; from_; to_ ])
    sup.Config.sup_pairs;
  emit [ "supdeclared"; (if sup.Config.sup_declared then "1" else "0") ];
  emit [ "supentry"; (if sup.Config.sup_entry then "1" else "0") ];
  emit [ "supparsed"; (if sup.Config.sup_parsed then "1" else "0") ];
  List.iter
    (fun v -> emit [ "variant"; v.Config.var_canonical; v.Config.var_variant ])
    (Config.admitted_variants grammar);
  List.iter
    (fun c ->
      emit
        [
          "count";
          c.Config.cb_count;
          c.Config.cb_value;
          c.Config.cb_artefact;
          string_of_int c.Config.cb_line;
        ])
    (Config.count_bindings charter);
  List.iter
    (fun c ->
      emit
        [
          "prose";
          c.Config.pb_count;
          c.Config.pb_artefact;
          string_of_int c.Config.pb_line;
        ])
    (Config.prose_bindings charter);
  List.iter
    (fun c ->
      emit
        [
          "criterion";
          c.Config.cr_id;
          string_of_int c.Config.cr_line;
          c.Config.cr_text;
        ])
    (Config.criteria charter);
  List.iter
    (fun first ->
      List.iteri
        (fun i r ->
          List.iter
            (fun c ->
              emit
                [
                  "tableof";
                  first;
                  string_of_int i;
                  string_of_int r.Config.tr_line;
                  c;
                ])
            r.Config.tr_cells)
        (Config.table_of charter first))
    [ "declaration"; "cell"; "pin" ];
  List.iter
    (fun s -> List.iter (fun w -> emit [ "wordsof"; s; w ]) (Config.words_of s))
    [ "The declaration block"; "a and the"; "GOT-S01 value cell" ];
  List.iter (fun w -> emit [ "surface"; w ]) (Config.surfaces charter);
  List.iter
    (fun h ->
      emit
        [
          "heading";
          string_of_int h.Config.h_level;
          h.Config.h_number;
          string_of_int h.Config.h_line;
        ])
    (Config.numbered_headings charter);
  List.iter
    (fun r ->
      emit
        [
          "declrow";
          r.Config.dr_key;
          r.Config.dr_value;
          string_of_int r.Config.dr_line;
        ])
    (Config.declaration_rows charter);
  List.iter
    (fun e ->
      emit
        [
          "register";
          e.Config.re_id;
          e.Config.re_definition;
          string_of_int e.Config.re_line;
        ])
    (Config.register_entries charter "GOT-S");
  let dc = Config.document_config charter grammar in
  emit
    [
      "docconfig";
      string_of_int (List.length dc.Config.dc_terms);
      string_of_int (List.length dc.Config.dc_pairs);
      string_of_int (List.length dc.Config.dc_variants);
      string_of_int (List.length dc.Config.dc_counts);
      string_of_int (List.length dc.Config.dc_prose_bindings);
      string_of_int (List.length dc.Config.dc_criteria);
      string_of_int (List.length dc.Config.dc_surfaces);
      string_of_int (List.length dc.Config.dc_headings);
      string_of_int (List.length dc.Config.dc_grammar_headings);
      string_of_int (List.length dc.Config.dc_declarations);
      string_of_int (List.length dc.Config.dc_register);
      string_of_int (List.length dc.Config.dc_grammar_ids);
    ];
  let pins_table = Config.cell_table (Filename.concat fixtures "pins.jdn") in
  List.iter
    (fun c ->
      emit
        [
          "celltable-cell";
          jstr c "name";
          jstr c "file";
          jstr c "class";
          jnum c "faults";
          jnum c "witnesses";
          jstr c "pin";
        ])
    (list_of_field pins_table "cells");
  List.iter
    (fun p ->
      emit [ "celltable-pin"; jstr p "id"; jstr p "file"; jstr p "blob" ])
    (list_of_field pins_table "pins");
  let vendor = Config.cell_table (Filename.concat fixtures "vendor/pins.jdn") in
  List.iter
    (fun v ->
      emit [ "celltable-vendor"; jstr v "id"; jstr v "file"; jstr v "blob" ])
    (list_of_field vendor "vendors");
  List.rev !lines

let cell () =
  Oracle_fixture.check_golden "config-cases" (build ())
    (Oracle_fixture.data "config-cases.txt")

let suite = ("config", [ Alcotest.test_case "config-cases" `Quick cell ])
