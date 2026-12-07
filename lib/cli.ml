(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* cli - the five verbs, the dispatch, the usage text and the exit codes.
   Licence: AGPL-3.0-or-later. README pointer: the using the checker section.
   Why: the charter's input contract names one run surface with four exit codes;
   this module composes it and dispatches the lock verbs. *)

type sink = string -> unit

let usage =
  "usage: trace-charter run <charter> <grammar> [class] [--sources <file>]\n\
  \       trace-charter check|record|frozen <charter> <grammar>\n\
  \       trace-charter review <charter> <grammar> <slot> <token>"

type class_run = {
  cr_findings : Report.finding list;
  cr_witnesses : Report.witness list;
}

let finding_of_sc0 (f : Parse.sc0_fault) =
  {
    Report.kind = Kinds.Slot;
    slot = f.Parse.sf_slot;
    subkind = f.Parse.sf_subkind;
    source = f.Parse.sf_source;
    line = f.Parse.sf_line;
    message = f.Parse.sf_message;
  }

let witness_of_sc0 (w : Parse.sc0_witness) =
  {
    Report.kind = Kinds.Attest;
    slot = w.Parse.sw_slot;
    source = w.Parse.sw_source;
    line = w.Parse.sw_line;
    duty = w.Parse.sw_duty;
  }

let class_findings text registry grammar =
  let klass =
    match Config.declaration text "document class" with
    | Some c -> c
    | None -> ""
  in
  let s0 = Parse.sc0 "charter" text registry klass in
  let s1 = Sc1.sc1 "charter" text registry klass in
  let dc = Config.document_config text grammar in
  let c1 = Classes.c1 "charter" dc in
  let c2 = Classes.c2 "charter" text dc in
  let c3 = Classes.c3 "charter" text dc in
  let c4 = Classes.c4 "charter" text dc in
  let c6 = Classes.c6 "charter" text dc in
  {
    cr_findings =
      List.map finding_of_sc0 s0.Parse.sr_faults
      @ s1.Sc1.s1_findings @ c1.Classes.c1_findings @ c2.Classes.c2_findings
      @ c3.Classes.c3_findings @ c4.Classes.c4_findings @ c6.Classes.c6_findings;
    cr_witnesses = List.map witness_of_sc0 s0.Parse.sr_witnesses;
  }

let report_of registry (result : Report.result) =
  let slots = match registry with Some r -> r.Config.slots | None -> [] in
  Report.report_text
    {
      Report.slots;
      findings = result.Report.findings;
      witnesses = result.Report.witnesses;
      refusal = result.Report.refusal;
    }

let report_of_checks registry (result : Report.result) checks =
  let slots = match registry with Some r -> r.Config.slots | None -> [] in
  Report.report_text_checks
    {
      Report.slots;
      findings = result.Report.findings;
      witnesses = result.Report.witnesses;
      refusal = result.Report.refusal;
    }
    checks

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

let verb_inputs charter grammar =
  let g =
    Input.guard
      {
        Input.charter;
        grammar;
        class_ = None;
        lock = None;
        pins = None;
        corpus_dir = None;
        extra_refusals = [];
      }
  in
  let charter_text = g.Input.charter_text in
  let rows =
    if g.Input.ok then
      match g.Input.registry with
      | Some r ->
          Parse.fill_rows r.Config.slots
            (Option.value ~default:"" g.Input.charter_text)
      | None -> []
    else []
  in
  let record_path =
    match charter_text with Some t -> Input.lock_path t charter | None -> None
  in
  let record_present =
    match record_path with
    | Some p -> Input.read_bytes p <> None
    | None -> false
  in
  let entries =
    if g.Input.ok && record_present then
      match record_path with
      | Some p -> (
          match Input.read_text p with
          | Some t -> (
              match Lock.read_record t with Some e -> e | None -> [])
          | None -> [])
      | None -> []
    else []
  in
  let record_refusal =
    if record_present then
      match record_path with
      | Some p -> Input.record_schema_refusal p
      | None -> None
    else None
  in
  let revision =
    match charter_text with
    | Some _ -> (
        match Input.read_bytes charter with
        | Some b -> Digest.sha256 b
        | None -> "")
    | None -> ""
  in
  {
    vi_boundary_refusal = g.Input.refusal;
    vi_boundary_exit = g.Input.exit;
    vi_charter_text = charter_text;
    vi_grammar_text = g.Input.grammar_text;
    vi_registry = g.Input.registry;
    vi_rows = rows;
    vi_record_path = record_path;
    vi_entries = entries;
    vi_record_refusal = record_refusal;
    vi_revision = revision;
  }

