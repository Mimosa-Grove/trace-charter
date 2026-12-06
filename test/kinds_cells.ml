(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* kinds_cells - the P1 kind, rank, exit and order cells.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: the values are captured from the reference tree. *)

open Trace_charter

let table_tags =
  [
    "kinds";
    "classes";
    "classkind";
    "classprop";
    "stages";
    "rank";
    "exit";
    "kindorder";
  ]

let check_table line =
  match Oracle_fixture.fields line with
  | [ "kinds"; which; kinds ] ->
      let got =
        match which with
        | "fault" -> List.map Kinds.string_of_fault_kind Kinds.fault_kinds
        | "witness" -> List.map Kinds.string_of_witness_kind Kinds.witness_kinds
        | "refusal" -> List.map Kinds.string_of_refusal_kind Kinds.refusal_kinds
        | _ -> failwith ("kinds_cells: unknown kind set " ^ which)
      in
      Alcotest.(check (list string)) line (Oracle_fixture.csv kinds) got
  | [ "classes"; classes ] ->
      Alcotest.(check (list string))
        line
        (Oracle_fixture.csv classes)
        (List.map Kinds.string_of_class Kinds.classes)
  | [ "classkind"; class_name; kind ] ->
      let cls =
        match Kinds.class_of_string class_name with
        | Some c -> c
        | None -> failwith ("kinds_cells: unknown class " ^ class_name)
      in
      Alcotest.(check string)
        line kind
        (Kinds.string_of_fault_kind (Kinds.fault_kind_of_class cls))
  | [ "classprop"; class_name; property ] ->
      let cls =
        match Kinds.class_of_string class_name with
        | Some c -> c
        | None -> failwith ("kinds_cells: unknown class " ^ class_name)
      in
      Alcotest.(check string) line property (Kinds.property_of_class cls)
  | [ "stages"; stages ] ->
      Alcotest.(check (list string))
        line
        (Oracle_fixture.csv stages)
        (List.map Kinds.string_of_stage Kinds.stages)
  | [ "rank"; kind; rank ] ->
      let k =
        match Kinds.refusal_kind_of_string kind with
        | Some k -> k
        | None -> failwith ("kinds_cells: unknown kind " ^ kind)
      in
      Alcotest.(check (option int))
        line
        (Some (int_of_string rank))
        (Kinds.kind_rank k)
  | [ "exit"; kind; code ] ->
      let k =
        match Kinds.refusal_kind_of_string kind with
        | Some k -> k
        | None -> failwith ("kinds_cells: unknown kind " ^ kind)
      in
      Alcotest.(check (option int))
        line
        (Some (int_of_string code))
        (Kinds.exit_of_kind k)
  | [ "kindorder"; order ] ->
      Alcotest.(check (list string))
        line (Oracle_fixture.csv order)
        (List.map Report.string_of_any_kind Report.kind_order)
  | _ -> Alcotest.failf "kinds_cells: malformed row %S" line

let cases =
  List.map
    (fun line -> Alcotest.test_case line `Quick (fun () -> check_table line))
    (List.filter
       (fun line ->
         match Oracle_fixture.fields line with
         | tag :: _ -> List.mem tag table_tags
         | [] -> false)
       (Oracle_fixture.rows "report-cases.txt"))

let suite = ("kinds", cases)
