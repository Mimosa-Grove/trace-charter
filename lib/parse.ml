(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* parse - the fill-table extraction and the SC0 clauses.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: the fill table is the contract's decision surface; the SC0 clauses are
   checked here against the sets the registry derives from the pinned grammar. *)

type fill_row = {
  fr_slot : string;
  fr_value : string;
  fr_evidence : string;
  fr_status : string;
  fr_line : int;
}

type table_row = { tw_cells : string list; tw_line : int }
type table = { tb_start : int; tb_rows : table_row list }
type cell_fault = { cf_subkind : string; cf_message : string }
type prompt_gap = { pg_duty : string }

type open_lines = {
  ol_readings : (string * int) list;
  ol_routing : (string * int) list;
  ol_last : int;
}

type label = Readings | Routing
type named = { nm_id : string; nm_pos : int }

type labelled_line = {
  ll_label : label;
  ll_slot : string;
  ll_slots : string list;
  ll_line : int;
  ll_text : string;
  ll_named : named list;
}

type segment = { sg_slot : string; sg_text : string }
type reading = { rd_axis : string; rd_candidates : string list }
type open_fault = { of_slot : string; of_line : int; of_message : string }
type missing = { ms_slot : string; ms_message : string }
type foreign = { fg_slot : string; fg_line : int }

type sc0_fault = {
  sf_subkind : string;
  sf_slot : string;
  sf_line : int;
  sf_source : string;
  sf_message : string;
}

type sc0_witness = {
  sw_slot : string;
  sw_line : int;
  sw_source : string;
  sw_duty : string;
}

type sc0_result = {
  sr_rows : fill_row list;
  sr_faults : sc0_fault list;
  sr_witnesses : sc0_witness list;
  sr_counts : (string * int) list;
  sr_fault_count : int;
  sr_witness_count : int;
}

let fill_header = "| slot | value | evidence | status |"

let lines_of text =
  let out = ref [] in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      out := { Config.lno = !n; ltext = Config.trim raw } :: !out)
    (Config.split_on "\n" text);
  List.rev !out

let fill_rows slot_ids text =
  let out = ref [] in
  List.iter
    (fun l ->
      let t = l.Config.ltext in
      if Config.has_prefix "|" t then
        let cells = Config.row_cells t in
        match cells with
        | [ c0; c1; c2; c3 ] when List.mem c0 slot_ids ->
            out :=
              {
                fr_slot = c0;
                fr_value = c1;
                fr_evidence = c2;
                fr_status = c3;
                fr_line = l.Config.lno;
              }
              :: !out
        | _ -> ())
    (lines_of text);
  List.rev !out

let fill_header_line text =
  let found = ref 1 in
  List.iter
    (fun l -> if l.Config.ltext = fill_header then found := l.Config.lno)
    (lines_of text);
  !found

let fill_table text =
  List.exists (fun l -> l.Config.ltext = fill_header) (lines_of text)

let tables text =
  let out = ref [] in
  let cur = ref None in
  List.iter
    (fun l ->
      let t = l.Config.ltext in
      if Config.has_prefix "|" t then (
        let cells = Config.row_cells t in
        match !cur with
        | None -> cur := Some { tb_start = l.Config.lno; tb_rows = [] }
        | Some tbl ->
            if not (Option.is_some (Config.find_sub "---" t)) then
              cur :=
                Some
                  {
                    tbl with
                    tb_rows =
                      tbl.tb_rows
                      @ [ { tw_cells = cells; tw_line = l.Config.lno } ];
                  })
      else
        match !cur with
        | Some tbl ->
            out := tbl :: !out;
            cur := None
        | None -> ())
    (lines_of text);
  (match !cur with Some tbl -> out := tbl :: !out | None -> ());
  List.rev !out

let table_rows_with_lines text first_cell =
  let out = ref [] in
  let found = ref false in
  List.iter
    (fun tbl ->
      if not !found then
        List.iter
          (fun row ->
            match row.tw_cells with
            | first :: _ when Config.has_prefix first_cell first ->
                found := true;
                out := row :: !out
            | _ -> ())
          tbl.tb_rows)
    (tables text);
  List.rev !out

let entries_of value =
  let parts = Config.split_on "; " value in
  let last_idx = List.length parts - 1 in
  let last_part =
    match List.nth_opt parts last_idx with Some x -> x | None -> ""
  in
  let dot = Config.find_sub ". " last_part in
  List.mapi
    (fun i part ->
      if i = last_idx then
        match dot with
        | Some d -> Config.slice last_part 0 d
        | None -> last_part
      else part)
    parts

