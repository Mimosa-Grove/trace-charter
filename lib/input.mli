(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* input - the three inputs, the entry checks, the two gates and the stages.
   Licence: AGPL-3.0-or-later. README pointer: the refusals section. *)

type record_field = string

val record_fields : record_field list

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

val read_bytes : string -> string option
val read_text : string -> string option

val entry_refusal :
  string ->
  string ->
  string option ->
  string option ->
  string option ->
  Config.registry option ->
  Kinds.refusal option

val record_list : Config.jdn option -> Config.jdn list option
val field_present : Config.jdn -> string -> bool
val schema_entries : Config.jdn option -> Config.jdn list option
val lock_path : string -> string -> string option
val record_schema_refusal : string -> Kinds.refusal option

val pre_parse_refusal :
  string ->
  string option ->
  string ->
  string option ->
  string option ->
  Kinds.refusal option

val unparsed_row : string -> string -> Kinds.anchored_refusal option

val corpus_refusals :
  string -> string -> Config.jdn -> string -> Kinds.refusal list

val routing_slot : Config.registry -> string option
val routing_section_number : string -> int option
val heading_number : string -> int -> bool
val top_level_sections : string -> (int * int) list
val section_gap : string -> int -> (int * int) option

val omitted_section :
  string ->
  string ->
  Config.registry ->
  int option ->
  Kinds.anchored_refusal option

val run_level : string -> string -> Kinds.refusal
val guard : guard_opts -> guard_result
