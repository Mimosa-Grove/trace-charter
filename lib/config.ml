(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* config - the declaration block read and the derived registry.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: the checker is config-driven, so the class, the pins and the closed
   sets are read from the document and the pinned grammar, never copied. *)

type line = { lno : int; ltext : string }
type axis = { ax_name : string; ax_tokens : string list; ax_multi : bool }

type registry_row = {
  rr_slot : string;
  rr_decision : string;
  rr_axes : axis list;
  rr_checks : string list;
  rr_cr : bool;
}

type registry = {
  slots : string list;
  decisions : (string * string) list;
  axes : (string * axis list) list;
  checks : (string * string list) list;
  family_sets : string list list;
  mandatory : (string * string list) list;
  class_ids : string list;
  attestation : string list;
}

type pin = { pin_revision : string; pin_blob : string }
type term_entry = { te_term : string; te_definition : string; te_line : int }

type supersession = {
  sup_pairs : (string * string) list;
  sup_declared : bool;
  sup_entry : bool;
  sup_parsed : bool;
}

type variant = { var_canonical : string; var_variant : string }

type count_binding = {
  cb_count : string;
  cb_value : string;
  cb_artefact : string;
  cb_line : int;
}

type prose_binding = { pb_count : string; pb_artefact : string; pb_line : int }
type criterion_id = { ci_id : string; ci_text : string }
type criterion = { cr_id : string; cr_line : int; cr_text : string }
type table_row = { tr_cells : string list; tr_line : int }
type heading = { h_level : int; h_number : string; h_line : int }
type decl_row = { dr_key : string; dr_value : string; dr_line : int }
type register_entry = { re_id : string; re_definition : string; re_line : int }

type document_config = {
  dc_terms : term_entry list;
  dc_pairs : (string * string) list;
  dc_supersession : supersession;
  dc_variants : variant list;
  dc_glossary : (int * int) option;
  dc_counts : count_binding list;
  dc_prose_bindings : prose_binding list;
  dc_criteria : criterion list;
  dc_surfaces : string list;
  dc_headings : heading list;
  dc_grammar_headings : string list;
  dc_declarations : decl_row list;
  dc_register : register_entry list;
  dc_grammar_ids : string list;
}

type jdn =
  | JStr of string
  | JInt of int
  | JBool of bool
  | JNull
  | JKey of string
  | JList of jdn list
  | JMap of (string * jdn) list

let is_space = function ' ' | '\t' | '\n' | '\r' -> true | _ -> false
let is_digit c = c >= '0' && c <= '9'
let is_alpha c = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')

let trim s =
  let n = String.length s in
  let i = ref 0 in
  while !i < n && is_space s.[!i] do
    incr i
  done;
  let j = ref (n - 1) in
  while !j >= !i && is_space s.[!j] do
    decr j
  done;
  if !j < !i then "" else String.sub s !i (!j - !i + 1)

let ascii_lower s =
  String.map
    (fun c -> if c >= 'A' && c <= 'Z' then Char.chr (Char.code c + 32) else c)
    s

let has_prefix p s =
  let np = String.length p and ns = String.length s in
  np <= ns && String.sub s 0 np = p

let has_suffix p s =
  let np = String.length p and ns = String.length s in
  np <= ns && String.sub s (ns - np) np = p

let find_sub ?(from = 0) needle haystack =
  let n = String.length needle and m = String.length haystack in
  if from > m then None
  else
    let rec loop i =
      if i + n > m then None
      else if String.sub haystack i n = needle then Some i
      else loop (i + 1)
    in
    if n = 0 then Some from else loop from

let slice s a b =
  let m = String.length s in
  let a = max 0 (min a m) in
  let b = max a (min b m) in
  String.sub s a (b - a)

let split_on sep s =
  let n = String.length sep in
  if n = 0 then [ s ]
  else
    let rec loop acc from =
      match find_sub ~from sep s with
      | None -> List.rev (String.sub s from (String.length s - from) :: acc)
      | Some i -> loop (String.sub s from (i - from) :: acc) (i + n)
    in
    loop [] 0

let replace_all pat repl s =
  let n = String.length pat in
  if n = 0 then s
  else
    let b = Buffer.create (String.length s) in
    let rec loop from =
      match find_sub ~from pat s with
      | None -> Buffer.add_string b (String.sub s from (String.length s - from))
      | Some i ->
          Buffer.add_string b (String.sub s from (i - from));
          Buffer.add_string b repl;
          loop (i + n)
    in
    loop 0;
    Buffer.contents b

