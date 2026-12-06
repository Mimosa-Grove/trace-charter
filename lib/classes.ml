(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* classes - C1 the term registry, C2 the ruling sweep, C3 the claim binding,
   C4 the citation resolution and C6 the criterion shape.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: each class reads the declared tables as data, so none copies a term
   list, a ruling or a criterion into the code. *)

open Kinds

type c1_result = {
  c1_findings : Report.finding list;
  c1_fault_count : int;
  c1_terms : Config.term_entry list;
}

type c2_result = {
  c2_findings : Report.finding list;
  c2_fault_count : int;
  c2_pairs : (string * string) list;
  c2_refusal : refusal option;
}

type c3_result = { c3_findings : Report.finding list; c3_fault_count : int }
type c6_result = { c6_findings : Report.finding list; c6_fault_count : int }
type c4_result = { c4_findings : Report.finding list; c4_fault_count : int }
type section_ref = { sr_number : string; sr_line : int; sr_grammar : bool }
type cited = { ci_id : string; ci_line : int }
type token = { tk_path : string }

let finding kind slot subkind source line message =
  { Report.kind; slot; subkind; source; line; message }

let normalise s =
  Config.trim (Config.replace_all "  " " " (Config.ascii_lower s))

let c1 source config =
  let entries = config.Config.dc_terms in
  let findings = ref [] in
  let seen = ref [] in
  List.iter
    (fun (e : Config.term_entry) ->
      let key = normalise e.Config.te_term in
      if Config.list_mem key !seen then
        findings :=
          finding Term e.Config.te_term "duplicate-definition" source
            e.Config.te_line
            ("a second definition of one concept: " ^ e.Config.te_term)
          :: !findings
      else seen := !seen @ [ key ])
    entries;
  List.iter
    (fun (v : Config.variant) ->
      let variant = normalise v.Config.var_variant in
      let canonical = normalise v.Config.var_canonical in
      List.iter
        (fun (e : Config.term_entry) ->
          if
            variant = normalise e.Config.te_term
            && Option.is_none
                 (Config.find_sub canonical (normalise e.Config.te_definition))
          then
            findings :=
              finding Term e.Config.te_term "variant-second-meaning" source
                e.Config.te_line
                ("a listed variant that carries a second grammar meaning: "
               ^ e.Config.te_term ^ ", canonical " ^ v.Config.var_canonical)
              :: !findings)
        entries)
    config.Config.dc_variants;
  let findings = List.rev !findings in
  {
    c1_findings = findings;
    c1_fault_count = List.length findings;
    c1_terms = entries;
  }

let word_byte c =
  (c >= 'A' && c <= 'Z')
  || (c >= 'a' && c <= 'z')
  || (c >= '0' && c <= '9')
  || c = '-'

let whole_token_find needle hay =
  let out = ref None in
  let start = ref 0 in
  while
    Option.is_none !out && !start <= String.length hay - String.length needle
  do
    match Config.find_sub ~from:!start needle hay with
    | None -> start := String.length hay + 1
    | Some pos ->
        let before = if pos = 0 then ' ' else hay.[pos - 1] in
        let after =
          if pos + String.length needle >= String.length hay then ' '
          else hay.[pos + String.length needle]
        in
        if (not (word_byte before)) && not (word_byte after) then
          out := Some pos
        else start := pos + 1
  done;
  !out

let body_lines text glossary =
  let out = ref [] in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      let in_glossary =
        match glossary with
        | None -> false
        | Some (start, stop) -> !n >= start && !n <= stop
      in
      if not in_glossary then out := (!n, raw) :: !out)
    (Config.split_on "\n" text);
  List.rev !out

let c2 source text config =
  let findings = ref [] in
  List.iter
    (fun (lno, raw) ->
      let low = Config.ascii_lower raw in
      List.iter
        (fun (from_, to_) ->
          if Option.is_some (whole_token_find (Config.ascii_lower from_) low)
          then
            findings :=
              finding Ruling from_ "superseded-form" source lno
                ("a superseded term named by the declared supersession list: "
               ^ from_ ^ " superseded by " ^ to_)
              :: !findings)
        config.Config.dc_pairs)
    (body_lines text config.Config.dc_glossary);
  let sup = config.Config.dc_supersession in
  let refusal =
    if sup.Config.sup_declared && not sup.Config.sup_parsed then
      Some
        (refusal ~kind:Construct ~stage:Construct_stage ~path:source
           ~reason:"the declared supersession list yields no pair")
    else None
  in
  let findings = List.rev !findings in
  {
    c2_findings = findings;
    c2_fault_count = List.length findings;
    c2_pairs = config.Config.dc_pairs;
    c2_refusal = refusal;
  }

