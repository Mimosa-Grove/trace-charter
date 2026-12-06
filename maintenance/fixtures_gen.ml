(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* fixtures_gen - the mutant-cell generator.
   Licence: AGPL-3.0-or-later. README pointer: the tests section.
   Why: every mutant cell is generated from the pinned conformant cell with one
   fault, so no fixture is hand-edited and each cell's blob is reproducible. *)

open Trace_charter

type generated_cell = {
  gc_cell : string;
  gc_expected : string;
  gc_file : string;
  gc_fault : string;
  gc_anchor : int;
  gc_text : string;
}

type generated_record = { gr_cell : string; gr_file : string; gr_text : string }

type built = {
  bb_base : string;
  bb_base_blob : string;
  bb_shuffle_file : string;
  bb_shuffle_text : string;
  bb_cells : generated_cell list;
  bb_records : generated_record list;
}

type manifest_entry = {
  me_anchor : int;
  me_blob : string;
  me_cell : string;
  me_expected : string;
  me_fault : string;
  me_file : string;
}

let base = "conformant-dc1.md"
let out_dir = "tests/corpus/mutants"

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let write_file path text =
  let oc = open_out_bin path in
  output_string oc text;
  close_out oc

let read_lines text = Config.split_on "\n" text
let join_lines lines = String.concat "\n" lines

let line_index lines exact =
  let rec loop i = function
    | [] -> None
    | x :: xs -> if x = exact then Some i else loop (i + 1) xs
  in
  loop 0 lines

let take n xs =
  let rec loop i acc = function
    | [] -> List.rev acc
    | _ when i = 0 -> List.rev acc
    | x :: xs -> loop (i - 1) (x :: acc) xs
  in
  loop n [] xs

let drop n xs =
  let rec loop i = function
    | [] -> []
    | xs when i = 0 -> xs
    | _ :: xs -> loop (i - 1) xs
  in
  loop n xs

let raise_bad message = failwith message

let fill_indexes slot_ids lines =
  List.mapi (fun i line -> (i, line)) lines
  |> List.filter_map (fun (i, line) ->
      let t = Config.trim line in
      if Config.has_prefix "|" t then
        let cells = Config.row_cells t in
        match cells with
        | first :: _ when List.length cells = 4 && List.mem first slot_ids ->
            Some (i, first, cells)
        | _ -> None
      else None)

let row_text cells =
  "|"
  ^ String.concat "|"
      (List.map (fun c -> if c = "" then " " else " " ^ c ^ " ") cells)
  ^ "|"

let replace_line lines idx text =
  List.mapi (fun i line -> if i = idx then text else line) lines

let insert_at idx new_lines lines = take idx lines @ new_lines @ drop idx lines

let insert_before lines heading new_lines =
  match line_index lines heading with
  | None -> raise_bad ("generator: heading not found: " ^ heading)
  | Some idx -> insert_at idx new_lines lines

let insert_after lines idx new_lines = insert_at (idx + 1) new_lines lines

let change_cell lines idx at value =
  let cells = Config.row_cells (Config.trim (List.nth lines idx)) in
  let next = List.mapi (fun i c -> if i = at then value else c) cells in
  replace_line lines idx (row_text next)

let drop_fill_table lines rows =
  let drop = Hashtbl.create 32 in
  let header = "| slot | value | evidence | status |" in
  (match line_index lines header with
  | Some h ->
      Hashtbl.replace drop h ();
      if
        h + 1 < List.length lines
        && Config.find_sub "---" (List.nth lines (h + 1)) <> None
      then Hashtbl.replace drop (h + 1) ()
  | None -> ());
  List.iter (fun (idx, _, _) -> Hashtbl.replace drop idx ()) rows;
  List.filteri (fun i _ -> not (Hashtbl.mem drop i)) lines

let routing_section_number value =
  let low = Config.ascii_lower value in
  match Config.find_sub "routing section" low with
  | None -> None
  | Some at ->
      let tail = Config.slice value at (String.length value) in
      let n = String.length tail in
      let digits start =
        let rec loop i acc =
          if i < n && tail.[i] >= '0' && tail.[i] <= '9' then
            loop (i + 1) ((acc * 10) + (Char.code tail.[i] - 48))
          else if i = start then None
          else Some acc
        in
        loop start 0
      in
      let rec search from =
        match Config.find_sub ~from "section " tail with
        | None -> None
        | Some p -> (
            match digits (p + 8) with Some d -> Some d | None -> search (p + 1))
      in
      search 0

let drop_section lines n =
  let dropping = ref false in
  let dropped = ref 0 in
  let out = ref [] in
  List.iter
    (fun line ->
      let t = Config.trim line in
      let heading = Config.has_prefix "## " t in
      if heading && Config.has_prefix ("## " ^ string_of_int n ^ ".") t then (
        dropping := true;
        incr dropped)
      else if heading && !dropping then (
        dropping := false;
        out := line :: !out)
      else if !dropping then ()
      else out := line :: !out)
    lines;
  if !dropped <> 1 then
    raise_bad "generator: the omitted section heading was not found";
  List.rev !out

let section_anchor lines n =
  let text = join_lines lines in
  let top =
    List.filter
      (fun (h : Config.heading) -> Config.find_sub "." h.Config.h_number = None)
      (Config.numbered_headings text)
  in
  let above =
    List.filter
      (fun (h : Config.heading) -> int_of_string h.Config.h_number > n)
      top
  in
  match above with
  | (h : Config.heading) :: _ -> h.Config.h_line
  | [] -> (
      match List.rev top with
      | (h : Config.heading) :: _ -> h.Config.h_line
      | [] -> 1)

let reverse_rows lines rows =
  let row_at = Hashtbl.create 32 in
  List.iter (fun (idx, _, _) -> Hashtbl.replace row_at idx ()) rows;
  let texts =
    ref (List.rev (List.map (fun (idx, _, _) -> List.nth lines idx) rows))
  in
  List.mapi
    (fun i line ->
      if Hashtbl.mem row_at i then
        match !texts with
        | t :: ts ->
            texts := ts;
            t
        | [] -> line
      else line)
    lines

let cell_of_kind name expected fault lines anchor =
  {
    gc_cell = name;
    gc_expected = expected;
    gc_file = name ^ ".md";
    gc_fault = fault;
    gc_anchor = anchor;
    gc_text = join_lines lines;
  }

let cell_of name fault lines anchor = cell_of_kind name name fault lines anchor
let nth_row rows i = List.nth rows i

let build_cells base_text grammar_text =
  let registry = Config.registry grammar_text in
  let slot_ids = registry.Config.slots in
  let lines = read_lines base_text in
  let rows = fill_indexes slot_ids lines in
  if List.length rows <> 27 then
    raise_bad "generator: the base cell does not carry 27 rows";
  List.iter
    (fun (idx, _, cells) ->
      if List.nth lines idx <> row_text cells then
        raise_bad "generator: the row rebuild is not byte-identical")
    rows;
  let cells = ref [] in
  let push c = cells := c :: !cells in
  let i8, _, cells8 = nth_row rows 8 in
  let slot_cells = List.mapi (fun i c -> if i = 1 then "" else c) cells8 in
  push
    (cell_of "slot" "one value cell emptied"
       (replace_line lines i8 (row_text slot_cells))
       (i8 + 1));
  let rank_line = "The kind ranks are entry, gate, construct and run-level." in
  let rank_lines =
    insert_before lines "## 5. The routing table" [ rank_line; rank_line ]
  in
  let rank_at =
    match line_index lines "## 5. The routing table" with
    | Some x -> x
    | None -> raise_bad "generator: the routing heading is missing"
  in
  push
    (cell_of "consistency" "one ranking stated twice" rank_lines (rank_at + 2));
  push
    (cell_of "term" "a second glossary definition"
       (insert_before lines "## 4. The fill table"
          [ "- Cell: a second definition of one check group." ])
       (match line_index lines "## 4. The fill table" with
       | Some x -> x + 1
       | None -> raise_bad "generator: the fill heading is missing"));
  let terms_anchor () =
    match line_index lines "## 3. Terms" with
    | Some x -> x + 1
    | None -> raise_bad "generator: the terms heading is missing"
  in
  push
    (cell_of "ruling" "a superseded form in a body section"
       (insert_before lines "## 3. Terms"
          [ "The frozen mode remains available for old runs." ])
       (terms_anchor ()));
  push
    (cell_of "claim" "one count without a binding"
       (insert_before lines "## 3. Terms"
          [ "The run reports twelve check counts." ])
       (terms_anchor ()));
  push
    (cell_of "criterion" "one criterion without an artefact"
       (insert_before lines "## 3. Terms"
          [ "AC1. The script reports its results." ])
       (terms_anchor ()));
  push
    (cell_of "reference" "one unresolved citation"
       (insert_before lines "## 3. Terms"
          [ "See section 12 for the record form." ])
       (terms_anchor ()));
  let i20, _, cells20 = nth_row rows 20 in
  let value20 = List.nth cells20 1 in
  let changed_value =
    Config.replace_all "rulings: none" "rulings: prose" value20
  in
  let pair_lines = change_cell lines i20 1 changed_value in
  push
    (cell_of "pair" "one changed fill against a current record" pair_lines
       (i20 + 1));
  let i0, _, cells0 = nth_row rows 0 in
  let bad_cells = cells0 @ [ "extra" ] in
  push
    (cell_of "construct" "one row that does not parse"
       (replace_line lines i0 (row_text bad_cells))
       (i0 + 1));
  let i25, _, cells25 = nth_row rows 25 in
  let section_number =
    match routing_section_number (List.nth cells25 1) with
    | Some n -> n
    | None -> raise_bad "generator: the routing row names no routing section"
  in
  push
    (cell_of_kind "omitted-section" "construct"
       ("one declared section omitted: section " ^ string_of_int section_number)
       (drop_section lines section_number)
       (i25 + 1));
  let dup_row = nth_row rows 8 in
  let di, _, _ = dup_row in
  push
    (cell_of_kind "duplicate-row" "slot" "a second row for one slot"
       (insert_after lines di [ List.nth lines di ])
       (di + 2));
  let foreign_cells =
    [
      "GOT-Z99";
      "domain: accept-iff total";
      "agent; section 1; rationale: synthetic; priority: none; owner: agent; \
       risk: none";
      "FILLED";
    ]
  in
  push
    (cell_of_kind "non-registry-row" "slot" "a fill row outside the registry"
       (insert_after lines di [ row_text foreign_cells ])
       (di + 2));
  List.iter
    (fun n ->
      let dropped = drop_section lines n in
      push
        (cell_of_kind
           ("omitted-section-" ^ string_of_int n)
           "construct"
           ("one undeclared section omitted: section " ^ string_of_int n)
           dropped (section_anchor dropped n)))
    [ 1; 6; 7 ];
  push
    (cell_of "review-lock" "a changed fill with a recorded entry" pair_lines
       (i20 + 1));
  let h = line_index lines "| slot | value | evidence | status |" in
  push
    (cell_of "entry" "a copy with no fill table"
       (drop_fill_table lines rows)
       (match h with Some x -> x + 1 | None -> 0));
  let records = ref [] in
  let revision = Digest.sha256 base_text in
  let slot20 = List.nth cells20 0 in
  let value20 = List.nth cells20 1 in
  let status20 = List.nth cells20 3 in
  let fill = Digest.fill_hash value20 status20 in
  List.iter
    (fun name ->
      let status = if name = "pair" then "recorded" else "reviewed" in
      let reviewer = if name = "pair" then "" else "s2-generator" in
      let text =
        Printf.sprintf
          "@[{:slot \"%s\" :fill \"%s\" :status \"%s\" :reviewer \"%s\" \
           :revision \"%s\"}]\n"
          slot20 fill status reviewer revision
      in
      records :=
        { gr_cell = name; gr_file = name ^ ".lock.jdn"; gr_text = text }
        :: !records)
    [ "pair"; "review-lock" ];
  let shuffle_text = join_lines (reverse_rows lines rows) in
  {
    bb_base = base;
    bb_base_blob = Digest.git_blob_hash base_text;
    bb_shuffle_file = "shuffle.md";
    bb_shuffle_text = shuffle_text;
    bb_cells = List.rev !cells;
    bb_records = List.rev !records;
  }

let quote_string s =
  let b = Buffer.create (String.length s + 2) in
  Buffer.add_char b '"';
  String.iter
    (fun c ->
      match c with
      | '"' -> Buffer.add_string b "\\\""
      | '\\' -> Buffer.add_string b "\\\\"
      | '\n' -> Buffer.add_string b "\\n"
      | '\r' -> Buffer.add_string b "\\r"
      | '\t' -> Buffer.add_string b "\\t"
      | c -> Buffer.add_char b c)
    s;
  Buffer.add_char b '"';
  Buffer.contents b

let write_cells dir built =
  if not (Sys.file_exists dir) then Sys.mkdir dir 0o755;
  let entries = ref [] in
  List.iter
    (fun c ->
      write_file (Filename.concat dir c.gc_file) c.gc_text;
      entries :=
        {
          me_anchor = c.gc_anchor;
          me_blob = Digest.git_blob_hash c.gc_text;
          me_cell = c.gc_cell;
          me_expected = c.gc_expected;
          me_fault = c.gc_fault;
          me_file = c.gc_file;
        }
        :: !entries)
    built.bb_cells;
  write_file (Filename.concat dir built.bb_shuffle_file) built.bb_shuffle_text;
  List.iter
    (fun r -> write_file (Filename.concat dir r.gr_file) r.gr_text)
    built.bb_records;
  let entries = List.rev !entries in
  let cell_text (e : manifest_entry) =
    "{:anchor " ^ string_of_int e.me_anchor ^ " :blob " ^ quote_string e.me_blob
    ^ " :cell " ^ quote_string e.me_cell ^ " :expected "
    ^ quote_string e.me_expected ^ " :fault " ^ quote_string e.me_fault
    ^ " :file " ^ quote_string e.me_file ^ "}"
  in
  let record_files =
    List.map (fun r -> quote_string r.gr_file) built.bb_records
  in
  let text =
    "{:base " ^ quote_string built.bb_base ^ " :base-blob "
    ^ quote_string built.bb_base_blob
    ^ " :cells @["
    ^ String.concat " " (List.map cell_text entries)
    ^ "] :records @["
    ^ String.concat " " record_files
    ^ "] :shuffle "
    ^ quote_string built.bb_shuffle_file
    ^ "}\n"
  in
  write_file (Filename.concat dir "manifest.jdn") text;
  entries
