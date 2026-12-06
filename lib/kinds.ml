(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* kinds - the closed kind set, the class map, the stage ranks and the exits.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: a kind's rank and exit code are pure functions of the kind, so the
   report renders a rank it never recomputes. *)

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

let fault_kinds =
  [
    Slot;
    Consistency;
    Term;
    Ruling;
    Claim;
    Reference;
    Pair;
    Criterion;
    Review_lock;
  ]

let witness_kinds = [ Attest ]
let refusal_kinds = [ Entry; Gate; Construct; Run_level ]
let classes = [ Sc0; Sc1; C1; C2; C3; C4; C5; C6 ]

let string_of_fault_kind = function
  | Slot -> "slot"
  | Consistency -> "consistency"
  | Term -> "term"
  | Ruling -> "ruling"
  | Claim -> "claim"
  | Reference -> "reference"
  | Pair -> "pair"
  | Criterion -> "criterion"
  | Review_lock -> "review-lock"

let fault_kind_of_string = function
  | "slot" -> Some Slot
  | "consistency" -> Some Consistency
  | "term" -> Some Term
  | "ruling" -> Some Ruling
  | "claim" -> Some Claim
  | "reference" -> Some Reference
  | "pair" -> Some Pair
  | "criterion" -> Some Criterion
  | "review-lock" -> Some Review_lock
  | _ -> None

let string_of_witness_kind = function Attest -> "attest"

let string_of_refusal_kind = function
  | Entry -> "entry"
  | Gate -> "gate"
  | Construct -> "construct"
  | Run_level -> "run-level"

let refusal_kind_of_string = function
  | "entry" -> Some Entry
  | "gate" -> Some Gate
  | "construct" -> Some Construct
  | "run-level" -> Some Run_level
  | _ -> None

let string_of_class = function
  | Sc0 -> "SC0"
  | Sc1 -> "SC1"
  | C1 -> "C1"
  | C2 -> "C2"
  | C3 -> "C3"
  | C4 -> "C4"
  | C5 -> "C5"
  | C6 -> "C6"

let class_of_string = function
  | "SC0" -> Some Sc0
  | "SC1" -> Some Sc1
  | "C1" -> Some C1
  | "C2" -> Some C2
  | "C3" -> Some C3
  | "C4" -> Some C4
  | "C5" -> Some C5
  | "C6" -> Some C6
  | _ -> None

let string_of_stage = function
  | Entry_stage -> "entry"
  | Pre_parse_gate -> "pre-parse-gate"
  | Construct_stage -> "construct"
  | Post_parse_gate -> "post-parse-gate"
  | Run_level_stage -> "run-level"

let stage_of_string = function
  | "entry" -> Some Entry_stage
  | "pre-parse-gate" -> Some Pre_parse_gate
  | "construct" -> Some Construct_stage
  | "post-parse-gate" -> Some Post_parse_gate
  | "run-level" -> Some Run_level_stage
  | _ -> None

let fault_kind_of_class = function
  | Sc0 -> Slot
  | Sc1 -> Consistency
  | C1 -> Term
  | C2 -> Ruling
  | C3 -> Claim
  | C4 -> Reference
  | C5 -> Pair
  | C6 -> Criterion

let property_of_class = function
  | Sc0 -> "slot completeness"
  | Sc1 -> "cross-slot consistency"
  | C1 -> "term registry"
  | C2 -> "ruling propagation"
  | C3 -> "claim-evidence binding"
  | C4 -> "cross-reference integrity"
  | C5 -> "declared consistency pairs"
  | C6 -> "acceptance-criterion shape"

let stages =
  [
    Entry_stage;
    Pre_parse_gate;
    Construct_stage;
    Post_parse_gate;
    Run_level_stage;
  ]

let rec index_of value = function
  | [] -> None
  | x :: _ when x = value -> Some 0
  | _ :: rest -> Option.map succ (index_of value rest)

let stage_rank stage = index_of stage stages

let stages_of_kind = function
  | Entry -> [ Entry_stage ]
  | Gate -> [ Pre_parse_gate; Post_parse_gate ]
  | Construct -> [ Construct_stage ]
  | Run_level -> [ Run_level_stage ]

let earliest_stage kind =
  match stages_of_kind kind with [] -> None | st :: _ -> Some st

let kind_rank kind = Option.bind (earliest_stage kind) stage_rank

let exit_of_kind = function
  | Entry -> Some 2
  | Gate -> Some 2
  | Construct -> Some 1
  | Run_level -> Some 3

let exit_of_findings = 0

type refusal = {
  kind : refusal_kind;
  stage : stage;
  rank : int;
  path : string;
  reason : string;
}

let refusal ~kind ~stage ~path ~reason =
  match kind_rank kind with
  | Some rank when List.mem stage (stages_of_kind kind) ->
      { kind; stage; rank; path; reason }
  | _ -> invalid_arg "refusal kind and stage do not pair"

type anchored_refusal = { refusal : refusal; line : int }

let anchored_refusal ~kind ~stage ~path ~reason ~line =
  { refusal = refusal ~kind ~stage ~path ~reason; line }

let first_refusal refusals =
  let better candidate best =
    match best with None -> true | Some y -> candidate.rank < y.rank
  in
  let rec loop best = function
    | [] -> best
    | r :: rest ->
        let best' = if better r best then Some r else best in
        loop best' rest
  in
  loop None refusals

let run_exit refusals =
  match first_refusal refusals with
  | None -> exit_of_findings
  | Some r -> (
      match exit_of_kind r.kind with
      | Some code -> code
      | None -> exit_of_findings)
