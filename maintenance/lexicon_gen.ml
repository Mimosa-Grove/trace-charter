(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lexicon_gen - emit the OCaml lexicon module from the locked data files.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: one generated source keeps the checker's word classes in one place. The
   data files are the source of truth; this tool is build machinery only. *)

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let escape s =
  let b = Buffer.create (String.length s + 2) in
  String.iter
    (fun c ->
      match c with
      | '"' -> Buffer.add_string b "\\\""
      | '\\' -> Buffer.add_string b "\\\\"
      | c -> Buffer.add_char b c)
    s;
  Buffer.contents b

let binding_name path =
  let base = Filename.remove_extension (Filename.basename path) in
  String.map (fun c -> if c = '-' then '_' else c) base

let is_pair name =
  name = "status_phrases" || name = "tension_forms" || name = "owner_forms"
  || name = "contractions"

let entries path =
  read_file path |> String.split_on_char '\n'
  |> List.filter_map (fun line ->
      let line = String.trim line in
      if line = "" || line.[0] = '#' then None
      else
        match String.split_on_char '\t' line with
        | lexeme :: rest when lexeme <> "" -> Some (lexeme, rest)
        | _ -> None)

let emit_list name rows =
  Printf.printf "let %s =\n  [\n" name;
  List.iter
    (fun (lexeme, _) -> Printf.printf "    \"%s\";\n" (escape lexeme))
    rows;
  Printf.printf "  ]\n\n"

let emit_pairs name rows =
  Printf.printf "let %s =\n  [\n" name;
  List.iter
    (fun (phrase, rest) ->
      let value = match rest with v :: _ -> v | [] -> "" in
      Printf.printf "    (\"%s\", \"%s\");\n" (escape phrase) (escape value))
    rows;
  Printf.printf "  ]\n\n"

let () =
  let files =
    match Array.to_list Sys.argv with _ :: rest -> rest | [] -> []
  in
  print_endline "(** Copyright 2026, Phill Clarke and contributors. *)";
  print_endline "";
  print_endline "(** SPDX-License-Identifier: AGPL-3.0-or-later *)";
  print_endline
    "(* lexicon_data - generated from lexicons/*.txt by lexicon_gen.";
  print_endline "   Licence: AGPL-3.0-or-later.";
  print_endline "   README pointer: the consistency checks section.";
  print_endline
    "   Why: the locked word classes have one source. Do not edit. *)";
  print_endline "";
  List.iter
    (fun path ->
      let name = binding_name path in
      let rows = entries path in
      if is_pair name then emit_pairs name rows else emit_list name rows)
    files
