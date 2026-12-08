(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* consistency - the eight warning-class consistency and citation checks.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: the form checks prove the charter's shape; these checks read the
   charter and its pinned structured sources and warn where a disposition, a
   citation or an ordering disagrees. A check never gates. *)

type table_row = (string * string) list

type manifest = {
  m_path : string;
  m_root : string;
  m_documents : (string * string) list;
  m_tables : (string * table_row list) list;
  m_problems : (string * string) list;
}

type md_row = { ml_line : int; ml_cells : string list }

type residue_row = {
  rr_line : int;
  rr_section : int;
  rr_heading : string;
  rr_cells : string list;
}

type claim = {
  cl_subject : string;
  cl_status : string;
  cl_owner : string;
  cl_line : int;
}

let read_file path =
  try
    let ic = open_in_bin path in
    let n = in_channel_length ic in
    let s = really_input_string ic n in
    close_in ic;
    Some s
  with _ -> None

let unopt = function Some s -> s | None -> ""

let load_manifest path =
  match Config.parse_jdn (unopt (read_file path)) with
  | None -> None
  | Some j ->
      let dir = Filename.dirname path in
      let problems = ref [] in
      let add_problem slot message = problems := (slot, message) :: !problems in
      let root =
        match Config.jfield j "root" with
        | Some v -> (
            match Config.jstring v with
            | Some r ->
                if Filename.is_relative r then Filename.concat dir r else r
            | None ->
                add_problem "root" "the manifest root value is not a path";
                dir)
        | None -> dir
      in
      let documents =
        match Config.jfield j "documents" with
        | Some (Config.JMap kv) ->
            List.filter_map
              (fun (k, v) ->
                match Config.jstring v with
                | Some s ->
                    let full =
                      if Filename.is_relative s then Filename.concat root s
                      else s
                    in
                    if Option.is_none (read_file full) then
                      add_problem k
                        (Printf.sprintf
                           "the manifest names document %s at %s and the file \
                            did not load"
                           k s);
                    Some (k, s)
                | None ->
                    add_problem k
                      (Printf.sprintf
                         "the manifest names document %s and the value is not \
                          a path"
                         k);
                    None)
              kv
        | Some _ ->
            add_problem "documents" "the manifest documents value is not a map";
            []
        | None -> []
      in
      let documents_shape_ok =
        match Config.jfield j "documents" with
        | Some (Config.JMap _) -> true
        | Some _ -> false
        | None -> true
      in
      if documents_shape_ok && not (List.mem_assoc "residue" documents) then
        add_problem "residue" "the manifest names no residue document";
      let tables =
        match Config.jfield j "tables" with
        | Some (Config.JList xs) ->
            List.filter_map
              (fun entry ->
                let name =
                  match Config.jfield entry "name" with
                  | Some v -> Config.jstring v
                  | None -> None
                in
                let p =
                  match Config.jfield entry "path" with
                  | Some v -> Config.jstring v
                  | None -> None
                in
                let columns, columns_ok =
                  match Config.jfield entry "columns" with
                  | Some (Config.JList cs) ->
                      if
                        List.for_all
                          (fun c -> Option.is_some (Config.jstring c))
                          cs
                      then (List.filter_map Config.jstring cs, true)
                      else (
                        (match name with
                        | Some n ->
                            add_problem n
                              (Printf.sprintf
                                 "the manifest table %s declares a column that \
                                  is not a name"
                                 n)
                        | None ->
                            add_problem "tables"
                              "the manifest declares a table column that is \
                               not a name");
                        (* The declared names do not map onto the row
                           cells; the table carries no usable columns. *)
                        ([], false))
                  | _ -> ([], true)
                in
                match (name, p) with
                | Some name, Some p ->
                    if columns = [] && columns_ok then
                      add_problem name
                        (Printf.sprintf
                           "the manifest names table %s and declares no columns"
                           name);
                    let full =
                      if Filename.is_relative p then Filename.concat root p
                      else p
                    in
                    let text = read_file full in
                    let rows =
                      match text with
                      | None ->
                          add_problem name
                            (Printf.sprintf
                               "the manifest names table %s at %s and the file \
                                did not load"
                               name p);
                          []
                      | Some t ->
                          List.filter_map
                            (fun line ->
                              let raw_cells = String.split_on_char '\t' line in
                              let line = Config.trim line in
                              if line = "" then None
                              else
                                let cells = String.split_on_char '\t' line in
                                if
                                  columns_ok && columns <> []
                                  && List.length raw_cells < List.length columns
                                then (
                                  add_problem name
                                    (Printf.sprintf
                                       "the manifest table %s carries a row \
                                        with %d cells for %d declared columns"
                                       name (List.length raw_cells)
                                       (List.length columns));
                                  None)
                                else
                                  Some
                                    (List.mapi
                                       (fun i c ->
                                         let key =
                                           match List.nth_opt columns i with
                                           | Some n -> n
                                           | None -> string_of_int i
                                         in
                                         (key, Config.trim c))
                                       cells))
                            (String.split_on_char '\n' t)
                    in
                    Some (name, rows)
                | _ ->
                    (match (name, p) with
                    | Some n, None ->
                        add_problem n
                          (Printf.sprintf
                             "the manifest names table %s and declares no path"
                             n)
                    | None, Some q ->
                        add_problem "tables"
                          (Printf.sprintf
                             "the manifest table entry %s carries no name" q)
                    | _ ->
                        add_problem "tables"
                          "the manifest carries a table entry with no name and \
                           no path");
                    None)
              xs
        | Some _ ->
            add_problem "tables" "the manifest tables value is not a list";
            []
        | None -> []
      in
      Some
        {
          m_path = path;
          m_root = root;
          m_documents = documents;
          m_tables = tables;
          m_problems = List.rev !problems;
        }

let document m role =
  match List.assoc_opt role m.m_documents with
  | Some p ->
      let full =
        if Filename.is_relative p then Filename.concat m.m_root p else p
      in
      unopt (read_file full)
  | None -> ""

let table m name =
  match List.assoc_opt name m.m_tables with Some rows -> rows | None -> []

(* A manifest table with a recorded problem is not read: the consumers
   skip instead of misreading shifted or missing cells (QCI-005). *)
let table_failed manifest name = List.mem_assoc name manifest.m_problems

let tables_prefix m prefix =
  List.filter_map
    (fun (name, rows) ->
      if
        String.length name >= String.length prefix
        && String.sub name 0 (String.length prefix) = prefix
      then Some (name, rows)
      else None)
    m.m_tables

let lcell row i = match List.nth_opt row i with Some s -> s | None -> ""
let rcell (row : md_row) i = lcell row.ml_cells i
let field row key = match List.assoc_opt key row with Some s -> s | None -> ""
let ascii_lower = Config.ascii_lower
let has_sub needle hay = Option.is_some (Config.find_sub needle hay)
let contains_ci hay needle = has_sub (ascii_lower needle) (ascii_lower hay)

