(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* sc1 - the six cross-slot rules of the SC1 inventory and C5.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: SC1 asserts the properties that hold across rows and tables, so each
   rule reads the parsed tables and the derived registry and copies neither. *)

open Kinds

type sentence = { sn_text : string; sn_line : int }
type rank_line = { rl_line : int; rl_order : string list; rl_stage : bool }
type c5_entry = { ce_slot : string; ce_fill : string }

type c5_result = {
  c5_findings : Report.finding list;
  c5_fault_count : int;
  c5_pair_count : int;
  c5_refusal_count : int;
}

type sc1_result = {
  s1_findings : Report.finding list;
  s1_fault_count : int;
  s1_rows : Parse.fill_row list;
  s1_class : string;
}

let finding source slot subkind line message =
  { Report.kind = Consistency; slot; subkind; source; line; message }

let pair_finding source slot line message =
  {
    Report.kind = Pair;
    slot;
    subkind = "disagreeing-pair";
    source;
    line;
    message;
  }

let absent_refusal source slot line =
  {
    Report.kind = Review_lock;
    slot;
    subkind = "absent-fill";
    source;
    line;
    message = "the check verb refuses an absent fill: " ^ slot;
  }

let slot_with_axis registry axis_name =
  let rec loop = function
    | [] -> None
    | slot :: rest -> (
        let axes =
          match List.assoc_opt slot registry.Config.axes with
          | Some a -> a
          | None -> []
        in
        match List.find_opt (fun ax -> ax.Config.ax_name = axis_name) axes with
        | Some _ -> Some slot
        | None -> loop rest)
  in
  loop registry.Config.slots

let row_by_slot rows slot = List.find_opt (fun r -> r.Parse.fr_slot = slot) rows

let tokens_of_axis registry row axis_name =
  let axes =
    match List.assoc_opt row.Parse.fr_slot registry.Config.axes with
    | Some a -> a
    | None -> []
  in
  let names = List.map (fun a -> a.Config.ax_name) axes in
  let out = ref [] in
  let pos = ref 0 in
  List.iter
    (fun entry ->
      let axis = ref None in
      let value = ref entry in
      (match Config.find_sub ": " entry with
      | Some colon -> (
          let nam =
            Config.ascii_lower (Config.trim (Config.slice entry 0 colon))
          in
          value := Config.slice entry (colon + 2) (String.length entry);
          match List.find_opt (fun a -> a.Config.ax_name = nam) axes with
          | Some a -> (
              axis := Some a;
              match Config.slot_order_index names nam with
              | Some idx -> pos := idx + 1
              | None -> ())
          | None -> ())
      | None ->
          if !pos < List.length axes then axis := Some (List.nth axes !pos);
          incr pos);
      match !axis with
      | Some a when a.Config.ax_name = axis_name ->
          List.iter
            (fun tok ->
              let t = Config.trim tok in
              if t <> "" then out := t :: !out)
            (Config.split_on ", " !value)
      | _ -> ())
    (Parse.entries_of row.Parse.fr_value);
  List.rev !out

let in_set tok set =
  List.exists (fun s -> Config.ascii_lower s = Config.ascii_lower tok) set

let is_prose_trim c = c = ' ' || c = '\n' || c = '\t'

let paragraph_sentences whole line_map =
  let out = ref [] in
  (if String.length whole > 0 then
     let start = ref 0 in
     List.iter
       (fun part ->
         let i = ref 0 in
         while !i < String.length part && is_prose_trim part.[!i] do
           incr i
         done;
         (if !i < String.length part then
            let at = min (!start + !i) (List.length line_map - 1) in
            let line = List.nth line_map at in
            out :=
              {
                sn_text = Config.ascii_lower (Config.trim part);
                sn_line = line;
              }
              :: !out);
         start := !start + String.length part + 2)
       (Config.split_on ". " whole));
  List.rev !out

