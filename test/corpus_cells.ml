(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* corpus_cells - the P7 differential cells for Corpus and the generator.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the five pinned baselines, the charter's own C6 run and the generated
   construct cells are captured from the reference tree, so the port
   proves agreement with the certified corpus outcomes. *)

open Trace_charter

let root = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname root

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let doc_text rel = read_file (Filename.concat root rel)
let fixtures () = root
let grammar () = read_file (Filename.concat repo_root "grammar.md")
let registry () = Config.registry (grammar ())

let units =
  [
    ("zero", 0);
    ("one", 1);
    ("two", 2);
    ("three", 3);
    ("four", 4);
    ("five", 5);
    ("six", 6);
    ("seven", 7);
    ("eight", 8);
    ("nine", 9);
    ("ten", 10);
    ("eleven", 11);
    ("twelve", 12);
    ("thirteen", 13);
    ("fourteen", 14);
    ("fifteen", 15);
    ("sixteen", 16);
    ("seventeen", 17);
    ("eighteen", 18);
    ("nineteen", 19);
  ]

let tens =
  [
    ("twenty", 20);
    ("thirty", 30);
    ("forty", 40);
    ("fifty", 50);
    ("sixty", 60);
    ("seventy", 70);
    ("eighty", 80);
    ("ninety", 90);
  ]

let number_words text =
  let current = ref 0 in
  let seen = ref false in
  List.iter
    (fun tok ->
      List.iter
        (fun part ->
          match List.assoc_opt part units with
          | Some n ->
              current := !current + n;
              seen := true
          | None -> (
              match List.assoc_opt part tens with
              | Some n ->
                  current := !current + n;
                  seen := true
              | None ->
                  if part = "hundred" then (
                    current := max !current 1 * 100;
                    seen := true)))
        (Config.split_on "-" tok))
    (Config.split_on " " (Config.ascii_lower text));
  if !seen then Some !current else None

let count_in segment word =
  let low = Config.ascii_lower segment in
  let s = Config.replace_all word "" low in
  let s = Config.replace_all "slot" "" s in
  let s = Config.replace_all "entry" "" s in
  let s = Config.replace_all " and " " " s in
  number_words (Config.trim s)

type stated = {
  faults : int option;
  witnesses : int option;
  refusals : int option;
}

let report_counts text =
  let acc = ref { faults = None; witnesses = None; refusals = None } in
  List.iter
    (fun segment ->
      let low = Config.ascii_lower segment in
      if Option.is_some (Config.find_sub "witness" low) then
        acc := { !acc with witnesses = count_in segment "witnesses" }
      else if Option.is_some (Config.find_sub "fault" low) then
        acc := { !acc with faults = count_in segment "faults" }
      else if Option.is_some (Config.find_sub "refusal" low) then
        acc := { !acc with refusals = count_in segment "refusal" })
    (Config.split_on ", " (Config.ascii_lower text));
  !acc

let charter_rows charter =
  List.concat_map
    (fun (tbl : Parse.table) ->
      List.filter_map
        (fun (row : Parse.table_row) ->
          let cs = row.Parse.tw_cells in
          if List.length cs = 5 && Config.has_prefix "P" (List.nth cs 2) then
            Some (List.nth cs 2, List.nth cs 3, List.nth cs 4)
          else None)
        tbl.Parse.tb_rows)
    (Parse.tables charter)

let take n xs =
  let rec loop i acc = function
    | [] -> List.rev acc
    | _ when i = 0 -> List.rev acc
    | x :: xs -> loop (i - 1) (x :: acc) xs
  in
  loop n [] xs

let source_class text =
  let head = String.concat "\n" (take 40 (Config.split_on "\n" text)) in
  let low = Config.ascii_lower head in
  let declared =
    match Config.find_sub "document class " low with
    | None -> None
    | Some at ->
        let tail = Config.slice head (at + 15) (String.length head) in
        if Config.has_prefix "DC-" tail then
          let n = String.length tail in
          let rec digits i =
            if i < n && tail.[i] >= '0' && tail.[i] <= '9' then digits (i + 1)
            else i
          in
          let stop = digits 3 in
          if stop > 3 then Some (Config.slice tail 0 stop) else None
        else None
  in
  match declared with
  | Some d -> d
  | None ->
      if not (Parse.fill_table text) then "none"
      else if Option.is_some (Config.find_sub "requirements" low) then "DC-1"
      else if Option.is_some (Config.find_sub "charter" low) then "DC-1"
      else if Option.is_some (Config.find_sub "specification" low) then "DC-2"
      else "unknown"

