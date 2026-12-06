(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* input - the three inputs, the entry checks, the two gates and the stages.
   Licence: AGPL-3.0-or-later. README pointer: the refusals section.
   Why: the input boundary decides whether a run can start at all, and the
   charter fixes the stage at which each refusal is raised. *)

type record_field = string

let record_fields = [ "slot"; "fill"; "status"; "reviewer"; "revision" ]

type guard_opts = {
  charter : string;
  grammar : string;
  class_ : string option;
  lock : string option;
  pins : Config.jdn option;
  corpus_dir : string option;
  extra_refusals : Kinds.refusal list;
}

type guard_result = {
  ok : bool;
  refusals : Kinds.refusal list;
  anchored : Kinds.anchored_refusal list;
  refusal : Kinds.refusal option;
  exit : int;
  charter_text : string option;
  grammar_text : string option;
  registry : Config.registry option;
  class_ : string option;
}

let read_file path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let read_bytes path =
  if Sys.file_exists path && not (Sys.is_directory path) then
    try Some (read_file path) with _ -> None
  else None

let read_text path = Option.map (fun b -> b) (read_bytes path)

let entry_refusal charter_path grammar_path charter_text grammar_text override
    registry =
  let cls =
    match override with
    | Some c -> Some c
    | None -> (
        match charter_text with
        | Some t -> Config.declaration t "document class"
        | None -> None)
  in
  match charter_text with
  | None ->
      Some
        (Kinds.refusal ~kind:Kinds.Entry ~stage:Kinds.Entry_stage
           ~path:charter_path ~reason:"unreadable input")
  | Some ct -> (
      match grammar_text with
      | None ->
          Some
            (Kinds.refusal ~kind:Kinds.Entry ~stage:Kinds.Entry_stage
               ~path:grammar_path ~reason:"unreadable input")
      | Some _ -> (
          match registry with
          | None ->
              Some
                (Kinds.refusal ~kind:Kinds.Entry ~stage:Kinds.Entry_stage
                   ~path:grammar_path ~reason:"unreadable input")
          | Some reg -> (
              if not (Parse.fill_table ct) then
                Some
                  (Kinds.refusal ~kind:Kinds.Entry ~stage:Kinds.Entry_stage
                     ~path:charter_path ~reason:"no fill table")
              else
                match cls with
                | None ->
                    Some
                      (Kinds.refusal ~kind:Kinds.Entry ~stage:Kinds.Entry_stage
                         ~path:charter_path ~reason:"no declared class")
                | Some c ->
                    if not (List.mem_assoc c reg.Config.mandatory) then
                      Some
                        (Kinds.refusal ~kind:Kinds.Entry
                           ~stage:Kinds.Entry_stage ~path:charter_path
                           ~reason:("unknown class: " ^ c))
                    else None)))

let record_list value =
  match value with
  | Some (Config.JList xs) -> Some xs
  | Some (Config.JMap kvs) -> (
      let arrays =
        List.filter_map
          (fun (_, v) -> match v with Config.JList xs -> Some xs | _ -> None)
          kvs
      in
      match arrays with [ x ] -> Some x | _ -> None)
  | _ -> None

let field_present entry field =
  match entry with
  | Config.JMap kvs -> (
      match List.assoc_opt field kvs with
      | Some Config.JNull -> false
      | Some _ -> true
      | None -> false)
  | _ -> false

let schema_entries value =
  match record_list value with
  | None -> None
  | Some entries ->
      let ok =
        List.for_all
          (fun entry ->
            match entry with
            | Config.JMap _ ->
                List.for_all (fun f -> field_present entry f) record_fields
            | _ -> false)
          entries
      in
      if ok then Some entries else None

let lock_path charter_text charter_path =
  match Config.declaration charter_text "lock record" with
  | None -> None
  | Some value ->
      let name = Config.strip_ticks value in
      if Config.has_prefix "/" name then Some name
      else Some (Filename.dirname charter_path ^ "/" ^ name)

let record_schema_refusal lock_path =
  match read_text lock_path with
  | None ->
      Some
        (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Pre_parse_gate
           ~path:lock_path ~reason:"unreadable record")
  | Some text -> (
      match schema_entries (Config.parse_jdn text) with
      | None ->
          Some
            (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Pre_parse_gate
               ~path:lock_path ~reason:"unresolvable record schema")
      | Some _ -> None)

