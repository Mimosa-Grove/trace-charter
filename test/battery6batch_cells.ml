(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* battery6batch_cells - the round-6 closing batch's typography landings.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: the widened blanker (single and curly quote spans, per-pair
   pairing) and its interaction cells, red-first. The dual-mark
   apostrophe cell lives with the oracle it extends (battery5_cells). *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "battery6batch_cells: repository root not found"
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

let grammar = read (Filename.concat cal_dir "grammar-0.1.0.md")
let registry = Config.registry grammar

let manifest =
  match Consistency.load_manifest (Filename.concat cal_dir "sources.jdn") with
  | Some m -> m
  | None -> failwith "battery6batch_cells: the sources manifest did not load"

let scope_charter scope s8 =
  Printf.sprintf
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: %s | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     %s\n"
    scope s8

let run charter =
  Consistency.run ~charter_name:"synthetic-charter.md" ~charter
    ~residue_name:"synthetic-residue.md" ~residue:"" ~registry ~manifest

let count checks fragment =
  List.length
    (List.filter
       (fun (c : Report.check) ->
         Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot))
       checks)

let conflicts checks = count checks "two dispositions"

let classes charter =
  String.concat "\n"
    (List.map (fun (c : Report.check) -> c.Report.ch_class) (run charter))

(* The widened quote-span character set (QCK6-002 and QCK6-102 rulings):
   an ASCII single-quoted status and the curly double and single marks
   leave the outer claim silent, exactly as the ASCII double twin does. *)
let quote_span_widening () =
  let s8 = "The policy is out of scope." in
  let status probe = conflicts (run (scope_charter probe s8)) in
  let ascii_double = "the policy is \"deferred\"" in
  let ascii_single = "the policy is 'deferred'" in
  let curly_double = "the policy is \xE2\x80\x9Cdeferred\xE2\x80\x9D" in
  let curly_single = "the policy is \xE2\x80\x98deferred\xE2\x80\x99" in
  Alcotest.(check int)
    "an ASCII double-quoted status leaves the outer claim silent" 0
    (status ascii_double);
  Alcotest.(check int)
    "an ASCII single-quoted status leaves the outer claim silent" 0
    (status ascii_single);
  Alcotest.(check int)
    "a curly double-quoted status leaves the outer claim silent" 0
    (status curly_double);
  Alcotest.(check int)
    "a curly single-quoted status leaves the outer claim silent" 0
    (status curly_single);
  Alcotest.(check string)
    "the ASCII and curly double spans produce identical checks"
    (classes (scope_charter ascii_double s8))
    (classes (scope_charter curly_double s8));
  Alcotest.(check string)
    "the ASCII and curly single spans produce identical checks"
    (classes (scope_charter ascii_single s8))
    (classes (scope_charter curly_single s8))

(* The per-pair span pairing (QCK6-101 ruling): two separate quoted
   spans leave the live claim between them live. The status word of the
   middle claim sits outside both spans; a quoted status is attribution
   under QCK6-002, so it stays silent. *)
let per_pair_spans () =
  let s8 = "The fallback is out of scope." in
  let live probe = conflicts (run (scope_charter probe s8)) in
  let control =
    "the note is done, the fallback is deferred, the policy is pending"
  in
  let ascii_double =
    "the note is \"done\", the fallback is deferred, the policy is \"pending\""
  in
  let ascii_single =
    "the note is 'done', the fallback is deferred, the policy is 'pending'"
  in
  let curly_double =
    "the note is \xE2\x80\x9Cdone\xE2\x80\x9D, the fallback is deferred, the \
     policy is \xE2\x80\x9Cpending\xE2\x80\x9D"
  in
  let curly_single =
    "the note is \xE2\x80\x98done\xE2\x80\x99, the fallback is deferred, the \
     policy is \xE2\x80\x98pending\xE2\x80\x99"
  in
  Alcotest.(check int)
    "the unquoted control fires the live claim" 1 (live control);
  Alcotest.(check int)
    "two separate double spans leave the middle claim live like the control" 1
    (live ascii_double);
  Alcotest.(check int)
    "two separate single spans leave the middle claim live" 1
    (live ascii_single);
  Alcotest.(check int)
    "two separate curly double spans leave the middle claim live" 1
    (live curly_double);
  Alcotest.(check int)
    "two separate curly single spans leave the middle claim live" 1
    (live curly_single);
  (* The strong arm's A1 sentence. The second span quotes the status
     word, so the word is attribution under QCK6-002: the sentence fires
     0 after the widening, and the ruling's live-claim sentence is the
     cell above, where the status sits outside both spans. *)
  Alcotest.(check int)
    "the A1 sentence with a quoted second status stays silent" 0
    (live "the note is \"done\", the fallback is \"deferred\"")

(* The interaction cells the rulings name: a contraction quoted with
   single marks, a live contraction beside a quoted span, and the
   three-level mixed nesting. *)
let interaction_cells () =
  let s8 = "The policy is out of scope." in
  Alcotest.(check int)
    "ain't inside single quotes reads as its spelled control"
    (conflicts (run (scope_charter "the policy is 'am not deferred'" s8)))
    (conflicts (run (scope_charter "the policy is 'ain't deferred'" s8)));
  Alcotest.(check int)
    "the ain't-inside-single-quotes cell stays silent" 0
    (conflicts (run (scope_charter "the policy is 'ain't deferred'" s8)));
  Alcotest.(check int)
    "a live contraction beside a quoted span reads as its spelled control"
    (conflicts
       (run
          (scope_charter
             "the policy is 'clear' and the fallback is not deferred"
             "The fallback is out of scope.")))
    (conflicts
       (run
          (scope_charter "the policy is 'clear' and the fallback isn't deferred"
             "The fallback is out of scope.")));
  let raw = "the note is \"the policy is 'isn't \"deferred\" today' clear\"" in
  let ctl = "the note is \"the policy is 'is not \"deferred\" today' clear\"" in
  Alcotest.(check int)
    "the three-level mixed nesting reads the contraction as its control"
    (conflicts (run (scope_charter ctl "The note is out of scope.")))
    (conflicts (run (scope_charter raw "The note is out of scope.")))

let suite =
  ( "battery6batch",
    [
      Alcotest.test_case "the widened quote-span character set" `Quick
        quote_span_widening;
      Alcotest.test_case "the per-pair span pairing" `Quick per_pair_spans;
      Alcotest.test_case "the interaction cells" `Quick interaction_cells;
    ] )