let corpus_baselines () =
  let report = Corpus.run_corpus (fixtures ()) in
  Alcotest.(check int) "the corpus run is clean" 0 report.Corpus.cr_fail_count;
  let charter = doc_text "vendor/charter.md" in
  let rows = charter_rows charter in
  List.iter
    (fun (row : Corpus.row) ->
      let cell = row.Corpus.rw_cell in
      let cmp = row.Corpus.rw_compare in
      Alcotest.(check bool)
        (cell.Corpus.cl_name ^ ": the pin re-derives")
        true row.Corpus.rw_pin_ok;
      Alcotest.(check int)
        (cell.Corpus.cl_name ^ ": the exit code")
        (if cmp.Corpus.cc_refused then 2 else 0)
        cmp.Corpus.cc_exit;
      if cmp.Corpus.cc_refused then (
        Alcotest.(check string)
          (cell.Corpus.cl_name ^ ": one entry refusal kind")
          "entry" cmp.Corpus.cc_kind;
        Alcotest.(check int)
          (cell.Corpus.cl_name ^ ": no fault kind")
          0 row.Corpus.rw_run.Corpus.rr_fault_count)
      else (
        Alcotest.(check int)
          (cell.Corpus.cl_name ^ ": the slot-kind count")
          cell.Corpus.cl_faults cmp.Corpus.cc_fault_count;
        Alcotest.(check int)
          (cell.Corpus.cl_name ^ ": the witness count")
          cell.Corpus.cl_witnesses cmp.Corpus.cc_witness_count);
      let trow =
        List.find_opt (fun (pin, _, _) -> pin = cell.Corpus.cl_pin) rows
      in
      Alcotest.(check bool)
        (cell.Corpus.cl_name ^ ": the charter table carries the pin")
        true (Option.is_some trow);
      (match trow with
      | Some (_, cls, report_text) ->
          let stated = report_counts report_text in
          if cmp.Corpus.cc_refused then
            Alcotest.(check (option int))
              (cell.Corpus.cl_name ^ ": the charter states one refusal")
              (Some 1) stated.refusals
          else (
            Alcotest.(check (option int))
              (cell.Corpus.cl_name ^ ": the charter's fault count")
              (Some cell.Corpus.cl_faults) stated.faults;
            Alcotest.(check (option int))
              (cell.Corpus.cl_name ^ ": the charter's witness count")
              (Some cell.Corpus.cl_witnesses) stated.witnesses);
          Alcotest.(check string)
            (cell.Corpus.cl_name ^ ": the charter's class")
            cell.Corpus.cl_class cls
      | None -> ());
      Alcotest.(check string)
        (cell.Corpus.cl_name ^ ": the class source")
        cell.Corpus.cl_class
        (source_class (read_file row.Corpus.rw_run.Corpus.rr_path)))
    report.Corpus.cr_rows

let ac10 () =
  let grammar = grammar () in
  let charter = doc_text "vendor/charter.md" in
  let c6 =
    Classes.c6 "vendor/charter.md" charter
      (Config.document_config charter grammar)
  in
  Alcotest.(check int)
    "AC10: the charter's C6 run reports zero criterion faults" 0
    c6.Classes.c6_fault_count

let manifest_entries () =
  let table = Config.cell_table (Filename.concat root "mutants/manifest.jdn") in
  match Config.jfield table "cells" with
  | Some (Config.JList xs) ->
      List.filter_map
        (fun j ->
          let f k =
            match Config.jfield j k with
            | Some v -> Config.jstring v
            | None -> None
          in
          let i k =
            match Config.jfield j k with
            | Some v -> Config.jint v
            | None -> None
          in
          match (f "cell", f "file", f "expected", i "anchor", f "blob") with
          | Some cell, Some file, Some expected, Some anchor, Some blob ->
              Some (cell, file, expected, anchor, blob)
          | _ -> None)
        xs
  | _ -> []

let built () =
  Fixtures_gen.build_cells (doc_text "conformant-dc1.md") (grammar ())

let construct_cells () =
  let b = built () in
  let reg = registry () in
  let entries = manifest_entries () in
  let construct =
    List.filter (fun (_, _, expected, _, _) -> expected = "construct") entries
  in
  Alcotest.(check bool)
    "the manifest carries the construct cells" true (construct <> []);
  List.iter
    (fun (name, file, expected, anchor, blob) ->
      let stored = doc_text ("mutants/" ^ file) in
      let generated =
        List.find_opt
          (fun (c : Fixtures_gen.generated_cell) ->
            c.Fixtures_gen.gc_cell = name)
          b.Fixtures_gen.bb_cells
      in
      Alcotest.(check bool)
        (name ^ ": the cell re-derives")
        true (Option.is_some generated);
      (match generated with
      | Some c ->
          Alcotest.(check string)
            (name ^ ": the blob") blob
            (Digest.git_blob_hash c.Fixtures_gen.gc_text)
      | None -> ());
      let refusal =
        if name = "construct" then Input.unparsed_row "cell.md" stored
        else Input.omitted_section "cell.md" stored reg (Some 9)
      in
      Alcotest.(check bool)
        (name ^ ": the cell yields one refusal")
        true (Option.is_some refusal);
      (match refusal with
      | Some (r : Kinds.anchored_refusal) ->
          Alcotest.(check string)
            (name ^ ": the refusal kind")
            "construct"
            (Kinds.string_of_refusal_kind r.Kinds.refusal.Kinds.kind);
          Alcotest.(check int)
            (name ^ ": the refusal anchor")
            anchor r.Kinds.line;
          Alcotest.(check int)
            (name ^ ": the refusal exits one")
            1
            (Kinds.run_exit [ r.Kinds.refusal ])
      | None -> ());
      Alcotest.(check string)
        (name ^ ": the expected kind")
        expected "construct")
    construct;
  Alcotest.(check bool)
    "the conformant cell yields no omitted-section refusal" true
    (Input.omitted_section "cell.md" (doc_text "conformant-dc1.md") reg (Some 9)
    = None)

