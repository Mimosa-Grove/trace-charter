(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* report - the line forms, the canonical order, the summary and the marker.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: one line form per finding kind keeps the report a pure function of the
   findings. The sort consumes the registry's slot order and the kind module's
   class order. *)

type finding = {
  kind : Kinds.fault_kind;
  slot : string;
  subkind : string;
  source : string;
  line : int;
  message : string;
}

type witness = {
  kind : Kinds.witness_kind;
  slot : string;
  source : string;
  line : int;
  duty : string;
}

type refusal_line = {
  kind : Kinds.refusal_kind;
  path : string;
  reason : string;
}

type any_kind =
  | Fault of Kinds.fault_kind
  | Witness of Kinds.witness_kind
  | Refusal of Kinds.refusal_kind

type result = {
  slots : string list;
  findings : finding list;
  witnesses : witness list;
  refusal : refusal_line option;
}

let end_marker = "CHECKER END-MARKER"

let string_of_any_kind = function
  | Fault k -> Kinds.string_of_fault_kind k
  | Witness k -> Kinds.string_of_witness_kind k
  | Refusal k -> Kinds.string_of_refusal_kind k

let anchor source line = source ^ ":" ^ string_of_int line

let fault_line (f : finding) =
  String.concat " "
    [
      "FAULT";
      Kinds.string_of_fault_kind f.kind;
      anchor f.source f.line;
      f.slot;
      f.message;
    ]

let witness_line (w : witness) =
  String.concat " "
    [
      "WITNESS";
      Kinds.string_of_witness_kind w.kind;
      anchor w.source w.line;
      w.slot;
      w.duty;
    ]

let refusal_line (r : refusal_line) =
  String.concat " "
    [ "REFUSAL"; Kinds.string_of_refusal_kind r.kind; r.path; r.reason ]

let class_ranks = List.map Kinds.fault_kind_of_class Kinds.classes

let class_rank kind =
  match kind with
  | Kinds.Review_lock -> List.length Kinds.classes
  | _ ->
      let rec find i = function
        | [] -> invalid_arg "unknown fault kind"
        | k :: _ when k = kind -> i
        | _ :: rest -> find (i + 1) rest
      in
      find 0 class_ranks

let rec index_of value = function
  | [] -> None
  | x :: _ when x = value -> Some 0
  | _ :: rest -> Option.map succ (index_of value rest)

let slot_rank slots slot =
  match index_of slot slots with Some i -> i | None -> List.length slots

type finding_key = FKey of (int * string * int * int * string * string)
type witness_key = WKey of (int * string * int * string)

let compare_finding_key (FKey a) (FKey b) = compare a b
let compare_witness_key (WKey a) (WKey b) = compare a b

let finding_key slots (f : finding) =
  FKey
    ( slot_rank slots f.slot,
      f.slot,
      class_rank f.kind,
      f.line,
      f.subkind,
      f.message )

let witness_key slots (w : witness) =
  WKey (slot_rank slots w.slot, w.slot, w.line, w.duty)

let sort_findings slots findings =
  List.stable_sort
    (fun a b -> compare_finding_key (finding_key slots a) (finding_key slots b))
    findings

let sort_witnesses slots witnesses =
  List.stable_sort
    (fun a b -> compare_witness_key (witness_key slots a) (witness_key slots b))
    witnesses

let kind_order =
  List.map (fun k -> Fault k) Kinds.fault_kinds
  @ List.map (fun k -> Witness k) Kinds.witness_kinds
  @ List.map (fun k -> Refusal k) Kinds.refusal_kinds

let count_kind kind kinds =
  List.fold_left (fun n k -> if k = kind then n + 1 else n) 0 kinds

let summary_line kinds =
  let parts =
    List.filter_map
      (fun k ->
        let n = count_kind k kinds in
        if n > 0 then Some (string_of_any_kind k ^ "=" ^ string_of_int n)
        else None)
      kind_order
  in
  let parts = parts @ [ "total=" ^ string_of_int (List.length kinds) ] in
  "SUMMARY " ^ String.concat " " parts

let report_lines result =
  match result.refusal with
  | Some refusal ->
      [
        refusal_line refusal; summary_line [ Refusal refusal.kind ]; end_marker;
      ]
  | None ->
      let findings = sort_findings result.slots result.findings in
      let witnesses = sort_witnesses result.slots result.witnesses in
      let fault_lines =
        List.map (fun f -> (fault_line f, Fault f.kind)) findings
      in
      let witness_lines =
        List.map (fun w -> (witness_line w, Witness w.kind)) witnesses
      in
      let lines = List.map fst (fault_lines @ witness_lines) in
      let kinds = List.map snd (fault_lines @ witness_lines) in
      lines @ [ summary_line kinds; end_marker ]

let report_text result = String.concat "\n" (report_lines result) ^ "\n"
