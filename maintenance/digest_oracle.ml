(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* digest_oracle - the P0 digest oracle leg. Licence: AGPL-3.0-or-later.
   README pointer: the tests section.
   Why: the oracle values are captured from the reference tree, so the
   port proves agreement with the certified implementation. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "digest_oracle: fixtures directory not found"
  else if Sys.file_exists (Filename.concat dir "fixtures") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let read_lines path =
  let ic = open_in path in
  let rec loop acc =
    match input_line ic with
    | line -> loop (line :: acc)
    | exception End_of_file ->
        close_in ic;
        List.rev acc
  in
  loop []

let () =
  let root = find_root (Sys.getcwd ()) 8 in
  let path = Filename.concat root "fixtures/oracle/digest-vectors.txt" in
  let rows =
    List.filter
      (fun line -> String.length line > 0 && line.[0] <> '#')
      (read_lines path)
  in
  let checks = ref 0 and fails = ref 0 in
  List.iter
    (fun line ->
      match String.split_on_char '|' line with
      | [ kind; name; text; expected ] ->
          incr checks;
          let got =
            match kind with
            | "sha256" -> Digest.sha256 text
            | "sha1" -> Digest.sha1 text
            | "blob" -> Digest.git_blob_hash text
            | "sha256-boundary" | "sha1-boundary" ->
                let n = int_of_string name in
                let s = String.make n 'a' in
                if kind = "sha256-boundary" then Digest.sha256 s
                else Digest.sha1 s
            | "sha256-large" -> Digest.sha256 (String.make 100000 'a')
            | "fill" ->
                if name = "spaces" then Digest.fill_hash "a   b" "FILLED"
                else Digest.fill_hash "a\t\nb" "OPEN"
            | _ -> failwith ("digest_oracle: unsupported kind " ^ kind)
          in
          if got = expected then Printf.printf "PASS %s %s\n" kind name
          else (
            incr fails;
            Printf.printf "FAIL %s %s: got %s want %s\n" kind name got expected)
      | _ -> failwith ("digest_oracle: malformed row " ^ line))
    rows;
  Printf.printf "DIGEST ORACLE: %d checks, %d failure(s)\n" !checks !fails;
  print_endline "DIGEST ORACLE END-MARKER";
  if !fails > 0 then exit 1