let generator_replay () =
  let a = built () in
  let b = built () in
  Alcotest.(check string)
    "the generator re-derives the base pin"
    "df234703c08244332fdba956b02eb1c50e45ce0d" a.Fixtures_gen.bb_base_blob;
  Alcotest.(check int)
    "the generator writes every cell" 17
    (List.length a.Fixtures_gen.bb_cells);
  Alcotest.(check (list string))
    "two generator runs produce the same cells"
    (List.map (fun c -> c.Fixtures_gen.gc_text) a.Fixtures_gen.bb_cells)
    (List.map (fun c -> c.Fixtures_gen.gc_text) b.Fixtures_gen.bb_cells);
  List.iter
    (fun (name, file, _, _, blob) ->
      let stored = doc_text ("mutants/" ^ file) in
      Alcotest.(check string)
        (name ^ ": the stored cell replays byte for byte")
        stored
        (match
           List.find_opt
             (fun (c : Fixtures_gen.generated_cell) ->
               c.Fixtures_gen.gc_cell = name)
             a.Fixtures_gen.bb_cells
         with
        | Some c -> c.Fixtures_gen.gc_text
        | None -> "");
      Alcotest.(check string)
        (name ^ ": the stored blob")
        blob
        (Digest.git_blob_hash stored))
    (manifest_entries ())

let determinism () =
  let a = Corpus.run_corpus (fixtures ()) in
  let b = Corpus.run_corpus (fixtures ()) in
  Alcotest.(check int)
    "two corpus runs carry the same failure count" a.Corpus.cr_fail_count
    b.Corpus.cr_fail_count;
  Alcotest.(check (list int))
    "two corpus runs carry the same per-cell counts"
    (List.map
       (fun r -> r.Corpus.rw_compare.Corpus.cc_fault_count)
       a.Corpus.cr_rows)
    (List.map
       (fun r -> r.Corpus.rw_compare.Corpus.cc_fault_count)
       b.Corpus.cr_rows)

let shuffle_projection () =
  let reg = registry () in
  let slots = reg.Config.slots in
  let text = doc_text "itf-janet-requirements.md" in
  let lines = Config.split_on "\n" text in
  let rows = Fixtures_gen.fill_indexes slots lines in
  let shuffled = String.concat "\n" (Fixtures_gen.reverse_rows lines rows) in
  let a = Parse.sc0 "cell.md" text reg "DC-1" in
  let b = Parse.sc0 "cell.md" shuffled reg "DC-1" in
  Alcotest.(check int) "the source carries 58 faults" 58 a.Parse.sr_fault_count;
  Alcotest.(check int)
    "the shuffled cell carries 58 faults" 58 b.Parse.sr_fault_count;
  let fault_projection r =
    List.sort String.compare
      (List.map
         (fun (f : Parse.sc0_fault) ->
           f.Parse.sf_slot ^ "\t" ^ f.Parse.sf_subkind ^ "\t"
           ^ f.Parse.sf_message)
         r.Parse.sr_faults)
  in
  Alcotest.(check (list string))
    "the shuffled fault projection is identical" (fault_projection a)
    (fault_projection b);
  let witness_projection r =
    List.sort String.compare
      (List.map
         (fun (w : Parse.sc0_witness) ->
           w.Parse.sw_slot ^ "\t" ^ w.Parse.sw_duty)
         r.Parse.sr_witnesses)
  in
  Alcotest.(check (list string))
    "the shuffled witness projection is identical" (witness_projection a)
    (witness_projection b)

let suite =
  ( "corpus",
    [
      Alcotest.test_case "baselines" `Quick corpus_baselines;
      Alcotest.test_case "ac10" `Quick ac10;
      Alcotest.test_case "construct-cells" `Quick construct_cells;
      Alcotest.test_case "generator-replay" `Quick generator_replay;
      Alcotest.test_case "determinism" `Quick determinism;
      Alcotest.test_case "shuffle-projection" `Quick shuffle_projection;
    ] )
