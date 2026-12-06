(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* main - the process entry. Licence: AGPL-3.0-or-later.
   README pointer: the using the checker section.
   Why: the process exit stays here, so the dispatch remains testable in
   process. *)

let () =
  let args = match Array.to_list Sys.argv with _ :: rest -> rest | [] -> [] in
  exit (Trace_charter.Cli.dispatch ~out:print_string ~err:prerr_string args)
