(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* digest_cells - the P0 differential cells. Licence: AGPL-3.0-or-later.
   README pointer: the tests section.
   Why: the oracle values are captured from the reference tree, so the
   port proves agreement with the certified implementation. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "digest_cells: fixtures directory not found"
  else if Sys.file_exists (Filename.concat dir "fixtures") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let fixture name =
  Filename.concat (find_root (Sys.getcwd ()) 8) ("fixtures/oracle/" ^ name)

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

let split_line line = String.split_on_char '|' line

let fixture_rows name =
  List.filter
    (fun line -> String.length line > 0 && line.[0] <> '#')
    (read_lines (fixture name))

let value_of kind name text =
  match kind with
  | "sha256" -> Digest.sha256 text
  | "sha1" -> Digest.sha1 text
  | "blob" -> Digest.git_blob_hash text
  | "sha256-boundary" -> Digest.sha256 (String.make (int_of_string name) 'a')
  | "sha1-boundary" -> Digest.sha1 (String.make (int_of_string name) 'a')
  | "sha256-large" -> Digest.sha256 (String.make (int_of_string name) 'a')
  | "fill" -> (
      match name with
      | "spaces" -> Digest.fill_hash "a   b" "FILLED"
      | "tab-newline" -> Digest.fill_hash "a\t\nb" "OPEN"
      | _ -> failwith ("digest_cells: unknown fill case " ^ name))
  | other -> failwith ("digest_cells: unknown kind " ^ other)

let check_row line =
  match split_line line with
  | [ kind; name; text; expected ] ->
      Alcotest.(check string)
        (kind ^ " " ^ name)
        expected (value_of kind name text)
  | _ -> Alcotest.failf "digest_cells: malformed fixture row %S" line

let cases =
  List.map
    (fun line -> Alcotest.test_case line `Quick (fun () -> check_row line))
    (fixture_rows "digest-vectors.txt")

let suite = ("digest", cases)