let number_word_set =
  [
    "zero";
    "one";
    "two";
    "three";
    "four";
    "five";
    "six";
    "seven";
    "eight";
    "nine";
    "ten";
    "eleven";
    "twelve";
    "thirteen";
    "fourteen";
    "fifteen";
    "sixteen";
    "seventeen";
    "eighteen";
    "nineteen";
    "twenty";
    "thirty";
    "forty";
    "fifty";
    "sixty";
    "seventy";
    "eighty";
    "ninety";
    "hundred";
    "thousand";
  ]

let is_word_char c =
  (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')

let word_tokens s =
  let b = Buffer.create (String.length s) in
  String.iter
    (fun c -> Buffer.add_char b (if is_word_char c then c else ' '))
    (Config.ascii_lower s);
  List.filter (fun t -> t <> "") (Config.split_on " " (Buffer.contents b))

let quantity s =
  String.exists (fun c -> c >= '0' && c <= '9') s
  || List.exists (fun t -> Config.list_mem t number_word_set) (word_tokens s)

let section_ref s =
  let low = Config.ascii_lower s in
  match Config.find_sub "section " low with
  | None -> false
  | Some at ->
      let i = ref (at + 8) in
      let hit = ref false in
      while !i < String.length low && low.[!i] >= '0' && low.[!i] <= '9' do
        hit := true;
        incr i
      done;
      !hit

let prose_lines text =
  let out = ref [] in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      if not (Config.has_prefix "|" (Config.trim raw)) then
        out := (!n, raw) :: !out)
    (Config.split_on "\n" text);
  List.rev !out

let c3 source text config =
  let findings = ref [] in
  let seen = ref [] in
  List.iter
    (fun (row : Config.count_binding) ->
      let name = row.Config.cb_count in
      if row.Config.cb_artefact = "" then
        findings :=
          finding Claim name "no-binding" source row.Config.cb_line
            ("a count with no binding: " ^ name)
          :: !findings
      else
        let k = normalise name in
        if Config.list_mem k !seen then
          findings :=
            finding Claim name "second-copy" source row.Config.cb_line
              ("a second copy of a count: " ^ name)
            :: !findings
        else seen := !seen @ [ k ])
    config.Config.dc_counts;
  List.iter
    (fun (b : Config.prose_binding) ->
      let key = normalise b.Config.pb_count in
      let artefact = normalise b.Config.pb_artefact in
      List.iter
        (fun (lno, raw) ->
          if
            key <> ""
            && Option.is_some (Config.find_sub key (normalise raw))
            && quantity raw
            && Option.is_none (Config.find_sub artefact (normalise raw))
          then
            findings :=
              finding Claim b.Config.pb_count "no-binding" source lno
                ("a count with no binding: " ^ b.Config.pb_count)
              :: !findings)
        (prose_lines text))
    config.Config.dc_prose_bindings;
  let findings = List.rev !findings in
  { c3_findings = findings; c3_fault_count = List.length findings }

let uncontrolled_words = [ "third-party"; "upstream"; "external"; "vendor" ]

let predicate_words =
  [
    "identical";
    "same";
    "equals";
    "exactly";
    "exits";
    "pass";
    "passes";
    "fail";
    "fails";
    "refuse";
    "refuses";
    "writes";
    "changes";
    "keeps";
    "round-trips";
    "matches";
    "mirrors";
    "replays";
    "reports";
    "produces";
    "returns";
    "byte-identical";
  ]

let is_space_char c = c = ' ' || c = '\t' || c = '\n' || c = '\r'

let remove_section_refs s =
  let b = Buffer.create (String.length s) in
  let i = ref 0 in
  let n = String.length s in
  let go = ref true in
  while !go do
    match Config.find_sub ~from:!i "section " s with
    | None ->
        Buffer.add_string b (String.sub s !i (n - !i));
        go := false
    | Some at ->
        let ws = ref at in
        while !ws > !i && is_space_char s.[!ws - 1] do
          decr ws
        done;
        Buffer.add_string b (String.sub s !i (!ws - !i));
        let j = ref (at + 8) in
        while !j < n && s.[!j] >= '0' && s.[!j] <= '9' do
          incr j
        done;
        let dots = ref true in
        while !dots && !j < n && s.[!j] = '.' && !j + 1 < n do
          if s.[!j + 1] >= '0' && s.[!j + 1] <= '9' then (
            incr j;
            while !j < n && s.[!j] >= '0' && s.[!j] <= '9' do
              incr j
            done)
          else dots := false
        done;
        i := !j
  done;
  Buffer.contents b

let has_predicate s =
  let t = remove_section_refs (Config.ascii_lower s) in
  quantity t
  || List.exists (fun w -> Config.list_mem w predicate_words) (word_tokens s)