let index_of x xs =
  let rec loop i = function
    | [] -> None
    | y :: rest -> if x = y then Some i else loop (i + 1) rest
  in
  loop 0 xs

let list_mem x xs = Option.is_some (index_of x xs)
let take n s = if String.length s <= n then s else String.sub s 0 n

let row_cells line =
  let parts = split_on "|" line in
  let out = List.map trim parts in
  let out = match out with "" :: rest -> rest | l -> l in
  match List.rev out with "" :: rest -> List.rev rest | _ -> out

let text_between text a b =
  match (find_sub a text, find_sub b text) with
  | Some start, Some stop when stop > start -> slice text start stop
  | _ -> ""

let table_rows text first_cell =
  let out = ref [] in
  let in_table = ref false in
  List.iter
    (fun line ->
      let t = trim line in
      if has_prefix "|" t && Option.is_some (find_sub "---" t) then
        in_table := true
      else if !in_table && has_prefix "|" t then
        let cells = row_cells t in
        match cells with
        | first :: _ when has_prefix first_cell first -> out := cells :: !out
        | _ -> ()
      else if !in_table && not (has_prefix "|" t) then in_table := false)
    (split_on "\n" text);
  List.rev !out

let declaration_block text =
  table_rows (text_between text "## The declaration block" "## 1. ") ""

let declaration text key =
  List.fold_left
    (fun found row ->
      match row with k :: v :: _ when k = key -> Some v | _ -> found)
    None (declaration_block text)

let declarations text =
  List.filter_map
    (fun row -> match row with k :: v :: _ -> Some (k, v) | _ -> None)
    (declaration_block text)

let pin_range_at s start =
  let n = String.length s in
  let rec digits i = if i < n && is_digit s.[i] then digits (i + 1) else i in
  let rec loop i =
    if i + 1 >= n then None
    else if s.[i] = 'P' && is_digit s.[i + 1] then
      let a_end = digits (i + 1) in
      let a = int_of_string (String.sub s (i + 1) (a_end - i - 1)) in
      if a_end + 5 <= n && String.sub s a_end 5 = " to P" then
        let b_start = a_end + 5 in
        if b_start < n && is_digit s.[b_start] then
          let b_end = digits b_start in
          let b = int_of_string (String.sub s b_start (b_end - b_start)) in
          Some (a, b, a_end)
        else loop (i + 1)
      else loop (i + 1)
    else loop (i + 1)
  in
  loop start

let expand_pin_range value ids =
  let out = ref ids in
  let start = ref 0 in
  let go = ref true in
  while !go && !start < String.length value do
    match pin_range_at value !start with
    | None -> go := false
    | Some (a, b, at) ->
        if a <= b then
          for n = a to b do
            let id = "P" ^ string_of_int n in
            if not (list_mem id !out) then out := !out @ [ id ]
          done;
        start := at + 1
  done;
  !out

let find_all_ids value =
  let n = String.length value in
  let out = ref [] in
  let i = ref 0 in
  while !i < n do
    if value.[!i] = 'P' && !i + 1 < n && is_digit value.[!i + 1] then (
      let j = ref (!i + 1) in
      while !j < n && is_digit value.[!j] do
        incr j
      done;
      out := String.sub value !i (!j - !i) :: !out;
      i := !j)
    else incr i
  done;
  List.rev !out

let declared_pin_ids value =
  match value with
  | None -> []
  | Some v ->
      let ids = ref [] in
      List.iter
        (fun id -> if not (list_mem id !ids) then ids := !ids @ [ id ])
        (find_all_ids v);
      let ids = expand_pin_range v !ids in
      let num id =
        try int_of_string (slice id 1 (String.length id)) with _ -> 0
      in
      List.stable_sort (fun a b -> compare (num a) (num b)) ids

let strip_ticks s = replace_all "`" "" s

let top_section text =
  match declaration text "top section" with
  | None -> None
  | Some value ->
      let s = strip_ticks value in
      let n = String.length s in
      let i = ref 0 in
      while !i < n && is_space s.[!i] do
        incr i
      done;
      let start = !i in
      while !i < n && is_digit s.[!i] do
        incr i
      done;
      if !i = start then None
      else
        let v = int_of_string (String.sub s start (!i - start)) in
        if v > 0 then Some v else None

