(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lock - the record form, the four states and the four verbs.
   Licence: AGPL-3.0-or-later. README pointer: the review lock section.
   Why: the fill and revision hashes decide the record's states, and the four
   verbs are one walk over the fill rows, so this module owns every record
   decision. *)

type entry = {
  en_slot : string;
  en_fill : string;
  en_status : string;
  en_reviewer : string;
  en_revision : string;
}

type row_state = Absent | Recorded | Reviewed | Stale

type trace_step = {
  ts_slot : string;
  ts_fill : string option;
  ts_current : string option;
  ts_revision : string;
  ts_status : string;
  ts_token : bool;
  ts_verb : string;
  ts_verdict : string;
  ts_exit : int;
}

type check_result = {
  ck_findings : Report.finding list;
  ck_steps : trace_step list;
  ck_verdict : string;
  ck_exit : int;
}

type record_result = {
  rc_entries : entry list;
  rc_witnesses : Report.witness list;
  rc_steps : trace_step list;
  rc_verdict : string;
  rc_exit : int;
  rc_record_text : string;
}

type review_result = {
  rv_entries : entry list;
  rv_steps : trace_step list;
  rv_verdict : string;
  rv_exit : int;
  rv_record_text : string;
}

type frozen_result = {
  fz_refusal : Kinds.refusal option;
  fz_steps : trace_step list;
  fz_verdict : string;
  fz_exit : int;
}

let record_fields = [ "slot"; "fill"; "status"; "reviewer"; "revision" ]
let row_states = [ Absent; Recorded; Reviewed; Stale ]

let string_of_row_state = function
  | Absent -> "absent"
  | Recorded -> "recorded"
  | Reviewed -> "reviewed"
  | Stale -> "stale"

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

let quote_option = function None -> "nil" | Some s -> quote_string s

let jfield_string j key =
  match Config.jfield j key with Some v -> Config.jstring v | None -> None

let entry_of_jdn j =
  match
    ( jfield_string j "slot",
      jfield_string j "fill",
      jfield_string j "status",
      jfield_string j "reviewer",
      jfield_string j "revision" )
  with
  | ( Some en_slot,
      Some en_fill,
      Some en_status,
      Some en_reviewer,
      Some en_revision ) ->
      Some { en_slot; en_fill; en_status; en_reviewer; en_revision }
  | _ -> None

let entry_shape j = Option.is_some (entry_of_jdn j)

let arrays_of_value value =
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

let record_list value =
  match arrays_of_value value with
  | None -> None
  | Some xs ->
      let typed = List.map entry_of_jdn xs in
      if List.for_all Option.is_some typed then Some (List.map Option.get typed)
      else None

let read_record text =
  match Config.parse_jdn text with
  | Some v -> record_list (Some v)
  | None -> None

let sort_entries entries =
  List.stable_sort (fun a b -> String.compare a.en_slot b.en_slot) entries

let entry_text e =
  "{:slot " ^ quote_string e.en_slot ^ " :fill " ^ quote_string e.en_fill
  ^ " :status " ^ quote_string e.en_status ^ " :reviewer "
  ^ quote_string e.en_reviewer ^ " :revision " ^ quote_string e.en_revision
  ^ "}"

let record_text entries =
  "@[" ^ String.concat " " (List.map entry_text (sort_entries entries)) ^ "]\n"

let token e = e.en_reviewer <> ""
let row_fill_hash row = Digest.fill_hash row.Parse.fr_value row.Parse.fr_status
let row_by_slot rows slot = List.find_opt (fun r -> r.Parse.fr_slot = slot) rows

let row_state entry current row_present =
  match entry with
  | None -> Absent
  | Some _ when not row_present -> Absent
  | Some e -> (
      match current with
      | None -> Stale
      | Some cur ->
          if e.en_fill <> cur then Stale
          else if token e then Reviewed
          else Recorded)

let trace_step ~slot ~entry ~current ~revision ~status ~token ~verb ~verdict
    ~exit =
  {
    ts_slot = slot;
    ts_fill = Option.map (fun e -> e.en_fill) entry;
    ts_current = current;
    ts_revision = revision;
    ts_status = status;
    ts_token = token;
    ts_verb = verb;
    ts_verdict = verdict;
    ts_exit = exit;
  }

