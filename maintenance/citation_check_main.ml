(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* citation_check_main - the citation check entry. Licence: AGPL-3.0-or-later.
   README pointer: the instruments section.
   Usage: citation_check.exe <root> <doc> [<doc> ...]. *)

let () =
  match Array.to_list Sys.argv with
  | _ :: root :: docs when docs <> [] ->
      let text, code = Citation_check.check ~root docs in
      print_string text;
      exit code
  | _ ->
      prerr_endline "usage: citation_check.exe <root> <doc> [<doc> ...]";
      exit 2
