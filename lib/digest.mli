(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* digest - SHA-256, SHA-1, the git blob hash and the fill hash.
   Licence: AGPL-3.0-or-later. README pointer: the tests section. *)

val sha256 : string -> string
(** [sha256 s] returns the SHA-256 digest of [s] as lowercase hex. *)

val sha1 : string -> string
(** [sha1 s] returns the SHA-1 digest of [s] as lowercase hex. *)

val git_blob_hash : string -> string
(** [git_blob_hash s] returns the git blob object hash of [s]. *)

val normalise_fill : string -> string
(** [normalise_fill s] collapses every whitespace run to one space and trims the
    ends. *)

val fill_text : string -> string -> string
(** [fill_text value status] returns the normalised value, one newline and the
    status. *)

val fill_hash : string -> string -> string
(** [fill_hash value status] returns the SHA-256 of [fill_text value status]. *)
