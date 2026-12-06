(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* corpus_digest - the corpus pin gate.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: a fixture that drifts silently would move every baseline, so the gate
   recomputes each blob hash and refuses a mismatch.
   Usage: corpus_digest.exe <corpus-dir>. *)

open Trace_charter

let args = Array.to_list Sys.argv |> List.tl

let corpus =
  match args with
  | x :: _ -> x
  | [] ->
      prerr_endline "usage: corpus_digest.exe <corpus dir>";
      exit 2

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let jstr j key =
  match Config.jfield j key with Some v -> Config.jstring v | None -> None

let jlist j key =
  match Config.jfield j key with Some (Config.JList xs) -> xs | _ -> []

let fails = ref 0

let fail printf =
  incr fails;
  printf

let () =
  let table = Corpus.table_of_file (corpus ^ "/pins.jdn") in
  List.iter
    (fun (p : Corpus.pin) ->
      let path = corpus ^ "/" ^ p.Corpus.pn_file in
      if not (Sys.file_exists path) then
        fail (Printf.printf "FAIL %s: file missing: %s\n" p.Corpus.pn_id path)
      else
        let got = Digest.git_blob_hash (read_file path) in
        if got = p.Corpus.pn_blob then
          Printf.printf "PASS %s %s\n" p.Corpus.pn_id got
        else
          fail
            (Printf.printf "FAIL %s: got %s want %s\n" p.Corpus.pn_id got
               p.Corpus.pn_blob))
    table.Corpus.tb_pins;
  let vendor_path = corpus ^ "/vendor/pins.jdn" in
  let vendor_count =
    if Sys.file_exists vendor_path then (
      let vendor_table = Config.cell_table vendor_path in
      let vendors = jlist vendor_table "vendors" in
      List.iter
        (fun v ->
          let id = match jstr v "id" with Some x -> x | None -> "?" in
          let file = match jstr v "file" with Some x -> x | None -> "" in
          let blob = match jstr v "blob" with Some x -> x | None -> "" in
          let path = corpus ^ "/vendor/" ^ file in
          if not (Sys.file_exists path) then
            fail (Printf.printf "FAIL %s: file missing: %s\n" id path)
          else
            let got = Digest.git_blob_hash (read_file path) in
            if got = blob then Printf.printf "PASS %s %s\n" id got
            else fail (Printf.printf "FAIL %s: got %s want %s\n" id got blob))
        vendors;
      let specs = jlist vendor_table "specs" in
      List.iter
        (fun s ->
          let file = match jstr s "file" with Some x -> x | None -> "" in
          let want = match jstr s "sha256" with Some x -> x | None -> "" in
          let path = corpus ^ "/vendor/specs/" ^ file in
          if not (Sys.file_exists path) then
            fail (Printf.printf "FAIL %s: file missing: %s\n" file path)
          else
            let got = Digest.sha256 (read_file path) in
            if got = want then Printf.printf "PASS %s %s\n" file got
            else fail (Printf.printf "FAIL %s: got %s want %s\n" file got want))
        specs;
      let frozen_line =
        String.concat "\n"
          (List.map
             (fun s ->
               let file = match jstr s "file" with Some x -> x | None -> "" in
               let sha =
                 match jstr s "sha256" with Some x -> x | None -> ""
               in
               sha ^ "  " ^ file)
             specs)
        ^ "\n"
      in
      let frozen = Digest.sha256 frozen_line in
      let want =
        match jstr vendor_table "frozen" with Some x -> x | None -> ""
      in
      if frozen = want then Printf.printf "PASS frozen digest %s\n" frozen
      else
        fail (Printf.printf "FAIL frozen digest: got %s want %s\n" frozen want);
      List.length vendors)
    else 0
  in
  Printf.printf "CORPUS DIGEST: %d pin(s), %d vendor(s), %d failure(s)\n"
    (List.length table.Corpus.tb_pins)
    vendor_count !fails;
  if !fails > 0 then exit 1 else print_endline "CORPUS DIGEST END-MARKER"