let sentences lines =
  let out = ref [] in
  let buf = Buffer.create 256 in
  let line_map = ref [] in
  let flush () =
    let map = Array.of_list (List.rev !line_map) in
    List.iter
      (fun s -> out := s :: !out)
      (paragraph_sentences (Buffer.contents buf) (Array.to_list map));
    Buffer.clear buf;
    line_map := []
  in
  List.iter
    (fun (l : Config.line) ->
      let t = Config.trim l.Config.ltext in
      let prose =
        t <> ""
        && (not (Config.has_prefix "|" t))
        && not (Config.has_prefix "#" t)
      in
      if prose then (
        String.iter
          (fun c ->
            Buffer.add_char buf c;
            line_map := l.Config.lno :: !line_map)
          t;
        Buffer.add_char buf ' ';
        line_map := l.Config.lno :: !line_map)
      else flush ())
    lines;
  flush ();
  List.rev !out

let kind_terms =
  [
    ("run-level", "run-level");
    ("run level", "run-level");
    ("entry", "entry");
    ("gate", "gate");
    ("construct", "construct");
  ]

let alnum_set = "abcdefghijklmnopqrstuvwxyz0123456789-"
let in_alnum_set c = String.contains alnum_set c

let bounded text start stop =
  let before = if start = 0 then None else Some text.[start - 1] in
  let after = if stop >= String.length text then None else Some text.[stop] in
  (match before with None -> true | Some b -> not (in_alnum_set b))
  && match after with None -> true | Some a -> not (in_alnum_set a)

let kind_sequence text =
  let hits = ref [] in
  List.iter
    (fun (term, kind) ->
      let start = ref 0 in
      let go = ref true in
      while !go do
        match Config.find_sub ~from:!start term text with
        | None -> go := false
        | Some pos ->
            if bounded text pos (pos + String.length term) then
              hits := (kind, pos) :: !hits;
            start := pos + 1
      done)
    kind_terms;
  let ordered =
    List.stable_sort (fun (_, a) (_, b) -> compare a b) (List.rev !hits)
  in
  let out = ref [] in
  List.iter
    (fun (kind, _) ->
      if not (Config.list_mem kind !out) then out := !out @ [ kind ])
    ordered;
  !out

let stage_sequence text =
  let marks =
    [
      ("entry", "entry");
      ("pre-parse gate", "gate");
      ("post-parse gate", "gate");
      ("construct", "construct");
      ("run-level", "run-level");
      ("run level", "run-level");
    ]
  in
  let hits = ref [] in
  List.iter
    (fun (term, kind) ->
      match Config.find_sub term text with
      | None -> ()
      | Some pos -> hits := (kind, pos) :: !hits)
    marks;
  let ordered =
    List.stable_sort (fun (_, a) (_, b) -> compare a b) (List.rev !hits)
  in
  let out = ref [] in
  List.iter
    (fun (kind, _) ->
      if not (Config.list_mem kind !out) then out := !out @ [ kind ])
    ordered;
  !out

let rank_lines sentences =
  let out = ref [] in
  List.iter
    (fun s ->
      let t = s.sn_text in
      let stage =
        Option.is_some (Config.find_sub "pre-parse gate" t)
        || Option.is_some (Config.find_sub "post-parse gate" t)
      in
      let rank = Option.is_some (Config.find_sub "rank" t) in
      let order =
        Option.is_some (Config.find_sub "order" t)
        || Option.is_some (Config.find_sub "stage" t)
      in
      if stage && (rank || order) then (
        let order = stage_sequence t in
        if List.length order > 1 then
          out :=
            { rl_line = s.sn_line; rl_order = order; rl_stage = true } :: !out)
      else if rank && not stage then
        let order = kind_sequence t in
        if List.length order > 1 then
          out :=
            { rl_line = s.sn_line; rl_order = order; rl_stage = false } :: !out)
    sentences;
  List.rev !out

let same_order a b =
  List.length a = List.length b && not (List.exists2 (fun x y -> x <> y) a b)

