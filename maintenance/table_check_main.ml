(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* table_check_main - the table check entry. Licence: AGPL-3.0-or-later.
   README pointer: the instruments section.
   Usage: table_check.exe <grammar> <doc> <self|corpus> [class]. *)

let () =
  match Array.to_list Sys.argv with
  | _ :: grammar :: doc :: rest ->
      let mode = match rest with m :: _ -> m | [] -> "corpus" in
      let class_ = match rest with _ :: c :: _ -> c | _ -> "none" in
      let text, code =
        if mode = "self" then Table_check.self ~grammar ~doc
        else Table_check.corpus ~grammar ~doc ~class_
      in
      print_string text;
      exit code
  | _ ->
      prerr_endline
        "usage: table_check.exe <grammar> <doc> <self|corpus> [class]";
      exit 2
