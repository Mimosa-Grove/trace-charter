(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* table_check - re-derive a charter's fill table, routing table, counts and
   pins, and apply the grammar's SC0 parse to the document under test.
   Licence: AGPL-3.0-or-later. README pointer: the instruments section.
   Why: the vendored charter's own table is a gate; the corpus leg checks a
   document against the grammar's registry. The docs-lane pin leg is not part
   of this tool: those pins name a repository this package does not ship. *)

open Trace_charter

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

type acc = {
  mutable out : string list;
  mutable checks : int;
  mutable fails : int;
}

let ok acc tag good note =
  acc.checks <- acc.checks + 1;
  let line =
    if good then "PASS " ^ tag
    else (
      acc.fails <- acc.fails + 1;
      "FAIL " ^ tag ^ ": " ^ note)
  in
  acc.out <- acc.out @ [ line ]

let row_cells line =
  let parts = List.map Config.trim (Config.split_on "|" line) in
  let parts = match parts with "" :: rest -> rest | _ -> parts in
  let parts =
    List.rev (match List.rev parts with "" :: rest -> rest | _ -> parts)
  in
  parts

let axis_list axes_cell decision =
  Config.split_on ". " axes_cell
  |> List.map Config.trim
  |> List.filter (fun t -> t <> "")
  |> List.map (fun t ->
      match Config.find_sub ": " t with
      | Some colon ->
          let name = Config.ascii_lower (Config.slice t 0 colon) in
          let values =
            Config.slice t (colon + 2) (String.length t) |> fun v ->
            Config.split_on " / " v |> List.map Config.trim
          in
          { Config.ax_name = name; ax_tokens = values; ax_multi = false }
      | None ->
          let values = Config.split_on " / " t |> List.map Config.trim in
          {
            Config.ax_name = Config.ascii_lower decision;
            ax_tokens = values;
            ax_multi = false;
          })

let reg_header =
  "| slot | mandatory decision | axes (closed set) | open output | slot-check |"

let parse_registry text =
  let reg = ref [] in
  let in_reg = ref false in
  List.iter
    (fun line ->
      let t = Config.trim line in
      if t = reg_header then in_reg := true
      else if !in_reg then
        if Config.has_prefix "| GOT-S" t then
          let cells = row_cells t in
          match cells with
          | slot :: decision :: axes :: _ ->
              reg := (slot, decision, axis_list axes decision) :: !reg
          | _ -> ()
        else if not (Config.has_prefix "|" t) then in_reg := false)
    (Config.split_on "\n" text);
  List.rev !reg

let parse_fills text =
  List.filter_map
    (fun line ->
      let t = Config.trim line in
      if Config.has_prefix "| GOT-S" t then
        match row_cells t with
        | [ slot; value; evid; status ] -> Some (slot, value, evid, status)
        | _ -> None
      else None)
    (Config.split_on "\n" text)

let entries_of value =
  let parts = Config.split_on "; " value in
  let n = List.length parts in
  List.mapi
    (fun i p ->
      if i = n - 1 then
        match Config.find_sub ". " p with
        | Some dot -> Config.slice p 0 dot
        | None -> p
      else p)
    parts

let cell_faults value axes =
  let out = ref [] in
  (if value <> "" then
     let pos = ref 0 in
     List.iter
       (fun entry ->
         let axis = ref None in
         let v = ref entry in
         (match Config.find_sub ": " entry with
         | Some colon -> (
             let name = Config.ascii_lower (Config.slice entry 0 colon) in
             v := Config.slice entry (colon + 2) (String.length entry);
             match
               List.find_opt
                 (fun (a : Config.axis) -> a.Config.ax_name = name)
                 axes
             with
             | None ->
                 out := !out @ [ ("label", "label does not resolve: " ^ name) ]
             | Some a -> (
                 axis := Some a;
                 let names =
                   List.map (fun (a : Config.axis) -> a.Config.ax_name) axes
                 in
                 match List.find_index (fun x -> x = name) names with
                 | Some idx -> pos := idx + 1
                 | None -> ()))
         | None ->
             if !pos < List.length axes then axis := Some (List.nth axes !pos)
             else
               out :=
                 !out @ [ ("order", "entry beyond the axis set: " ^ entry) ];
             pos := !pos + 1);
         match !axis with
         | Some (a : Config.axis) ->
             Config.split_on ", " !v
             |> List.iter (fun tok ->
                 if not (List.mem tok a.Config.ax_tokens) then
                   out :=
                     !out
                     @ [
                         ( "token",
                           "token not in the closed set: " ^ a.Config.ax_name
                           ^ "=" ^ tok );
                       ])
         | None -> ())
       (entries_of value));
  !out

