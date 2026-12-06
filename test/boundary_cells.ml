(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* boundary_cells - the P3 section-boundary differential cells.
   Licence: AGPL-3.0-or-later. README pointer: the refusals section.
   Why: the absent, gap, tail, unnumbered and above-top shapes are captured
   from the reference tree and compared line for line. *)

open Trace_charter

let fixtures = Filename.dirname (Filename.dirname (Oracle_fixture.path "x"))
let repo_root = Filename.dirname fixtures

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let build () =
  let grammar = read_file (Filename.concat repo_root "grammar.md") in
  let reg = Config.registry grammar in
  let base = read_file (Filename.concat fixtures "conformant-dc1.md") in
  let boundary name =
    read_file (Filename.concat fixtures ("oracle/boundary/" ^ name ^ ".md"))
  in
  let lines = ref [] in
  let emit xs = lines := String.concat "\t" xs :: !lines in
  let cap name text top =
    let omitted = Input.omitted_section "cell.md" text reg top in
    (match omitted with
    | Some a ->
        emit
          [
            "omitted";
            name;
            Kinds.string_of_refusal_kind a.Kinds.refusal.Kinds.kind;
            string_of_int a.Kinds.line;
            a.Kinds.refusal.Kinds.reason;
          ]
    | None -> emit [ "omitted"; name; "none"; "-1"; "" ]);
    match top with
    | None -> emit [ "gap"; name; "-1"; "-1" ]
    | Some n -> (
        match Input.section_gap text n with
        | Some (num, line) ->
            emit [ "gap"; name; string_of_int num; string_of_int line ]
        | None -> emit [ "gap"; name; "-1"; "-1" ])
  in
  cap "tail" (boundary "tail") (Some 9);
  cap "unnumbered" (boundary "unnumbered") (Some 9);
  cap "above-top" (boundary "above-top") (Some 9);
  cap "absent" base None;
  cap "conformant" base (Some 9);
  List.rev !lines

let cell () =
  Oracle_fixture.check_golden "boundary-cases" (build ())
    (Oracle_fixture.data "boundary-cases.txt")

let suite = ("boundary", [ Alcotest.test_case "boundary-cases" `Quick cell ])
