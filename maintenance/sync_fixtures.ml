(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* sync_fixtures - copy the pinned corpus blobs and the vendored artefacts.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the fixtures are the pinned bytes, so every copy verifies its hash and
   the sync copies nothing it cannot verify.
   Usage: sync_fixtures.exe corpus <src-root> <dest>
          sync_fixtures.exe vendor <docs-root> [vendor-dir]. *)

open Trace_charter

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let write_file path text =
  let oc = open_out_bin path in
  output_string oc text;
  close_out oc

let jstr j key =
  match Config.jfield j key with Some v -> Config.jstring v | None -> None

let jlist j key =
  match Config.jfield j key with Some (Config.JList xs) -> xs | _ -> []

let fails = ref 0

let copy_verified id src dst want alg =
  if not (Sys.file_exists src) then (
    incr fails;
    Printf.printf "FAIL %s: source missing: %s\n" id src)
  else
    let bytes = read_file src in
    let got_hash = alg src in
    if got_hash <> want then (
      incr fails;
      Printf.printf "FAIL %s: moved bytes: got %s want %s\n" id got_hash want)
    else (
      write_file dst bytes;
      let back = alg dst in
      if back <> want then (
        incr fails;
        Printf.printf "FAIL %s: copy does not re-derive: %s\n" id back)
      else Printf.printf "PASS %s %s\n" id dst)

let copy_blob id src dst want =
  if not (Sys.file_exists src) then (
    incr fails;
    Printf.printf "FAIL %s: source missing: %s\n" id src)
  else
    let got = Digest.git_blob_hash (read_file src) in
    if got <> want then (
      incr fails;
      Printf.printf "FAIL %s: moved blob: got %s want %s\n" id got want)
    else (
      write_file dst (read_file src);
      let back = Digest.git_blob_hash (read_file dst) in
      if back <> want then (
        incr fails;
        Printf.printf "FAIL %s: copy does not re-derive: %s\n" id back)
      else Printf.printf "PASS %s %s\n" id dst)

let sync_corpus src_root dest =
  let table = Corpus.table_of_file (dest ^ "/pins.jdn") in
  List.iter
    (fun (p : Corpus.pin) ->
      copy_blob p.Corpus.pn_id
        (src_root ^ "/" ^ p.Corpus.pn_source)
        (dest ^ "/" ^ p.Corpus.pn_file)
        p.Corpus.pn_blob)
    table.Corpus.tb_pins;
  Printf.printf "CORPUS SYNC: %d blob(s), %d failure(s)\n"
    (List.length table.Corpus.tb_pins)
    !fails;
  if !fails > 0 then exit 1 else print_endline "CORPUS SYNC END-MARKER"

let sync_vendor docs_root vendor_dir =
  let spec_dir = vendor_dir ^ "/specs" in
  if not (Sys.file_exists spec_dir) then Sys.mkdir spec_dir 0o755;
  let table = Config.cell_table (vendor_dir ^ "/pins.jdn") in
  let vendors = jlist table "vendors" in
  List.iter
    (fun v ->
      let id = match jstr v "id" with Some x -> x | None -> "?" in
      let file = match jstr v "file" with Some x -> x | None -> "" in
      let source = match jstr v "source" with Some x -> x | None -> "" in
      let blob = match jstr v "blob" with Some x -> x | None -> "" in
      copy_blob id (docs_root ^ "/" ^ source) (vendor_dir ^ "/" ^ file) blob)
    vendors;
  let specs = jlist table "specs" in
  List.iter
    (fun s ->
      let file = match jstr s "file" with Some x -> x | None -> "" in
      let source = match jstr s "source" with Some x -> x | None -> "" in
      let want = match jstr s "sha256" with Some x -> x | None -> "" in
      copy_verified file
        (docs_root ^ "/" ^ source)
        (spec_dir ^ "/" ^ file)
        want
        (fun p -> Digest.sha256 (read_file p)))
    specs;
  let frozen_line =
    String.concat "\n"
      (List.map
         (fun s ->
           let file = match jstr s "file" with Some x -> x | None -> "" in
           let sha = match jstr s "sha256" with Some x -> x | None -> "" in
           sha ^ "  " ^ file)
         specs)
    ^ "\n"
  in
  let frozen = Digest.sha256 frozen_line in
  let want = match jstr table "frozen" with Some x -> x | None -> "" in
  if frozen = want then Printf.printf "PASS frozen digest %s\n" frozen
  else (
    incr fails;
    Printf.printf "FAIL frozen digest: got %s want %s\n" frozen want);
  Printf.printf "VENDOR SYNC: %d vendor(s), %d spec(s), %d failure(s)\n"
    (List.length vendors) (List.length specs) !fails;
  if !fails > 0 then exit 1 else print_endline "VENDOR SYNC END-MARKER"

let () =
  let args = Array.to_list Sys.argv |> List.tl in
  match args with
  | "corpus" :: src :: dest :: _ -> sync_corpus src dest
  | "vendor" :: docs :: rest ->
      let vendor_dir =
        match rest with x :: _ -> x | [] -> "fixtures/vendor"
      in
      sync_vendor docs vendor_dir
  | _ ->
      prerr_endline
        "usage: sync_fixtures.exe corpus <src-root> <dest> | vendor \
         <docs-root> [vendor-dir]";
      exit 2
