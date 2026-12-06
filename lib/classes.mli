(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* classes - C1, C2, C3, C4 and C6 over one document's parsed text and
   declared config. Licence: AGPL-3.0-or-later. README pointer: the what it checks
   section. *)

type c1_result = {
  c1_findings : Report.finding list;
  c1_fault_count : int;
  c1_terms : Config.term_entry list;
}

type c2_result = {
  c2_findings : Report.finding list;
  c2_fault_count : int;
  c2_pairs : (string * string) list;
  c2_refusal : Kinds.refusal option;
}

type c3_result = { c3_findings : Report.finding list; c3_fault_count : int }
type c6_result = { c6_findings : Report.finding list; c6_fault_count : int }
type c4_result = { c4_findings : Report.finding list; c4_fault_count : int }

val c1 : string -> Config.document_config -> c1_result
(** [c1 source config] reports a second definition of one term and a listed
    variant that carries a second grammar meaning. *)

val c2 : string -> string -> Config.document_config -> c2_result
(** [c2 source text config] sweeps the body for a superseded form named by the
    declared supersession list. A declared list that yields no pair is the
    construct refusal. *)

val c3 : string -> string -> Config.document_config -> c3_result
(** [c3 source text config] reports a count with no binding, a second copy of a
    count and a prose count that does not name its declared artefact. *)

val c4 : string -> string -> Config.document_config -> c4_result
(** [c4 source text config] resolves every section, id, artefact and anchor
    reference and reports a register entry with no definition. *)

val c6 : string -> string -> Config.document_config -> c6_result
(** [c6 source text config] reports a criterion with no artefact, no predicate
    or an uncontrolled artefact, in that precedence. *)

val classes : string -> string -> Config.document_config -> Report.finding list
(** [classes source text config] composes C1 and C2. *)
