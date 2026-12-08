(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lexicon_digest - the lexicon lock gate.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: a lexicon is a contract, so the gate recomputes every sha256 and refuses
   a drift.
   Usage: lexicon_digest.exe <lexicons-dir>. *)

open Trace_charter

let args = Array.to_list Sys.argv |> List.tl

let dir =
  match args with
  | x :: _ -> x
  | [] ->
      prerr_endline "usage: lexicon_digest.exe <lexicons dir>";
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
  let table =
    match Config.parse_jdn (read_file (Filename.concat dir "pins.jdn")) with
    | Some t -> t
    | None ->
        prerr_endline "lexicon_digest: pins.jdn did not load";
        exit 2
  in
  let files = jlist table "files" in
  let lines =
    List.map
      (fun f ->
        let file = match jstr f "file" with Some x -> x | None -> "" in
        let want = match jstr f "sha256" with Some x -> x | None -> "" in
        let path = Filename.concat dir file in
        if not (Sys.file_exists path) then (
          fail (Printf.printf "FAIL %s: file missing: %s\n" file path);
          "")
        else
          let got = Digest.sha256 (read_file path) in
          if got = want then Printf.printf "PASS %s %s\n" file got
          else fail (Printf.printf "FAIL %s: got %s want %s\n" file got want);
          got ^ "  " ^ file)
      files
  in
  let frozen = Digest.sha256 (String.concat "\n" lines ^ "\n") in
  let want = match jstr table "frozen" with Some x -> x | None -> "" in
  if frozen = want then Printf.printf "PASS frozen digest %s\n" frozen
  else fail (Printf.printf "FAIL frozen digest: got %s want %s\n" frozen want);
  Printf.printf "LEXICON DIGEST: %d file(s), %d failure(s)\n"
    (List.length files) !fails;
  if !fails > 0 then exit 1 else print_endline "LEXICON DIGEST END-MARKER"