let rule_rank source text rows registry =
  ignore rows;
  let out = ref [] in
  let statements = rank_lines (sentences (Parse.lines_of text)) in
  let kinds = List.filter (fun s -> not s.rl_stage) statements in
  let stages = List.filter (fun s -> s.rl_stage) statements in
  let reference =
    match stages with
    | s :: _ -> Some s.rl_order
    | [] -> ( match kinds with s :: _ -> Some s.rl_order | [] -> None)
  in
  let rank_slot =
    match slot_with_axis registry "rank statement" with
    | Some s -> s
    | None -> "SC1"
  in
  (match kinds with
  | _ :: _ :: _ ->
      let first_order = (List.hd kinds).rl_order in
      let conflict =
        List.find_opt
          (fun s -> not (same_order s.rl_order first_order))
          (List.tl kinds)
      in
      let off = match conflict with Some c -> c | None -> List.nth kinds 1 in
      out :=
        finding source rank_slot
          (if Option.is_some conflict then "rank-conflict" else "rank-duplicate")
          off.rl_line
          (if Option.is_some conflict then "a kind ranked twice"
           else "the ranking is stated twice")
        :: !out
  | [ k ] -> (
      match reference with
      | Some ref_order when not (same_order k.rl_order ref_order) ->
          out :=
            finding source rank_slot "rank-conflict" k.rl_line
              "a kind ranked twice"
            :: !out
      | _ -> ())
  | [] -> (
      match stages with
      | _ :: _ :: _ -> (
          let first_order = (List.hd stages).rl_order in
          match
            List.find_opt
              (fun s -> not (same_order s.rl_order first_order))
              (List.tl stages)
          with
          | Some conflict ->
              out :=
                finding source rank_slot "rank-conflict" conflict.rl_line
                  "a kind ranked twice"
                :: !out
          | None -> ())
      | _ -> ()));
  List.rev !out

let table_header text tbl =
  let lines = Parse.lines_of text in
  let at = tbl.Parse.tb_start in
  if at > 0 && at <= List.length lines then
    Config.trim (List.nth lines (at - 1)).Config.ltext
  else ""

let count_table text tables =
  List.find_opt
    (fun t -> Config.has_prefix "| count |" (table_header text t))
    tables

let rule_count source text registry =
  let out = ref [] in
  match count_table text (Parse.tables text) with
  | None -> []
  | Some tbl ->
      let slot =
        match slot_with_axis registry "home" with Some s -> s | None -> "SC1"
      in
      let seen = ref [] in
      List.iter
        (fun row ->
          let cells = row.Parse.tw_cells in
          let cell i =
            match List.nth_opt cells i with Some c -> c | None -> ""
          in
          let name = cell 0 in
          let artefact = cell 2 in
          let line = row.Parse.tw_line in
          if List.length cells < 3 || artefact = "" then
            out :=
              finding source slot "count-binding" line
                ("count with no artefact: " ^ name)
              :: !out;
          if name <> "" then
            if Config.list_mem name !seen then
              out :=
                finding source slot "count-duplicate" line
                  ("two artefacts for one count: " ^ name)
                :: !out
            else seen := !seen @ [ name ])
        tbl.Parse.tb_rows;
      List.rev !out

let rule_s05 source rows registry =
  let out = ref [] in
  (match
     ( slot_with_axis registry "overstatement argument",
       slot_with_axis registry "node disposition" )
   with
  | Some s05, Some s01 -> (
      match (row_by_slot rows s05, row_by_slot rows s01) with
      | Some row, Some formal ->
          let forms = tokens_of_axis registry formal "node disposition" in
          List.iter
            (fun tok ->
              if not (in_set tok forms) then
                out :=
                  finding source s05 "s05-disposition" row.Parse.fr_line
                    ("an S05 disposition outside the S01 forms: " ^ tok)
                  :: !out)
            (tokens_of_axis registry row "disposition")
      | _ -> ())
  | _ -> ());
  List.rev !out

let routing_table text tables =
  List.find_opt
    (fun t -> Config.has_prefix "| clause |" (table_header text t))
    tables

let section_number lines at =
  let num = ref None in
  let i = ref 0 in
  let end_ = min at (List.length lines) in
  while !i < end_ do
    let t = Config.trim (List.nth lines !i).Config.ltext in
    if
      String.length t > 3
      && Config.has_prefix "## " t
      && String.exists (fun c -> c >= '0' && c <= '9') t
    then (
      let tail = Config.slice t 3 (String.length t) in
      let j = ref 0 in
      while !j < String.length tail && tail.[!j] >= '0' && tail.[!j] <= '9' do
        incr j
      done;
      if !j > 0 then num := Some (int_of_string (String.sub tail 0 !j)));
    incr i
  done;
  !num

