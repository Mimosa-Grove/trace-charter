(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* cli - the five verbs, the dispatch, the usage text and the exit codes.
   Licence: AGPL-3.0-or-later. README pointer: the using the checker section. *)

type sink = string -> unit
(** One output channel: the process's stdout or stderr, or a test buffer. *)

val usage : string
(** The usage text. The dispatch writes it to stderr and exits two. *)

type class_run = {
  cr_findings : Report.finding list;
  cr_witnesses : Report.witness list;
}
(** One completed class run's findings and witnesses. *)

val class_findings : string -> Config.registry -> string -> class_run
(** [class_findings text registry grammar] composes the class modules in the
    charter's stage order. *)

val report_of : Config.registry option -> Report.result -> string
(** [report_of registry result] renders one run's report. A [None] registry
    renders the empty slot order, so a refusal report still renders. *)

type verb_inputs = {
  vi_boundary_refusal : Kinds.refusal option;
  vi_boundary_exit : int;
  vi_charter_text : string option;
  vi_grammar_text : string option;
  vi_registry : Config.registry option;
  vi_rows : Parse.fill_row list;
  vi_record_path : string option;
  vi_entries : Lock.entry list;
  vi_record_refusal : Kinds.refusal option;
  vi_revision : string;
}
(** The shared parse of a verb's two class-run inputs. *)

val verb_inputs : string -> string -> verb_inputs
(** [verb_inputs charter grammar] runs the input boundary and reads the declared
    record. A failed boundary carries its refusal. *)

val boundary_refusal : verb_inputs -> Kinds.refusal option
(** The input boundary's refusal, or [None]. *)

val refuse_record : verb_inputs -> Kinds.refusal option
(** The gate refusal for a declared record that does not resolve, or [None]. *)

val run_run : out:sink -> string list -> int
(** The class run: one report, the exit code per the input contract. *)

val run_check : out:sink -> string list -> int
(** The check verb: read-only, exit zero with its review-lock and pair findings.
*)

val run_record : out:sink -> string list -> int
(** The record verb: writes the declared record and prints its witnesses. *)

val run_review : out:sink -> string list -> int
(** The review verb: names the token on one recorded fill. *)

val run_frozen : out:sink -> string list -> int
(** The frozen verb: the CI form, which writes nothing. *)

val dispatch : out:sink -> err:sink -> string list -> int
(** [dispatch ~out ~err argv] runs one verb. An unknown verb or a short argv
    writes the usage text to [err] and returns two. *)