let pre_parse_refusal charter_path charter_text grammar_path grammar_text lock =
  let declared =
    match charter_text with
    | Some t -> Config.declaration t "grammar pin"
    | None -> None
  in
  let pin =
    match declared with
    | None -> None
    | Some _ -> (
        match charter_text with Some t -> Config.grammar_pin t | None -> None)
  in
  let top =
    match charter_text with Some t -> Config.top_section t | None -> None
  in
  match declared with
  | None ->
      Some
        (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Pre_parse_gate
           ~path:charter_path ~reason:"missing grammar pin")
  | Some _ -> (
      match pin with
      | None ->
          Some
            (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Pre_parse_gate
               ~path:charter_path ~reason:"missing grammar pin")
      | Some _ -> (
          let grammar = match grammar_text with Some t -> t | None -> "" in
          if not (Config.verify_grammar pin grammar) then
            Some
              (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Pre_parse_gate
                 ~path:grammar_path ~reason:"the grammar pin does not re-derive")
          else
            match top with
            | None ->
                Some
                  (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Pre_parse_gate
                     ~path:charter_path
                     ~reason:"missing top-section declaration")
            | Some _ -> (
                match lock with
                | None -> None
                | Some lp -> record_schema_refusal lp)))

let unparsed_row path text =
  let in_table = ref false in
  let n = ref 0 in
  let found = ref None in
  List.iter
    (fun raw ->
      incr n;
      let t = Config.trim raw in
      if t = Parse.fill_header then in_table := true
      else if !in_table then
        if Config.has_prefix "|" t then (
          if !found = None && not (Option.is_some (Config.find_sub "---" t))
          then
            let cells = Config.row_cells t in
            if List.length cells <> 4 then
              found :=
                Some
                  (Kinds.anchored_refusal ~kind:Kinds.Construct
                     ~stage:Kinds.Construct_stage ~path
                     ~reason:"a fill row that does not parse" ~line:!n))
        else in_table := false)
    (Config.split_on "\n" text);
  !found

let corpus_refusals charter_path charter_text pins corpus_dir =
  let declared =
    Config.declared_pin_ids (Config.declaration charter_text "corpus pins")
  in
  let pin_rows =
    match Config.jfield pins "pins" with
    | Some (Config.JList xs) -> xs
    | _ -> []
  in
  List.filter_map
    (fun id ->
      let id_of row =
        match Config.jfield row "id" with
        | Some (Config.JStr s) -> Some s
        | _ -> None
      in
      match List.find_opt (fun row -> id_of row = Some id) pin_rows with
      | None ->
          Some
            (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Post_parse_gate
               ~path:charter_path
               ~reason:("missing corpus pin: " ^ id))
      | Some row -> (
          let file =
            match Config.jfield row "file" with
            | Some (Config.JStr f) -> f
            | _ -> ""
          in
          let file_path = corpus_dir ^ "/" ^ file in
          match read_bytes file_path with
          | None ->
              Some
                (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Post_parse_gate
                   ~path:file_path
                   ~reason:("missing corpus pin: " ^ id))
          | Some bytes ->
              let blob =
                match Config.jfield row "blob" with
                | Some (Config.JStr b) -> b
                | _ -> ""
              in
              if blob <> Digest.git_blob_hash bytes then
                Some
                  (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Post_parse_gate
                     ~path:file_path
                     ~reason:("corpus pin does not re-derive: " ^ id))
              else None))
    declared

let routing_slot registry =
  List.find_opt
    (fun slot ->
      match List.assoc_opt slot registry.Config.axes with
      | Some axes ->
          List.exists (fun a -> a.Config.ax_name = "backend per clause") axes
      | None -> false)
    registry.Config.slots

let routing_section_number value =
  match Config.find_sub "routing section" (Config.ascii_lower value) with
  | None -> None
  | Some at ->
      let tail = Config.slice value at (String.length value) in
      let rec scan from =
        match Config.find_sub ~from "section " tail with
        | None -> None
        | Some p ->
            let after = p + 8 in
            let n = String.length tail in
            let i = ref after in
            while !i < n && tail.[!i] >= '0' && tail.[!i] <= '9' do
              incr i
            done;
            if !i > after then
              Some (int_of_string (String.sub tail after (!i - after)))
            else scan (p + 1)
      in
      scan 0

let heading_number text n =
  List.exists
    (fun h ->
      try int_of_string h.Config.h_number = n
      with _ -> (
        try float_of_string h.Config.h_number = float_of_int n with _ -> false))
    (Config.numbered_headings text)

let top_level_sections text =
  let out = ref [] in
  List.iter
    (fun h ->
      let s = h.Config.h_number in
      if not (Option.is_some (Config.find_sub "." s)) then
        try out := !out @ [ (int_of_string s, h.Config.h_line) ] with _ -> ())
    (Config.numbered_headings text);
  !out

