(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* corpus - the corpus runner and the five pinned baselines.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the five pinned blobs are the certified baselines, so one run per cell
   compares the SC0 leg against the pin and never re-derives the expectation. *)

type cell = {
  cl_name : string;
  cl_file : string;
  cl_class : string;
  cl_pin : string;
  cl_faults : int;
  cl_witnesses : int;
}

type pin = {
  pn_id : string;
  pn_file : string;
  pn_blob : string;
  pn_source : string;
}

type table = { tb_cells : cell list; tb_pins : pin list }

type run_result = {
  rr_name : string;
  rr_path : string;
  rr_refused : bool;
  rr_refusal : Kinds.refusal option;
  rr_faults : Parse.sc0_fault list;
  rr_witnesses : Parse.sc0_witness list;
  rr_fault_count : int;
  rr_witness_count : int;
  rr_exit : int;
}

type compare_result = {
  cc_name : string;
  cc_refused : bool;
  cc_kind : string;
  cc_fault_count : int;
  cc_witness_count : int;
  cc_exit : int;
  cc_ok : bool;
}

type row = {
  rw_cell : cell;
  rw_pin : pin option;
  rw_pin_ok : bool;
  rw_run : run_result;
  rw_compare : compare_result;
}

type corpus_result = { cr_rows : row list; cr_fail_count : int; cr_ok : bool }

let jstr j key =
  match Config.jfield j key with Some v -> Config.jstring v | None -> None

let jint j key =
  match Config.jfield j key with Some v -> Config.jint v | None -> None

let cell_of_jdn j =
  match
    ( jstr j "name",
      jstr j "file",
      jstr j "class",
      jstr j "pin",
      jint j "faults",
      jint j "witnesses" )
  with
  | ( Some cl_name,
      Some cl_file,
      Some cl_class,
      Some cl_pin,
      Some cl_faults,
      Some cl_witnesses ) ->
      Some { cl_name; cl_file; cl_class; cl_pin; cl_faults; cl_witnesses }
  | _ -> None

let pin_of_jdn j =
  match (jstr j "id", jstr j "file", jstr j "blob", jstr j "source") with
  | Some pn_id, Some pn_file, Some pn_blob, Some pn_source ->
      Some { pn_id; pn_file; pn_blob; pn_source }
  | _ -> None

let list_of j key =
  match Config.jfield j key with Some (Config.JList xs) -> xs | _ -> []

let table_of_jdn j =
  {
    tb_cells = List.filter_map cell_of_jdn (list_of j "cells");
    tb_pins = List.filter_map pin_of_jdn (list_of j "pins");
  }

let table_of_file path = table_of_jdn (Config.cell_table path)
let pin_of table id = List.find_opt (fun p -> p.pn_id = id) table.tb_pins

let run_cell cell corpus_dir grammar_path grammar_text registry =
  let path = corpus_dir ^ "/" ^ cell.cl_file in
  let text = Input.read_text path in
  let entry =
    Input.entry_refusal path grammar_path text (Some grammar_text)
      (Some cell.cl_class) (Some registry)
  in
  match entry with
  | Some r ->
      {
        rr_name = cell.cl_name;
        rr_path = path;
        rr_refused = true;
        rr_refusal = Some r;
        rr_faults = [];
        rr_witnesses = [];
        rr_fault_count = 0;
        rr_witness_count = 0;
        rr_exit = Kinds.run_exit [ r ];
      }
  | None ->
      let sc0 =
        Parse.sc0 path (Option.value ~default:"" text) registry cell.cl_class
      in
      {
        rr_name = cell.cl_name;
        rr_path = path;
        rr_refused = false;
        rr_refusal = None;
        rr_faults = sc0.Parse.sr_faults;
        rr_witnesses = sc0.Parse.sr_witnesses;
        rr_fault_count = sc0.Parse.sr_fault_count;
        rr_witness_count = sc0.Parse.sr_witness_count;
        rr_exit = Kinds.run_exit [];
      }

let compare_cell run cell =
  if run.rr_refused then
    let r = Option.get run.rr_refusal in
    let kind = Kinds.string_of_refusal_kind r.Kinds.kind in
    {
      cc_name = run.rr_name;
      cc_refused = true;
      cc_kind = kind;
      cc_fault_count = 0;
      cc_witness_count = 0;
      cc_exit = run.rr_exit;
      cc_ok = kind = "entry" && run.rr_exit = 2;
    }
  else
    {
      cc_name = run.rr_name;
      cc_refused = false;
      cc_kind = "slot";
      cc_fault_count = run.rr_fault_count;
      cc_witness_count = run.rr_witness_count;
      cc_exit = run.rr_exit;
      cc_ok =
        run.rr_fault_count = cell.cl_faults
        && run.rr_witness_count = cell.cl_witnesses
        && run.rr_exit = 0;
    }

let run_corpus corpus_dir =
  let table = table_of_file (corpus_dir ^ "/pins.jdn") in
  let grammar_path =
    Filename.concat (Filename.dirname corpus_dir) "grammar.md"
  in
  let grammar_text = Option.value ~default:"" (Input.read_text grammar_path) in
  let registry = Config.registry grammar_text in
  let rows =
    List.map
      (fun cell ->
        let pin = pin_of table cell.cl_pin in
        let path = corpus_dir ^ "/" ^ cell.cl_file in
        let bytes = Input.read_bytes path in
        let pin_ok =
          match (pin, bytes) with
          | Some p, Some b -> Digest.git_blob_hash b = p.pn_blob
          | _ -> false
        in
        let run = run_cell cell corpus_dir grammar_path grammar_text registry in
        let cmp = compare_cell run cell in
        {
          rw_cell = cell;
          rw_pin = pin;
          rw_pin_ok = pin_ok;
          rw_run = run;
          rw_compare = cmp;
        })
      table.tb_cells
  in
  let fail_count =
    List.length
      (List.filter (fun r -> not (r.rw_pin_ok && r.rw_compare.cc_ok)) rows)
  in
  { cr_rows = rows; cr_fail_count = fail_count; cr_ok = fail_count = 0 }
