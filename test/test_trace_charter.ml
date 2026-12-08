(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* test_trace_charter - the port suite root. Licence: AGPL-3.0-or-later.
   README pointer: the tests section. *)

open Trace_charter

let version_cell () =
  Alcotest.(check string)
    "the library reports its version" "0.3.0" Version.value

let () =
  Alcotest.run "trace_charter"
    [
      ("scaffold", [ Alcotest.test_case "version" `Quick version_cell ]);
      Digest_cells.suite;
      Kinds_cells.suite;
      Report_cells.suite;
      Config_cells.suite;
      Parse_cells.suite;
      Input_cells.suite;
      Boundary_cells.suite;
      Clause_cells.suite;
      Sc1_cells.suite;
      Classes_cells.suite;
      Lock_cells.suite;
      Corpus_cells.suite;
      Cli_cells.suite;
      Instrument_cells.suite;
      Consistency_cells.suite;
      Lexicon_cells.suite;
      Bench_cells.suite;
      Consistency_grid_cells.suite;
      Consistency_surface_cells.suite;
      Consistency_typography_cells.suite;
      Consistency_degree_cells.suite;
      One_copy.suite;
    ]