let section_number_of_heading text =
  let text = Config.trim text in
  if Config.has_prefix "## " text then (
    let tail = Config.slice text 3 (String.length text) in
    let n = String.length tail in
    let i = ref 0 in
    while !i < n && tail.[!i] >= '0' && tail.[!i] <= '9' do
      incr i
    done;
    if !i > 0 then Some (int_of_string (String.sub tail 0 !i)) else None)
  else None

let find_tables text first_cell =
  let lines = Config.lines_of text in
  let rec collect acc = function
    | [] -> List.rev acc
    | l :: rest ->
        let t = Config.trim l.Config.ltext in
        if Config.has_prefix "|" t then
          if Option.is_some (Config.find_sub "---" t) then collect acc rest
          else
            collect
              ({ ml_line = l.Config.lno; ml_cells = Config.row_cells t } :: acc)
              rest
        else List.rev acc
  in
  let rec skip = function
    | [] -> []
    | l :: rest ->
        let t = Config.trim l.Config.ltext in
        if Config.has_prefix "|" t then skip rest else l :: rest
  in
  let rec scan acc = function
    | [] -> List.rev acc
    | l :: rest ->
        let t = Config.trim l.Config.ltext in
        if
          Config.has_prefix "|" t
          && Config.has_prefix first_cell (ascii_lower t)
        then
          let rows = collect [] rest in
          scan (rows :: acc) (skip rest)
        else scan acc rest
  in
  scan [] lines

let first_table text first_cell =
  match find_tables text first_cell with rows :: _ -> rows | [] -> []

let residue_rows text =
  let lines = Config.lines_of text in
  let section = ref 0 in
  let heading = ref "" in
  let in_table = ref false in
  let out = ref [] in
  List.iter
    (fun l ->
      let t = Config.trim l.Config.ltext in
      if Config.has_prefix "## " t then (
        in_table := false;
        (match section_number_of_heading t with
        | Some n -> section := n
        | None -> ());
        heading := t)
      else if
        Config.has_prefix "| item |" (ascii_lower t)
        && not (Option.is_some (Config.find_sub "---" t))
      then in_table := true
      else if !in_table && Config.has_prefix "|" t then (
        if not (Option.is_some (Config.find_sub "---" t)) then
          out :=
            {
              rr_line = l.Config.lno;
              rr_section = !section;
              rr_heading = !heading;
              rr_cells = Config.row_cells t;
            }
            :: !out)
      else if !in_table then in_table := false)
    lines;
  List.rev !out

let find_line text needle =
  let rec loop = function
    | [] -> 1
    | l :: rest ->
        if contains_ci l.Config.ltext needle then l.Config.lno else loop rest
  in
  loop (Config.lines_of text)

(* ---------- token helpers ---------- *)

