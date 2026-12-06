(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* corpus - the corpus runner and the five pinned baselines.
   Licence: AGPL-3.0-or-later. README pointer: the tests section. *)

type cell = {
  cl_name : string;
  cl_file : string;
  cl_class : string;
  cl_pin : string;
  cl_faults : int;
  cl_witnesses : int;
}
(** One pinned corpus cell. *)

type pin = {
  pn_id : string;
  pn_file : string;
  pn_blob : string;
  pn_source : string;
}
(** One pinned blob. *)

type table = { tb_cells : cell list; tb_pins : pin list }
(** The corpus cell table. *)

type run_result = {
  rr_name : string;
  rr_path : string;
  rr_refused : bool;
  rr_refusal : Kinds.refusal option;
  rr_faults : Parse.sc0_fault list;
  rr_witnesses : Parse.sc0_witness list;
  rr_fault_count : int;
  rr_witness_count : int;
  rr_exit : int;
}
(** One cell's run: the entry refusal when the input cannot start, else the SC0
    leg with the cell's declared class. *)

type compare_result = {
  cc_name : string;
  cc_refused : bool;
  cc_kind : string;
  cc_fault_count : int;
  cc_witness_count : int;
  cc_exit : int;
  cc_ok : bool;
}
(** One cell's comparison against its pin. *)

type row = {
  rw_cell : cell;
  rw_pin : pin option;
  rw_pin_ok : bool;
  rw_run : run_result;
  rw_compare : compare_result;
}
(** One cell's pin check, run and comparison. *)

type corpus_result = { cr_rows : row list; cr_fail_count : int; cr_ok : bool }
(** The five pinned cells: each pin re-derives and each run compares to its pin.
*)

val table_of_file : string -> table
(** [table_of_file path] reads and decodes the corpus cell table. *)

val pin_of : table -> string -> pin option
(** [pin_of table id] returns the pin row with one id, or [None]. *)

val run_cell :
  cell -> string -> string -> string -> Config.registry -> run_result
(** [run_cell cell corpus_dir grammar_path grammar_text registry] runs one cell:
    the entry refusal when the input cannot start, else the SC0 leg with the
    cell's declared class. *)

val compare_cell : run_result -> cell -> compare_result
(** [compare_cell run cell] compares one run's counts and exit code against the
    pin. A refused cell asserts one entry refusal line and no fault. *)

val run_corpus : string -> corpus_result
(** [run_corpus corpus_dir] runs the five pinned cells. *)
