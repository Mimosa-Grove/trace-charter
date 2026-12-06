(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* build_fixtures - write the generated mutant cells and the records.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the stored fixtures regrow byte for byte from the pinned conformant
   cell. Usage: build_fixtures.exe <corpus-dir> <out-dir>. *)

let args = Array.to_list Sys.argv |> List.tl
let corpus = match args with x :: _ -> x | [] -> "fixtures"
let out = match args with _ :: x :: _ -> x | _ -> "fixtures/mutants"

let () =
  let base = Fixtures_gen.read_file (corpus ^ "/conformant-dc1.md") in
  let grammar =
    Fixtures_gen.read_file
      (Filename.concat (Filename.dirname corpus) "grammar.md")
  in
  let built = Fixtures_gen.build_cells base grammar in
  if
    built.Fixtures_gen.bb_base_blob
    <> "df234703c08244332fdba956b02eb1c50e45ce0d"
  then failwith "build_fixtures: the base cell does not re-derive pin P2";
  let manifest = Fixtures_gen.write_cells out built in
  List.iter
    (fun (e : Fixtures_gen.manifest_entry) ->
      Printf.printf "CELL %s anchor=%d blob=%s\n" e.Fixtures_gen.me_cell
        e.Fixtures_gen.me_anchor e.Fixtures_gen.me_blob)
    manifest;
  print_endline "CELLS END-MARKER"