let row_faults value evid status axes =
  let out = ref [] in
  (match status with
  | "N/A" ->
      if not (Config.has_prefix "N/A: " value) then
        out := !out @ [ ("na", "N/A reason prefix missing") ];
      if String.length value < 20 then
        out := !out @ [ ("na", "N/A reason too thin to name an absence") ]
  | "OPEN" -> ()
  | "FILLED" -> (
      match axes with
      | Some a when a <> [] -> out := cell_faults value a
      | _ -> ())
  | _ ->
      out := !out @ [ ("status", "status outside the closed set: " ^ status) ]);
  let first_entry =
    match Config.split_on "; " evid with x :: _ -> x | [] -> ""
  in
  if not (List.mem first_entry [ "draft"; "person"; "agent" ]) then
    out := !out @ [ ("origin", "origin token absent: " ^ first_entry) ];
  List.iter
    (fun pr ->
      if Config.find_sub pr evid = None then
        out := !out @ [ ("prompt", "four-prompt answer absent: " ^ pr) ])
    [ "rationale: "; "priority: "; "owner: "; "risk: " ];
  !out

let count_keys =
  [ "token"; "label"; "order"; "status"; "na"; "origin"; "prompt" ]

let at_slots =
  [
    "GOT-S01"; "GOT-S02d"; "GOT-S05"; "GOT-S07"; "GOT-S14"; "GOT-S19"; "GOT-S21";
  ]

let core_ids =
  [
    "GOT-S01";
    "GOT-S02";
    "GOT-S03";
    "GOT-S04";
    "GOT-S05";
    "GOT-S06";
    "GOT-S07";
    "GOT-S08";
    "GOT-S09";
    "GOT-S10";
    "GOT-S11";
    "GOT-S12";
    "GOT-S13";
    "GOT-S14";
    "GOT-S15";
    "GOT-S16";
    "GOT-S17";
    "GOT-S18";
    "GOT-S19";
    "GOT-S20";
    "GOT-S21";
    "GOT-S24";
    "GOT-S25";
  ]

type doc_state = {
  ds_lines : string list;
  ds_registry_count : int;
  ds_fills : (string * string * string * string) list;
  ds_n_filled : int;
  ds_n_open : int;
  ds_n_na : int;
  ds_bad_rows : int;
  ds_sc0 : int;
  ds_prompt : int;
  ds_witness_lines : int;
  ds_missing : string list;
}

let slot_norm slot =
  Config.replace_all "a" ""
    (Config.replace_all "b" ""
       (Config.replace_all "c" ""
          (Config.replace_all "d" "" (Config.replace_all "e" "" slot))))

