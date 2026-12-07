(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* consistency_check_main - the warning-class checks over one charter pair.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Usage: consistency_check_main <charter> <residue> <grammar> <manifest> *)

let () =
  let args = match Array.to_list Sys.argv with _ :: rest -> rest | [] -> [] in
  match args with
  | charter :: residue :: grammar :: manifest_path :: _ ->
      let read path =
        let ic = open_in_bin path in
        let n = in_channel_length ic in
        let s = really_input_string ic n in
        close_in ic;
        s
      in
      let registry = Trace_charter.Config.registry (read grammar) in
      let manifest =
        match Trace_charter.Consistency.load_manifest manifest_path with
        | Some m -> m
        | None ->
            prerr_endline "consistency_check_main: manifest did not load";
            exit 2
      in
      let checks =
        Trace_charter.Consistency.run ~charter_name:charter
          ~charter:(read charter) ~residue_name:residue ~residue:(read residue)
          ~registry ~manifest
      in
      List.iter
        (fun c -> print_endline (Trace_charter.Report.check_line c))
        checks;
      Printf.printf "CHECKS: %d\n" (List.length checks);
      print_endline "CONSISTENCY END-MARKER"
  | _ ->
      prerr_endline
        "usage: consistency_check_main <charter> <residue> <grammar> <manifest>";
      exit 2