let pin_row text pin_id =
  let rows =
    table_rows
      (text_between text "## 13. Pins and sources" "The grammar sections cited")
      "P"
  in
  let rec loop = function
    | [] -> None
    | row :: rest -> (
        match row with
        | r0 :: r1 :: r2 :: _ ->
            let id = take 2 r0 in
            let revision = strip_ticks r1 in
            let blob = strip_ticks r2 in
            if pin_id = id then
              Some { pin_revision = revision; pin_blob = blob }
            else loop rest
        | _ -> loop rest)
  in
  loop rows

let grammar_pin text =
  let value = declaration text "grammar pin" in
  let ids = declared_pin_ids value in
  match ids with [] -> None | first :: _ -> pin_row text first

let slot_order_index slots id =
  let rec loop i = function
    | [] -> None
    | s :: rest -> if s = id then Some i else loop (i + 1) rest
  in
  loop 0 slots

let axis_list axes_cell decision =
  let out = ref [] in
  List.iter
    (fun part ->
      let t = trim part in
      if t <> "" then
        match find_sub ": " t with
        | Some colon ->
            let nm = ascii_lower (slice t 0 colon) in
            let vs =
              List.map trim
                (split_on " / " (slice t (colon + 2) (String.length t)))
            in
            out := { ax_name = nm; ax_tokens = vs; ax_multi = false } :: !out
        | None ->
            let vs = List.map trim (split_on " / " t) in
            out :=
              {
                ax_name = ascii_lower decision;
                ax_tokens = vs;
                ax_multi = false;
              }
              :: !out)
    (split_on ". " axes_cell);
  List.rev !out

let registry_header =
  "| slot | mandatory decision | axes (closed set) | open output | slot-check |"

let registry_rows grammar =
  let rows = ref [] in
  let in_reg = ref false in
  let cr = ref false in
  List.iter
    (fun line ->
      let t = trim line in
      if has_prefix "### " t then
        cr := Option.is_some (find_sub "Change-request class" t);
      if t = registry_header then in_reg := true
      else (
        (if
           !in_reg && has_prefix "|" t
           && not (Option.is_some (find_sub "---" t))
         then
           let cells = row_cells t in
           if List.length cells = 5 then
             match cells with
             | [ c0; c1; c2; _c3; c4 ] ->
                 rows :=
                   {
                     rr_slot = c0;
                     rr_decision = c1;
                     rr_axes = axis_list c2 c1;
                     rr_checks = split_on ", " c4;
                     rr_cr = !cr;
                   }
                   :: !rows
             | _ -> ());
        if !in_reg && not (has_prefix "|" t) then in_reg := false))
    (split_on "\n" grammar);
  List.rev !rows

let same_set a b =
  List.length a = List.length b
  && not (List.exists (fun x -> not (list_mem x b)) a)

let family_sets rows =
  let sets = ref [] in
  List.iter
    (fun row ->
      List.iter
        (fun axis ->
          let nm = axis.ax_name in
          if
            Option.is_some (find_sub "disposition" nm)
            || nm = "kind" || nm = "pins"
          then
            let toks = axis.ax_tokens in
            if not (List.exists (fun s -> same_set s toks) !sets) then
              sets := !sets @ [ toks ])
        row.rr_axes)
    rows;
  !sets

let annotated_axes axes families =
  List.map
    (fun axis ->
      let toks = axis.ax_tokens in
      let multi = List.exists (fun s -> same_set s toks) families in
      { axis with ax_multi = multi })
    axes

let expand_range slots piece =
  let p = trim piece in
  match find_sub " to " p with
  | Some arrow -> (
      let a = trim (slice p 0 arrow) in
      let b = trim (slice p (arrow + 4) (String.length p)) in
      match (slot_order_index slots a, slot_order_index slots b) with
      | Some ia, Some ib when ia <= ib ->
          let rec collect k acc =
            if k > ib then List.rev acc
            else collect (k + 1) (List.nth slots k :: acc)
          in
          collect ia []
      | _ -> [])
  | None -> [ p ]

let slot_prefix slot =
  let n = String.length slot in
  let i = ref 0 in
  while !i < n && not (is_digit slot.[!i]) do
    incr i
  done;
  slice slot 0 !i

let all_ids prefix text =
  let n = String.length text in
  let np = String.length prefix in
  let out = ref [] in
  let i = ref 0 in
  while !i + np < n do
    if String.sub text !i np = prefix && is_digit text.[!i + np] then (
      let j = ref (!i + np) in
      while !j < n && is_digit text.[!j] do
        incr j
      done;
      out := String.sub text !i (!j - !i) :: !out;
      i := !j)
    else incr i
  done;
  List.rev !out

let class_table grammar =
  table_rows (text_between grammar "## 4. The document classes" "## 5. ") "DC-"