let build grammar_path doc_path class_ =
  let grammar = read_file grammar_path in
  let doc = read_file doc_path in
  let reg = parse_registry grammar in
  let reg_by_slot = List.map (fun (slot, _, axes) -> (slot, axes)) reg in
  let fills = parse_fills doc in
  let n_filled = ref 0 and n_open = ref 0 and n_na = ref 0 in
  List.iter
    (fun (_, _, _, status) ->
      match status with
      | "FILLED" -> incr n_filled
      | "OPEN" -> incr n_open
      | "N/A" -> incr n_na
      | _ -> ())
    fills;
  let counts = Hashtbl.create 8 in
  List.iter (fun k -> Hashtbl.replace counts k 0) count_keys;
  let bad_slots = Hashtbl.create 8 in
  let fault_lines = ref [] in
  List.iter
    (fun (slot, value, evid, status) ->
      let axes = List.assoc_opt slot reg_by_slot in
      let fs = row_faults value evid status axes in
      if fs <> [] then Hashtbl.replace bad_slots slot ();
      List.iter
        (fun (k, m) ->
          Hashtbl.replace counts k
            (1 + Option.value ~default:0 (Hashtbl.find_opt counts k));
          fault_lines :=
            !fault_lines @ [ Printf.sprintf "  %s [%s] %s" slot k m ])
        fs)
    fills;
  let count_of k = Option.value ~default:0 (Hashtbl.find_opt counts k) in
  let total ks = List.fold_left (fun n k -> n + count_of k) 0 ks in
  let sc0 = total [ "token"; "label"; "order"; "status"; "na"; "origin" ] in
  let at_witnesses =
    List.fold_left
      (fun n (slot, _, _, status) ->
        if status = "FILLED" && List.mem slot at_slots then n + 1 else n)
      0 fills
  in
  let witness_lines = at_witnesses + count_of "prompt" in
  let present = Hashtbl.create 32 in
  List.iter
    (fun (slot, _, _, _) -> Hashtbl.replace present (slot_norm slot) ())
    fills;
  let missing =
    if class_ = "DC-1" || class_ = "DC-2" then
      List.filter (fun id -> not (Hashtbl.mem present id)) core_ids
    else []
  in
  let sorted_keys =
    List.sort compare (Hashtbl.fold (fun k _ acc -> k :: acc) counts [])
  in
  let summary =
    [
      Printf.sprintf "rows %d FILLED %d OPEN %d N/A %d missing %d"
        (List.length fills) !n_filled !n_open !n_na (List.length missing);
    ]
    @ List.map (fun k -> Printf.sprintf "%s %d" k (count_of k)) sorted_keys
    @ [
        Printf.sprintf "rows with a fault %d of %d" (Hashtbl.length bad_slots)
          (List.length fills);
      ]
  in
  {
    ds_lines = !fault_lines @ summary;
    ds_registry_count = List.length reg;
    ds_fills = fills;
    ds_n_filled = !n_filled;
    ds_n_open = !n_open;
    ds_n_na = !n_na;
    ds_bad_rows = Hashtbl.length bad_slots;
    ds_sc0 = sc0;
    ds_prompt = count_of "prompt";
    ds_witness_lines = witness_lines;
    ds_missing = missing;
  }

let registry_check acc state =
  ok acc
    (Printf.sprintf "registry slots %d" 29)
    (state.ds_registry_count = 29)
    (Printf.sprintf "slots %d" state.ds_registry_count)

let corpus ~grammar ~doc ~class_ =
  let state = build grammar doc class_ in
  let acc = { out = state.ds_lines; checks = 0; fails = 0 } in
  registry_check acc state;
  acc.out <-
    acc.out
    @ [
        Printf.sprintf "SC0 faults %d, witness lines %d"
          (state.ds_sc0 + List.length state.ds_missing)
          state.ds_witness_lines;
        "TABLE CHECK END-MARKER";
      ];
  (String.concat "\n" acc.out ^ "\n", match acc.fails with 0 -> 0 | _ -> 1)

let section_between text a b =
  match (Config.find_sub a text, Config.find_sub b text) with
  | Some start, Some stop when stop > start -> Config.slice text start stop
  | _ -> ""

let table_rows text first_cell =
  let out = ref [] in
  let in_table = ref false in
  List.iter
    (fun line ->
      let t = Config.trim line in
      if Config.has_prefix "|" t && Config.find_sub "---" t <> None then
        in_table := true
      else if !in_table && Config.has_prefix "|" t then
        let cells = row_cells t in
        match cells with
        | first :: _ when Config.has_prefix first_cell first ->
            out := !out @ [ cells ]
        | _ -> ()
      else if !in_table && not (Config.has_prefix "|" t) then in_table := false)
    (Config.split_on "\n" text);
  !out

let count_value rows key =
  List.fold_left
    (fun found row ->
      match row with k :: v :: _ when k = key -> Some v | _ -> found)
    None rows

