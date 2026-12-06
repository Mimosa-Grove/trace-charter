(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* one_copy - the one-copy gate over the library sources.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: the registry must derive from the pinned grammar. A library module that
   carries a slot literal or a derivation count has copied the oracle. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "one_copy: the library directory was not found"
  else if Sys.file_exists (Filename.concat dir "lib") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let root = find_root (Sys.getcwd ()) 8

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let modules =
  Sys.readdir (Filename.concat root "lib")
  |> Array.to_list
  |> List.filter (fun name ->
      Filename.check_suffix name ".ml" || Filename.check_suffix name ".mli")
  |> List.sort compare

let alnum c =
  (c >= '0' && c <= '9')
  || (c >= 'A' && c <= 'Z')
  || (c >= 'a' && c <= 'z')
  || c = '_'

let literal_at text i =
  let before = if i = 0 then '\000' else text.[i - 1] in
  let after = if i + 1 >= String.length text then '\000' else text.[i + 1] in
  (not (alnum before)) && not (alnum after)

let count_hits text =
  let out = ref [] in
  let i = ref 0 in
  while !i < String.length text - 1 do
    let a = text.[!i] and b = text.[!i + 1] in
    if a = '2' && (b = '7' || b = '9') && literal_at text !i then
      out := String.sub text !i 2 :: !out;
    incr i
  done;
  List.rev !out

let scan () =
  let slot_hits = ref 0 in
  let count_total = ref 0 in
  List.iter
    (fun name ->
      let text =
        read_file (Filename.concat (Filename.concat root "lib") name)
      in
      if Config.find_sub "GOT-S" text <> None then incr slot_hits;
      count_total := !count_total + List.length (count_hits text))
    modules;
  (!slot_hits, !count_total)

let cell () =
  Alcotest.(check bool) "the scan reads the library" true (modules <> []);
  let slots, counts = scan () in
  Alcotest.(check int) "no library module carries a slot literal" 0 slots;
  Alcotest.(check int) "no library module carries a derivation count" 0 counts

let suite = ("one-copy", [ Alcotest.test_case "library-sources" `Quick cell ])