let mandatory_sets grammar slots =
  let prefix = match slots with s :: _ -> slot_prefix s | [] -> "" in
  let out = ref [] in
  List.iter
    (fun row ->
      match row with
      | r0 :: r1 :: rest ->
          let cls = match split_on " " r0 with c :: _ -> c | [] -> "" in
          let cell = r1 in
          let note = match rest with n :: _ -> n | [] -> "none" in
          let ids = ref [] in
          let add id = if not (list_mem id !ids) then ids := !ids @ [ id ] in
          List.iter
            (fun piece -> List.iter add (expand_range slots piece))
            (split_on "," cell);
          List.iter add (all_ids prefix note);
          let sorted =
            List.stable_sort
              (fun a b ->
                match (slot_order_index slots a, slot_order_index slots b) with
                | Some x, Some y -> compare x y
                | Some _, None -> -1
                | None, Some _ -> 1
                | None, None -> compare a b)
              !ids
          in
          out := !out @ [ (cls, sorted) ]
      | _ -> ())
    (class_table grammar);
  !out

let registry grammar =
  let rows = registry_rows grammar in
  let core = List.filter (fun r -> not r.rr_cr) rows in
  let cr = List.filter (fun r -> r.rr_cr) rows in
  let ordered = core @ cr in
  let slots = List.map (fun r -> r.rr_slot) ordered in
  let decisions = List.map (fun r -> (r.rr_slot, r.rr_decision)) ordered in
  let checks = List.map (fun r -> (r.rr_slot, r.rr_checks)) ordered in
  let families = family_sets ordered in
  let axes =
    List.map (fun r -> (r.rr_slot, annotated_axes r.rr_axes families)) ordered
  in
  let class_ids = ref [] in
  let attestation = ref [] in
  List.iter
    (fun row ->
      match row with
      | head :: _ ->
          if list_mem head slots then (
            let duty = match row with _ :: _ :: d :: _ -> d | _ -> "none" in
            if duty <> "none" then attestation := head :: !attestation)
          else if not (list_mem head !class_ids) then
            class_ids := !class_ids @ [ head ]
      | [] -> ())
    (table_rows
       (text_between grammar "## 9. The enforcement mapping" "## 10. ")
       "");
  {
    slots;
    decisions;
    axes;
    checks;
    family_sets = families;
    mandatory = mandatory_sets grammar slots;
    class_ids = !class_ids;
    attestation = List.sort compare !attestation;
  }

let parse_jdn s =
  let n = String.length s in
  let i = ref 0 in
  let delim c =
    is_space c || c = ',' || c = '{' || c = '}' || c = '[' || c = ']' || c = '('
    || c = ')' || c = '"'
  in
  let skip_ws () =
    while
      !i < n
      && match s.[!i] with ' ' | '\t' | '\n' | '\r' | ',' -> true | _ -> false
    do
      incr i
    done
  in
  let rec parse_value () =
    skip_ws ();
    if !i >= n then raise Exit;
    match s.[!i] with
    | '{' ->
        incr i;
        parse_map '}'
    | '@' -> (
        incr i;
        skip_ws ();
        if !i >= n then raise Exit
        else
          match s.[!i] with
          | '[' ->
              incr i;
              parse_list ']'
          | '(' ->
              incr i;
              parse_list ')'
          | '{' ->
              incr i;
              parse_map '}'
          | '"' -> parse_string ()
          | _ -> raise Exit)
    | '[' ->
        incr i;
        parse_list ']'
    | '(' ->
        incr i;
        parse_list ')'
    | '"' -> parse_string ()
    | ':' -> parse_keyword ()
    | _ -> parse_atom ()
  and parse_map close =
    let acc = ref [] in
    skip_ws ();
    while !i < n && s.[!i] <> close do
      let k = parse_key () in
      let v = parse_value () in
      acc := (k, v) :: !acc;
      skip_ws ()
    done;
    if !i >= n then raise Exit;
    incr i;
    JMap (List.rev !acc)
  and parse_list close =
    let acc = ref [] in
    skip_ws ();
    while !i < n && s.[!i] <> close do
      acc := parse_value () :: !acc;
      skip_ws ()
    done;
    if !i >= n then raise Exit;
    incr i;
    JList (List.rev !acc)
  and parse_key () =
    skip_ws ();
    if !i >= n then raise Exit;
    if s.[!i] = ':' then
      match parse_keyword () with JKey k -> k | _ -> raise Exit
    else if s.[!i] = '"' then
      match parse_string () with JStr k -> k | _ -> raise Exit
    else raise Exit
  and parse_keyword () =
    incr i;
    let start = !i in
    while !i < n && not (delim s.[!i]) do
      incr i
    done;
    if !i = start then raise Exit;
    JKey (String.sub s start (!i - start))
  and parse_string () =
    incr i;
    let b = Buffer.create 16 in
    let rec loop () =
      if !i >= n then raise Exit;
      match s.[!i] with
      | '"' ->
          incr i;
          JStr (Buffer.contents b)
      | '\\' ->
          incr i;
          if !i >= n then raise Exit;
          let c = s.[!i] in
          Buffer.add_char b
            (match c with
            | 'n' -> '\n'
            | 't' -> '\t'
            | 'r' -> '\r'
            | '"' -> '"'
            | '\\' -> '\\'
            | c -> c);
          incr i;
          loop ()
      | c ->
          Buffer.add_char b c;
          incr i;
          loop ()
    in
    loop ()
  and parse_atom () =
    let start = !i in
    while !i < n && not (delim s.[!i]) do
      incr i
    done;
    if !i = start then raise Exit;
    let tok = String.sub s start (!i - start) in
    match tok with
    | "true" -> JBool true
    | "false" -> JBool false
    | "nil" -> JNull
    | _ -> ( try JInt (int_of_string tok) with _ -> JStr tok)
  in
  try
    let v = parse_value () in
    skip_ws ();
    if !i < n then None else Some v
  with _ -> None