let boundary_refusal (v : verb_inputs) = v.vi_boundary_refusal
let refuse_record (v : verb_inputs) = v.vi_record_refusal

let refusal_line_of (r : Kinds.refusal) : Report.refusal_line =
  { Report.kind = r.Kinds.kind; path = r.Kinds.path; reason = r.Kinds.reason }

let empty_result ~refusal () : Report.result =
  {
    slots = [];
    findings = [];
    witnesses = [];
    refusal = Option.map refusal_line_of refusal;
  }

let report_boundary ~out (v : verb_inputs) refusal code =
  out (report_of v.vi_registry (empty_result ~refusal ()));
  code

let split_run_args rest =
  let rec loop class_ sources = function
    | [] -> (class_, sources)
    | "--sources" :: path :: more -> loop class_ (Some path) more
    | _ :: more when class_ <> None -> loop class_ sources more
    | c :: more -> loop (Some c) sources more
  in
  loop None None rest

let run_run ~out args =
  match args with
  | charter :: grammar :: rest ->
      let class_, sources_path = split_run_args rest in
      let g =
        Input.guard
          {
            Input.charter;
            grammar;
            class_;
            lock = None;
            pins = None;
            corpus_dir = None;
            extra_refusals = [];
          }
      in
      if g.Input.ok then (
        let registry =
          match g.Input.registry with Some r -> r | None -> Config.registry ""
        in
        let run =
          class_findings
            (Option.value ~default:"" g.Input.charter_text)
            registry
            (Option.value ~default:"" g.Input.grammar_text)
        in
        let result =
          empty_result ~refusal:None () |> fun r ->
          {
            r with
            Report.findings = run.cr_findings;
            witnesses = run.cr_witnesses;
          }
        in
        let checks =
          match sources_path with
          | None -> Some []
          | Some p -> (
              match Consistency.load_manifest p with
              | None -> None
              | Some m ->
                  let residue =
                    match
                      List.assoc_opt "residue" m.Consistency.m_documents
                    with
                    | Some _ -> Consistency.document m "residue"
                    | None -> ""
                  in
                  Some
                    (Consistency.run ~charter_name:charter
                       ~charter:(Option.value ~default:"" g.Input.charter_text)
                       ~residue_name:"residue" ~residue ~registry ~manifest:m))
        in
        (match checks with
        | None ->
            out
              (report_of g.Input.registry
                 (empty_result
                    ~refusal:
                      (Some
                         (Kinds.refusal ~kind:Kinds.Entry
                            ~stage:Kinds.Entry_stage
                            ~path:(Option.get sources_path)
                            ~reason:"the sources manifest did not load"))
                    ()));
            2
        | Some checks ->
            out (report_of_checks g.Input.registry result checks);
            0))
      else
        let result = empty_result ~refusal:g.Input.refusal () in
        out (report_of g.Input.registry result);
        g.Input.exit
  | _ -> 2

let run_check ~out args =
  match args with
  | charter :: grammar :: _ -> (
      let v = verb_inputs charter grammar in
      match boundary_refusal v with
      | Some br -> report_boundary ~out v (Some br) v.vi_boundary_exit
      | None -> (
          match refuse_record v with
          | Some rr -> report_boundary ~out v (Some rr) 2
          | None -> (
              match v.vi_registry with
              | None ->
                  out
                    (report_of None
                       (empty_result
                          ~refusal:
                            (Some
                               (Input.run_level charter
                                  "the run did not complete"))
                          ()));
                  3
              | Some registry ->
                  let r =
                    Lock.check ~source:charter ~entries:v.vi_entries
                      ~rows:v.vi_rows ()
                  in
                  let c5 =
                    Sc1.c5 charter
                      (Option.value ~default:"" v.vi_charter_text)
                      registry
                      (List.map
                         (fun (e : Lock.entry) ->
                           {
                             Sc1.ce_slot = e.Lock.en_slot;
                             ce_fill = e.Lock.en_fill;
                           })
                         v.vi_entries)
                  in
                  let pairs =
                    List.filter
                      (fun (f : Report.finding) -> f.Report.kind = Kinds.Pair)
                      c5.Sc1.c5_findings
                  in
                  out
                    (report_of v.vi_registry
                       {
                         Report.slots = [];
                         findings = r.Lock.ck_findings @ pairs;
                         witnesses = [];
                         refusal = None;
                       });
                  0)))
  | _ -> 2