let self ~grammar ~doc =
  let state = build grammar doc "none" in
  let doc = read_file doc in
  let acc = { out = state.ds_lines; checks = 0; fails = 0 } in
  registry_check acc state;
  ok acc "fill rows 27"
    (List.length state.ds_fills = 27)
    (Printf.sprintf "rows %d" (List.length state.ds_fills));
  ok acc "FILLED 22" (state.ds_n_filled = 22)
    (Printf.sprintf "FILLED %d" state.ds_n_filled);
  ok acc "OPEN 0" (state.ds_n_open = 0)
    (Printf.sprintf "OPEN %d" state.ds_n_open);
  ok acc "N/A 5" (state.ds_n_na = 5) (Printf.sprintf "N/A %d" state.ds_n_na);
  ok acc "SC0 faults 0" (state.ds_sc0 = 0)
    (Printf.sprintf "faults %d" state.ds_sc0);
  ok acc "witness gaps 0" (state.ds_prompt = 0)
    (Printf.sprintf "gaps %d" state.ds_prompt);
  ok acc "witness lines 6"
    (state.ds_witness_lines = 6)
    (Printf.sprintf "witnesses %d" state.ds_witness_lines);
  let class_rows =
    section_between doc "## 4. The eight classes" "## 5. The review-lock check"
  in
  let rt_text =
    section_between doc "## 3. The routing table" "## 4. The eight classes"
  in
  let count_text =
    section_between doc "## 12. The count bindings" "## 13. Pins and sources"
  in
  let ac_text =
    section_between doc "### 7.1 The criteria" "### 7.3 The mutant set"
  in
  let corpus_text =
    section_between doc "### 7.2 The corpus cells" "### 7.3 The mutant set"
  in
  let glob_text =
    section_between doc "## 11. The glossary" "## 12. The count bindings"
  in
  let classes = table_rows class_rows "" in
  ok acc "classes 8"
    (List.length classes = 8)
    (Printf.sprintf "classes %d" (List.length classes));
  let kinds =
    classes
    |> List.filter_map (function _ :: _ :: _ :: k :: _ -> Some k | _ -> None)
    |> List.sort_uniq compare
  in
  ok acc "fault kinds 8 in the class table plus review-lock"
    (List.length classes = 8 && List.mem "slot" kinds)
    ("kinds " ^ String.concat ", " kinds);
  let rt_rows = table_rows rt_text "the " in
  let has_token row tok =
    List.exists (fun cell -> Config.find_sub tok cell <> None) row
  in
  let planned =
    List.length
      (List.filter
         (fun r -> has_token r "checked-with-a-planned-instrument")
         rt_rows)
  in
  let deferred =
    List.length
      (List.filter (fun r -> has_token r "deferred-with-evidence") rt_rows)
  in
  let now =
    List.length (List.filter (fun r -> has_token r "checked-now") rt_rows)
  in
  ok acc "routing rows 25"
    (List.length rt_rows = 25)
    (Printf.sprintf "rows %d" (List.length rt_rows));
  ok acc "routing 22 planned" (planned = 22)
    (Printf.sprintf "planned %d" planned);
  ok acc "routing 3 deferred" (deferred = 3)
    (Printf.sprintf "deferred %d" deferred);
  ok acc "routing 0 checked-now" (now = 0) (Printf.sprintf "now %d" now);
  let acs =
    List.length
      (List.filter
         (fun line -> Config.has_prefix "AC" line)
         (Config.split_on "\n" ac_text))
  in
  ok acc "acceptance criteria 10" (acs = 10) (Printf.sprintf "ACs %d" acs);
  let cell_rows =
    table_rows corpus_text ""
    |> List.filter (fun row ->
        match row with
        | first :: _ ->
            Config.has_prefix "conformant" first
            || Config.has_prefix "adopted" first
            || Config.has_prefix "pre-grammar" first
        | [] -> false)
  in
  ok acc "corpus cells 5"
    (List.length cell_rows = 5)
    (Printf.sprintf "cells %d" (List.length cell_rows));
  let glob_terms =
    List.length
      (List.filter
         (fun line -> Config.has_prefix "- " (Config.trim line))
         (Config.split_on "\n" glob_text))
  in
  ok acc "glossary terms 23" (glob_terms = 23)
    (Printf.sprintf "terms %d" glob_terms);
  let count_rows = table_rows count_text "" in
  let count_want =
    [
      ("fill rows in this charter", "27");
      ("FILLED rows", "22");
      ("N/A rows", "5");
      ("OPEN rows", "0");
      ("classes", "8");
      ("SC1 rules", "6");
      ("routing rows", "25");
      ("acceptance criteria", "10");
      ("corpus cells", "5");
      ("glossary terms", "23");
      ("lock states", "4");
      ("slot identifiers in the grammar registry", "29");
      ("fault kinds, witness kinds, refusal kinds", "9, 1, 4");
      ("routed planned, deferred, checked-now", "22, 3, 0");
    ]
  in
  List.iter
    (fun (key, want) ->
      let got = count_value count_rows key in
      ok acc ("count: " ^ key) (got = Some want)
        ("got " ^ Option.value ~default:"<absent>" got))
    count_want;
  let register = Hashtbl.create 32 in
  List.iter
    (fun line ->
      let t = Config.trim line in
      if Config.has_prefix "- GOT-S" t then
        match Config.find_sub ": " t with
        | Some stop -> Hashtbl.replace register (Config.slice t 2 stop) ()
        | None -> ())
    (Config.split_on "\n" doc);
  let cited = Hashtbl.create 32 in
  let n = String.length doc in
  let i = ref 0 in
  while !i < n do
    if
      !i + 4 < n
      && doc.[!i] = 'G'
      && doc.[!i + 1] = 'O'
      && doc.[!i + 2] = 'T'
      && doc.[!i + 3] = '-'
      && doc.[!i + 4] = 'S'
    then (
      let j = ref (!i + 5) in
      while
        !j < n
        &&
        let c = doc.[!j] in
        (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z')
      do
        incr j
      done;
      let raw = Config.slice doc !i !j in
      if String.length raw > 5 then Hashtbl.replace cited (slot_norm raw) ();
      i := !j)
    else incr i
  done;
  let undefined =
    Hashtbl.fold (fun id () acc -> id :: acc) cited []
    |> List.filter (fun id -> not (Hashtbl.mem register id))
    |> List.sort compare
  in
  ok acc "slot register covers every cited id" (undefined = [])
    ("undefined " ^ String.concat " " undefined);
  acc.out <- acc.out @ [ "SKIP pins 7: the pin targets are outside this tree" ];
  let rows = ref 0 and over = ref 0 and intense = ref 0 and dashes = ref 0 in
  let in_code = ref false in
  List.iter
    (fun raw_line ->
      let line = Config.trim raw_line in
      if Config.has_prefix "```" line then in_code := not !in_code
      else if
        (not !in_code) && line <> ""
        && (not (Config.has_prefix "#" line))
        && not (Config.has_prefix "|" line)
      then
        Config.split_on ". " line |> List.map Config.trim
        |> List.filter (fun s -> s <> "")
        |> List.iter (fun s ->
            incr rows;
            let words =
              Config.split_on " " s |> List.filter (fun w -> w <> "")
            in
            if List.length words > 25 then incr over;
            List.iter
              (fun w ->
                if
                  List.mem (Config.ascii_lower w)
                    [
                      "very";
                      "extremely";
                      "highly";
                      "significantly";
                      "utilise";
                      "utilize";
                    ]
                then incr intense)
              words;
            if Config.find_sub " - " s <> None then incr dashes))
    (Config.split_on "\n" doc);
  acc.out <-
    acc.out
    @ [
        Printf.sprintf "CENSUS: %d total, %d over, %d intensifiers, %d dashes"
          !rows !over !intense !dashes;
      ];
  ok acc "census: no over-length sentence" (!over = 0)
    (Printf.sprintf "over %d" !over);
  ok acc "census: no intensifier" (!intense = 0)
    (Printf.sprintf "intensifiers %d" !intense);
  acc.out <-
    acc.out
    @ [
        Printf.sprintf "TABLE CHECK: %d checks, %d fails" acc.checks acc.fails;
        "TABLE CHECK END-MARKER";
      ];
  (String.concat "\n" acc.out ^ "\n", match acc.fails with 0 -> 0 | _ -> 1)
