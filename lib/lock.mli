(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lock - the record form, the four states and the four verbs.
   Licence: AGPL-3.0-or-later. README pointer: the review lock section. *)

type entry = {
  en_slot : string;
  en_fill : string;
  en_status : string;
  en_reviewer : string;
  en_revision : string;
}
(** One lock record entry: the slot, the fill hash, the status, the review token
    and the revision hash. *)

type row_state =
  | Absent
  | Recorded
  | Reviewed
  | Stale  (** The four fill states. *)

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
(** One trace step: the record entry, the current fill hash, the derived state
    and the verb's outcome. *)

type check_result = {
  ck_findings : Report.finding list;
  ck_steps : trace_step list;
  ck_verdict : string;
  ck_exit : int;
}
(** The check verb's review-lock findings, trace steps and exit code. *)

type record_result = {
  rc_entries : entry list;
  rc_witnesses : Report.witness list;
  rc_steps : trace_step list;
  rc_verdict : string;
  rc_exit : int;
  rc_record_text : string;
}
(** The record verb's written entries, its witness lines, the record bytes and
    the exit code. *)

type review_result = {
  rv_entries : entry list;
  rv_steps : trace_step list;
  rv_verdict : string;
  rv_exit : int;
  rv_record_text : string;
}
(** The review verb's updated entries, the record bytes and the exit code. *)

type frozen_result = {
  fz_refusal : Kinds.refusal option;
  fz_steps : trace_step list;
  fz_verdict : string;
  fz_exit : int;
}
(** The frozen verb's gate refusal, its trace steps and the exit code. *)

val record_fields : string list
(** The five record fields in their declared order. *)

val row_states : row_state list
(** The four fill states. *)

val string_of_row_state : row_state -> string
(** [string_of_row_state state] returns the state's lowercase name. *)

val entry_shape : Config.jdn -> bool
(** [entry_shape value] reports whether the value carries the five record fields
    as strings. *)

val record_list : Config.jdn option -> entry list option
(** [record_list value] returns the record's typed entry list, or [None]. A bare
    array is the list; a struct must carry exactly one array value. *)

val read_record : string -> entry list option
(** [read_record text] returns the record's entries parsed from its JDN text, or
    [None] when unreadable. *)

val sort_entries : entry list -> entry list
(** [sort_entries entries] returns the entries in slot-id order. *)

val entry_text : entry -> string
(** [entry_text entry] renders one entry as a JDN struct in field order. *)

val record_text : entry list -> string
(** [record_text entries] renders the record's JDN text; entries sort by slot
    id, so two record runs over one charter produce one byte-identical record.
*)

val token : entry -> bool
(** [token entry] reports whether the entry names a non-empty review token. *)

val row_fill_hash : Parse.fill_row -> string
(** [row_fill_hash row] returns the current fill hash of one parsed fill row. *)

val row_by_slot : Parse.fill_row list -> string -> Parse.fill_row option
(** [row_by_slot rows slot] returns the fill row for a slot id, or [None]. *)

val row_state : entry option -> string option -> bool -> row_state
(** [row_state entry current row_present] derives one fill row's state. Absent
    when the record carries no entry or the tracked fill has no current row;
    stale when the recorded hash differs from the current fill; reviewed when a
    token is present; recorded otherwise. *)

val trace_step :
  slot:string ->
  entry:entry option ->
  current:string option ->
  revision:string ->
  status:string ->
  token:bool ->
  verb:string ->
  verdict:string ->
  exit:int ->
  trace_step
(** [trace_step ~slot ~entry ~current ~revision ~status ~token ~verb ~verdict
     ~exit] builds one trace step. *)

val trace_entry_text : trace_step -> string
(** [trace_entry_text step] renders one trace step as a JDN struct. *)

val trace_text : trace_step list -> string
(** [trace_text steps] renders the trace's JDN text, one step per entry in
    append order. *)

val read_trace : string -> trace_step list option
(** [read_trace text] returns the trace steps parsed from its JDN text, or
    [None] when unreadable. *)

val review_finding :
  string -> string -> string -> int -> string -> Report.finding
(** [review_finding source slot subkind line message] builds one review-lock
    finding. *)

val entry_of : entry list -> string -> entry option
(** [entry_of entries slot] returns the record entry for one slot id. *)

val tracked_slots : Parse.fill_row list -> entry list -> string list
(** [tracked_slots rows entries] returns the slots one verb walks: the
    document's fill rows in table order, then the entries whose slot carries no
    row. *)

val refusal_text : string -> string
(** [refusal_text state] returns the article for one row state. *)

val check :
  ?source:string ->
  entries:entry list ->
  rows:Parse.fill_row list ->
  unit ->
  check_result
(** [check ~source ~entries ~rows ()] runs the read-only check verb. The fill
    rows drive the walk, so every row with an absent, recorded or stale state is
    a review-lock fault, and the run exits zero. *)

val record :
  ?source:string ->
  entries:entry list ->
  rows:Parse.fill_row list ->
  revision:string ->
  unit ->
  record_result
(** [record ~source ~entries ~rows ~revision ()] runs the record verb: writes
    each changed fill as recorded, keeps a current entry's status, drops an
    entry whose row is gone and reports each written fill as a witness. *)

val review :
  entries:entry list ->
  rows:Parse.fill_row list ->
  slot:string ->
  token:string ->
  review_result
(** [review ~entries ~rows ~slot ~token] names the token and writes the reviewed
    status on one current, recorded entry. A fill that is absent, stale or
    already reviewed raises [Invalid_argument]. *)

val frozen :
  ?source:string ->
  entries:entry list ->
  rows:Parse.fill_row list ->
  record_:string option ->
  unit ->
  frozen_result
(** [frozen ~source ~entries ~rows ~record_ ()] runs the CI form. It records
    nothing and refuses an absent or stale record as a gate refusal, exiting
    two. *)
