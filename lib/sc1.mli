(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* sc1 - the six cross-slot rules of the SC1 inventory and C5.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section. *)

type c5_entry = { ce_slot : string; ce_fill : string }
(** One lock record entry: its slot and the recorded fill hash. *)

type c5_result = {
  c5_findings : Report.finding list;
  c5_fault_count : int;
  c5_pair_count : int;
  c5_refusal_count : int;
}
(** [c5_findings] carries the pair findings followed by the absent-fill
    refusals; the two counts separate them. *)

type sc1_result = {
  s1_findings : Report.finding list;
  s1_fault_count : int;
  s1_rows : Parse.fill_row list;
  s1_class : string;
}
(** The SC1 report: the six rules' findings, the parsed rows and the class. *)

val c5 : string -> string -> Config.registry -> c5_entry list -> c5_result
(** [c5 source text registry entries] reports every declared consistency pair
    that disagrees. An entry whose slot carries no fill row is the check verb's
    absent-fill refusal. *)

val sc1 : string -> string -> Config.registry -> string -> sc1_result
(** [sc1 source text registry class] reports the six cross-slot rules over one
    document's text and its derived registry. *)