let jfield j name =
  match j with JMap kvs -> List.assoc_opt name kvs | _ -> None

let jstring = function JStr s -> Some s | JKey s -> Some s | _ -> None
let jint = function JInt n -> Some n | _ -> None
let jlist = function JList xs -> Some xs | _ -> None

let cell_table path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  match parse_jdn s with
  | Some (JMap _ as j) -> j
  | Some _ -> failwith ("the cell table at " ^ path ^ " is not a struct")
  | None -> failwith ("the cell table at " ^ path ^ " is not a struct")

let verify_grammar pin grammar_bytes =
  match pin with
  | Some p -> p.pin_blob = Digest.git_blob_hash grammar_bytes
  | None -> false

let lines_of text =
  let out = ref [] in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      out := { lno = !n; ltext = raw } :: !out)
    (split_on "\n" text);
  List.rev !out

let section_number value =
  match find_sub "section " value with
  | None -> None
  | Some at ->
      let rest = slice value (at + 8) (String.length value) in
      let n = String.length rest in
      let i = ref 0 in
      while !i < n && is_digit rest.[!i] do
        incr i
      done;
      if !i = 0 then None else Some (int_of_string (String.sub rest 0 !i))

let section_range text n =
  let head = "## " ^ string_of_int n ^ "." in
  let lines = lines_of text in
  let start = ref None in
  let stop = ref None in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if !start = None && has_prefix head t then start := Some l.lno
      else if !start <> None && !stop = None && has_prefix "## " t then
        stop := Some (l.lno - 1))
    lines;
  match !start with
  | None -> None
  | Some s ->
      Some (s, match !stop with Some x -> x | None -> List.length lines)

let heading_section_number text needle =
  let found = ref None in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if !found = None && has_prefix "## " t then
        let body = slice t 3 (String.length t) in
        match find_sub ". " body with
        | Some dot ->
            let num = slice body 0 dot in
            let title =
              ascii_lower (slice body (dot + 2) (String.length body))
            in
            if
              (try
                 ignore (int_of_string num);
                 true
               with _ -> false)
              && Option.is_some (find_sub needle title)
            then found := Some (int_of_string num)
        | None -> ())
    (lines_of text);
  !found

let section_text text n =
  match section_range text n with
  | None -> ""
  | Some (start, stop) ->
      let keep =
        List.filter (fun l -> l.lno >= start && l.lno <= stop) (lines_of text)
      in
      String.concat "\n" (List.map (fun l -> l.ltext) keep)

let glossary_range text =
  let decl = declaration text "term registry" in
  let n = match decl with Some d -> section_number d | None -> None in
  let found =
    match n with
    | Some _ -> n
    | None -> (
        match heading_section_number text "term" with
        | Some _ as x -> x
        | None -> heading_section_number text "glossary")
  in
  match found with Some f -> section_range text f | None -> None

