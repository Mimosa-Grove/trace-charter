(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* spec_digest - the frozen-spec digest gate. Licence: AGPL-3.0-or-later.
   README pointer: the tests section.
   Why: the specification set is frozen, so every slice boundary re-derives one
   digest and refuses a moved file. *)

open Trace_charter

let frozen = "6ff98b36fbbf685731338c1c26bc60e353d0e10696dd4dd91d0aa8e2b785f3c1"

let files =
  [
    "00-scope.md";
    "01-contract.md";
    "ac-traceability.md";
    "coverage.md";
    "fill_completeness.qnt";
    "refusal_taxonomy.qnt";
    "review_lock.qnt";
  ]

let rec find_root dir fuel =
  if fuel = 0 then failwith "spec_digest: repository root not found"
  else if Sys.file_exists (Filename.concat dir "dune-project") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let digest_of dir =
  let lines =
    List.map
      (fun f -> Digest.sha256 (read_file (Filename.concat dir f)) ^ "  " ^ f)
      files
  in
  Digest.sha256 (String.concat "\n" lines ^ "\n")

let check name dir =
  let got = digest_of dir in
  Printf.printf "SPEC-DIGEST %s %s\n" name got;
  if got = frozen then (
    Printf.printf "PASS %s\n" name;
    true)
  else (
    Printf.printf "FAIL %s: got %s want %s\n" name got frozen;
    false)

let () =
  let root = find_root (Sys.getcwd ()) 8 in
  let docs = Filename.concat root "docs/specs" in
  let vendor = Filename.concat root "fixtures/vendor/specs" in
  let ok = check "docs/specs" docs && check "fixtures/vendor/specs" vendor in
  print_endline "SPEC-DIGEST END-MARKER";
  if not ok then exit 1
