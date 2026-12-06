(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* instrument_cells - the P9 differential cells for the three instruments.
   Licence: AGPL-3.0-or-later. README pointer: the instruments section.
   Why: each instrument's verdict over the corpus fixtures is captured from the
   reference tree, so the port proves agreement byte for byte. *)

open Trace_charter

let root = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname root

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

let fixture rel = Filename.concat root rel
let grammar = Filename.concat repo_root "grammar.md"
let charter = fixture "vendor/charter.md"

let work_dir =
  lazy
    (let probe = Filename.temp_file "tc-instr-" "" in
     Sys.remove probe;
     Sys.mkdir probe 0o700;
     probe)

let work name = Filename.concat (Lazy.force work_dir) name
let oracle name = read_file (Oracle_fixture.path ("instruments/" ^ name))

let table_cell name doc class_ =
  let got, code = Table_check.corpus ~grammar ~doc ~class_ in
  Alcotest.(check string)
    (name ^ " replays the captured verdict")
    (oracle ("tablecheck-" ^ name ^ ".txt"))
    got;
  Alcotest.(check int) (name ^ " exits zero") 0 code

let table_cells () =
  table_cell "charter" charter "DC-1";
  table_cell "conformant" (fixture "conformant-dc1.md") "DC-1";
  table_cell "itf-janet" (fixture "itf-janet-requirements.md") "DC-1";
  table_cell "qocq" (fixture "qocq-slot-table.md") "DC-2";
  table_cell "itf-ocaml" (fixture "itf-ocaml-requirements.md") "none";
  table_cell "quint" (fixture "quint-check-trace-requirements.md") "none"

let triad_doc_cell () =
  let got, code = Triad_check.doc charter in
  let canonical = Config.replace_all charter "fixtures/vendor/charter.md" got in
  Alcotest.(check string)
    "the triad doc verdict replays the capture" (oracle "triad.txt") canonical;
  Alcotest.(check int) "the triad doc verdict exits zero" 0 code

let triad_brief_cells () =
  let pass = work "brief-pass.md" in
  write_file pass
    "The class sweep, the strictest path and the contradiction matrix.\n";
  let got, code = Triad_check.brief pass in
  Alcotest.(check int) "a complete brief passes" 0 code;
  Alcotest.(check bool)
    "a complete brief reports the pass" true
    (String.length got > 0 && Config.has_prefix "TRIAD: BRIEF PASS" got);
  let fail = work "brief-fail.md" in
  write_file fail "Only the class sweep.\n";
  let got, code = Triad_check.brief fail in
  Alcotest.(check int) "an incomplete brief fails" 1 code;
  Alcotest.(check bool)
    "an incomplete brief names the strictest-path duty" true
    (Config.find_sub "missing STRICTEST PATH" got <> None)

let citation_cell () =
  let got, code = Citation_check.check ~root:(fixture ".") [ charter ] in
  Alcotest.(check string)
    "the citation verdict replays the capture" (oracle "citation.txt") got;
  Alcotest.(check int) "the citation verdict exits zero" 0 code

let citation_edge_cells () =
  let dir = work "citroot" in
  let sub = Filename.concat dir "sub" in
  if not (Sys.file_exists dir) then Sys.mkdir dir 0o700;
  if not (Sys.file_exists sub) then Sys.mkdir sub 0o700;
  let target = Filename.concat sub "target.md" in
  write_file target "one\ntwo\nthree\n";
  let doc = work "cites.md" in
  write_file doc "See sub/target.md:2 and sub/gone.md:1 and sub/target.md:9.\n";
  let got, code = Citation_check.check ~root:dir [ doc ] in
  Alcotest.(check int) "a stale citation exits one" 1 code;
  Alcotest.(check bool)
    "a missing path is named" true
    (Config.find_sub ("PATH MISSING: " ^ Filename.concat sub "gone.md") got
    <> None);
  Alcotest.(check bool)
    "an out-of-range line is named" true
    (Config.find_sub
       "LINE OUT OF RANGE: sub/target.md (line 9, file has 4 lines)" got
    <> None);
  Alcotest.(check bool)
    "the stale count is reported" true
    (Config.find_sub "CITATIONS: 2 stale" got <> None)

let suite =
  ( "instruments",
    [
      Alcotest.test_case "tablecheck" `Quick table_cells;
      Alcotest.test_case "triad-doc" `Quick triad_doc_cell;
      Alcotest.test_case "triad-brief" `Quick triad_brief_cells;
      Alcotest.test_case "citation" `Quick citation_cell;
      Alcotest.test_case "citation-edges" `Quick citation_edge_cells;
    ] )
