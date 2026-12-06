(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* report_cells - the P1 report order, rendering, summary and marker cells.
   Licence: AGPL-3.0-or-later. README pointer: the what it checks section.
   Why: the expected output is captured from the reference tree. *)

open Trace_charter

type case = {
  name : string;
  slots : string list;
  findings : Report.finding list;
  witnesses : Report.witness list;
  refusal : Report.refusal_line option;
  summary_kinds : Report.any_kind list;
  lines : string list;
}

let empty_case name =
  {
    name;
    slots = [];
    findings = [];
    witnesses = [];
    refusal = None;
    summary_kinds = [];
    lines = [];
  }

let fault_kind name =
  match Kinds.fault_kind_of_string name with
  | Some k -> k
  | None -> failwith ("report_cells: unknown fault kind " ^ name)

let refusal_kind name =
  match Kinds.refusal_kind_of_string name with
  | Some k -> k
  | None -> failwith ("report_cells: unknown refusal kind " ^ name)

let any_kind name =
  match Kinds.fault_kind_of_string name with
  | Some k -> Report.Fault k
  | None -> (
      match Kinds.refusal_kind_of_string name with
      | Some k -> Report.Refusal k
      | None ->
          if name = "attest" then Report.Witness Kinds.Attest
          else failwith ("report_cells: unknown kind " ^ name))

let flush acc = function None -> acc | Some c -> c :: acc

let parse rows =
  let rec loop acc cur = function
    | [] -> List.rev (flush acc cur)
    | line :: rest -> (
        match Oracle_fixture.fields line with
        | [ "case"; name ] -> loop (flush acc cur) (Some (empty_case name)) rest
        | [ "slots"; slots ] -> (
            match cur with
            | Some c ->
                loop acc (Some { c with slots = Oracle_fixture.csv slots }) rest
            | None -> loop acc cur rest)
        | [ "finding"; kind; slot; source; line_no; subkind; message ] -> (
            match cur with
            | Some c ->
                let finding =
                  {
                    Report.kind = fault_kind kind;
                    slot;
                    subkind;
                    source;
                    line = int_of_string line_no;
                    message;
                  }
                in
                loop acc
                  (Some { c with findings = c.findings @ [ finding ] })
                  rest
            | None -> loop acc cur rest)
        | [ "witness"; kind; slot; source; line_no; duty ] -> (
            match (cur, kind) with
            | Some c, "attest" ->
                let witness =
                  {
                    Report.kind = Kinds.Attest;
                    slot;
                    source;
                    line = int_of_string line_no;
                    duty;
                  }
                in
                loop acc
                  (Some { c with witnesses = c.witnesses @ [ witness ] })
                  rest
            | _ -> loop acc cur rest)
        | [ "refusal"; kind; path; reason ] -> (
            match cur with
            | Some c ->
                let refusal =
                  { Report.kind = refusal_kind kind; path; reason }
                in
                loop acc (Some { c with refusal = Some refusal }) rest
            | None -> loop acc cur rest)
        | [ "summarykinds"; kinds ] -> (
            match cur with
            | Some c ->
                loop acc
                  (Some
                     {
                       c with
                       summary_kinds =
                         List.map any_kind (Oracle_fixture.csv kinds);
                     })
                  rest
            | None -> loop acc cur rest)
        | [ "line"; text ] -> (
            match cur with
            | Some c ->
                loop acc (Some { c with lines = c.lines @ [ text ] }) rest
            | None -> loop acc cur rest)
        | "endcase" :: _ -> loop (flush acc cur) None rest
        | _ -> loop acc cur rest)
  in
  loop [] None rows

let check_case case =
  if case.summary_kinds <> [] then
    Alcotest.(check (list string))
      case.name case.lines
      [ Report.summary_line case.summary_kinds ]
  else
    let result =
      {
        Report.slots = case.slots;
        findings = case.findings;
        witnesses = case.witnesses;
        refusal = case.refusal;
      }
    in
    Alcotest.(check (list string))
      case.name case.lines
      (Report.report_lines result)

let cases =
  List.map
    (fun case ->
      Alcotest.test_case case.name `Quick (fun () -> check_case case))
    (parse (Oracle_fixture.rows "report-cases.txt"))

let suite = ("report", cases)