let trace_entry_text s =
  "{:slot " ^ quote_string s.ts_slot ^ " :fill " ^ quote_option s.ts_fill
  ^ " :current " ^ quote_option s.ts_current ^ " :revision "
  ^ quote_string s.ts_revision ^ " :status " ^ quote_string s.ts_status
  ^ " :token "
  ^ (if s.ts_token then "true" else "false")
  ^ " :verb " ^ quote_string s.ts_verb ^ " :verdict "
  ^ quote_string s.ts_verdict ^ " :exit " ^ string_of_int s.ts_exit ^ "}"

let trace_text steps =
  "@[" ^ String.concat " " (List.map trace_entry_text steps) ^ "]\n"

let jfield_opt_string j key =
  match Config.jfield j key with
  | Some Config.JNull -> Some None
  | Some v -> (
      match Config.jstring v with Some s -> Some (Some s) | None -> None)
  | None -> None

let jfield_bool j key =
  match Config.jfield j key with Some (Config.JBool b) -> Some b | _ -> None

let jfield_int j key =
  match Config.jfield j key with Some v -> Config.jint v | None -> None

let trace_step_of_jdn j =
  match
    ( jfield_string j "slot",
      jfield_opt_string j "fill",
      jfield_opt_string j "current",
      jfield_string j "revision",
      jfield_string j "status",
      jfield_bool j "token",
      jfield_string j "verb",
      jfield_string j "verdict",
      jfield_int j "exit" )
  with
  | ( Some ts_slot,
      Some ts_fill,
      Some ts_current,
      Some ts_revision,
      Some ts_status,
      Some ts_token,
      Some ts_verb,
      Some ts_verdict,
      Some ts_exit ) ->
      Some
        {
          ts_slot;
          ts_fill;
          ts_current;
          ts_revision;
          ts_status;
          ts_token;
          ts_verb;
          ts_verdict;
          ts_exit;
        }
  | _ -> None

let read_trace text =
  match Config.parse_jdn text with
  | Some (Config.JList xs) ->
      let typed = List.map trace_step_of_jdn xs in
      if List.for_all Option.is_some typed then Some (List.map Option.get typed)
      else None
  | _ -> None

let review_finding source slot subkind line message =
  { Report.kind = Kinds.Review_lock; slot; subkind; source; line; message }

let entry_of entries slot = List.find_opt (fun e -> e.en_slot = slot) entries

let tracked_slots rows entries =
  let seen = Hashtbl.create 32 in
  let out = ref [] in
  List.iter
    (fun r ->
      Hashtbl.replace seen r.Parse.fr_slot ();
      out := r.Parse.fr_slot :: !out)
    rows;
  List.iter
    (fun e ->
      if not (Hashtbl.mem seen e.en_slot) then (
        Hashtbl.replace seen e.en_slot ();
        out := e.en_slot :: !out))
    (sort_entries entries);
  List.rev !out

let refusal_text state =
  if state = "absent" then "the check verb refuses an absent fill: "
  else "the check verb refuses a " ^ state ^ " fill: "

let check ?(source = "charter.md") ~entries ~rows () =
  let findings = ref [] in
  let steps = ref [] in
  List.iter
    (fun slot ->
      let e = entry_of entries slot in
      let row = row_by_slot rows slot in
      let cur = Option.map row_fill_hash row in
      let state = row_state e cur (Option.is_some row) in
      let st = string_of_row_state state in
      if state <> Reviewed then
        findings :=
          review_finding source slot (st ^ "-fill")
            (match row with Some r -> r.Parse.fr_line | None -> 0)
            (refusal_text st ^ slot)
          :: !findings;
      let verdict =
        if state = Reviewed then "pass" else "review-lock-refusal"
      in
      steps :=
        trace_step ~slot ~entry:e ~current:cur
          ~revision:(match e with Some x -> x.en_revision | None -> "")
          ~status:st
          ~token:(match e with Some x -> token x | None -> false)
          ~verb:"check" ~verdict ~exit:0
        :: !steps)
    (tracked_slots rows entries);
  let findings = List.rev !findings in
  {
    ck_findings = findings;
    ck_steps = List.rev !steps;
    ck_verdict = (if findings = [] then "pass" else "review-lock-refusal");
    ck_exit = 0;
  }

