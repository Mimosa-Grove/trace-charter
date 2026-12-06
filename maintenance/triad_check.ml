(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* triad_check - the fix-round triad, mechanically.
   Licence: AGPL-3.0-or-later. README pointer: the instruments section.
   Why: the id census and the open-question matrix are the mechanical part of
   the three fix-round disciplines; semantic adjudication stays with the
   author. Modes: doc <file>, brief <file>, doc <file> --brief <file>. *)

open Trace_charter

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let not_ids = [ "UTF-8"; "AGPL-3" ]
let is_upper c = c >= 'A' && c <= 'Z'
let is_digit c = c >= '0' && c <= '9'

let id_shape s =
  let n = String.length s in
  let i = ref 0 in
  while !i < n && is_upper s.[!i] do
    incr i
  done;
  if !i = 0 || !i >= n || s.[!i] <> '-' then false
  else (
    incr i;
    let start = !i in
    while !i < n && is_digit s.[!i] do
      incr i
    done;
    !i > start)

(* The id scan consumes letters, digits and hyphens, then skips one delimiter
   byte, exactly as the reference scanner does. *)
let extract_ids text =
  let n = String.length text in
  let out = ref [] in
  let i = ref 0 in
  while !i < n do
    if is_upper text.[!i] then (
      let buf = Buffer.create 8 in
      let j = ref !i in
      let stop = ref false in
      while (not !stop) && !j < n do
        let c = text.[!j] in
        if is_upper c || is_digit c || c = '-' then (
          Buffer.add_char buf c;
          incr j)
        else stop := true
      done;
      let s = Buffer.contents buf in
      if id_shape s then out := s :: !out;
      i := !j + 1)
    else incr i
  done;
  List.rev !out

(* A definition line: an optional bullet, then a list id, then a delimiter;
   or a list id flush at column 0 followed by a delimiter. *)
let definition_id line =
  let n = String.length line in
  let try_id start =
    let i = ref start in
    while !i < n && is_upper line.[!i] do
      incr i
    done;
    if !i = start || !i >= n || line.[!i] <> '-' then None
    else
      let d = ref (!i + 1) in
      while !d < n && is_digit line.[!d] do
        incr d
      done;
      if !d = !i + 1 then None else Some (String.sub line start (!d - start), !d)
  in
  let has_delim pos = pos < n && line.[pos] <> '\001' in
  let skip_spaces i =
    let j = ref i in
    while !j < n && line.[!j] = ' ' do
      incr j
    done;
    !j
  in
  let b = skip_spaces 0 in
  let bullet_end =
    if b < n && (line.[b] = '-' || line.[b] = '*' || line.[b] = '>') then
      Some (b + 1)
    else
      let d = ref b in
      while !d < n && is_digit line.[!d] do
        incr d
      done;
      if !d > b && !d < n && line.[!d] = '.' then Some (!d + 1) else None
  in
  match bullet_end with
  | Some e -> (
      let e = skip_spaces e in
      match try_id e with Some (id, p) when has_delim p -> Some id | _ -> None)
  | None -> (
      match try_id 0 with Some (id, p) when has_delim p -> Some id | _ -> None)

let para_of lines idx =
  let arr = Array.of_list lines in
  let len = Array.length arr in
  let start = ref idx in
  while !start > 0 && arr.(!start - 1) <> "" do
    decr start
  done;
  let stop = ref idx in
  while !stop < len - 1 && arr.(!stop + 1) <> "" do
    incr stop
  done;
  Array.to_list (Array.sub arr !start (!stop - !start + 1))

let distinct xs =
  let seen = Hashtbl.create 16 in
  List.filter
    (fun x ->
      if Hashtbl.mem seen x then false
      else (
        Hashtbl.add seen x ();
        true))
    xs

let all_digits s = s <> "" && String.for_all (fun c -> is_digit c) s

let oq_shape id =
  Config.has_prefix "OQ-" id
  && all_digits (Config.slice id 3 (String.length id))
  && String.length id > 3

