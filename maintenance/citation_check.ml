(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* citation_check - resolve every path:line citation in a document.
   Licence: AGPL-3.0-or-later. README pointer: the instruments section.
   Why: a stale citation is a finding in its own right, and the check needs one
   explicit root so the tool works outside the author's checkout. *)

open Trace_charter

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let trim_chars chars text =
  let n = String.length text in
  let mem c = String.contains chars c in
  let start = ref 0 in
  while !start < n && mem text.[!start] do
    incr start
  done;
  let stop = ref n in
  while !stop > !start && mem text.[!stop - 1] do
    decr stop
  done;
  String.sub text !start (!stop - !start)

let all_digits text =
  text <> "" && String.for_all (fun c -> c >= '0' && c <= '9') text

let looks_like_path text =
  Config.find_sub "/" text <> None && String.length text > 3

let line_count path = List.length (Config.split_on "\n" (read_file path))

let check_doc ~root docpath =
  let issues = ref [] in
  let line_no = ref 0 in
  List.iter
    (fun raw_line ->
      incr line_no;
      let line = Config.replace_all "`" "" raw_line in
      List.iter
        (fun tok ->
          let clean = trim_chars "();:,.[]\"'" tok in
          match Config.find_sub ":" clean with
          | Some colon when colon > 3 ->
              let path_part = Config.slice clean 0 colon in
              let line_part =
                Config.slice clean (colon + 1) (String.length clean)
              in
              if all_digits line_part && looks_like_path path_part then
                let target = Filename.concat root path_part in
                let line_num = int_of_string_opt line_part in
                if Sys.file_exists target then
                  let count = line_count target in
                  match line_num with
                  | Some n when n > count ->
                      issues :=
                        Printf.sprintf
                          "%s:%d: LINE OUT OF RANGE: %s (line %d, file has %d \
                           lines)"
                          docpath !line_no path_part n count
                        :: !issues
                  | _ -> ()
                else
                  issues :=
                    Printf.sprintf "%s:%d: PATH MISSING: %s" docpath !line_no
                      target
                    :: !issues
          | _ -> ())
        (Config.split_on " " line))
    (Config.split_on "\n" (read_file docpath));
  List.rev !issues

let check ~root docs =
  let issues = List.concat_map (fun doc -> check_doc ~root doc) docs in
  let lines =
    match issues with
    | [] ->
        [ Printf.sprintf "CITATIONS: all resolve (%d docs)" (List.length docs) ]
    | _ ->
        issues @ [ Printf.sprintf "CITATIONS: %d stale" (List.length issues) ]
  in
  (String.concat "\n" lines ^ "\n", match issues with [] -> 0 | _ -> 1)