let token_faults val_ axis seen =
  let out = ref [] in
  let seen = ref seen in
  List.iter
    (fun tok ->
      let t = Config.trim tok in
      let known = axis.Config.ax_tokens in
      if not (List.mem t known) then
        out :=
          {
            cf_subkind = "token";
            cf_message =
              "token not in the closed set: " ^ axis.Config.ax_name ^ "=" ^ t;
          }
          :: !out
      else if List.mem t !seen then
        out :=
          {
            cf_subkind = "token";
            cf_message =
              "token repeated on its axis: " ^ axis.Config.ax_name ^ "=" ^ t;
          }
          :: !out
      else seen := !seen @ [ t ])
    (Config.split_on ", " val_);
  (List.rev !out, !seen)

let cell_faults value axes =
  let out = ref [] in
  let add f = out := !out @ [ f ] in
  (if axes <> [] && value <> "" then
     let pos = ref 0 in
     let seen = Hashtbl.create 8 in
     List.iter
       (fun entry ->
         let axis = ref None in
         let val_ = ref entry in
         (match Config.find_sub ": " entry with
         | Some colon -> (
             let nam = Config.ascii_lower (Config.slice entry 0 colon) in
             val_ := Config.slice entry (colon + 2) (String.length entry);
             match List.find_opt (fun a -> a.Config.ax_name = nam) axes with
             | None ->
                 add
                   {
                     cf_subkind = "label";
                     cf_message = "label does not resolve: " ^ nam;
                   }
             | Some a -> (
                 axis := Some a;
                 let names = List.map (fun a -> a.Config.ax_name) axes in
                 match Config.slot_order_index names nam with
                 | Some idx -> pos := idx + 1
                 | None -> ()))
         | None ->
             if !pos < List.length axes then axis := Some (List.nth axes !pos)
             else
               add
                 {
                   cf_subkind = "order";
                   cf_message = "entry beyond the axis set: " ^ entry;
                 };
             incr pos);
         match !axis with
         | None -> ()
         | Some a ->
             let nm = a.Config.ax_name in
             let seen_here =
               match Hashtbl.find_opt seen nm with Some x -> x | None -> []
             in
             let faults, seen' = token_faults !val_ a seen_here in
             List.iter add faults;
             Hashtbl.replace seen nm seen')
       (entries_of value));
  !out

let row_faults row axes =
  let value = row.fr_value in
  let st = row.fr_status in
  let evid = row.fr_evidence in
  let out = ref [] in
  let add f = out := !out @ [ f ] in
  if st <> "OPEN" && value = "" then
    add { cf_subkind = "value"; cf_message = "empty value outside an OPEN row" };
  if st = "N/A" then (
    if not (Config.has_prefix "N/A: " value) then
      add { cf_subkind = "na"; cf_message = "N/A reason prefix missing" };
    if String.length value < 20 then
      add
        {
          cf_subkind = "na";
          cf_message = "N/A reason too thin to name an absence";
        })
  else if st = "OPEN" then ()
  else if st = "FILLED" then
    List.iter add
      (cell_faults value (match axes with Some a -> a | None -> []))
  else
    add
      {
        cf_subkind = "status";
        cf_message = "status outside the closed set: " ^ st;
      };
  let first_entry =
    match Config.split_on "; " evid with x :: _ -> x | [] -> ""
  in
  if not (List.mem first_entry [ "draft"; "person"; "agent" ]) then
    add
      {
        cf_subkind = "origin";
        cf_message = "origin token absent: " ^ first_entry;
      };
  !out

let prompt_gaps row =
  let evid = row.fr_evidence in
  let out = ref [] in
  List.iter
    (fun pr ->
      if not (Option.is_some (Config.find_sub pr evid)) then
        out := { pg_duty = "four-prompt answer absent: " ^ pr } :: !out)
    [ "rationale: "; "priority: "; "owner: "; "risk: " ];
  List.rev !out

let open_lines prefix text =
  let readings = ref [] in
  let routing = ref [] in
  let last = ref 0 in
  List.iter
    (fun l ->
      let t = l.Config.ltext in
      let which =
        if Option.is_some (Config.find_sub "readings:" t) then Some `Readings
        else if Option.is_some (Config.find_sub "routing:" t) then Some `Routing
        else None
      in
      match which with
      | None -> ()
      | Some w -> (
          let ids = Config.all_ids prefix t in
          match ids with
          | first :: _ ->
              (match w with
              | `Readings -> readings := !readings @ [ (first, l.Config.lno) ]
              | `Routing -> routing := !routing @ [ (first, l.Config.lno) ]);
              last := l.Config.lno
          | [] -> ()))
    (lines_of text);
  { ol_readings = !readings; ol_routing = !routing; ol_last = !last }

let labelled_lines slot_ids text =
  let out = ref [] in
  let arr = Array.of_list (lines_of text) in
  let total = Array.length arr in
  let i = ref 0 in
  while !i < total do
    let l = arr.(!i) in
    let t = l.Config.ltext in
    let kind_label =
      if Option.is_some (Config.find_sub "readings:" t) then Some Readings
      else if Option.is_some (Config.find_sub "routing:" t) then Some Routing
      else None
    in
    match kind_label with
    | None -> incr i
    | Some label ->
        let parts = ref [ t ] in
        let j = ref (!i + 1) in
        let go = ref true in
        while !go && !j < total do
          let nt = arr.(!j).Config.ltext in
          if
            nt <> ""
            && (not (Config.has_prefix "#" nt))
            && (not (Config.has_prefix "|" nt))
            && (not (Option.is_some (Config.find_sub "readings:" nt)))
            && not (Option.is_some (Config.find_sub "routing:" nt))
          then (
            parts := !parts @ [ nt ];
            incr j)
          else go := false
        done;
        let full = String.concat " " !parts in
        let named = ref [] in
        List.iter
          (fun id ->
            match Config.find_sub id full with
            | Some pos -> named := { nm_id = id; nm_pos = pos } :: !named
            | None -> ())
          slot_ids;
        let named = List.sort (fun a b -> compare a.nm_pos b.nm_pos) !named in
        (match named with
        | [] -> ()
        | first :: _ ->
            out :=
              {
                ll_label = label;
                ll_slot = first.nm_id;
                ll_slots = List.map (fun n -> n.nm_id) named;
                ll_line = l.Config.lno;
                ll_text = full;
                ll_named = named;
              }
              :: !out);
        i := !j
  done;
  List.rev !out

let line_segments line text =
  let out = ref [] in
  let named = Array.of_list line.ll_named in
  let n = Array.length named in
  for i = 0 to n - 1 do
    let cur = named.(i) in
    let start = cur.nm_pos + String.length cur.nm_id in
    let stop = if i + 1 < n then named.(i + 1).nm_pos else String.length text in
    out :=
      { sg_slot = cur.nm_id; sg_text = Config.slice text start stop } :: !out
  done;
  List.rev !out

let readings_entries segment =
  let out = ref [] in
  List.iter
    (fun sent ->
      match Config.find_sub " axis reads " sent with
      | None -> ()
      | Some at ->
          let axis =
            Config.ascii_lower (Config.trim (Config.slice sent 0 at))
          in
          let rest = Config.slice sent (at + 12) (String.length sent) in
          let cands = ref [] in
          List.iter
            (fun c ->
              let t = Config.trim c in
              let v =
                if Config.has_suffix "." t then
                  Config.slice t 0 (String.length t - 1)
                else t
              in
              if v <> "" then
                cands := !cands @ [ Config.ascii_lower (Config.trim v) ])
            (Config.split_on " or " rest);
          out := { rd_axis = axis; rd_candidates = !cands } :: !out)
    (Config.split_on ". " segment);
  List.rev !out

let open_faults rows lines =
  let out = ref [] in
  List.iter
    (fun row ->
      if row.fr_status = "OPEN" then (
        let slot = row.fr_slot in
        let line = row.fr_line in
        if not (List.mem_assoc slot lines.ol_readings) then
          out :=
            {
              of_slot = slot;
              of_line = line;
              of_message = "OPEN row has no readings line";
            }
            :: !out;
        if not (List.mem_assoc slot lines.ol_routing) then
          out :=
            {
              of_slot = slot;
              of_line = line;
              of_message = "OPEN row has no routing line";
            }
            :: !out))
    rows;
  List.rev !out

let missing_rows rows registry class_ =
  let out = ref [] in
  let mandatory =
    match List.assoc_opt class_ registry.Config.mandatory with
    | Some m -> m
    | None -> []
  in
  let present = Hashtbl.create 32 in
  List.iter (fun row -> Hashtbl.replace present row.fr_slot ()) rows;
  List.iter
    (fun slot ->
      if not (Hashtbl.mem present slot) then
        out :=
          { ms_slot = slot; ms_message = "mandatory slot has no row: " ^ slot }
          :: !out)
    mandatory;
  List.rev !out

let duplicate_rows rows =
  let seen = Hashtbl.create 32 in
  let out = ref [] in
  List.iter
    (fun row ->
      if Hashtbl.mem seen row.fr_slot then out := row :: !out
      else Hashtbl.replace seen row.fr_slot ())
    rows;
  List.rev !out

let foreign_rows slot_ids text =
  let out = ref [] in
  let in_table = ref false in
  List.iter
    (fun l ->
      let t = l.Config.ltext in
      if t = fill_header then in_table := true
      else if !in_table then
        if Config.has_prefix "|" t then (
          if not (Option.is_some (Config.find_sub "---" t)) then
            let cells = Config.row_cells t in
            match cells with
            | [ c0; _; _; _ ] when not (List.mem c0 slot_ids) ->
                out := { fg_slot = c0; fg_line = l.Config.lno } :: !out
            | _ -> ())
        else in_table := false)
    (lines_of text);
  List.rev !out

let empty_counts =
  [
    ("token", 0);
    ("label", 0);
    ("order", 0);
    ("status", 0);
    ("na", 0);
    ("origin", 0);
    ("value", 0);
    ("open", 0);
    ("missing", 0);
    ("prompt", 0);
    ("duplicate", 0);
    ("non-registry", 0);
  ]

let sc0 source text registry class_ =
  let slot_ids = registry.Config.slots in
  let prefix =
    match slot_ids with s :: _ -> Config.slot_prefix s | [] -> ""
  in
  let rows = fill_rows slot_ids text in
  let header = fill_header_line text in
  let axes = registry.Config.axes in
  let att = registry.Config.attestation in
  let faults = ref [] in
  let witnesses = ref [] in
  let counts = Hashtbl.create 16 in
  List.iter (fun (k, v) -> Hashtbl.replace counts k v) empty_counts;
  let bump k =
    let cur = match Hashtbl.find_opt counts k with Some n -> n | None -> 0 in
    Hashtbl.replace counts k (cur + 1)
  in
  List.iter
    (fun row ->
      let slot = row.fr_slot in
      let line = row.fr_line in
      let row_axes = List.assoc_opt slot axes in
      List.iter
        (fun f ->
          faults :=
            {
              sf_subkind = f.cf_subkind;
              sf_slot = slot;
              sf_line = line;
              sf_source = source;
              sf_message = f.cf_message;
            }
            :: !faults;
          bump f.cf_subkind)
        (row_faults row row_axes);
      if row.fr_status = "FILLED" && List.mem slot att then
        witnesses :=
          {
            sw_slot = slot;
            sw_line = line;
            sw_source = source;
            sw_duty = "attestation duty";
          }
          :: !witnesses;
      List.iter
        (fun g ->
          witnesses :=
            {
              sw_slot = slot;
              sw_line = line;
              sw_source = source;
              sw_duty = g.pg_duty;
            }
            :: !witnesses;
          bump "prompt")
        (prompt_gaps row))
    rows;
  List.iter
    (fun f ->
      faults :=
        {
          sf_subkind = "open";
          sf_slot = f.of_slot;
          sf_line = f.of_line;
          sf_source = source;
          sf_message = f.of_message;
        }
        :: !faults;
      bump "open")
    (open_faults rows (open_lines prefix text));
  List.iter
    (fun m ->
      faults :=
        {
          sf_subkind = "missing";
          sf_slot = m.ms_slot;
          sf_line = header;
          sf_source = source;
          sf_message = m.ms_message;
        }
        :: !faults;
      bump "missing")
    (missing_rows rows registry class_);
  List.iter
    (fun row ->
      let slot = row.fr_slot in
      faults :=
        {
          sf_subkind = "duplicate";
          sf_slot = slot;
          sf_line = row.fr_line;
          sf_source = source;
          sf_message = "slot carries more than one row: " ^ slot;
        }
        :: !faults;
      bump "duplicate")
    (duplicate_rows rows);
  List.iter
    (fun row ->
      let slot = row.fg_slot in
      faults :=
        {
          sf_subkind = "non-registry";
          sf_slot = slot;
          sf_line = row.fg_line;
          sf_source = source;
          sf_message = "fill row slot is outside the registry: " ^ slot;
        }
        :: !faults;
      bump "non-registry")
    (foreign_rows slot_ids text);
  let faults = List.rev !faults in
  let witnesses = List.rev !witnesses in
  {
    sr_rows = rows;
    sr_faults = faults;
    sr_witnesses = witnesses;
    sr_counts = List.map (fun (k, _) -> (k, Hashtbl.find counts k)) empty_counts;
    sr_fault_count = List.length faults;
    sr_witness_count = List.length witnesses;
  }