let uncontrolled s =
  Option.is_some (Config.find_sub "://" s)
  || List.exists (fun w -> Config.list_mem w uncontrolled_words) (word_tokens s)

let c6 source _text config =
  let findings = ref [] in
  let surface = config.Config.dc_surfaces in
  List.iter
    (fun (c : Config.criterion) ->
      let t = c.Config.cr_text in
      let id = c.Config.cr_id in
      let named =
        section_ref t
        || List.exists (fun w -> Config.list_mem w surface) (word_tokens t)
      in
      if not named then
        findings :=
          finding Criterion id "no-artefact" source c.Config.cr_line
            ("a criterion with no artefact: " ^ id)
          :: !findings
      else if not (has_predicate t) then
        findings :=
          finding Criterion id "no-predicate" source c.Config.cr_line
            ("a criterion with no backend and pass condition: " ^ id)
          :: !findings
      else if uncontrolled t then
        findings :=
          finding Criterion id "uncontrolled-artefact" source c.Config.cr_line
            ("a criterion bound to an artefact the project does not control: "
           ^ id)
          :: !findings)
    config.Config.dc_criteria;
  let findings = List.rev !findings in
  { c6_findings = findings; c6_fault_count = List.length findings }

let digits_run s i =
  let j = ref i in
  while !j < String.length s && s.[!j] >= '0' && s.[!j] <= '9' do
    incr j
  done;
  !j

let number_run s i =
  let j = ref (digits_run s i) in
  let go = ref true in
  while
    !go && !j < String.length s && s.[!j] = '.' && !j + 1 < String.length s
  do
    if s.[!j + 1] >= '0' && s.[!j + 1] <= '9' then j := digits_run s (!j + 1)
    else go := false
  done;
  Config.slice s i !j

let section_refs text =
  let out = ref [] in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      let low = Config.ascii_lower raw in
      let start = ref 0 in
      let len = String.length low in
      while !start <= len - 8 do
        match Config.find_sub ~from:!start "section " low with
        | None -> start := len
        | Some at ->
            let num = number_run low (at + 8) in
            (if num <> "" then
               let before = Config.slice low 0 at in
               let cut =
                 max
                   (match Config.find_sub "(" before with
                   | Some x -> x
                   | None -> 0)
                   (max
                      (match Config.find_sub ". " before with
                      | Some x -> x
                      | None -> 0)
                      (match Config.find_sub "; " before with
                      | Some x -> x
                      | None -> 0))
               in
               let scope = Config.slice before cut (String.length before) in
               out :=
                 {
                   sr_number = num;
                   sr_line = !n;
                   sr_grammar = Option.is_some (Config.find_sub "grammar" scope);
                 }
                 :: !out);
            start := at + 8
      done)
    (Config.split_on "\n" text);
  List.rev !out

let cited_ids prefix text =
  let out = ref [] in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      let start = ref 0 in
      let plen = String.length prefix in
      while !start <= String.length raw - plen do
        match Config.find_sub ~from:!start prefix raw with
        | None -> start := String.length raw
        | Some at ->
            let num_end = digits_run raw (at + plen) in
            if num_end = at + plen then start := at + 1
            else
              let j = ref num_end in
              while
                !j < String.length raw && raw.[!j] >= 'a' && raw.[!j] <= 'z'
              do
                incr j
              done;
              out := { ci_id = Config.slice raw at !j; ci_line = !n } :: !out;
              start := !j
      done)
    (Config.split_on "\n" text);
  List.rev !out

let family_id id =
  let i = ref (String.length id) in
  while !i > 0 && id.[!i - 1] >= 'a' && id.[!i - 1] <= 'z' do
    decr i
  done;
  Config.slice id 0 !i

let all_digits s = s <> "" && String.for_all (fun c -> c >= '0' && c <= '9') s

let trim_set s cutset =
  let n = String.length s in
  let a = ref 0 in
  while !a < n && String.contains cutset s.[!a] do
    incr a
  done;
  let b = ref n in
  while !b > !a && String.contains cutset s.[!b - 1] do
    decr b
  done;
  Config.slice s !a !b

let citation_tokens line =
  let clean_line = Config.replace_all "`" "" line in
  let out = ref [] in
  List.iter
    (fun tok ->
      let clean = trim_set tok "();:,.[]\"'" in
      match Config.find_sub ":" clean with
      | Some colon
        when colon > 3
             && all_digits
                  (Config.slice clean (colon + 1) (String.length clean)) ->
          let path = Config.slice clean 0 colon in
          if Option.is_some (Config.find_sub "/" path) && String.length path > 3
          then out := { tk_path = path } :: !out
      | _ -> ())
    (Config.split_on " " clean_line);
  List.rev !out

