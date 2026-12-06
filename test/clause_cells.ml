(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* clause_cells - the P3 differential cells for the four clause shapes the
   corpus does not carry: status, N/A, OPEN and the four-prompt witness.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: the expected lines are captured from the reference tree, so the
   port proves the whole twelve-clause SC0 surface. *)

open Trace_charter

let fixtures = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname fixtures

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let names = [ "status"; "na"; "open"; "prompt" ]

let build () =
  let grammar = read_file (Filename.concat repo_root "grammar.md") in
  let reg = Config.registry grammar in
  let lines = ref [] in
  let emit xs = lines := String.concat "\t" xs :: !lines in
  List.iter
    (fun name ->
      let source = "oracle/clauses/" ^ name ^ ".md" in
      let text = read_file (Filename.concat fixtures source) in
      let r = Parse.sc0 source text reg "DC-1" in
      emit
        [
          "clause";
          name;
          string_of_int r.Parse.sr_fault_count;
          string_of_int r.Parse.sr_witness_count;
        ];
      List.iter
        (fun f ->
          emit
            [
              "cfault";
              name;
              f.Parse.sf_subkind;
              string_of_int f.Parse.sf_line;
              f.Parse.sf_message;
            ])
        r.Parse.sr_faults;
      List.iter
        (fun w ->
          emit
            [
              "cwitness";
              name;
              w.Parse.sw_slot;
              string_of_int w.Parse.sw_line;
              w.Parse.sw_duty;
            ])
        r.Parse.sr_witnesses)
    names;
  List.rev !lines

let cell () =
  Oracle_fixture.check_golden "clause-cases" (build ())
    (Oracle_fixture.data "clause-cases.txt")

let suite = ("clause", [ Alcotest.test_case "clause-cases" `Quick cell ])