let write_record path text =
  let oc = open_out_bin path in
  output_string oc text;
  close_out oc

let run_record ~out args =
  match args with
  | charter :: grammar :: _ -> (
      let v = verb_inputs charter grammar in
      match boundary_refusal v with
      | Some br -> report_boundary ~out v (Some br) v.vi_boundary_exit
      | None -> (
          match refuse_record v with
          | Some rr -> report_boundary ~out v (Some rr) 2
          | None -> (
              match v.vi_record_path with
              | None ->
                  out
                    (report_of v.vi_registry
                       (empty_result
                          ~refusal:
                            (Some
                               (Kinds.refusal ~kind:Kinds.Gate
                                  ~stage:Kinds.Post_parse_gate ~path:charter
                                  ~reason:"the charter declares no lock record"))
                          ()));
                  2
              | Some path ->
                  let r =
                    Lock.record ~source:charter ~entries:v.vi_entries
                      ~rows:v.vi_rows ~revision:v.vi_revision ()
                  in
                  write_record path r.Lock.rc_record_text;
                  out
                    (report_of v.vi_registry
                       {
                         Report.slots = [];
                         findings = [];
                         witnesses = r.Lock.rc_witnesses;
                         refusal = None;
                       });
                  0)))
  | _ -> 2

let run_review ~out args =
  match args with
  | charter :: grammar :: slot :: rest -> (
      let token = match rest with t :: _ -> t | [] -> "" in
      let v = verb_inputs charter grammar in
      match boundary_refusal v with
      | Some br -> report_boundary ~out v (Some br) v.vi_boundary_exit
      | None -> (
          match refuse_record v with
          | Some rr -> report_boundary ~out v (Some rr) 2
          | None -> (
              match v.vi_record_path with
              | None ->
                  out
                    (report_of v.vi_registry
                       (empty_result
                          ~refusal:
                            (Some
                               (Kinds.refusal ~kind:Kinds.Gate
                                  ~stage:Kinds.Post_parse_gate ~path:charter
                                  ~reason:"the charter declares no lock record"))
                          ()));
                  2
              | Some path -> (
                  try
                    let r =
                      Lock.review ~entries:v.vi_entries ~rows:v.vi_rows ~slot
                        ~token
                    in
                    write_record path r.Lock.rv_record_text;
                    out
                      (report_of v.vi_registry (empty_result ~refusal:None ()));
                    0
                  with Invalid_argument msg | Failure msg ->
                    out
                      (report_of v.vi_registry
                         (empty_result
                            ~refusal:
                              (Some
                                 (Kinds.refusal ~kind:Kinds.Gate
                                    ~stage:Kinds.Post_parse_gate ~path
                                    ~reason:msg))
                            ()));
                    2))))
  | _ -> 2

let run_frozen ~out args =
  match args with
  | charter :: grammar :: _ -> (
      let v = verb_inputs charter grammar in
      match boundary_refusal v with
      | Some br -> report_boundary ~out v (Some br) v.vi_boundary_exit
      | None -> (
          match refuse_record v with
          | Some rr -> report_boundary ~out v (Some rr) 2
          | None -> (
              let r =
                Lock.frozen ~source:charter ~entries:v.vi_entries
                  ~rows:v.vi_rows ~record_:v.vi_record_path ()
              in
              match r.Lock.fz_refusal with
              | Some refusal ->
                  out
                    (report_of v.vi_registry
                       (empty_result ~refusal:(Some refusal) ()));
                  2
              | None ->
                  out (report_of v.vi_registry (empty_result ~refusal:None ()));
                  0)))
  | _ -> 2

let dispatch ~out ~err args =
  let arity n = List.length args >= n + 1 in
  match args with
  | [] ->
      err usage;
      2
  | verb :: rest -> (
      match verb with
      | "run" when arity 2 -> run_run ~out rest
      | "check" when arity 2 -> run_check ~out rest
      | "record" when arity 2 -> run_record ~out rest
      | "review" when arity 4 -> run_review ~out rest
      | "frozen" when arity 2 -> run_frozen ~out rest
      | _ ->
          err usage;
          2)
