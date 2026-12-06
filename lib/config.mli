(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* config - the declaration block read and the derived registry.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section. *)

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

val trim : string -> string
val ascii_lower : string -> string
val has_prefix : string -> string -> bool
val has_suffix : string -> string -> bool
val find_sub : ?from:int -> string -> string -> int option
val slice : string -> int -> int -> string
val split_on : string -> string -> string list
val replace_all : string -> string -> string -> string
val row_cells : string -> string list
val text_between : string -> string -> string -> string
val table_rows : string -> string -> string list list
val declaration_block : string -> string list list
val declaration : string -> string -> string option
val declarations : string -> (string * string) list
val expand_pin_range : string -> string list -> string list
val declared_pin_ids : string option -> string list
val strip_ticks : string -> string
val top_section : string -> int option
val pin_row : string -> string -> pin option
val grammar_pin : string -> pin option

val slot_order_index : string list -> string -> int option
(** [slot_order_index slots id] returns the position of [id] in [slots]. *)

val list_mem : 'a -> 'a list -> bool
val axis_list : string -> string -> axis list
val registry_rows : string -> registry_row list
val same_set : string list -> string list -> bool
val family_sets : registry_row list -> string list list
val annotated_axes : axis list -> string list list -> axis list
val expand_range : string list -> string -> string list
val slot_prefix : string -> string
val all_ids : string -> string -> string list
val class_table : string -> string list list
val mandatory_sets : string -> string list -> (string * string list) list
val registry : string -> registry
val parse_jdn : string -> jdn option
val jfield : jdn -> string -> jdn option
val jstring : jdn -> string option
val jint : jdn -> int option
val jlist : jdn -> jdn list option
val cell_table : string -> jdn
val verify_grammar : pin option -> string -> bool
val lines_of : string -> line list
val section_number : string -> int option
val section_range : string -> int -> (int * int) option
val heading_section_number : string -> string -> int option
val section_text : string -> int -> string
val glossary_range : string -> (int * int) option
val glossary_term_entries : string -> term_entry list
val supersession_status : string -> supersession
val admitted_variants : string -> variant list
val count_bindings : string -> count_binding list
val prose_bindings : string -> prose_binding list
val criterion_id : string -> criterion_id option
val criteria : string -> criterion list
val table_of : string -> string -> table_row list
val words_of : string -> string list
val surfaces : string -> string list
val numbered_headings : string -> heading list
val declaration_rows : string -> decl_row list
val register_entries : string -> string -> register_entry list
val document_config : string -> string -> document_config
