(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* triad_check_main - the triad check entry. Licence: AGPL-3.0-or-later.
   README pointer: the instruments section.
   Usage: triad_check.exe doc <file> [--brief <file>] | brief <file>. *)

let () =
  match Array.to_list Sys.argv with
  | _ :: "doc" :: path :: rest -> (
      let text, code = Triad_check.doc path in
      print_string text;
      match rest with
      | "--brief" :: brief_path :: _ ->
          let brief_text, brief_code = Triad_check.brief brief_path in
          print_string brief_text;
          exit (if code <> 0 || brief_code <> 0 then 1 else 0)
      | _ -> exit code)
  | _ :: "brief" :: path :: _ ->
      let text, code = Triad_check.brief path in
      print_string text;
      exit code
  | _ ->
      prerr_endline
        "usage: triad_check.exe doc <file> [--brief <brief>] | brief <file>";
      exit 2
