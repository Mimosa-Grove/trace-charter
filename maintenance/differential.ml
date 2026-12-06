(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* differential - the corpus leg of the differential harness.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the checker must agree with the throwaway instrument cell for cell, and
   both must reproduce the pinned baselines. The instrument's counts are
   captured once, so the gate runs no external tool.
   Usage: differential.exe <corpus-dir> <oracle-file>. *)

open Trace_charter

let args = Array.to_list Sys.argv |> List.tl

let corpus =
  match args with
  | x :: _ -> x
  | [] -> failwith "differential: the corpus dir is required"

let oracle_file =
  match args with _ :: x :: _ -> x | _ -> corpus ^ "/oracle-corpus-cases.txt"

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let lines_of path =
  Config.split_on "\n" (read_file path)
  |> List.filter (fun l -> String.length l > 0 && l.[0] <> '#')

let field line i =
  match List.nth_opt (Config.split_on "\t" line) i with
  | Some s -> s
  | None -> ""

let int_field line i =
  match int_of_string_opt (field line i) with Some n -> n | None -> -1

let checks = ref 0
let fails = ref 0

let check tag good note =
  incr checks;
  if good then Printf.printf "PASS %s\n" tag
  else (
    incr fails;
    Printf.printf "FAIL %s: %s\n" tag note)

let table = Corpus.table_of_file (corpus ^ "/pins.jdn")
let grammar_path = Filename.concat (Filename.dirname corpus) "grammar.md"
let grammar_text = read_file grammar_path
let registry = Config.registry grammar_text
let oracle_lines = lines_of oracle_file

let oracle_for kind name =
  List.find_opt (fun l -> field l 0 = kind && field l 1 = name) oracle_lines

let () =
  List.iter
    (fun (p : Corpus.pin) ->
      let path = corpus ^ "/" ^ p.Corpus.pn_file in
      let got =
        if Sys.file_exists path then Digest.git_blob_hash (read_file path)
        else ""
      in
      check ("pin " ^ p.Corpus.pn_id) (got = p.Corpus.pn_blob)
        ("got " ^ got ^ " want " ^ p.Corpus.pn_blob))
    table.Corpus.tb_pins;
  let cells = table.Corpus.tb_cells in
  List.iter
    (fun (cell : Corpus.cell) ->
      let path = corpus ^ "/" ^ cell.Corpus.cl_file in
      let text = read_file path in
      let sc0 = Parse.sc0 path text registry cell.Corpus.cl_class in
      let oracle =
        match oracle_for "cell" cell.Corpus.cl_name with
        | Some l -> Some l
        | None -> None
      in
      match oracle with
      | None ->
          check (cell.Corpus.cl_name ^ ": oracle row") false "no captured row"
      | Some l ->
          let inst_faults = int_field l 2 in
          let inst_witnesses = int_field l 3 in
          check
            (cell.Corpus.cl_name ^ ": checker matches instrument")
            (sc0.Parse.sr_fault_count = inst_faults
            && sc0.Parse.sr_witness_count = inst_witnesses)
            (Printf.sprintf "checker %d/%d instrument %d/%d"
               sc0.Parse.sr_fault_count sc0.Parse.sr_witness_count inst_faults
               inst_witnesses);
          check
            (cell.Corpus.cl_name ^ ": baseline")
            (sc0.Parse.sr_fault_count = cell.Corpus.cl_faults
            && sc0.Parse.sr_witness_count = cell.Corpus.cl_witnesses)
            (Printf.sprintf "checker %d/%d pinned %d/%d"
               sc0.Parse.sr_fault_count sc0.Parse.sr_witness_count
               cell.Corpus.cl_faults cell.Corpus.cl_witnesses))
    cells;
  let charter = corpus ^ "/vendor/charter.md" in
  let charter_text = read_file charter in
  let cls =
    match Config.declaration charter_text "document class" with
    | Some c -> c
    | None -> "DC-1"
  in
  let self = Parse.sc0 charter charter_text registry cls in
  (match oracle_for "self" "charter" with
  | Some l ->
      check "checker on the charter: 0 faults"
        (self.Parse.sr_fault_count = int_field l 2)
        (Printf.sprintf "faults %d" self.Parse.sr_fault_count);
      check "checker on the charter: witnesses"
        (self.Parse.sr_witness_count = int_field l 3)
        (Printf.sprintf "witnesses %d" self.Parse.sr_witness_count)
  | None -> check "checker on the charter: oracle row" false "no captured row");
  Printf.printf "DIFFERENTIAL: %d cell check(s), %d failure(s)\n" !checks !fails;
  print_endline "DIFFERENTIAL END-MARKER";
  if !fails > 0 then exit 1
