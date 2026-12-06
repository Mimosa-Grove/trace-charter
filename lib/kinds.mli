(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* kinds - the closed kind set, the class map, the stage ranks and the exits.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section. *)

type fault_kind =
  | Slot
  | Consistency
  | Term
  | Ruling
  | Claim
  | Reference
  | Pair
  | Criterion
  | Review_lock

type witness_kind = Attest
type refusal_kind = Entry | Gate | Construct | Run_level
type class_ = Sc0 | Sc1 | C1 | C2 | C3 | C4 | C5 | C6

type stage =
  | Entry_stage
  | Pre_parse_gate
  | Construct_stage
  | Post_parse_gate
  | Run_level_stage

val fault_kinds : fault_kind list
val witness_kinds : witness_kind list
val refusal_kinds : refusal_kind list
val classes : class_ list
val string_of_fault_kind : fault_kind -> string
val fault_kind_of_string : string -> fault_kind option
val string_of_witness_kind : witness_kind -> string
val string_of_refusal_kind : refusal_kind -> string
val refusal_kind_of_string : string -> refusal_kind option
val string_of_class : class_ -> string
val class_of_string : string -> class_ option
val string_of_stage : stage -> string
val stage_of_string : string -> stage option
val fault_kind_of_class : class_ -> fault_kind
val property_of_class : class_ -> string
val stages : stage list
val stage_rank : stage -> int option
val stages_of_kind : refusal_kind -> stage list
val earliest_stage : refusal_kind -> stage option
val kind_rank : refusal_kind -> int option
val exit_of_kind : refusal_kind -> int option
val exit_of_findings : int

type refusal = {
  kind : refusal_kind;
  stage : stage;
  rank : int;
  path : string;
  reason : string;
}

val refusal :
  kind:refusal_kind -> stage:stage -> path:string -> reason:string -> refusal
(** [refusal ~kind ~stage ~path ~reason] builds a refusal. An invalid kind and
    stage pair raises [Invalid_argument]. *)

type anchored_refusal = { refusal : refusal; line : int }

val anchored_refusal :
  kind:refusal_kind ->
  stage:stage ->
  path:string ->
  reason:string ->
  line:int ->
  anchored_refusal

val first_refusal : refusal list -> refusal option
val run_exit : refusal list -> int