let doc_lines path =
  let text = read_file path in
  let lines = Config.split_on "\n" text in
  let all_ids = extract_ids text in
  let defined = Hashtbl.create 16 in
  let def_counts = Hashtbl.create 16 in
  List.iter
    (fun line ->
      match definition_id line with
      | Some id when not (List.mem id not_ids) ->
          Hashtbl.replace defined id ();
          let count =
            1 + Option.value ~default:0 (Hashtbl.find_opt def_counts id)
          in
          Hashtbl.replace def_counts id count
      | _ -> ())
    lines;
  let counted =
    Hashtbl.fold
      (fun id count acc -> if count > 1 then (id, count) :: acc else acc)
      def_counts []
  in
  let mentions = Hashtbl.create 16 in
  List.iter
    (fun id -> if not (List.mem id not_ids) then Hashtbl.replace mentions id ())
    all_ids;
  let sorted_keys table =
    Hashtbl.fold (fun k () acc -> k :: acc) table [] |> List.sort compare
  in
  let adjudicate =
    List.sort (fun (a, _) (b, _) -> compare a b) counted
    |> List.map (fun (id, count) ->
        Printf.sprintf "DUPLICATE DEFINITION: %s defined %dx" id count)
  in
  let fails =
    sorted_keys mentions
    |> List.filter (fun id -> not (Hashtbl.mem defined id))
    |> List.map (fun id ->
        Printf.sprintf "DANGLING REFERENCE: %s referenced, never defined" id)
  in
  (* The reference tests the mentions SET against 1 and so never prints a note.
     The port mirrors the observed output: no ORPHAN note prints. *)
  let notes = [] in
  let oq_ids = sorted_keys mentions |> List.filter oq_shape in
  let matrix =
    List.map
      (fun oq ->
        match
          List.find_index (fun line -> Config.find_sub oq line <> None) lines
        with
        | None -> (oq, [])
        | Some idx ->
            let par_lines = para_of lines idx in
            let capped =
              if List.length par_lines > 12 then
                match par_lines with first :: _ -> [ first ] | [] -> []
              else par_lines
            in
            let par = String.concat " " capped in
            let touch =
              extract_ids par
              |> List.filter (fun id -> id <> oq && Hashtbl.mem defined id)
              |> distinct
            in
            (oq, touch))
      oq_ids
  in
  let markers =
    List.concat_map
      (fun line ->
        List.filter_map
          (fun marker ->
            if Config.find_sub marker line <> None then
              Some ("MARKER " ^ Config.trim line)
            else None)
          [ "TODO"; "FIXME"; "TBD" ])
      lines
  in
  let out =
    [
      "TRIAD: doc " ^ path;
      Printf.sprintf "ids: %d mentions, %d defined" (List.length all_ids)
        (Hashtbl.length defined);
      Printf.sprintf "OQ open: %d" (List.length oq_ids);
    ]
    @ List.map (fun n -> "NOTE  " ^ n) notes
    @ List.map (fun f -> "FAIL  " ^ f) fails
    @ [ "ADJUDICATE (author dispositions each in the round record):" ]
    @ List.map (fun a -> "  ADJ  " ^ a) adjudicate
    @ [
        Printf.sprintf
          "OQ MATRIX (%d rows; author adjudicates each; record in round \
           record):"
          (List.length matrix);
      ]
    @ List.map
        (fun (oq, touch) ->
          Printf.sprintf "  %s touches: %s" oq
            (match touch with
            | [] -> "(none - is it genuinely open?)"
            | xs -> String.concat ", " xs))
        matrix
    @ markers
    @ [
        (if fails = [] then "TRIAD: DOC PASS"
         else Printf.sprintf "TRIAD: DOC FAIL (%d)" (List.length fails));
        "TRIAD END-MARKER";
      ]
  in
  (String.concat "\n" out ^ "\n", match fails with [] -> 0 | _ -> 1)

let doc path = doc_lines path

let brief path =
  let text = Config.ascii_lower (read_file path) in
  let fails = ref [] in
  let need phrase message =
    if Config.find_sub phrase text = None then fails := !fails @ [ message ]
  in
  need "class sweep" "missing CLASS SWEEP duty (triad 1)";
  need "strictest path"
    "missing STRICTEST PATH decision-upfront statement (triad 2)";
  need "contradiction matrix" "missing CONTRADICTION MATRIX duty (triad 3)";
  let out =
    List.map (fun f -> "FAIL  " ^ f) !fails
    @ [
        (if !fails = [] then "TRIAD: BRIEF PASS " ^ path
         else Printf.sprintf "TRIAD: BRIEF FAIL (%d)" (List.length !fails));
        "TRIAD END-MARKER";
      ]
  in
  (String.concat "\n" out ^ "\n", match !fails with [] -> 0 | _ -> 1)