let declared_names config =
  let out = ref [] in
  List.iter
    (fun (d : Config.decl_row) ->
      let value = d.Config.dr_value in
      let start = ref 0 in
      while !start <= String.length value - 2 do
        match Config.find_sub ~from:!start "`" value with
        | None -> start := String.length value
        | Some open_ -> (
            match Config.find_sub ~from:(open_ + 1) "`" value with
            | None -> start := String.length value
            | Some close ->
                out := Config.slice value (open_ + 1) close :: !out;
                start := close + 1)
      done)
    config.Config.dc_declarations;
  !out

let c4 source text config =
  let findings = ref [] in
  let headings = config.Config.dc_headings in
  let numbers =
    List.map (fun (h : Config.heading) -> h.Config.h_number) headings
  in
  let seen_heading = ref [] in
  List.iter
    (fun (h : Config.heading) ->
      let num = h.Config.h_number in
      if Config.list_mem num !seen_heading then
        findings :=
          finding Reference ("section " ^ num) "duplicate-anchor" source
            h.Config.h_line
            ("a duplicate anchor: section " ^ num)
          :: !findings
      else seen_heading := !seen_heading @ [ num ])
    headings;
  let grammar_numbers = config.Config.dc_grammar_headings in
  List.iter
    (fun (r : section_ref) ->
      if
        (not (Config.list_mem r.sr_number numbers))
        && not (r.sr_grammar && Config.list_mem r.sr_number grammar_numbers)
      then
        findings :=
          finding Reference ("section " ^ r.sr_number) "unresolved-citation"
            source r.sr_line
            ("an unresolved citation: section " ^ r.sr_number)
          :: !findings)
    (section_refs text);
  let register = config.Config.dc_register in
  let entered = ref [] in
  List.iter
    (fun (e : Config.register_entry) ->
      let id = e.Config.re_id in
      if Config.list_mem id !entered then
        findings :=
          finding Reference id "duplicate-anchor" source e.Config.re_line
            ("a duplicate anchor: " ^ id)
          :: !findings
      else entered := !entered @ [ id ];
      if e.Config.re_definition = "" then
        findings :=
          finding Reference id "undefined-register-entry" source
            e.Config.re_line
            ("a register entry with no definition: " ^ id)
          :: !findings)
    register;
  let ids = config.Config.dc_grammar_ids in
  let prefix = match ids with s :: _ -> Config.slot_prefix s | [] -> "" in
  let cited = if prefix = "" then [] else cited_ids prefix text in
  List.iter
    (fun (c : cited) ->
      if
        (not (Config.list_mem c.ci_id ids))
        && (not (Config.list_mem c.ci_id !entered))
        && not (Config.list_mem (family_id c.ci_id) !entered)
      then
        findings :=
          finding Reference c.ci_id "unresolved-citation" source c.ci_line
            ("an unresolved citation: " ^ c.ci_id)
          :: !findings)
    cited;
  if register <> [] then
    List.iter
      (fun (c : cited) ->
        if
          (not (Config.list_mem c.ci_id !entered))
          && not (Config.list_mem (family_id c.ci_id) !entered)
        then
          findings :=
            finding Reference c.ci_id "undefined-register-entry" source
              c.ci_line
              ("a register entry with no definition: " ^ c.ci_id)
            :: !findings)
      cited;
  List.iter
    (fun (d : Config.decl_row) ->
      let key = d.Config.dr_key in
      let low_key = Config.ascii_lower key in
      if
        Option.is_none (Config.find_sub "class" low_key)
        && low_key <> "top section"
      then
        let value = d.Config.dr_value in
        let has_section =
          List.exists
            (fun (r : section_ref) -> Config.list_mem r.sr_number numbers)
            (section_refs value)
        in
        let has_tick = Option.is_some (Config.find_sub "`" value) in
        let has_id =
          prefix <> ""
          && List.exists
               (fun (c : cited) -> Config.list_mem c.ci_id ids)
               (cited_ids prefix value)
        in
        if not (has_section || has_tick || has_id) then
          findings :=
            finding Reference key "dangling-artefact" source d.Config.dr_line
              ("a dangling artefact: " ^ key)
            :: !findings)
    config.Config.dc_declarations;
  let declared = declared_names config in
  let n = ref 0 in
  List.iter
    (fun raw ->
      incr n;
      List.iter
        (fun (tok : token) ->
          if not (Config.list_mem tok.tk_path declared) then
            findings :=
              finding Reference tok.tk_path "dangling-artefact" source !n
                ("a dangling artefact: " ^ tok.tk_path)
              :: !findings)
        (citation_tokens raw))
    (Config.split_on "\n" text);
  let findings = List.rev !findings in
  { c4_findings = findings; c4_fault_count = List.length findings }

let classes source text config =
  let a = c1 source config in
  let b = c2 source text config in
  a.c1_findings @ b.c2_findings