let section_gap text top =
  let hs = top_level_sections text in
  let present = Hashtbl.create 16 in
  List.iter (fun (n, _) -> Hashtbl.replace present n ()) hs;
  let missing = ref None in
  let n = ref 1 in
  while !missing = None && !n <= top do
    if not (Hashtbl.mem present !n) then missing := Some !n;
    incr n
  done;
  match !missing with
  | None -> None
  | Some m ->
      let after = List.find_opt (fun (num, _) -> num > m) hs in
      let anchor =
        match after with
        | Some (_, l) -> l
        | None -> ( match List.rev hs with (_, l) :: _ -> l | [] -> 1)
      in
      Some (m, anchor)

let omitted_section path text registry top =
  let result = ref None in
  (match routing_slot registry with
  | None -> ()
  | Some slot -> (
      let rows = Parse.fill_rows registry.Config.slots text in
      match List.find_opt (fun r -> r.Parse.fr_slot = slot) rows with
      | None -> ()
      | Some row -> (
          match routing_section_number row.Parse.fr_value with
          | Some n when not (heading_number text n) ->
              result :=
                Some
                  (Kinds.anchored_refusal ~kind:Kinds.Construct
                     ~stage:Kinds.Construct_stage ~path
                     ~reason:("an omitted section: section " ^ string_of_int n)
                     ~line:row.Parse.fr_line)
          | _ -> ())));
  (match !result with
  | None -> (
      match top with
      | None -> ()
      | Some t -> (
          match section_gap text t with
          | None -> ()
          | Some (num, line) ->
              result :=
                Some
                  (Kinds.anchored_refusal ~kind:Kinds.Construct
                     ~stage:Kinds.Construct_stage ~path
                     ~reason:("an omitted section: section " ^ string_of_int num)
                     ~line)))
  | Some _ -> ());
  !result

let run_level path reason =
  Kinds.refusal ~kind:Kinds.Run_level ~stage:Kinds.Run_level_stage ~path ~reason

let guard opts =
  let charter_text = read_text opts.charter in
  let grammar_text = read_text opts.grammar in
  let registry =
    match grammar_text with
    | Some t -> (
        try
          let r = Config.registry t in
          if r.Config.slots = [] then None else Some r
        with _ -> None)
    | None -> None
  in
  let entry =
    entry_refusal opts.charter opts.grammar charter_text grammar_text
      opts.class_ registry
  in
  let all = ref (match entry with Some e -> [ e ] | None -> []) in
  let anchored = ref [] in
  (match entry with
  | Some _ -> ()
  | None -> (
      let charter_s = match charter_text with Some t -> t | None -> "" in
      let declared = lock_path charter_s opts.charter in
      let lock =
        match opts.lock with
        | Some l -> Some l
        | None -> (
            match declared with
            | Some d -> (
                match read_bytes d with Some _ -> Some d | None -> None)
            | None -> None)
      in
      let pre =
        pre_parse_refusal opts.charter charter_text opts.grammar grammar_text
          lock
      in
      (match pre with Some p -> all := !all @ [ p ] | None -> ());
      let construct =
        match pre with
        | None -> unparsed_row opts.charter charter_s
        | Some _ -> None
      in
      (match construct with
      | Some c ->
          all := !all @ [ c.Kinds.refusal ];
          anchored := !anchored @ [ c ]
      | None -> ());
      (match (pre, construct) with
      | None, None -> (
          match registry with
          | Some reg -> (
              match
                omitted_section opts.charter charter_s reg
                  (Config.top_section charter_s)
              with
              | Some o ->
                  all := !all @ [ o.Kinds.refusal ];
                  anchored := !anchored @ [ o ]
              | None -> ())
          | None -> ())
      | _ -> ());
      match (pre, construct) with
      | None, None -> (
          match opts.pins with
          | Some pins -> (
              match opts.corpus_dir with
              | None ->
                  all :=
                    !all
                    @ [
                        Kinds.refusal ~kind:Kinds.Gate
                          ~stage:Kinds.Post_parse_gate ~path:opts.charter
                          ~reason:"missing corpus pin: no corpus directory";
                      ]
              | Some dir ->
                  all := !all @ corpus_refusals opts.charter charter_s pins dir)
          | None -> ())
      | _ -> ()));
  all := !all @ opts.extra_refusals;
  let first = Kinds.first_refusal !all in
  {
    ok = first = None;
    refusals = !all;
    anchored = !anchored;
    refusal = first;
    exit = Kinds.run_exit !all;
    charter_text;
    grammar_text;
    registry;
    class_ =
      (match opts.class_ with
      | Some c -> Some c
      | None -> (
          match charter_text with
          | Some t -> Config.declaration t "document class"
          | None -> None));
  }
