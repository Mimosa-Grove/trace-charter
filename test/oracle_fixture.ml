(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* oracle_fixture - the shared reader for the captured oracle files.
   Licence: AGPL-3.0-or-later. README pointer: the tests section. *)

let rec find_root dir fuel =
  if fuel = 0 then failwith "oracle_fixture: fixtures directory not found"
  else if Sys.file_exists (Filename.concat dir "fixtures") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let path name =
  Filename.concat (find_root (Sys.getcwd ()) 8) ("fixtures/oracle/" ^ name)

let read_lines name =
  let ic = open_in (path name) in
  let rec loop acc =
    match input_line ic with
    | line -> loop (line :: acc)
    | exception End_of_file ->
        close_in ic;
        List.rev acc
  in
  loop []

let rows name =
  List.filter
    (fun line -> String.length line > 0 && line.[0] <> '#')
    (read_lines name)

let data name =
  List.filter
    (fun line ->
      String.length line > 0
      && line.[0] <> '#'
      && not (String.ends_with ~suffix:"END-MARKER" line))
    (read_lines name)

let first_difference got want =
  let rec loop i = function
    | [], [] -> None
    | g :: gs, w :: ws ->
        if g = w then loop (i + 1) (gs, ws) else Some (i + 1, g, w)
    | g :: _, [] -> Some (i + 1, g, "<missing>")
    | [], w :: _ -> Some (i + 1, "<missing>", w)
  in
  loop 0 (got, want)

let check_golden name got want =
  match first_difference got want with
  | None -> ()
  | Some (i, g, w) ->
      Alcotest.failf "%s: first difference at line %d\n got: %S\nwant: %S" name
        i g w

let fields line = String.split_on_char '|' line
let csv value = String.split_on_char ',' value
