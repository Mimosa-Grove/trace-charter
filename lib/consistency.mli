(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* consistency - the eight warning-class consistency and citation checks.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: the form checks prove the charter's shape; these checks read the
   charter and its pinned structured sources and warn where a disposition, a
   citation or an ordering disagrees. A check never gates. *)

type table_row = (string * string) list

type manifest = {
  m_path : string;
  m_root : string;
  m_documents : (string * string) list;
  m_tables : (string * table_row list) list;
  m_problems : (string * string) list;
}
(** A structured-source manifest. [m_documents] maps a role name to a path;
    [m_tables] maps a table name to its parsed rows. Paths are relative to
    [m_root]. [m_problems] names the tables and documents that did not load;
    [run] renders each one as a CHECK line. *)

val load_manifest : string -> manifest option
(** [load_manifest path] reads a JDN manifest and its tables. A missing or
    unparsable manifest returns [None]. *)

val document : manifest -> string -> string
(** [document manifest role] returns the text of a declared companion document,
    or the empty string. *)

val run :
  charter_name:string ->
  charter:string ->
  residue_name:string ->
  residue:string ->
  registry:Config.registry ->
  manifest:manifest ->
  Report.check list
(** [run ~charter_name ~charter ~residue_name ~residue ~registry ~manifest]
    applies the eight checks and returns their CHECK lines in canonical order.
    The registry is accepted for symmetry with the form classes and is not read.
*)

val prep_sentence : string -> string
(** [prep_sentence sentence] returns the sentence blanked of quoted spans and
    expanded. Every claim reader consumes the prepared form, in the ruling's
    order: blanking first, expansion second. *)

val expand_contractions : string -> string
(** [expand_contractions s] rewrites every contraction table row to its spelled
    form on word boundaries. *)
