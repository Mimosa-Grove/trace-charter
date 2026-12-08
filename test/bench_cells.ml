(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* bench_cells - the expansion-pass bench cell (QCK4-106).
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the expansion pass proves its cost with a number; the cell reports
   min-of-5 time over a realistic fixture mix and asserts nothing about the
   machine. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "bench_cells: repository root not found"
  else if Sys.file_exists (Filename.concat dir "fixtures") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let cal_dir =
  Filename.concat (find_root (Sys.getcwd ()) 8) "tests/calibration/qocq"

let read path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

(* The fixture mix: the five calibration charters and the grammar, line by
   line, plus the plain and contracted claim forms the expansion targets. *)
let fixtures =
  List.concat_map
    (fun name ->
      let text = read (Filename.concat cal_dir name) in
      List.filter
        (fun l -> String.trim l <> "")
        (String.split_on_char '\n' text))
    [
      "charter-ab31590.md";
      "charter-a988d98.md";
      "charter-63fa010.md";
      "charter-cba8ca8.md";
      "charter-059701d.md";
      "grammar-0.1.0.md";
    ]
  @ [
      "the showcase order is deferred to the project owner and the fallback is \
       out of scope for this revision";
      "the showcase order isn't deferred to the project owner and the fallback \
       isn't out of scope for this revision";
    ]

let bench_cell () =
  (* Sys.time's tick is ~10ms and one fixture pass costs ~35-44ms, so a
     single-pass round quantises; each timed round runs the fixture list
     ten times to put the round cost far above the tick. *)
  let rounds = 3 and passes = 10 in
  let best_expand = ref max_float in
  let best_prep = ref max_float in
  for _r = 1 to rounds do
    let t0 = Sys.time () in
    for _p = 1 to passes do
      List.iter (fun s -> ignore (Consistency.expand_contractions s)) fixtures
    done;
    let dt = Sys.time () -. t0 in
    if dt < !best_expand then best_expand := dt;
    let t0 = Sys.time () in
    for _p = 1 to passes do
      List.iter (fun s -> ignore (Consistency.prep_sentence s)) fixtures
    done;
    let dt = Sys.time () -. t0 in
    if dt < !best_prep then best_prep := dt
  done;
  let n = List.length fixtures in
  Printf.printf "BENCH expand %.0f ns/line (%d lines, min of %d x %d passes)\n"
    (!best_expand *. 1e9 /. float (n * passes))
    n rounds passes;
  Printf.printf "BENCH prep %.0f ns/line (%d lines, min of %d x %d passes)\n"
    (!best_prep *. 1e9 /. float (n * passes))
    n rounds passes;
  Alcotest.(check bool) "the bench ran its fixtures" true (n > 0)

let suite =
  ( "expansion-bench",
    [ Alcotest.test_case "the expansion pass bench" `Quick bench_cell ] )
