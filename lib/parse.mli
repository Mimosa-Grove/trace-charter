(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* parse - the fill-table extraction and the SC0 clauses.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section. *)

type fill_row = {
  fr_slot : string;
  fr_value : string;
  fr_evidence : string;
  fr_status : string;
  fr_line : int;
}

type table_row = { tw_cells : string list; tw_line : int }
type table = { tb_start : int; tb_rows : table_row list }
type cell_fault = { cf_subkind : string; cf_message : string }
type prompt_gap = { pg_duty : string }

type open_lines = {
  ol_readings : (string * int) list;
  ol_routing : (string * int) list;
  ol_last : int;
}

type label = Readings | Routing
type named = { nm_id : string; nm_pos : int }

type labelled_line = {
  ll_label : label;
  ll_slot : string;
  ll_slots : string list;
  ll_line : int;
  ll_text : string;
  ll_named : named list;
}

type segment = { sg_slot : string; sg_text : string }
type reading = { rd_axis : string; rd_candidates : string list }
type open_fault = { of_slot : string; of_line : int; of_message : string }
type missing = { ms_slot : string; ms_message : string }
type foreign = { fg_slot : string; fg_line : int }

type sc0_fault = {
  sf_subkind : string;
  sf_slot : string;
  sf_line : int;
  sf_source : string;
  sf_message : string;
}

type sc0_witness = {
  sw_slot : string;
  sw_line : int;
  sw_source : string;
  sw_duty : string;
}

type sc0_result = {
  sr_rows : fill_row list;
  sr_faults : sc0_fault list;
  sr_witnesses : sc0_witness list;
  sr_counts : (string * int) list;
  sr_fault_count : int;
  sr_witness_count : int;
}

val fill_header : string
val lines_of : string -> Config.line list
val fill_rows : string list -> string -> fill_row list
val fill_header_line : string -> int
val fill_table : string -> bool
val tables : string -> table list
val table_rows_with_lines : string -> string -> table_row list
val entries_of : string -> string list

val token_faults :
  string -> Config.axis -> string list -> cell_fault list * string list

val cell_faults : string -> Config.axis list -> cell_fault list
val row_faults : fill_row -> Config.axis list option -> cell_fault list
val prompt_gaps : fill_row -> prompt_gap list
val open_lines : string -> string -> open_lines
val labelled_lines : string list -> string -> labelled_line list
val line_segments : labelled_line -> string -> segment list
val readings_entries : string -> reading list
val open_faults : fill_row list -> open_lines -> open_fault list
val missing_rows : fill_row list -> Config.registry -> string -> missing list
val duplicate_rows : fill_row list -> fill_row list
val foreign_rows : string list -> string -> foreign list
val sc0 : string -> string -> Config.registry -> string -> sc0_result
