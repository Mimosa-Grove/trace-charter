(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lexicon - the locked word classes the consistency checks read.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: the word classes decide what the readers can see, so they live in one
   locked place and every reader consumes them. *)

let stop_words = Lexicon_data.stop_words
let negators = Lexicon_data.negators
let hedges = Lexicon_data.hedges
let negation_preps = Lexicon_data.negation_preps
let copulas = Lexicon_data.copulas
let connectives = Lexicon_data.clause_connectives
let is_negator word = List.mem word negators
let is_hedge word = List.mem word hedges
let is_negation_prep word = List.mem word negation_preps
let is_copula word = List.mem word copulas
let is_connective word = List.mem word connectives
let owner_forms = Lexicon_data.owner_forms
let status_phrases = Lexicon_data.status_phrases
let tension_forms = Lexicon_data.tension_forms
let contractions = Lexicon_data.contractions