let record ?(source = "charter.md") ~entries ~rows ~revision () =
  let existing = Hashtbl.create 32 in
  List.iter (fun e -> Hashtbl.replace existing e.en_slot e) entries;
  let out = ref [] in
  let witnesses = ref [] in
  let steps = ref [] in
  List.iter
    (fun row ->
      let slot = row.Parse.fr_slot in
      let cur = row_fill_hash row in
      let e = Hashtbl.find_opt existing slot in
      let keep = match e with Some x -> x.en_fill = cur | None -> false in
      let written =
        if keep then Option.get e
        else
          {
            en_slot = slot;
            en_fill = cur;
            en_status = "recorded";
            en_reviewer = "";
            en_revision = revision;
          }
      in
      out := written :: !out;
      if not keep then
        witnesses :=
          {
            Report.kind = Kinds.Attest;
            slot;
            source;
            line = row.Parse.fr_line;
            duty = "the record verb records a changed fill: " ^ slot;
          }
          :: !witnesses;
      steps :=
        trace_step ~slot ~entry:(Some written) ~current:(Some cur)
          ~revision:written.en_revision
          ~status:
            (string_of_row_state (row_state (Some written) (Some cur) true))
          ~token:(token written) ~verb:"record" ~verdict:"none" ~exit:0
        :: !steps)
    rows;
  let sorted = sort_entries (List.rev !out) in
  {
    rc_entries = sorted;
    rc_witnesses = List.rev !witnesses;
    rc_steps = List.rev !steps;
    rc_verdict = "none";
    rc_exit = 0;
    rc_record_text = record_text sorted;
  }

let review ~entries ~rows ~slot ~token:review_token =
  let e = entry_of entries slot in
  let row = row_by_slot rows slot in
  let cur = Option.map row_fill_hash row in
  let state = row_state e cur (Option.is_some row) in
  if not (state = Recorded && review_token <> "") then
    invalid_arg
      (Printf.sprintf "review: the fill is not recorded: %s (%s)" slot
         (string_of_row_state state));
  let updated =
    List.map
      (fun x ->
        if x.en_slot = slot then
          { x with en_status = "reviewed"; en_reviewer = review_token }
        else x)
      entries
  in
  let sorted = sort_entries updated in
  let step_entry = entry_of sorted slot in
  {
    rv_entries = sorted;
    rv_steps =
      [
        trace_step ~slot ~entry:step_entry ~current:cur
          ~revision:
            (match step_entry with Some x -> x.en_revision | None -> "")
          ~status:"reviewed" ~token:true ~verb:"review" ~verdict:"none" ~exit:0;
      ];
    rv_verdict = "none";
    rv_exit = 0;
    rv_record_text = record_text sorted;
  }

let frozen ?(source = "charter.md") ~entries ~rows ~record_ () =
  let record_path = match record_ with Some r -> r | None -> source in
  let refusal = ref None in
  let steps = ref [] in
  if entries = [] then
    refusal :=
      Some
        (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Post_parse_gate
           ~path:record_path ~reason:"an absent record");
  List.iter
    (fun slot ->
      let e = entry_of entries slot in
      let row = row_by_slot rows slot in
      let cur = Option.map row_fill_hash row in
      let state = row_state e cur (Option.is_some row) in
      let st = string_of_row_state state in
      let refuse = state = Absent || state = Stale in
      (match !refusal with
      | None when refuse ->
          refusal :=
            Some
              (Kinds.refusal ~kind:Kinds.Gate ~stage:Kinds.Post_parse_gate
                 ~path:record_path
                 ~reason:("a " ^ st ^ " record: " ^ slot))
      | _ -> ());
      steps :=
        trace_step ~slot ~entry:e ~current:cur
          ~revision:(match e with Some x -> x.en_revision | None -> "")
          ~status:st
          ~token:(match e with Some x -> token x | None -> false)
          ~verb:"frozen"
          ~verdict:(if refuse then "gate-refusal" else "pass")
          ~exit:(if refuse then 2 else 0)
        :: !steps)
    (tracked_slots rows entries);
  let refused = !refusal in
  {
    fz_refusal = refused;
    fz_steps = List.rev !steps;
    fz_verdict =
      (match refused with None -> "pass" | Some _ -> "gate-refusal");
    fz_exit = (match refused with None -> 0 | Some _ -> 2);
  }