let number_words =
  [
    ("zero", 0);
    ("one", 1);
    ("two", 2);
    ("three", 3);
    ("four", 4);
    ("five", 5);
    ("six", 6);
    ("seven", 7);
    ("eight", 8);
    ("nine", 9);
    ("ten", 10);
    ("eleven", 11);
    ("twelve", 12);
    ("thirteen", 13);
    ("fourteen", 14);
    ("fifteen", 15);
    ("sixteen", 16);
    ("seventeen", 17);
    ("eighteen", 18);
    ("nineteen", 19);
    ("twenty", 20);
  ]

let number_word word =
  let w = Config.ascii_lower (Config.trim word) in
  match int_of_string_opt w with
  | Some n -> Some n
  | None -> (
      match List.assoc_opt w number_words with
      | Some n -> Some n
      | None -> (
          match Config.find_sub "-" w with
          | Some _ -> (
              match Config.split_on "-" w with
              | a :: b :: _ -> (
                  match
                    ( List.assoc_opt a number_words,
                      List.assoc_opt b number_words )
                  with
                  | Some x, Some y -> Some (x + y)
                  | _ -> None)
              | _ -> None)
          | None -> None))

let coverage_counts rows =
  let out = ref [] in
  List.iter
    (fun row ->
      let cells = row.Parse.tw_cells in
      if List.length cells >= 4 then
        let cls = List.nth cells 3 in
        let n =
          match List.assoc_opt cls !out with Some x -> x + 1 | None -> 1
        in
        out := (cls, n) :: List.remove_assoc cls !out)
    rows;
  !out

type coverage_claim = { cc_class : string; cc_n : int; cc_line : int }

let counts_sentence lines table_start =
  let out = ref [] in
  let in_section = ref false in
  List.iter
    (fun (l : Config.line) ->
      let t = l.Config.ltext in
      if l.Config.lno >= table_start then in_section := true;
      if
        !in_section && l.Config.lno > table_start
        && Config.has_prefix "## " (Config.trim t)
      then in_section := false;
      if !in_section then
        match Config.find_sub "counts are" t with
        | None -> ()
        | Some at ->
            let part = Config.slice t at (String.length t) in
            List.iter
              (fun piece ->
                List.iter
                  (fun bit ->
                    List.iter
                      (fun cls ->
                        match Config.find_sub cls bit with
                        | None -> ()
                        | Some pos -> (
                            let prefix = Config.trim (Config.slice bit 0 pos) in
                            let words = Config.split_on " " prefix in
                            match
                              number_word
                                (List.nth words (List.length words - 1))
                            with
                            | Some n ->
                                out :=
                                  {
                                    cc_class = cls;
                                    cc_n = n;
                                    cc_line = l.Config.lno;
                                  }
                                  :: !out
                            | None -> ()))
                      [
                        "checked-with-a-planned-instrument";
                        "checked-now";
                        "deferred-with-evidence";
                      ])
                  (Config.split_on " and " piece))
              (Config.split_on ", " part))
    lines;
  List.rev !out