let tokens s =
  let b = Buffer.create 24 in
  String.iter
    (fun c ->
      let c = Char.lowercase_ascii c in
      if (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') then
        Buffer.add_char b c
      else if c = '-' then Buffer.add_char b c
      else Buffer.add_char b ' ')
    s;
  String.split_on_char ' ' (Buffer.contents b)
  |> List.filter (fun t -> t <> "" && not (List.mem t Lexicon.stop_words))

let subset a b = List.for_all (fun t -> List.mem t b) a

let overlap a b =
  List.fold_left (fun n t -> if List.mem t b then n + 1 else n) 0 a

(* Id matching is token-boundary anchored (QCI-004): an id starts at a
   non-identifier character or the string's start and ends at one, so the
   id inside a longer token ("MQGS-999", "SP1") is no id. *)
let is_ident_char c =
  (c >= 'a' && c <= 'z')
  || (c >= 'A' && c <= 'Z')
  || (c >= '0' && c <= '9')
  || c = '_' || c = '-'

let qgs_ids s =
  let n = String.length s in
  let out = ref [] in
  let i = ref 0 in
  while !i + 5 <= n do
    let start_ok = !i = 0 || not (is_ident_char s.[!i - 1]) in
    if start_ok && s.[!i] = 'Q' && String.sub s !i 4 = "QGS-" then (
      let j = ref (!i + 4) in
      while !j < n && s.[!j] >= '0' && s.[!j] <= '9' && !j - (!i + 4) < 4 do
        incr j
      done;
      let len = !j - (!i + 4) in
      let terminated = !j >= n || not (is_ident_char s.[!j]) in
      if len >= 1 && terminated then (
        out := String.sub s !i (!j - !i) :: !out;
        i := !j)
      else incr i)
    else incr i
  done;
  List.rev !out

let is_pin_ident_char c =
  (c >= 'a' && c <= 'z')
  || (c >= 'A' && c <= 'Z')
  || (c >= '0' && c <= '9')
  || c = '_'

let pin_ids s =
  let n = String.length s in
  let out = ref [] in
  let i = ref 0 in
  while !i + 2 <= n do
    let start_ok = !i = 0 || not (is_pin_ident_char s.[!i - 1]) in
    if start_ok && s.[!i] = 'P' && s.[!i + 1] >= '1' && s.[!i + 1] <= '9' then (
      let j = ref (!i + 1) in
      while !j < n && s.[!j] >= '0' && s.[!j] <= '9' do
        incr j
      done;
      let terminated = !j >= n || not (is_pin_ident_char s.[!j]) in
      if terminated then (
        out := String.sub s !i (!j - !i) :: !out;
        i := !j)
      else incr i)
    else incr i
  done;
  List.rev !out

let register_definitions text =
  List.filter_map
    (fun l ->
      let t = Config.trim l.Config.ltext in
      if Config.has_prefix "- QGS-" t then
        match Config.find_sub ": " t with
        | Some at ->
            let id = Config.trim (Config.slice t 2 at) in
            let rest =
              Config.trim (Config.slice t (at + 2) (String.length t))
            in
            let rest =
              if String.length rest > 0 && rest.[String.length rest - 1] = '.'
              then Config.slice rest 0 (String.length rest - 1)
              else rest
            in
            if id <> "" then Some (id, rest) else None
        | None -> None
      else None)
    (Config.lines_of text)

(* ---------- charter and residue projections ---------- *)

let capability_rows charter = first_table charter "| capability |"
let routing_rows charter = first_table charter "| clause |"
let decision_rows charter = first_table charter "| id |"

let fill_row registry charter slot =
  match
    List.find_opt
      (fun (r : Parse.fill_row) -> r.Parse.fr_slot = slot)
      (Parse.fill_rows registry.Config.slots charter)
  with
  | Some r -> Some r
  | None -> None

let slot_by_decision registry fragment =
  let rec loop = function
    | [] -> "SC1"
    | (slot, decision) :: rest ->
        if contains_ci decision fragment then slot else loop rest
  in
  loop registry.Config.decisions

let set_prefix heading =
  let h = ascii_lower heading in
  if has_sub "chonkybft" h then "specs/chonkybft-all"
  else if has_sub "hotshot" h then "specs/hotshot"
  else if has_sub "zksync" h then "specs/zksync-governance"
  else if has_sub "aztec" h then "specs/aztec-governance"
  else ""

let mk class_ slot source line message =
  {
    Report.ch_class = class_;
    ch_slot = slot;
    ch_source = source;
    ch_line = line;
    ch_message = message;
  }

(* ---------- 1. duplicate membership ---------- *)

let check_duplicate ~charter_name ~charter ~residue =
  let caps = capability_rows charter in
  let shared =
    ascii_lower
      (String.concat " "
         (List.map
            (fun r -> rcell r 0 ^ " " ^ rcell r 1 ^ " " ^ rcell r 2)
            caps))
  in
  let register = register_definitions charter in
  let groups = Hashtbl.create 8 in
  List.iter
    (fun r ->
      if r.rr_section >= 1 && r.rr_section <= 4 then
        let text = String.concat " " r.rr_cells in
        List.iter
          (fun id ->
            match List.assoc_opt id register with
            | Some def
              when tokens def <> [] && subset (tokens def) (tokens shared) ->
                let prev =
                  match Hashtbl.find_opt groups id with
                  | Some l -> l
                  | None -> []
                in
                Hashtbl.replace groups id ((r.rr_line, r.rr_section) :: prev)
            | _ -> ())
          (qgs_ids text))
    (residue_rows residue);
  Hashtbl.fold
    (fun id lines acc ->
      (* mentions inside one row count as one row (QCF-003) *)
      let rows = List.sort_uniq compare lines in
      let first = List.fold_left (fun a (l, _) -> min a l) max_int rows in
      mk "duplicate-membership" id charter_name first
        (Printf.sprintf
           "%s is a shared capability and appears on %d residue row(s)" id
           (List.length rows))
      :: acc)
    groups []

(* ---------- 2. coverage completeness ---------- *)

let check_coverage ~charter ~residue_name ~residue ~manifest =
  let caps = capability_rows charter in
  let res = residue_rows residue in
  let covered =
    ascii_lower
      (String.concat " "
         (List.map (fun r -> rcell r 0 ^ " " ^ rcell r 1 ^ " " ^ rcell r 2) caps
         @ List.map (fun r -> String.concat " " r.rr_cells) res
         @ [ residue; Config.section_text charter 8 ]))
  in
  let dependency_checks =
    if table_failed manifest "dependencies" then []
    else
      List.filter_map
        (fun row ->
          let set_ = field row "set" in
          let dep = field row "dependency" in
          let cover = field row "covering_surface" in
          if cover = "" || contains_ci covered cover then None
          else
            let section =
              let rec loop = function
                | [] -> 1
                | (_, h) :: rest ->
                    if contains_ci h set_ then find_line residue set_
                    else loop rest
              in
              loop (List.map (fun r -> (r.rr_section, r.rr_heading)) res)
            in
            Some
              (mk "coverage-completeness" dep residue_name section
                 (Printf.sprintf
                    "the %s census names %s and no capability row, residue row \
                     or exclusion carries %s"
                    set_ dep cover)))
        (table manifest "dependencies")
  in
  let boundary_checks =
    let cap6 =
      List.find_opt (fun r -> contains_ci (rcell r 0) "scalar residue") caps
    in
    match cap6 with
    | None -> []
    | Some row ->
        let admits = rcell row 1 in
        let boundary_line =
          find_line residue "The scalar residue row carries"
        in
        let boundary =
          let rec gather acc = function
            | [] -> List.rev acc
            | l :: rest ->
                let t = Config.trim l.Config.ltext in
                if t = "" then List.rev acc else gather (t :: acc) rest
          in
          let rec drop = function
            | [] -> []
            | l :: rest ->
                if contains_ci l.Config.ltext "The scalar residue row carries"
                then gather [ l.Config.ltext ] rest
                else drop rest
          in
          String.concat " " (drop (Config.lines_of residue))
        in
        let missing =
          List.filter
            (fun term ->
              contains_ci admits term && not (contains_ci boundary term))
            [ "get()"; "Option[" ]
        in
        if missing = [] then []
        else
          [
            mk "coverage-completeness" (rcell row 0) residue_name boundary_line
              (Printf.sprintf
                 "the residue boundary sentence omits shared members: %s"
                 (String.concat ", " missing));
          ]
  in
  dependency_checks @ boundary_checks

(* ---------- 3. citation resolution ---------- *)

let check_citations ~registry ~charter_name ~charter ~residue_name ~residue
    ~manifest =
  let failed name = List.mem_assoc name manifest.m_problems in
  let caps = capability_rows charter in
  let res = residue_rows residue in
  let findings = table manifest "findings" in
  let cited_by_caps = List.concat_map (fun r -> qgs_ids (rcell r 2)) caps in
  let cited_by_residue =
    List.concat_map
      (fun r ->
        if r.rr_section >= 1 && r.rr_section <= 4 then
          qgs_ids (String.concat " " r.rr_cells)
        else [])
      res
  in
  let cited = cited_by_caps @ cited_by_residue in
  let coverage_checks =
    if failed "findings" then []
    else
      List.filter_map
        (fun row ->
          let id = field row "id" in
          let disposition = field row "disposition" in
          if disposition = "instrument" || List.mem id cited then None
          else
            Some
              (mk "citation-resolution" id charter_name 1
                 (Printf.sprintf
                    "%s is a survey finding and no capability row or residue \
                     row cites it"
                    id)))
        findings
  in
  let resolution_checks =
    if failed "findings" then []
    else
      let known = List.map (fun r -> field r "id") findings in
      let seen = Hashtbl.create 8 in
      List.filter_map
        (fun id ->
          if List.mem id known then None
          else if Hashtbl.mem seen id then None
          else (
            Hashtbl.add seen id ();
            Some
              (mk "citation-resolution" id charter_name 1
                 (Printf.sprintf
                    "%s does not resolve in the survey finding table" id))))
        cited
  in
  let attribution =
    List.map (fun r -> field r "construct") (table manifest "attribution")
  in
  let census = table manifest "census" @ table manifest "census-chonky" in
  let decls = tables_prefix manifest "decls-" in
  let census_files prefix construct =
    List.filter_map
      (fun row ->
        let file = field row "file" in
        let con = field row "construct" in
        if
          con = construct
          && String.length file >= String.length prefix
          && String.sub file 0 (String.length prefix) = prefix
        then Some file
        else None)
      census
  in
  let decl_files prefix kind =
    List.concat_map
      (fun (_, rows) ->
        List.filter_map
          (fun row ->
            let file = field row "file" in
            let k = field row "kind" in
            if
              k = kind
              && String.length file >= String.length prefix
              && String.sub file 0 (String.length prefix) = prefix
            then Some file
            else None)
          rows)
      decls
  in
  let failed_decls =
    (* The decls set is read only when every table entry loaded; an
       unnamed entry records under "tables" (QCI-006). *)
    List.exists
      (fun (slot, _) ->
        slot = "tables"
        || (String.length slot >= 6 && String.sub slot 0 6 = "decls-"))
      manifest.m_problems
  in
  let file_checks =
    if
      failed "census" || failed "census-chonky" || failed "attribution"
      || failed_decls
    then []
    else
      List.concat_map
        (fun r ->
          if r.rr_section < 1 || r.rr_section > 4 then []
          else
            let prefix = set_prefix r.rr_heading in
            if prefix = "" then []
            else
              let row_text = String.concat " " r.rr_cells in
              List.concat_map
                (fun id ->
                  match List.find_opt (fun f -> field f "id" = id) findings with
                  | None -> []
                  | Some f ->
                      let constructs =
                        String.split_on_char ',' (field f "constructs")
                        |> List.map Config.trim
                        |> List.filter (fun c -> c <> "")
                      in
                      let required =
                        List.filter (fun c -> List.mem c attribution) constructs
                      in
                      if required = [] then []
                      else
                        let files =
                          List.concat_map
                            (fun c ->
                              census_files prefix c @ decl_files prefix c)
                            required
                        in
                        let named =
                          List.exists
                            (fun file ->
                              let base = Filename.basename file in
                              String.length base >= 5
                              && contains_ci row_text base)
                            files
                        in
                        if named then []
                        else
                          [
                            mk "citation-resolution" id residue_name r.rr_line
                              (Printf.sprintf
                                 "the row cites the %s census and names no \
                                  file that the census attributes to %s"
                                 (List.hd required)
                                 (String.concat ", " required));
                          ])
                (qgs_ids row_text))
        res
  in
  let required = table manifest "required-citations" in
  let required_checks =
    if failed "required-citations" then []
    else
      let fill_slots =
        List.filter_map
          (fun row ->
            let kind = field row "kind" in
            if kind = "fill" then Some (field row "name", field row "keyword")
            else None)
          required
      in
      let cap_slots =
        List.filter_map
          (fun row ->
            let kind = field row "kind" in
            if kind = "capability" then
              Some (field row "name", field row "keyword")
            else None)
          required
      in
      let fill_checks =
        List.filter_map
          (fun (slot, keyword) ->
            match fill_row registry charter slot with
            | None -> None
            | Some fr ->
                if contains_ci fr.Parse.fr_evidence keyword then None
                else
                  Some
                    (mk "citation-resolution" slot charter_name fr.Parse.fr_line
                       (Printf.sprintf
                          "the evidence cell cites no declared source that \
                           carries %s"
                          keyword)))
          fill_slots
      in
      let cap_checks =
        List.filter_map
          (fun (name, keyword) ->
            match
              List.find_opt (fun r -> contains_ci (rcell r 0) name) caps
            with
            | None -> None
            | Some row ->
                if contains_ci (rcell row 2) keyword then None
                else
                  Some
                    (mk "citation-resolution" name charter_name row.ml_line
                       (Printf.sprintf
                          "the capability cites no survey source that carries \
                           %s"
                          keyword)))
          cap_slots
      in
      fill_checks @ cap_checks
  in
  let artefact_checks =
    if failed "survey-artefacts" then []
    else
      let artefacts =
        List.map (fun r -> field r "name") (table manifest "survey-artefacts")
      in
      List.filter_map
        (fun row ->
          let cited = rcell row 2 in
          let known = List.exists (fun a -> contains_ci cited a) artefacts in
          let names_matrix =
            if contains_ci cited "completeness matrix" then true else false
          in
          if names_matrix && not known then
            Some
              (mk "citation-resolution" (rcell row 0) charter_name row.ml_line
                 "the capability cites a survey artefact that does not exist: \
                  the completeness matrix")
          else None)
        caps
  in
  let results = table manifest "survey-results" in
  let result_checks =
    if failed "survey-results" then []
    else
      match results with
      | row :: _ -> (
          let uncoded = field row "uncoded" in
          let flat =
            String.concat " "
              (List.map (fun l -> l.Config.ltext) (Config.lines_of residue))
          in
          let line = find_line residue "one ranked code" in
          let sentence =
            List.find_opt
              (fun s -> contains_ci s "one ranked code per file")
              (Config.split_on ". " flat)
          in
          match sentence with
          | Some s when (not (contains_ci s "except")) && uncoded <> "0" ->
              [
                mk "citation-resolution" "residue-source" residue_name line
                  (Printf.sprintf
                     "the source-limit sentence claims one ranked code per \
                      file and the survey records %s file(s) with no code"
                     uncoded);
              ]
          | _ -> [])
      | [] -> []
  in
  coverage_checks @ resolution_checks @ file_checks @ required_checks
  @ artefact_checks @ result_checks

(* ---------- 4. disposition uniqueness ---------- *)

let owner_of rest =
  let rec pick = function
    | [] -> ""
    | (form, owner) :: tl ->
        if owner <> "inline" && contains_ci rest form then owner else pick tl
  in
  pick Lexicon.owner_forms

(* The negation family. A phrase occurrence is a claim only when its own
   context carries no negation: the text from the fragment's start to the
   occurrence, and the token that carries the phrase. The scan drops
   trailing hedge words and matches the negation forms as a suffix, so a
   negation governs its own clause and not the whole value (QCI-001,
   QCI-002; the window scan is QCH-001). A negator at the fragment start
   negates the whole fragment (QCJ2-001). The word classes are locked in
   lexicons/. *)
let window_words window =
  let b = Buffer.create 16 in
  let out = ref [] in
  String.iter
    (fun c ->
      if (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c = '-' then
        Buffer.add_char b (Char.lowercase_ascii c)
      else if Buffer.length b > 0 then (
        out := Buffer.contents b :: !out;
        Buffer.clear b))
    window;
  if Buffer.length b > 0 then out := Buffer.contents b :: !out;
  !out

let ends_in_negation window =
  (* A hedge fills the window; a word that carries negation never does, so
     a negator that also carries a hedge row keeps its reading (QCK6-103,
     hardly). *)
  let rec drop = function
    | w :: rest when Lexicon.is_hedge w && not (Lexicon.is_negator w) ->
        drop rest
    | ws -> ws
  in
  match drop (window_words window) with
  | [] -> false
  | last :: rest ->
      if Lexicon.is_negator last then true
      else
        let rec no_prep = function
          | "no" :: prep :: _ -> Lexicon.is_negation_prep prep
          | _ :: tail -> no_prep tail
          | [] -> false
        in
        no_prep rest

let after_axis_label s =
  match Config.find_sub ":" s with
  | Some at -> Config.slice s (at + 1) (String.length s)
  | None -> s

let starts_in_negation window =
  match List.rev (window_words (after_axis_label window)) with
  | w :: _ -> Lexicon.is_negator w
  | [] -> false

let negated_context window =
  starts_in_negation window || ends_in_negation window

(* An occurrence of [phrase] is a claim when its own prefix, from the
   fragment's start to the occurrence, carries no negation. One negated
   occurrence drops no other claim in the same value (QCI-002). *)
let unnegated_occurrence hay phrase =
  let s = ascii_lower hay in
  let plen = String.length phrase in
  let n = String.length s in
  let rec loop i =
    if i + plen > n then false
    else if String.sub s i plen = phrase then
      if negated_context (String.sub s 0 i) then loop (i + plen) else true
    else loop (i + 1)
  in
  loop 0

(* An exclusion is negated when any occurrence of its phrase sits under a
   negation. The trigger is the locked negator class, so every negator
   spelling writes the exclusion (QCKV-002), not the single word not. *)
let negated_phrase phrase hay =
  let s = ascii_lower hay in
  let plen = String.length phrase in
  let n = String.length s in
  let rec loop i =
    if i + plen > n then false
    else if String.sub s i plen = phrase then
      if negated_context (String.sub s 0 i) then true else loop (i + plen)
    else loop (i + 1)
  in
  loop 0

let status_of rest =
  (* "not in scope" is itself an exclusion (QCE-007); the negator class
     carries every spelling of the negation (QCKV-002). *)
  if negated_phrase "in scope" rest then "excluded"
  else
    let rec pick = function
      | [] -> ""
      | (phrase, status) :: tl ->
          if unnegated_occurrence rest phrase then status else pick tl
    in
    pick Lexicon.status_phrases

(* Quoted text is attribution, not the outer sentence's claim (QCJ2-007).
   The blanker covers the quote classes as spans: the ASCII double and
   single marks and the curly classes U+201C/201D and U+2018/2019
   (QCK6-002 and QCK6-102 rulings). Spans pair per class, each opening
   mark with the next mark of its class, so a live claim between two
   separate spans stays live (QCK6-101 ruling). An apostrophe inside a
   token is a word character, not a mark, for both the straight and the
   curly glyph (QCK6-001, QCK6-104). *)
let strip_quoted s =
  let n = String.length s in
  let b = Bytes.of_string s in
  let wordish i =
    i >= 0 && i < n
    &&
    let c = s.[i] in
    (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')
  in
  let begins i pat =
    i >= 0
    && i + String.length pat <= n
    && String.sub s i (String.length pat) = pat
  in
  let curly_right_single = "\xE2\x80\x99" in
  (* A token-final apostrophe after the plural -s or -z belongs to the
     token: it is a possessive, not a quote mark, so it opens no span and
     closes none (QCKV-001; the peer exceptions are `.*s'` and `.*z'`). *)
  let possessive i =
    wordish (i - 1)
    &&
    let c = Char.lowercase_ascii s.[i - 1] in
    c = 's' || c = 'z'
  in
  let blank from upto =
    if from >= 0 && from <= upto && upto < n then
      Bytes.fill b from (upto - from + 1) ' '
  in
  (* The directionless classes: each mark alternates open and close. *)
  let blank_alternating is_mark =
    let open_pos = ref None in
    for i = 0 to n - 1 do
      if is_mark i then
        match !open_pos with
        | None -> open_pos := Some i
        | Some first ->
            blank first i;
            open_pos := None
    done
  in
  blank_alternating (fun i -> s.[i] = '"');
  blank_alternating (fun i ->
      s.[i] = '\''
      && (not (wordish (i - 1) && wordish (i + 1)))
      && not (possessive i));
  (* The directional curly classes: an opener pairs with the next closer. *)
  let blank_directional open_mark close_mark close_ok =
    let open_pos = ref None in
    let i = ref 0 in
    while !i < n do
      if begins !i open_mark then (
        if !open_pos = None then open_pos := Some !i;
        i := !i + String.length open_mark)
      else if begins !i close_mark && close_ok !i then (
        (match !open_pos with
        | Some first -> blank first (!i + String.length close_mark - 1)
        | None -> ());
        open_pos := None;
        i := !i + String.length close_mark)
      else incr i
    done
  in
  blank_directional "\xE2\x80\x9C" "\xE2\x80\x9D" (fun _ -> true);
  blank_directional "\xE2\x80\x98" curly_right_single (fun i ->
      (not (wordish (i - 1) && wordish (i + 3))) && not (possessive i));
  Bytes.to_string b

(* The contraction expansion (owner ruling 2026-12-08): a negation-bearing
   contraction normalises to its spelled form, so the closed word classes
   read the negation. The pass runs after the quoted-span blanking and
   before the clause split. A contraction matches on word boundaries, so
   a longer token never carries the expansion. The scan is single-pass
   (QCK4-106): one position scan, the row match compares characters in
   place and no position allocates a substring. *)
let expand_contractions s =
  let lower = ascii_lower s in
  let n = String.length s in
  let begins i pat =
    i >= 0
    && i + String.length pat <= n
    && String.sub s i (String.length pat) = pat
  in
  let curly_apostrophe = "\xE2\x80\x99" in
  (* An apostrophe is a word character only inside a token: a quote mark
     beside the token is a boundary, so a contraction quoted with single
     marks still expands (QCK6-001). The token-internal apostrophe
     accepts the straight mark and the curly glyph (QCK6-104). *)
  let wordish i =
    if i < 0 || i >= n then false
    else
      let c = lower.[i] in
      (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')
  in
  let is_word i =
    if i < 0 || i >= n then false
    else if wordish i then true
    else if lower.[i] = '\'' then wordish (i - 1) && wordish (i + 1)
    else if begins i curly_apostrophe then wordish (i - 1) && wordish (i + 3)
    else false
  in
  let b = Buffer.create n in
  let piece_start = ref 0 in
  let pos = ref 0 in
  let append from upto = Buffer.add_substring b s from (upto - from) in
  (* Dual-mark match: the row's straight apostrophe accepts the curly
     glyph too, consuming its three bytes (QCK6-104). The returned length
     is the bytes consumed in [s], not the row length. *)
  let row_at pos =
    let matches c =
      let cl = String.length c in
      let rec walk j k =
        if j >= cl then Some (k - pos)
        else if c.[j] = '\'' then
          if k < n && lower.[k] = '\'' then walk (j + 1) (k + 1)
          else if begins k curly_apostrophe then walk (j + 1) (k + 3)
          else None
        else if k < n && lower.[k] = c.[j] then walk (j + 1) (k + 1)
        else None
      in
      walk 0 pos
    in
    let rec try_rows = function
      | [] -> None
      | (c, expansion) :: tl -> (
          match matches c with
          | Some cl when (not (is_word (pos - 1))) && not (is_word (pos + cl))
            ->
              Some (cl, expansion)
          | _ -> try_rows tl)
    in
    try_rows Lexicon.contractions
  in
  let rec scan () =
    if !pos >= n then ()
    else
      match row_at !pos with
      | Some (cl, expansion) ->
          append !piece_start !pos;
          Buffer.add_string b expansion;
          pos := !pos + cl;
          piece_start := !pos;
          scan ()
      | None ->
          incr pos;
          scan ()
  in
  scan ();
  append !piece_start n;
  Buffer.contents b

(* One sentence enters the claim readers blanked and expanded: the quoted
   span leaves first (QCJ2-007), the contraction expansion follows the
   ruling's order, and the clause split sees the spelled forms. *)
let prep_sentence sentence =
  expand_contractions (strip_quoted (Config.trim sentence))

(* The copula needle (QCKV-003): the locked copula matches on tokens, so
   case, punctuation beside the copula and runs of whitespace normalise
   before the match. The lock order keeps the pinned priority: the first
   copula row that occurs decides. *)
let copula_tokens s =
  let n = String.length s in
  let toks = ref [] in
  let start = ref (-1) in
  for i = 0 to n - 1 do
    let c = s.[i] in
    let wordish =
      (c >= 'a' && c <= 'z')
      || (c >= 'A' && c <= 'Z')
      || (c >= '0' && c <= '9')
      || c = '-'
    in
    if wordish then (if !start < 0 then start := i)
    else if !start >= 0 then (
      let w = String.lowercase_ascii (String.sub s !start (i - !start)) in
      toks := (w, !start, i) :: !toks;
      start := -1)
  done;
  (if !start >= 0 then
     let w = String.lowercase_ascii (String.sub s !start (n - !start)) in
     toks := (w, !start, n) :: !toks);
  Array.of_list (List.rev !toks)

let find_copula s =
  let toks = copula_tokens s in
  let ntok = Array.length toks in
  let rec row = function
    | [] -> None
    | c :: tl -> (
        let parts = Array.of_list (String.split_on_char ' ' c) in
        let k = Array.length parts in
        let rec at i =
          if i + k > ntok then None
          else
            let rec ok j =
              j >= k
              ||
              let w, _, _ = toks.(i + j) in
              String.equal w parts.(j) && ok (j + 1)
            in
            if ok 0 then
              let _, start, _ = toks.(i) in
              let _, _, stop = toks.(i + k - 1) in
              Some (start, stop)
            else at (i + 1)
        in
        match at 0 with Some r -> Some r | None -> row tl)
  in
  row Lexicon.copulas

let claims_of_sentence ~line sentence =
  let sentence = strip_quoted (Config.trim sentence) in
  match find_copula sentence with
  | None -> []
  | Some (cstart, cend) ->
      let subject = Config.slice sentence 0 cstart in
      let rest = Config.slice sentence cend (String.length sentence) in
      if starts_in_negation subject then []
      else
        let status = status_of rest in
        if status = "" then []
        else
          [
            {
              cl_subject = subject;
              cl_status = status;
              cl_owner = owner_of rest;
              cl_line = line;
            };
          ]

let split_sentences text =
  List.concat_map
    (fun l ->
      let t = Config.trim l.Config.ltext in
      if t = "" || Config.has_prefix "|" t || Config.has_prefix "#" t then []
      else
        List.filter_map
          (fun s -> if Config.trim s = "" then None else Some (l.Config.lno, s))
          (Config.split_on ". " t))
    (Config.lines_of text)

(* A clause is the negation's scope (QCI-002): the semicolon splits the
   sentence like the comma and the clause connectives. A word connective
   splits only when the left side already carries a copula, so a compound
   subject stays with its predicate (QCJ2-005). Every claim reader splits
   the same way, so a claim belongs to its clause and carries its own
   subject (QCK-001). *)
let carries_copula piece =
  match find_copula piece with
  | None -> false
  | Some (_, stop) ->
      (* A copula that ends the piece opens the coming clause. A comma
         directly after the copula carries an appositive, not a clause
         boundary (the copula's own predicate follows). *)
      stop < String.length piece && piece.[stop] <> ','

let split_sep ~guard sep s =
  let rec loop piece_start search_from acc =
    match Config.find_sub ~from:search_from sep s with
    | None ->
        let last = Config.slice s piece_start (String.length s) in
        List.rev (last :: acc)
    | Some at ->
        let left = Config.slice s piece_start at in
        if guard left then
          loop (at + String.length sep) (at + String.length sep) (left :: acc)
        else loop piece_start (at + 1) acc
  in
  loop 0 0 []

let clauses_of_sentence sentence =
  List.fold_left
    (fun pieces c ->
      List.concat_map
        (fun piece ->
          if c = ";" then split_sep ~guard:(fun _ -> true) (c ^ " ") piece
          else if c = "," then split_sep ~guard:carries_copula (c ^ " ") piece
          else split_sep ~guard:carries_copula (" " ^ c ^ " ") piece)
        pieces)
    [ sentence ] Lexicon.connectives

let claims_in text =
  List.concat_map
    (fun (line, s) ->
      let s = prep_sentence s in
      List.concat_map
        (fun part -> claims_of_sentence ~line part)
        (clauses_of_sentence s))
    (split_sentences text)

let related a b =
  let ta = tokens a and tb = tokens b in
  ta <> [] && tb <> [] && (subset ta tb || subset tb ta || overlap ta tb >= 2)

let dedupe_groups claims =
  let groups = ref [] in
  List.iter
    (fun c ->
      let rec insert = function
        | [] -> [ [ c ] ]
        | (g : claim list) :: rest ->
            if List.exists (fun d -> related c.cl_subject d.cl_subject) g then
              (c :: g) :: rest
            else g :: insert rest
      in
      groups := insert !groups)
    claims;
  !groups

let s21_clauses ~registry charter =
  match
    fill_row registry charter (slot_by_decision registry "scope and deferral")
  with
  | None -> ([], 1)
  | Some fr ->
      let sentences =
        List.filter_map
          (fun s ->
            if Config.trim s = "" then None
            else Some (fr.Parse.fr_line, prep_sentence s))
          (Config.split_on ". " fr.Parse.fr_value)
      in
      let clauses =
        List.concat_map
          (fun (line, sentence) ->
            List.concat_map
              (fun part -> [ (line, part) ])
              (clauses_of_sentence sentence))
          sentences
      in
      ( List.concat_map (fun (line, s) -> claims_of_sentence ~line s) clauses,
        fr.Parse.fr_line )

let check_dispositions ~registry ~charter_name ~charter ~residue_name ~residue =
  let scope = slot_by_decision registry "scope and deferral" in
  let s8 = claims_in (Config.section_text charter 8) in
  let s21, s21_line = s21_clauses ~registry charter in
  let all = s8 @ s21 in
  let groups = dedupe_groups all in
  let conflict_checks =
    List.filter_map
      (fun group ->
        let s8s = List.filter (fun c -> List.mem c s8) group in
        let s21s = List.filter (fun c -> List.mem c s21) group in
        if s8s = [] || s21s = [] then None
        else
          let statuses = List.map (fun c -> c.cl_status) (s8s @ s21s) in
          let owners =
            List.filter
              (fun o -> o <> "")
              (List.map (fun c -> c.cl_owner) (s8s @ s21s))
          in
          let status_conflict =
            List.mem "deferred" statuses && List.mem "excluded" statuses
          in
          let owner_conflict =
            List.mem "owner" owners && List.mem "authors" owners
          in
          if status_conflict || owner_conflict then
            Some
              (mk "disposition-uniqueness" scope charter_name s21_line
                 (Printf.sprintf "one subject carries two dispositions: %s"
                    (List.hd group).cl_subject))
          else None)
      groups
  in
  let temporal_rows =
    List.filter
      (fun r ->
        r.rr_section >= 1 && r.rr_section <= 4
        && (contains_ci (lcell r.rr_cells 0) "always"
           || contains_ci (lcell r.rr_cells 0) "temporal")
        && contains_ci (lcell r.rr_cells 3) "deferred")
      (residue_rows residue)
  in
  let temporal_checks =
    if
      List.exists
        (fun c ->
          contains_ci c.cl_subject "temporal"
          || contains_ci c.cl_subject "always")
        s8
      && List.exists (fun c -> c.cl_status = "excluded") (s8 @ s21)
    then
      List.map
        (fun r ->
          mk "disposition-uniqueness" scope residue_name r.rr_line
            "a temporal item is deferred and section 8 excludes the temporal \
             layer")
        temporal_rows
    else []
  in
  let residue_text = ascii_lower residue in
  let definition_checks =
    if
      has_sub "no charter row carries" residue_text
      || has_sub "no fill-table row carries" residue_text
    then
      match
        fill_row registry charter
          (slot_by_decision registry "scope and deferral")
      with
      | Some fr when contains_ci fr.Parse.fr_value "non-goal" ->
          [
            mk "disposition-uniqueness" scope residue_name
              (find_line residue "row carries")
              "the non-goal definition says no row carries the item and the \
               scope row names the non-goal";
          ]
      | _ -> []
    else []
  in
  let owner_definition_checks =
    let definition_has_temporal = has_sub "temporal layer" residue_text in
    let temporal_non_goal_rows =
      List.filter
        (fun r ->
          r.rr_section >= 1 && r.rr_section <= 4
          && (contains_ci (lcell r.rr_cells 0) "always"
             || contains_ci (lcell r.rr_cells 0) "temporal")
          && contains_ci (lcell r.rr_cells 3) "non-goal")
        (residue_rows residue)
    in
    if temporal_non_goal_rows <> [] && not definition_has_temporal then
      [
        mk "disposition-uniqueness" scope residue_name
          (find_line residue "non-goal: charter section 8 excludes")
          "the non-goal definition names one owner and the temporal rows take \
           another";
      ]
    else []
  in
  let deferred_owner_checks =
    match
      fill_row registry charter (slot_by_decision registry "scope and deferral")
    with
    | None -> []
    | Some fr ->
        let value = fr.Parse.fr_value in
        (* The owner is named by the prose form ("deferred to the") or
           inline after the axis term ("deferred with owner the project
           owner"); the axis list itself ("deferred with owner;") names
           none (QCK-002). *)
        let inline_owner =
          let lowered = ascii_lower value in
          match Config.find_sub "deferred with owner" lowered with
          | Some at ->
              let i = ref (at + String.length "deferred with owner") in
              let n = String.length lowered in
              while
                !i < n && not (lowered.[!i] >= 'a' && lowered.[!i] <= 'z')
              do
                incr i
              done;
              if !i >= n then false
              else
                let tail = Config.slice lowered !i n in
                List.exists
                  (fun (form, owner) ->
                    owner = "inline" && Config.has_prefix form tail)
                  Lexicon.owner_forms
          | None -> false
        in
        if
          contains_ci value "deferred with owner"
          && (not (contains_ci value "deferred to the"))
          && not inline_owner
        then
          [
            mk "disposition-uniqueness" scope charter_name fr.Parse.fr_line
              "the scope axis names a deferred item and no sentence names its \
               owner";
          ]
        else []
  in
  conflict_checks @ temporal_checks @ definition_checks
  @ owner_definition_checks @ deferred_owner_checks

(* ---------- 5. binding resolution ---------- *)

let check_bindings ~registry ~charter_name ~charter ~manifest =
  let routing = routing_rows charter in
  let bindings = table manifest "bindings" in
  let normalize s =
    let s = ascii_lower (Config.trim s) in
    if Config.has_prefix "the " s then Config.slice s 4 (String.length s) else s
  in
  let slot_checks =
    if table_failed manifest "bindings" then []
    else
      List.filter_map
        (fun row ->
          let clause = normalize (rcell row 0) in
          let slot = rcell row 1 in
          match
            List.find_opt
              (fun b -> normalize (field b "clause") = clause)
              bindings
          with
          | Some b ->
              let bound = field b "slot" in
              if bound <> "" && bound <> slot then
                Some
                  (mk "binding-resolution" slot charter_name row.ml_line
                     (Printf.sprintf
                        "the clause binds to %s and the declared binding is %s"
                        slot bound))
              else None
          | None -> None)
        routing
  in
  let fill_slots =
    List.map
      (fun (r : Parse.fill_row) -> r.Parse.fr_slot)
      (Parse.fill_rows registry.Config.slots charter)
  in
  let resolution_checks =
    List.filter_map
      (fun row ->
        let slot = rcell row 1 in
        if List.mem slot fill_slots then None
        else
          Some
            (mk "binding-resolution" slot charter_name row.ml_line
               "the routing target does not resolve to a fill-table row"))
      routing
  in
  let clause_checks =
    if table_failed manifest "clause-rows" then []
    else
      List.filter_map
        (fun row ->
          let slot = field row "slot" in
          if List.exists (fun r -> rcell r 1 = slot) routing then None
          else
            Some
              (mk "binding-resolution" slot charter_name 1
                 (Printf.sprintf "the settled clause %s carries no routing row"
                    (field row "clause"))))
        (table manifest "clause-rows")
  in
  let reason_checks =
    List.filter_map
      (fun row ->
        let coverage = rcell row 3 in
        let lowered = rcell row 4 in
        if
          contains_ci coverage "deferred-with-evidence"
          && contains_ci lowered "n/a with the reason"
          && not (contains_ci lowered "reason: ")
        then
          Some
            (mk "binding-resolution" (rcell row 1) charter_name row.ml_line
               "the deferred row carries an empty reason cell")
        else None)
      routing
  in
  slot_checks @ resolution_checks @ clause_checks @ reason_checks

(* ---------- 6. tension detection ---------- *)

let check_tension ~charter_name ~charter =
  let claims = ref [] in
  List.iter
    (fun (line, sentence) ->
      let s = ascii_lower sentence in
      let add subject status =
        claims :=
          {
            cl_subject = subject;
            cl_status = status;
            cl_owner = "";
            cl_line = line;
          }
          :: !claims
      in
      List.iter
        (fun (phrase, status) ->
          match Config.find_sub (" " ^ phrase) s with
          | Some at ->
              let tail =
                Config.slice sentence
                  (at + 1 + String.length phrase)
                  (String.length sentence)
              in
              let subject =
                if phrase = "no rule decides" then
                  let words = tokens tail in
                  String.concat " " (List.filteri (fun i _ -> i < 5) words)
                else Config.slice sentence 0 at
              in
              add subject status
          | None -> ())
        Lexicon.tension_forms)
    (split_sentences (Config.section_text charter 3)
    @ split_sentences (Config.section_text charter 4));
  List.iter
    (fun row ->
      if contains_ci (rcell row 3) "deferred-with-evidence" then
        claims :=
          {
            cl_subject = rcell row 0;
            cl_status = "deferred";
            cl_owner = "";
            cl_line = row.ml_line;
          }
          :: !claims)
    (routing_rows charter);
  let groups = dedupe_groups (List.rev !claims) in
  List.filter_map
    (fun group ->
      let fixed = List.filter (fun c -> c.cl_status = "fixed") group in
      let deferred = List.filter (fun c -> c.cl_status = "deferred") group in
      if fixed <> [] && deferred <> [] then
        Some
          (mk "tension-detection" "SC1" charter_name (List.hd deferred).cl_line
             (Printf.sprintf
                "one subject is fixed and deferred across sections: %s"
                (List.hd group).cl_subject))
      else None)
    groups

(* ---------- 7. deviation markers ---------- *)

let check_deviation ~charter_name ~charter ~manifest =
  if table_failed manifest "stack-rank" then []
  else
    let caps = capability_rows charter in
    let ranks = table manifest "stack-rank" in
    let rank_of name =
      match
        List.find_opt (fun r -> contains_ci name (field r "capability")) ranks
      with
      | Some r -> int_of_string_opt (field r "rank")
      | None -> None
    in
    let ranked =
      List.filter_map
        (fun row ->
          match rank_of (rcell row 0) with
          | Some n -> Some (n, rcell row 0, row.ml_line)
          | None -> None)
        caps
    in
    let rec inversion = function
      | [] -> None
      | (n, name, _) :: rest -> (
          let later = List.find_opt (fun (m, _, _) -> m < n) rest in
          match later with
          | Some (m, name2, _) -> Some (n, name, m, name2)
          | None -> inversion rest)
    in
    match inversion ranked with
    | None -> []
    | Some (n, name, m, name2) ->
        let marked =
          List.exists
            (fun l ->
              contains_ci l.Config.ltext "deviation"
              && (contains_ci l.Config.ltext "ranking"
                 || contains_ci l.Config.ltext "order"
                 || contains_ci l.Config.ltext "stack"))
            (Config.lines_of charter)
        in
        if marked then []
        else
          [
            mk "deviation-markers" "SC1" charter_name 1
              (Printf.sprintf
                 "the stack places %s (rank %d) before %s (rank %d) and \
                  records no deviation reason"
                 name n name2 m);
          ]

(* ---------- 8. self-consistent evidence ---------- *)

let check_evidence ~registry ~charter_name ~charter ~manifest:_manifest =
  let decisions = decision_rows charter in
  let decision_checks =
    List.filter_map
      (fun row ->
        let decision = rcell row 1 in
        let criterion = rcell row 3 in
        let verdict = rcell row 4 in
        let citation = rcell row 5 in
        if
          contains_ci decision "non-goal" || contains_ci decision "out of scope"
        then
          let declared =
            contains_ci citation "survey"
            || contains_ci citation "roadmap note"
            || contains_ci citation "grammar"
            || contains_ci citation "section"
            || pin_ids citation <> []
          in
          let owner =
            contains_ci verdict "owner"
            || contains_ci citation "owner ruling"
            || contains_ci criterion "owner ruling"
          in
          let undeclared_criterion = contains_ci criterion "brief" in
          if (declared && not undeclared_criterion) || owner then None
          else
            Some
              (mk "self-consistent-evidence" (rcell row 0) charter_name
                 row.ml_line
                 "the non-goal cites an artefact that section 13 does not \
                  declare")
        else None)
      decisions
  in
  let pin_rows = first_table charter "| pin |" in
  let pin_text =
    ascii_lower
      (String.concat " " (List.concat_map (fun r -> r.ml_cells) pin_rows))
  in
  let pin_claim_checks =
    List.filter_map
      (fun slot ->
        match fill_row registry charter slot with
        | None -> None
        | Some fr ->
            (* The pin reader consumes the shared prepared form (QCK4-101):
               the quoted span blanks first, the contraction expansion
               follows, then the scan (the ruling's order). *)
            let v = ascii_lower (prep_sentence fr.Parse.fr_value) in
            (* A "pinned" occurrence is a claim only when its own context
               carries no negation: the text before it and a negating
               prefix on its own token. One negated occurrence drops no
               neighbour claim (QCI-003; the window scan is QCH-002). *)
            let claims_pin s =
              let n = String.length s in
              let rec loop i =
                if i + 6 > n then false
                else if String.sub s i 6 = "pinned" then
                  let prefixed =
                    let check pre =
                      let l = String.length pre in
                      i >= l && String.sub s (i - l) l = pre
                    in
                    check "un-" || check "un" || check "non-" || check "non"
                  in
                  if prefixed || ends_in_negation (String.sub s 0 i) then
                    loop (i + 6)
                  else true
                else loop (i + 1)
              in
              loop 0
            in
            let has_pin_row =
              has_sub "tool" pin_text || has_sub "producer" pin_text
            in
            if claims_pin v && not has_pin_row then
              Some
                (mk "self-consistent-evidence" slot charter_name
                   fr.Parse.fr_line
                   "the row claims a tool pin and section 13 carries no such \
                    pin row")
            else None)
      [
        slot_by_decision registry "version identity";
        slot_by_decision registry "oracle and unit";
      ]
  in
  decision_checks @ pin_claim_checks

(* ---------- composition ---------- *)

let run ~charter_name ~charter ~residue_name ~residue ~registry ~manifest =
  let problem_checks =
    List.map
      (fun (slot, message) ->
        mk "citation-resolution" slot manifest.m_path 1 message)
      manifest.m_problems
  in
  let checks =
    problem_checks
    @ check_duplicate ~charter_name ~charter ~residue
    @ check_coverage ~charter ~residue_name ~residue ~manifest
    @ check_citations ~registry ~charter_name ~charter ~residue_name ~residue
        ~manifest
    @ check_dispositions ~registry ~charter_name ~charter ~residue_name ~residue
    @ check_bindings ~registry ~charter_name ~charter ~manifest
    @ check_tension ~charter_name ~charter
    @ check_deviation ~charter_name ~charter ~manifest
    @ check_evidence ~registry ~charter_name ~charter ~manifest
  in
  Report.sort_checks checks
