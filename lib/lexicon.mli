(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lexicon - the locked word classes the consistency checks read.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section. *)

val stop_words : string list
(** The tokens the subject matching drops. *)

val negators : string list
(** The closed negator class. *)

val hedges : string list
(** The window filler words. *)

val negation_preps : string list
(** The closed negation-preposition class. *)

val copulas : string list
(** The copula forms. *)

val connectives : string list
(** The clause connectives. *)

val is_negator : string -> bool
(** [is_negator word] reports whether [word] is a closed-class negator. *)

val is_hedge : string -> bool
(** [is_hedge word] reports whether [word] is a window filler word. *)

val is_negation_prep : string -> bool
(** [is_negation_prep word] reports whether [word] carries a multi-word
    negation. *)

val is_copula : string -> bool
(** [is_copula word] reports whether [word] links a subject to a status. *)

val is_connective : string -> bool
(** [is_connective word] reports whether [word] splits one sentence into
    clauses. *)

val owner_forms : (string * string) list
(** The prose owner forms and the inline name starts, with their owner class. *)

val status_phrases : (string * string) list
(** The status phrases and their status class. *)

val tension_forms : (string * string) list
(** The settled and deferred sentence forms and their status class. *)

val contractions : (string * string) list
(** The negation-bearing contractions and their spelled forms. The expansion
    normalises a contraction before the clause split, so the closed word classes
    read the negation. *)