let rule_routing source text rows registry =
  let out = ref [] in
  (match
     ( slot_with_axis registry "backend per clause",
       routing_table text (Parse.tables text) )
   with
  | Some s24, Some tbl -> (
      let row = row_by_slot rows s24 in
      let data = tbl.Parse.tb_rows in
      let backends = ref [] in
      let coverages = ref [] in
      List.iter
        (fun r ->
          let cells = r.Parse.tw_cells in
          let line = r.Parse.tw_line in
          let cell i =
            match List.nth_opt cells i with Some c -> c | None -> ""
          in
          let missing = ref [] in
          List.iter
            (fun (name, at) ->
              if at >= List.length cells || cell at = "" then
                missing := !missing @ [ name ])
            [
              ("slot", 1);
              ("backend", 2);
              ("coverage class", 3);
              ("lowering artefact", 4);
            ];
          List.iter
            (fun m ->
              out :=
                finding source s24 "routing-attribute" line
                  ("a routing row with a missing attribute: " ^ m)
                :: !out)
            !missing;
          if List.length cells >= 4 then (
            backends := !backends @ [ cell 2 ];
            coverages := !coverages @ [ cell 3 ]))
        data;
      match row with
      | None -> ()
      | Some row ->
          List.iter
            (fun tok ->
              if not (in_set tok !backends) then
                out :=
                  finding source s24 "routing-agreement" row.Parse.fr_line
                    ("an S24 fill that contradicts the routing table: " ^ tok)
                  :: !out)
            (tokens_of_axis registry row "backend per clause");
          List.iter
            (fun tok ->
              if not (in_set tok !coverages) then
                out :=
                  finding source s24 "routing-agreement" row.Parse.fr_line
                    ("an S24 fill that contradicts the routing table: " ^ tok)
                  :: !out)
            (tokens_of_axis registry row "coverage class");
          let claimed =
            let rec scan from =
              match Config.find_sub ~from "section " row.Parse.fr_value with
              | None -> None
              | Some at ->
                  let tail =
                    Config.slice row.Parse.fr_value (at + 8)
                      (String.length row.Parse.fr_value)
                  in
                  let j = ref 0 in
                  while
                    !j < String.length tail
                    && tail.[!j] >= '0'
                    && tail.[!j] <= '9'
                  do
                    incr j
                  done;
                  if !j > 0 then Some (String.sub tail 0 !j) else scan (at + 1)
            in
            scan 0
          in
          let lines = Parse.lines_of text in
          let actual = section_number lines tbl.Parse.tb_start in
          (match claimed with
          | None ->
              out :=
                finding source s24 "routing-section" row.Parse.fr_line
                  "the S24 fill names no routing section"
                :: !out
          | Some claimed -> (
              match actual with
              | Some actual when int_of_string claimed <> actual ->
                  out :=
                    finding source s24 "routing-section" row.Parse.fr_line
                      ("the S24 fill names section " ^ claimed
                     ^ " and the routing table sits in section "
                     ^ string_of_int actual)
                    :: !out
              | _ -> ()));
          List.iter
            (fun (c : coverage_claim) ->
              let got =
                match List.assoc_opt c.cc_class (coverage_counts data) with
                | Some n -> n
                | None -> 0
              in
              if got <> c.cc_n then
                out :=
                  finding source s24 "routing-aggregate" c.cc_line
                    ("the routing table's count disagrees: " ^ c.cc_class ^ "="
                   ^ string_of_int got)
                  :: !out)
            (counts_sentence lines tbl.Parse.tb_start))
  | _ -> ());
  List.rev !out

let reading_key entries =
  let parts = ref [] in
  List.iter
    (fun (e : Parse.reading) ->
      let cands = List.sort compare e.Parse.rd_candidates in
      parts := (e.Parse.rd_axis ^ "=" ^ String.concat "," cands) :: !parts)
    entries;
  String.concat ";" (List.sort compare !parts)

let own_readings lines =
  let out = ref [] in
  List.iter
    (fun (l : Parse.labelled_line) ->
      if l.Parse.ll_label = Parse.Readings then
        let segs = Parse.line_segments l l.Parse.ll_text in
        match
          List.find_opt (fun s -> s.Parse.sg_slot = l.Parse.ll_slot) segs
        with
        | None -> ()
        | Some own ->
            out :=
              ( l.Parse.ll_slot,
                ( reading_key (Parse.readings_entries own.Parse.sg_text),
                  l.Parse.ll_line ) )
              :: List.remove_assoc l.Parse.ll_slot !out)
    lines;
  !out