let glossary_term_entries text =
  let rng = glossary_range text in
  let lines = lines_of text in
  let out = ref [] in
  (match rng with
  | None -> ()
  | Some (start, stop) ->
      let arr = Array.of_list lines in
      let total = Array.length arr in
      let i = ref 0 in
      while !i < total do
        let l = arr.(!i) in
        let n = l.lno in
        let t = trim l.ltext in
        let consume = ref 1 in
        if n >= start && n <= stop && has_prefix "- " t then (
          let parts = ref [ slice t 2 (String.length t) ] in
          let j = ref (!i + 1) in
          let go = ref true in
          while !go && !j < total do
            let nt = trim arr.(!j).ltext in
            let nn = arr.(!j).lno in
            if
              nn <= stop && nt <> ""
              && (not (has_prefix "- " nt))
              && (not (has_prefix "#" nt))
              && not (has_prefix "|" nt)
            then (
              parts := !parts @ [ nt ];
              incr j)
            else go := false
          done;
          let body = String.concat " " !parts in
          (match find_sub ": " body with
          | Some colon ->
              let term = trim (slice body 0 colon) in
              let definition =
                trim (slice body (colon + 2) (String.length body))
              in
              if
                term <> ""
                && String.length term < 60
                && (not (Option.is_some (find_sub "," term)))
                && not (has_prefix "`" term)
              then
                out :=
                  { te_term = term; te_definition = definition; te_line = n }
                  :: !out
          | None -> ());
          consume := !j - !i);
        i := !i + !consume
      done);
  List.rev !out

let supersession_status text =
  let decl = declaration text "supersession list" in
  let entries = glossary_term_entries text in
  let entry =
    List.find_opt
      (fun e -> ascii_lower (trim e.te_term) = "supersession list")
      entries
  in
  let pairs = ref [] in
  let parsed = ref false in
  (match entry with
  | None -> ()
  | Some e -> (
      let d = e.te_definition in
      match (find_sub "names " d, find_sub ", superseded by " d) with
      | Some a, Some b when b > a ->
          let froms = List.map trim (split_on ", " (slice d (a + 6) b)) in
          let tos =
            List.map
              (fun x ->
                let x = trim x in
                if has_suffix "." x then slice x 0 (String.length x - 1) else x)
              (split_on ", " (slice d (b + 16) (String.length d)))
          in
          if tos <> [] then (
            let froms_arr = Array.of_list froms in
            let tos_arr = Array.of_list tos in
            Array.iteri
              (fun i from ->
                let to_ =
                  if i < Array.length tos_arr then tos_arr.(i) else tos_arr.(0)
                in
                if from <> "" then pairs := !pairs @ [ (from, to_) ])
              froms_arr;
            parsed := !pairs <> [])
      | _ -> ()));
  {
    sup_pairs = !pairs;
    sup_declared = Option.is_some decl || Option.is_some entry;
    sup_entry = Option.is_some entry;
    sup_parsed = !parsed;
  }

let collapse_spaces s =
  let rec loop s =
    let next = replace_all "  " " " s in
    if next = s then s else loop next
  in
  loop s

let word_before s pos =
  let i = ref pos in
  while !i > 0 && is_alpha s.[!i - 1] do
    decr i
  done;
  String.sub s !i (pos - !i)

let word_after s pos =
  let n = String.length s in
  let i = ref pos in
  while !i < n && is_alpha s.[!i] do
    incr i
  done;
  String.sub s pos (!i - pos)

let admitted_variants grammar =
  let flat = collapse_spaces (replace_all "\n" " " (section_text grammar 3)) in
  let out = ref [] in
  (match find_sub " is the canonical noun. The verb " flat with
  | Some at ->
      let canonical = word_before flat at in
      let vstart = at + String.length " is the canonical noun. The verb " in
      let variant = word_after flat vstart in
      if canonical <> "" && variant <> "" then
        out := { var_canonical = canonical; var_variant = variant } :: !out
  | None -> ());
  (match find_sub " is the canonical form for the " flat with
  | Some at -> (
      let canonical = word_before flat at in
      let concept_start =
        at + String.length " is the canonical form for the "
      in
      let concept_end =
        match find_sub " concept. " flat with
        | Some p -> p
        | None -> concept_start
      in
      if concept_end > concept_start then
        let after = concept_end + String.length " concept. " in
        match find_sub " is admitted for that concept only" flat with
        | Some at2 when at2 >= after ->
            let variant = word_before flat at2 in
            if canonical <> "" && variant <> "" then
              out :=
                { var_canonical = canonical; var_variant = variant } :: !out
        | _ -> ())
  | None -> ());
  List.rev !out

