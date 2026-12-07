(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* report - the line forms, the canonical order, the summary and the marker.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section. *)

type finding = {
  kind : Kinds.fault_kind;
  slot : string;
  subkind : string;
  source : string;
  line : int;
  message : string;
}

type witness = {
  kind : Kinds.witness_kind;
  slot : string;
  source : string;
  line : int;
  duty : string;
}

type refusal_line = {
  kind : Kinds.refusal_kind;
  path : string;
  reason : string;
}

type check = {
  ch_class : string;
  ch_slot : string;
  ch_source : string;
  ch_line : int;
  ch_message : string;
}
(** A warning-class consistency or citation line. A check never gates. *)

type any_kind =
  | Fault of Kinds.fault_kind
  | Witness of Kinds.witness_kind
  | Refusal of Kinds.refusal_kind

type result = {
  slots : string list;
  findings : finding list;
  witnesses : witness list;
  refusal : refusal_line option;
}

val end_marker : string
val string_of_any_kind : any_kind -> string
val anchor : string -> int -> string
val fault_line : finding -> string
val witness_line : witness -> string
val refusal_line : refusal_line -> string
val check_line : check -> string
val class_rank : Kinds.fault_kind -> int
val slot_rank : string list -> string -> int
val sort_findings : string list -> finding list -> finding list
val sort_witnesses : string list -> witness list -> witness list
val sort_checks : check list -> check list
val kind_order : any_kind list
val summary_line : any_kind list -> string
val summary_line_checks : any_kind list -> int -> string
val report_lines : result -> string list
val report_lines_checks : result -> check list -> string list
val report_text : result -> string
val report_text_checks : result -> check list -> string