let rule_readings source text rows =
  let out = ref [] in
  let slot_ids = List.map (fun r -> r.Parse.fr_slot) rows in
  let lines = Parse.labelled_lines slot_ids text in
  let reads = List.filter (fun l -> l.Parse.ll_label = Parse.Readings) lines in
  let own = own_readings lines in
  List.iter
    (fun (l : Parse.labelled_line) ->
      let carrier = l.Parse.ll_slot in
      List.iter
        (fun (seg : Parse.segment) ->
          let target = seg.Parse.sg_slot in
          if target <> carrier then
            let stated =
              reading_key (Parse.readings_entries seg.Parse.sg_text)
            in
            let mine = List.assoc_opt target own in
            let mine_key = match mine with Some (k, _) -> k | None -> "" in
            if stated <> mine_key then
              out :=
                finding source target "readings-disagree"
                  (match mine with
                  | Some (_, line) -> line
                  | None -> l.Parse.ll_line)
                  ("an affected slot's readings line disagrees with its "
                 ^ "carrier's: " ^ target)
                :: !out)
        (Parse.line_segments l l.Parse.ll_text))
    reads;
  let open_rows = List.filter (fun r -> r.Parse.fr_status = "OPEN") rows in
  let ordered =
    List.stable_sort
      (fun a b -> compare a.Parse.fr_line b.Parse.fr_line)
      open_rows
  in
  let last = ref 0 in
  List.iter
    (fun (row : Parse.fill_row) ->
      match
        List.find_opt
          (fun (l : Parse.labelled_line) ->
            l.Parse.ll_label = Parse.Readings
            && l.Parse.ll_slot = row.Parse.fr_slot)
          reads
      with
      | None -> ()
      | Some line_of ->
          let pos = line_of.Parse.ll_line in
          if !last > 0 && pos < !last then
            out :=
              finding source row.Parse.fr_slot "pair-order" pos
                "the OPEN line pairs do not follow the table order"
              :: !out;
          last := pos)
    ordered;
  List.rev !out

let rule_dual source text registry =
  let out = ref [] in
  List.iter
    (fun (s : sentence) ->
      let t = s.sn_text in
      let declared =
        Option.is_some (Config.find_sub "implement one contract" t)
        || Option.is_some (Config.find_sub "implement the same contract" t)
      in
      let named_pair = Option.is_some (Config.find_sub " and " t) in
      let shared = Option.is_some (Config.find_sub "generated table" t) in
      if declared && named_pair && not shared then
        out :=
          finding source
            (match slot_with_axis registry "lowering artefact" with
            | Some s -> s
            | None -> "SC1")
            "dual-implementation" s.sn_line
            "two implementing artefacts and no shared generated table"
          :: !out)
    (sentences (Parse.lines_of text));
  List.rev !out

let c5 source text registry entries =
  let slot_ids = registry.Config.slots in
  let rows = Parse.fill_rows slot_ids text in
  let header = Parse.fill_header_line text in
  let pair_findings = ref [] in
  let refusals = ref [] in
  List.iter
    (fun (entry : c5_entry) ->
      match row_by_slot rows entry.ce_slot with
      | None ->
          refusals := absent_refusal source entry.ce_slot header :: !refusals
      | Some row ->
          let current =
            Digest.fill_hash row.Parse.fr_value row.Parse.fr_status
          in
          if current <> entry.ce_fill then
            pair_findings :=
              pair_finding source entry.ce_slot row.Parse.fr_line
                ("a disagreeing pair: " ^ entry.ce_slot)
              :: !pair_findings)
    entries;
  let pairs = List.rev !pair_findings in
  let refusals = List.rev !refusals in
  {
    c5_findings = pairs @ refusals;
    c5_fault_count = List.length pairs + List.length refusals;
    c5_pair_count = List.length pairs;
    c5_refusal_count = List.length refusals;
  }

let sc1 source text registry class_ =
  let slot_ids = registry.Config.slots in
  let rows = Parse.fill_rows slot_ids text in
  let findings = ref [] in
  let add fs = List.iter (fun f -> findings := f :: !findings) fs in
  add (rule_rank source text rows registry);
  add (rule_count source text registry);
  add (rule_s05 source rows registry);
  add (rule_routing source text rows registry);
  add (rule_readings source text rows);
  add (rule_dual source text registry);
  let findings = List.rev !findings in
  {
    s1_findings = findings;
    s1_fault_count = List.length findings;
    s1_rows = rows;
    s1_class = class_;
  }