let count_bindings text =
  let out = ref [] in
  let in_table = ref false in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if (not !in_table) && has_prefix "| count |" (ascii_lower t) then
        in_table := true
      else if !in_table && has_prefix "|" t then (
        if not (Option.is_some (find_sub "---" t)) then
          let cells = row_cells t in
          let get i =
            match List.nth_opt cells i with Some x -> x | None -> ""
          in
          out :=
            {
              cb_count = get 0;
              cb_value = get 1;
              cb_artefact = get 2;
              cb_line = l.lno;
            }
            :: !out)
      else if !in_table then in_table := false)
    (lines_of text);
  List.rev !out

let prose_bindings text =
  let out = ref [] in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if has_prefix "|" t then
        let cells = row_cells t in
        let value =
          match List.nth_opt cells 1 with Some x -> x | None -> ""
        in
        if
          has_prefix "binding:" (ascii_lower (trim value))
          && Option.is_some (find_sub " binds to " value)
        then
          List.iter
            (fun s ->
              match find_sub " binds to " s with
              | None -> ()
              | Some at ->
                  let from0 = trim (slice s 0 at) in
                  let from =
                    if has_prefix "the " (ascii_lower from0) then
                      trim (slice from0 4 (String.length from0))
                    else from0
                  in
                  let to_ = trim (slice s (at + 10) (String.length s)) in
                  if
                    Option.is_some (find_sub "count" (ascii_lower from))
                    && to_ <> ""
                  then
                    out :=
                      { pb_count = from; pb_artefact = to_; pb_line = l.lno }
                      :: !out)
            (split_on ". " value))
    (lines_of text);
  List.rev !out

let criterion_id t =
  let s = trim t in
  if has_prefix "AC" s then (
    let n = String.length s in
    let i = ref 2 in
    while !i < n && is_digit s.[!i] do
      incr i
    done;
    if !i > 2 && !i < n && s.[!i] = '.' then
      Some
        {
          ci_id = slice s 0 !i;
          ci_text = trim (slice s (!i + 1) (String.length s));
        }
    else None)
  else None

let criteria text =
  let out = ref [] in
  let cur = ref None in
  List.iter
    (fun l ->
      let t = l.ltext in
      let trimmed = trim t in
      match criterion_id t with
      | Some id ->
          (match !cur with Some c -> out := c :: !out | None -> ());
          cur :=
            Some { cr_id = id.ci_id; cr_line = l.lno; cr_text = id.ci_text }
      | None -> (
          if
            !cur = None || trimmed = "" || has_prefix "#" trimmed
            || has_prefix "|" trimmed
          then
            match !cur with
            | Some c ->
                out := c :: !out;
                cur := None
            | None -> ()
          else
            match !cur with
            | Some c ->
                cur := Some { c with cr_text = c.cr_text ^ " " ^ trimmed }
            | None -> ()))
    (lines_of text);
  (match !cur with Some c -> out := c :: !out | None -> ());
  List.rev !out

let table_of text first_cell =
  let out = ref [] in
  let in_table = ref false in
  let needle = "| " ^ first_cell ^ " |" in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if (not !in_table) && has_prefix needle (ascii_lower t) then
        in_table := true
      else if !in_table && has_prefix "|" t then (
        if not (Option.is_some (find_sub "---" t)) then
          out := { tr_cells = row_cells t; tr_line = l.lno } :: !out)
      else if !in_table then in_table := false)
    (lines_of text);
  List.rev !out

let stopwords =
  [
    "the";
    "and";
    "for";
    "with";
    "from";
    "that";
    "this";
    "these";
    "those";
    "into";
    "over";
    "under";
    "each";
    "every";
    "which";
    "when";
    "where";
    "what";
    "whose";
    "their";
    "there";
    "then";
    "than";
    "have";
    "has";
    "are";
    "was";
    "were";
    "will";
    "would";
    "could";
    "should";
    "must";
    "not";
    "but";
    "its";
    "per";
    "via";
    "any";
    "all";
    "one";
    "two";
    "three";
    "four";
    "five";
    "six";
    "does";
    "own";
  ]

let words_of s =
  let lower = ascii_lower s in
  let b = Buffer.create (String.length lower) in
  String.iter
    (fun c ->
      if (c >= 'a' && c <= 'z') || is_digit c then Buffer.add_char b c
      else Buffer.add_char b ' ')
    lower;
  let flat = Buffer.contents b in
  List.filter
    (fun w -> String.length w >= 4 && not (list_mem w stopwords))
    (split_on " " flat)

let surfaces text =
  let set = Hashtbl.create 64 in
  let add w = Hashtbl.replace set w () in
  List.iter
    (fun l ->
      let trimmed = trim l.ltext in
      if has_prefix "#" trimmed then List.iter add (words_of trimmed))
    (lines_of text);
  List.iter
    (fun row -> List.iter (fun c -> List.iter add (words_of c)) row.tr_cells)
    (table_of text "declaration");
  List.iter
    (fun e -> List.iter add (words_of e.te_term))
    (glossary_term_entries text);
  List.iter
    (fun row -> List.iter (fun c -> List.iter add (words_of c)) row.tr_cells)
    (table_of text "cell");
  List.iter
    (fun row -> List.iter (fun c -> List.iter add (words_of c)) row.tr_cells)
    (table_of text "pin");
  List.sort compare (Hashtbl.fold (fun k () acc -> k :: acc) set [])

let numbered_headings text =
  let out = ref [] in
  List.iter
    (fun l ->
      let s = l.ltext in
      let n = String.length s in
      let h = ref 0 in
      while !h < n && s.[!h] = '#' do
        incr h
      done;
      if !h > 0 && !h < n && s.[!h] = ' ' then
        let i = ref (!h + 1) in
        let start = !i in
        if !i < n && is_digit s.[!i] then (
          while !i < n && is_digit s.[!i] do
            incr i
          done;
          let continue = ref true in
          while !continue && !i < n && s.[!i] = '.' do
            if !i + 1 < n && is_digit s.[!i + 1] then (
              incr i;
              while !i < n && is_digit s.[!i] do
                incr i
              done)
            else continue := false
          done;
          let num = slice s start !i in
          if !i < n && (s.[!i] = ' ' || s.[!i] = '.') then
            out := { h_level = !h; h_number = num; h_line = l.lno } :: !out))
    (lines_of text);
  List.rev !out

let declaration_rows text =
  let out = ref [] in
  let in_table = ref false in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if (not !in_table) && has_prefix "| declaration |" (ascii_lower t) then
        in_table := true
      else if !in_table && has_prefix "|" t then (
        if not (Option.is_some (find_sub "---" t)) then
          let cells = row_cells t in
          let get i =
            match List.nth_opt cells i with Some x -> x | None -> ""
          in
          out := { dr_key = get 0; dr_value = get 1; dr_line = l.lno } :: !out)
      else if !in_table then in_table := false)
    (lines_of text);
  List.rev !out

let register_entries text prefix =
  let lines = lines_of text in
  let start = ref None in
  let level = ref 0 in
  List.iter
    (fun l ->
      let t = trim l.ltext in
      if
        !start = None && has_prefix "#" t
        && Option.is_some (find_sub "slot register" (ascii_lower t))
      then (
        start := Some l.lno;
        level := match split_on " " t with h :: _ -> String.length h | [] -> 0))
    lines;
  let out = ref [] in
  (match !start with
  | None -> ()
  | Some start_line ->
      let stop = ref None in
      List.iter
        (fun l ->
          if !stop = None && l.lno > start_line then
            let t = trim l.ltext in
            let depth =
              match split_on " " t with h :: _ -> String.length h | [] -> 0
            in
            if has_prefix "#" t && depth <= !level then stop := Some l.lno
            else if
              has_prefix "- " t
              && has_prefix prefix (slice t 2 (String.length t))
            then
              match find_sub ":" t with
              | Some colon ->
                  out :=
                    {
                      re_id = trim (slice t 2 colon);
                      re_definition =
                        trim (slice t (colon + 1) (String.length t));
                      re_line = l.lno;
                    }
                    :: !out
              | None -> ())
        lines);
  List.rev !out

let document_config text grammar =
  let sup = supersession_status text in
  let reg = registry grammar in
  let prefix = match reg.slots with s :: _ -> slot_prefix s | [] -> "" in
  {
    dc_terms = glossary_term_entries text;
    dc_pairs = sup.sup_pairs;
    dc_supersession = sup;
    dc_variants = admitted_variants grammar;
    dc_glossary = glossary_range text;
    dc_counts = count_bindings text;
    dc_prose_bindings = prose_bindings text;
    dc_criteria = criteria text;
    dc_surfaces = surfaces text;
    dc_headings = numbered_headings text;
    dc_grammar_headings =
      List.map (fun h -> h.h_number) (numbered_headings grammar);
    dc_declarations = declaration_rows text;
    dc_register = register_entries text prefix;
    dc_grammar_ids = reg.slots;
  }
