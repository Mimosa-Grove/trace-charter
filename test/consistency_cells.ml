(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* consistency_cells - the five-state calibration of the eight checks.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: the battery chain recorded findings at five qocq charter states. Each
   cell replays one state and asserts the class-matched CHECK lines. The
   settled state asserts zero CHECK lines, the precision leg. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "consistency_cells: repository root not found"
  else if Sys.file_exists (Filename.concat dir "fixtures") then dir
  else find_root (Filename.dirname dir) (fuel - 1)

let cal_dir =
  Filename.concat (find_root (Sys.getcwd ()) 8) "tests/calibration/qocq"

let read path =
  let ic = open_in_bin path in
  let n = in_channel_length ic in
  let s = really_input_string ic n in
  close_in ic;
  s

let grammar = read (Filename.concat cal_dir "grammar-0.1.0.md")
let registry = Config.registry grammar

let manifest =
  match Consistency.load_manifest (Filename.concat cal_dir "sources.jdn") with
  | Some m -> m
  | None -> failwith "consistency_cells: the sources manifest did not load"

let checks state =
  let charter = read (Filename.concat cal_dir ("charter-" ^ state ^ ".md")) in
  let residue = read (Filename.concat cal_dir ("residue-" ^ state ^ ".md")) in
  Consistency.run
    ~charter_name:("charter-" ^ state ^ ".md")
    ~charter
    ~residue_name:("residue-" ^ state ^ ".md")
    ~residue ~registry ~manifest

let has checks class_ fragment =
  List.exists
    (fun (c : Report.check) ->
      c.Report.ch_class = class_
      && (Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot)))
    checks

let assert_has state checks class_ fragment =
  Alcotest.(check bool)
    (Printf.sprintf "%s: %s: %s" state class_ fragment)
    true
    (has checks class_ fragment)

let ab31590 () =
  let c = checks "ab31590" in
  assert_has "ab31590" c "duplicate-membership" "QGS-010";
  assert_has "ab31590" c "coverage-completeness" "tuples";
  assert_has "ab31590" c "coverage-completeness" "get()";
  assert_has "ab31590" c "coverage-completeness" "Option[";
  assert_has "ab31590" c "citation-resolution" "QGS-014";
  assert_has "ab31590" c "citation-resolution" "the assume census";
  assert_has "ab31590" c "citation-resolution" "GOT-S02a";
  assert_has "ab31590" c "disposition-uniqueness" "the per-spec strengthening";
  assert_has "ab31590" c "binding-resolution" "GOT-S07";
  assert_has "ab31590" c "binding-resolution" "GOT-S06";
  assert_has "ab31590" c "binding-resolution" "GOT-S03";
  assert_has "ab31590" c "binding-resolution" "GOT-S09";
  assert_has "ab31590" c "binding-resolution" "GOT-S13";
  assert_has "ab31590" c "tension-detection" "the showcase order";
  assert_has "ab31590" c "deviation-markers" "nondeterministic draws";
  assert_has "ab31590" c "self-consistent-evidence" "D8"

let a988d98 () =
  let c = checks "a988d98" in
  assert_has "a988d98" c "disposition-uniqueness" "a temporal item is deferred";
  assert_has "a988d98" c "disposition-uniqueness" "no row carries the item";
  assert_has "a988d98" c "self-consistent-evidence" "claims a tool pin";
  assert_has "a988d98" c "citation-resolution" "carries ranking";
  assert_has "a988d98" c "coverage-completeness" "values()";
  assert_has "a988d98" c "binding-resolution" "empty reason cell"

let f63fa010 () =
  let c = checks "63fa010" in
  assert_has "63fa010" c "disposition-uniqueness" "no row carries the item";
  assert_has "63fa010" c "disposition-uniqueness" "names one owner";
  assert_has "63fa010" c "disposition-uniqueness"
    "scope axis names a deferred item";
  assert_has "63fa010" c "duplicate-membership" "QGS-010";
  assert_has "63fa010" c "citation-resolution" "completeness matrix";
  assert_has "63fa010" c "binding-resolution" "residue location decision"

let cba8ca8 () =
  let c = checks "cba8ca8" in
  assert_has "cba8ca8" c "coverage-completeness" "boundary sentence";
  assert_has "cba8ca8" c "citation-resolution" "one ranked code per file"

let settled () =
  let c = checks "059701d" in
  Alcotest.(check int)
    "the settled charter carries no CHECK line" 0 (List.length c)

let class_sweep () =
  let classes =
    List.concat_map
      (fun state ->
        List.map (fun (c : Report.check) -> c.Report.ch_class) (checks state))
      [ "ab31590"; "a988d98"; "63fa010"; "cba8ca8" ]
  in
  let expected =
    [
      "duplicate-membership";
      "coverage-completeness";
      "citation-resolution";
      "disposition-uniqueness";
      "binding-resolution";
      "tension-detection";
      "deviation-markers";
      "self-consistent-evidence";
    ]
  in
  List.iter
    (fun class_ ->
      Alcotest.(check bool)
        (class_ ^ " reproduces at least one recorded finding")
        true (List.mem class_ classes))
    expected

(* ---------- synthetic-edge cells ---------- *)

let temp_dir = Filename.temp_dir "trace-charter-consistency" ""

let write_temp dir name content =
  let p = Filename.concat dir name in
  let oc = open_out_bin p in
  output_string oc content;
  close_out oc;
  p

let check_count checks fragment =
  List.length
    (List.filter
       (fun (c : Report.check) ->
         Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot))
       checks)

let synth_manifest dir tables documents =
  write_temp dir "sources.jdn"
    (Printf.sprintf "{:root \".\" :documents {%s} :tables [%s]}" documents
       tables)

let synth_charter () =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | QGS-999 |\n\
   | cap b | text | QGS-999 |\n\n\
   ## 8. The exclusions\n\n\
   The temporal layer is not a non-goal. The Y layer is a non-goal.\n"

let synth_residue () =
  "## 1. The residue\n\n\
   | item | a | b | status |\n\
   | --- | --- | --- | --- |\n\
   | always | x | y | deferred |\n"

let synth_setup dir =
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  ()

let synth_checks dir charter residue =
  synth_setup dir;
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the synthetic manifest did not load"
  in
  Consistency.run ~charter_name:"synthetic-charter.md" ~charter
    ~residue_name:"synthetic-residue.md" ~residue ~registry ~manifest

(* One capability table carries the decision register the pin guard reads. *)
let synth_charter_pins () =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | QGS-999 |\n\n\
   ## 13. The pins\n\n\
   | id | decision | axis | criterion | verdict | citation |\n\
   | --- | --- | --- | --- | --- | --- |\n\
   | D1 | the layer is a non-goal | x | none | none | P15 |\n"

let edges () =
  let dir = Filename.concat temp_dir "edges" in
  Sys.mkdir dir 0o755;
  let c = synth_checks dir (synth_charter ()) (synth_residue ()) in
  Alcotest.(check int)
    "the unknown id resolves once" 1 (check_count c "QGS-999")

let truncation () =
  let dir = Filename.concat temp_dir "truncation" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-123\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | QGS-1234 |\n"
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the truncation manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"synthetic-residue.md" ~residue:"" ~registry ~manifest
  in
  Alcotest.(check int)
    "the long id fails to resolve instead of crediting its prefix" 1
    (check_count c "QGS-1234")

(* The two-digit-pin cell: a two-digit pin id reads as a pin reference
   (QCI-004; the one-digit scanner is the strong arm's finding). *)
let pin_guard () =
  let dir = Filename.concat temp_dir "pin-guard" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the pin-guard manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md"
      ~charter:(synth_charter_pins ()) ~residue_name:"synthetic-residue.md"
      ~residue:"" ~registry ~manifest
  in
  Alcotest.(check bool)
    "a two-digit pin form reads as a pin reference" false
    (has c "self-consistent-evidence" "does not declare")

let negation () =
  let dir = Filename.concat temp_dir "negation" in
  Sys.mkdir dir 0o755;
  let c = synth_checks dir (synth_charter ()) (synth_residue ()) in
  Alcotest.(check bool)
    "not a non-goal is not read as an exclusion" false
    (has c "disposition-uniqueness" "a temporal item is deferred")

let load_problems () =
  let dir = Filename.concat temp_dir "load-problems" in
  Sys.mkdir dir 0o755;
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings-GONE.tsv\" :columns [\"id\"]}" ""
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the load-problems manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md"
      ~charter:(synth_charter ()) ~residue_name:"synthetic-residue.md"
      ~residue:"" ~registry ~manifest
  in
  Alcotest.(check bool)
    "a vanished table file is named" true
    (has c "citation-resolution" "findings-GONE.tsv");
  Alcotest.(check bool)
    "a missing residue document is named" true
    (has c "citation-resolution" "names no residue document");
  Alcotest.(check bool)
    "the empty findings table fires no resolution cascade" false
    (has c "citation-resolution" "does not resolve")

(* The negation-family cell: a negated scope phrase is no claim, so a
   section 8 exclusion makes no false conflict. Probe N1. *)
let negation_family () =
  let dir = Filename.concat temp_dir "negation-family" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: the showcase order is not deferred, and the per-spec \
     strengthening is never in scope | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     The showcase order is out of scope. The per-spec strengthening is a \
     non-goal.\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "a negated scope phrase makes no false conflict" false
    (has c "disposition-uniqueness" "two dispositions")

(* The malformed-entry cell: a table entry with no name records one
   problem line and degrades without a flood. Probe N2. *)
let malformed_entry () =
  let dir = Filename.concat temp_dir "malformed-entry" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ = write_temp dir "residue.md" "## 1. The residue\n" in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | QGS-001 |\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\"]}"
      ":residue \"residue.md\""
  in
  let good =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the good manifest did not load"
  in
  let g =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest:good
  in
  Alcotest.(check bool)
    "the good manifest carries no problem line" false
    (has g "citation-resolution" "the manifest");
  let _ =
    synth_manifest dir "{:path \"findings.tsv\" :columns [\"id\"]}"
      ":residue \"residue.md\""
  in
  let bad =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the malformed manifest did not load"
  in
  let b =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest:bad
  in
  Alcotest.(check int)
    "the malformed entry names one problem line" 1
    (check_count b "carries no name");
  Alcotest.(check int)
    "the malformed entry degrades without a flood" 1
    (check_count b "does not resolve");
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\"]}"
      ":residue 5"
  in
  let docbad =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the document-value manifest did not load"
  in
  let d =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest:docbad
  in
  Alcotest.(check int)
    "a document entry that is not a path names one problem line" 1
    (check_count d "is not a path")

(* The duplicate-count cell: two mentions of one id in one row count as
   one residue row. Probe N3. *)
let duplicate_row_count () =
  let dir = Filename.concat temp_dir "duplicate-rows" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | the shared capability | text | none |\n\n\
     - QGS-001: the shared capability\n"
  in
  let residue =
    "## 1. The residue\n\n\
     | item | a | b | status |\n\
     | --- | --- | --- | --- |\n\
     | row one | QGS-001 | QGS-001 | none |\n"
  in
  let c = synth_checks dir charter residue in
  Alcotest.(check bool)
    "two mentions in one row count as one row" true
    (has c "duplicate-membership" "appears on 1 residue row(s)");
  Alcotest.(check bool)
    "the row count is not the mention count" false
    (has c "duplicate-membership" "appears on 2 residue row(s)")

(* The compound-negation cell: a status phrase negated through an
   intervening adverb or filler is no claim, so the section 8 exclusions
   make no false conflict. Probe C1. *)
let negation_compounds () =
  let dir = Filename.concat temp_dir "negation-compounds" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: the showcase order is not currently deferred, and the \
     fast path is not in the non-goal, and the per-spec strengthening is no \
     longer a non-goal | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     The showcase order is out of scope. The fast path is out of scope. The \
     per-spec strengthening is out of scope.\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "a compound negation makes no false conflict" false
    (has c "disposition-uniqueness" "two dispositions")

(* The pin-negation cell: a negated pin claim fires no pin check. Probe
   C2. *)
let pin_negation () =
  let dir = Filename.concat temp_dir "pin-negation" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S13 | pins: the qocq tool and the Quint producer are never pinned \
     by this charter, and section 13 carries no pin rows | agent; section 13 | \
     FILLED |\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "a negated pin claim fires no pin check" false
    (has c "self-consistent-evidence" "claims a tool pin")

(* The manifest-shapes cell: a whole-section value with the wrong shape
   records one problem line naming the cause, a column entry that is not
   a name records one problem line and fires no cascade. Probe C3. *)
let manifest_shapes () =
  let dir = Filename.concat temp_dir "manifest-shapes" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ = write_temp dir "residue.md" "## 1. The residue\n" in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | QGS-001 |\n"
  in
  let run_with () =
    let manifest =
      match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
      | Some m -> m
      | None -> failwith "the manifest-shapes manifest did not load"
    in
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest
  in
  let _ =
    write_temp dir "sources.jdn"
      "{:root \".\" :documents {:residue \"residue.md\"} :tables \
       \"findings.tsv\"}"
  in
  let c1 = run_with () in
  Alcotest.(check int)
    "a tables value that is not a list names one problem" 1
    (check_count c1 "is not a list");
  let _ =
    write_temp dir "sources.jdn" "{:root \".\" :documents [1 2] :tables []}"
  in
  let c2 = run_with () in
  Alcotest.(check int)
    "a documents value that is not a map names one problem" 1
    (check_count c2 "is not a map");
  Alcotest.(check int)
    "a malformed documents value names no false residue problem" 0
    (check_count c2 "names no residue document");
  let _ =
    write_temp dir "sources.jdn"
      "{:root \".\" :documents {:residue \"residue.md\"} :tables [{:name \
       \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" 9 \
       \"constructs\"]}]}"
  in
  let c3 = run_with () in
  Alcotest.(check int)
    "a column entry that is not a name records one problem" 1
    (check_count c3 "is not a name");
  Alcotest.(check int)
    "the broken columns fire no coverage cascade" 0
    (check_count c3 "is a survey finding and no capability row")

(* The decls-vanished cell: a vanished decls table records its problem
   line and fires no misattributed file check. Probe C4. *)
let decls_vanished () =
  let dir = Filename.concat temp_dir "decls-vanished" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tmodule\n"
  in
  let _ = write_temp dir "attribution.tsv" "module\n" in
  let _ =
    write_temp dir "census-constructs.tsv"
      "specs/hotshot/other.qnt\tmodule\t5\n"
  in
  let _ =
    write_temp dir "census-decls-hotshot.tsv"
      "specs/hotshot/communication.qnt\tmodule\t1\n"
  in
  let residue =
    "## 1. The hotshot residue\n\n\
     | item | a | b | status |\n\
     | --- | --- | --- | --- |\n\
     | row one | QGS-001 | specs/hotshot/communication.qnt | deferred |\n"
  in
  let _ = write_temp dir "residue.md" residue in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n"
  in
  let tables good =
    Printf.sprintf
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]} {:name \"attribution\" :path \
       \"attribution.tsv\" :columns [\"construct\"]} {:name \"census\" :path \
       \"census-constructs.tsv\" :columns [\"file\" \"construct\" \"count\"]} \
       {:name \"decls-hotshot\" :path \"%s\" :columns [\"file\" \"kind\" \
       \"count\"]}"
      (if good then "census-decls-hotshot.tsv" else "census-decls-GONE.tsv")
  in
  let run_with tables =
    let _ = synth_manifest dir tables ":residue \"residue.md\"" in
    let manifest =
      match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
      | Some m -> m
      | None -> failwith "the decls-vanished manifest did not load"
    in
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue ~registry ~manifest
  in
  let good = run_with (tables true) in
  Alcotest.(check int)
    "the present decls table fires no check" 0 (List.length good);
  let bad = run_with (tables false) in
  Alcotest.(check int)
    "a vanished decls table is named" 1
    (check_count bad "census-decls-GONE.tsv");
  Alcotest.(check int)
    "the vanished decls table fires no attribution check" 0
    (check_count bad "names no file that the census attributes")

(* The multi-word-negation cell: a status phrase under a multi-word or
   unlisted negation is no claim, so the section 8 exclusion makes no
   false conflict (QCI-001; probes D1f, D1g, D2d, D2g). The bare forms
   of probes D1a to D1d and D2f stay the controls. *)
let negation_multiword () =
  let forms =
    [
      "the showcase order is at present not deferred";
      "the showcase order is by design not deferred";
      "the showcase order is by no means deferred";
      "the showcase order is under no circumstances deferred";
      "the showcase order is nowhere deferred";
      "the showcase order is no longer deferred";
      "the showcase order is neither deferred nor excluded";
    ]
  in
  List.iteri
    (fun i scope ->
      let dir = Filename.concat temp_dir (Printf.sprintf "neg-mw-%d" i) in
      Sys.mkdir dir 0o755;
      let charter =
        Printf.sprintf
          "## 2. The stack\n\n\
           | capability | admits | evidence |\n\
           | --- | --- | --- |\n\
           | cap a | text | none |\n\n\
           | GOT-S21 | scope: %s | agent; section 1 | FILLED |\n\n\
           ## 8. The exclusions\n\n\
           The showcase order is out of scope.\n"
          scope
      in
      let c = synth_checks dir charter (synth_residue ()) in
      Alcotest.(check bool)
        (Printf.sprintf "the negated scope form %s makes no conflict" scope)
        false
        (has c "disposition-uniqueness" "two dispositions"))
    forms

(* The negation-after cell: a trailing negated phrase does not erase the
   unnegated claim in the same value (QCI-001; probe D2c). The deferred
   claim stands and the conflict with section 8 fires. *)
let negation_after () =
  let dir = Filename.concat temp_dir "negation-after" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: the showcase order is deferred, not out of scope | \
     agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     The showcase order is out of scope.\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "the unnegated claim survives the trailing negated phrase" true
    (has c "disposition-uniqueness" "two dispositions")

(* The per-clause cell: one negated clause drops no later affirmative
   clause's claim (QCI-002; probe D2e). The semicolon splits the scope
   value like the comma and the "and". *)
let negation_per_clause () =
  let dir = Filename.concat temp_dir "negation-per-clause" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: the fast path is not deferred; the showcase order is \
     deferred | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     The showcase order is out of scope.\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "the affirmative clause's claim survives the negated clause" true
    (has c "disposition-uniqueness" "two dispositions")

(* The pin-neighbour cell: an unpinned neighbour drops no unnegated pin
   claim in the same value (QCI-003; probe D3a). *)
let pin_neighbor_claim () =
  let dir = Filename.concat temp_dir "pin-neighbor" in
  Sys.mkdir dir 0o755;
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S13 | pins: the qocq tool is unpinned and the Quint producer is \
     pinned by version | agent; section 13 | FILLED |\n"
  in
  let c = synth_checks dir charter (synth_residue ()) in
  Alcotest.(check bool)
    "the unnegated pin claim survives the unpinned neighbour" true
    (has c "self-consistent-evidence" "claims a tool pin")

(* The pin-claim differential (QCK4-101): the pin reader is the second
   negation surface, so every contraction lexeme and its spelled form
   classify identically in the pin class. The spelled form is the control;
   a divergence is the mis-scan the raw form makes. *)
let pin_charter value =
  "## 2. The stack\n\n\
   | capability | admits | evidence |\n\
   | --- | --- | --- |\n\
   | cap a | text | none |\n\n\
   | GOT-S14 | oracle: external; unit: values. " ^ value
  ^ " | agent; section 13 | FILLED |\n\n\
     ## 13. Pins and sources\n\n\
     | pin | revision | blob or commit |\n\
     | --- | --- | --- |\n\
     | P1 the grammar | 0.1.0 | abc |\n"

let pin_differential name pairs =
  let dir = Filename.concat temp_dir name in
  Sys.mkdir dir 0o755;
  List.iter
    (fun (c, spelled) ->
      let raw =
        has
          (synth_checks dir
             (pin_charter
                (Printf.sprintf "the tool %s pinned by this charter" c))
             (synth_residue ()))
          "self-consistent-evidence" "claims a tool pin"
      in
      let control =
        has
          (synth_checks dir
             (pin_charter
                (Printf.sprintf "the tool %s pinned by this charter" spelled))
             (synth_residue ()))
          "self-consistent-evidence" "claims a tool pin"
      in
      Alcotest.(check bool)
        (Printf.sprintf "the pin class reads %s as %s" c spelled)
        control raw)
    pairs

let pin_contraction_differential () =
  pin_differential "pin-differential" Lexicon.contractions

(* The missing-contraction differential (QCK4-104): the six negation
   contractions the table misses. At the pre-landing tip the raw form
   mis-scans in the pin class where the spelled form does not; after the
   rows land the two classify identically. *)
let pin_missing_contraction_differential () =
  pin_differential "pin-missing-differential"
    [
      ("needn't", "need not");
      ("mightn't", "might not");
      ("oughtn't", "ought not");
      ("daren't", "dare not");
      ("shan't", "shall not");
      ("ain't", "am not");
    ]

(* The token-boundary cell: an id inside a longer token is no id (QCI-004;
   probes D6a, D7a). "MQGS-999" hides no survey id, "see SP1" hides no
   pin id. *)
let token_boundaries () =
  let dir = Filename.concat temp_dir "token-boundaries" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ""
  in
  let run_with charter =
    let manifest =
      match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
      | Some m -> m
      | None -> failwith "the token-boundary manifest did not load"
    in
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"synthetic-residue.md" ~residue:"" ~registry ~manifest
  in
  let c1 =
    run_with
      "## 2. The stack\n\n\
       | capability | admits | evidence |\n\
       | --- | --- | --- |\n\
       | cap a | text | MQGS-999 |\n"
  in
  Alcotest.(check int)
    "an id inside a longer token names no false resolution" 0
    (check_count c1 "does not resolve");
  let decision citation =
    Printf.sprintf
      "## 2. The stack\n\n\
       | capability | admits | evidence |\n\
       | --- | --- | --- |\n\
       | cap a | text | none |\n\n\
       ## 13. The pins\n\n\
       | id | decision | axis | criterion | verdict | citation |\n\
       | --- | --- | --- | --- | --- | --- |\n\
       | D1 | the layer is a non-goal | x | none | none | %s |\n"
      citation
  in
  let c2 = run_with (decision "see SP1") in
  Alcotest.(check bool)
    "a pin-shaped fragment inside a longer token declares nothing" true
    (has c2 "self-consistent-evidence" "does not declare")

(* The column-shift cell: a table with a broken column records one
   problem and no consumer reads the table (QCI-005; probe D4). *)
let column_shift () =
  let dir = Filename.concat temp_dir "column-shift" in
  Sys.mkdir dir 0o755;
  let _ = write_temp dir "deps.tsv" "the set\tsomething\tzzz\tcap a\n" in
  let _ = write_temp dir "residue.md" "## 1. The residue\n" in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n"
  in
  let _ =
    write_temp dir "sources.jdn"
      "{:root \".\" :documents {:residue \"residue.md\"} :tables [{:name \
       \"dependencies\" :path \"deps.tsv\" :columns [\"set\" 9 \"dependency\" \
       \"covering_surface\"]}]}"
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the column-shift manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest
  in
  Alcotest.(check int)
    "the broken column records one problem" 1
    (check_count c "is not a name");
  Alcotest.(check int)
    "the shifted columns fire no coverage check" 0
    (check_count c "and no capability row")

(* The unnamed-decls cell: a decls table entry with no name records one
   problem and the decls consumers skip (QCI-006; probe D5b). *)
let decls_unnamed () =
  let dir = Filename.concat temp_dir "decls-unnamed" in
  Sys.mkdir dir 0o755;
  let _ =
    write_temp dir "findings.tsv" "QGS-001\tthe surface\tinstrument\tmodule\n"
  in
  let _ = write_temp dir "attribution.tsv" "module\n" in
  let _ =
    write_temp dir "census-constructs.tsv"
      "specs/hotshot/other.qnt\tmodule\t5\n"
  in
  let _ =
    write_temp dir "census-decls-hotshot.tsv"
      "specs/hotshot/communication.qnt\tmodule\t1\n"
  in
  let residue =
    "## 1. The hotshot residue\n\n\
     | item | a | b | status |\n\
     | --- | --- | --- | --- |\n\
     | row one | QGS-001 | specs/hotshot/communication.qnt | deferred |\n"
  in
  let _ = write_temp dir "residue.md" residue in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]} {:name \"attribution\" :path \
       \"attribution.tsv\" :columns [\"construct\"]} {:name \"census\" :path \
       \"census-constructs.tsv\" :columns [\"file\" \"construct\" \"count\"]} \
       {:path \"census-decls-hotshot.tsv\" :columns [\"file\" \"kind\" \
       \"count\"]}"
      ":residue \"residue.md\""
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the unnamed-decls manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue ~registry ~manifest
  in
  Alcotest.(check int)
    "the unnamed table entry records one problem" 1
    (check_count c "carries no name");
  Alcotest.(check int)
    "the unnamed table entry fires no attribution check" 0
    (check_count c "names no file that the census attributes")

(* The under-filled-row cell: a row with fewer cells than declared
   columns records one problem and no consumer reads the table (QCI-007;
   probe D10). *)
let underfilled_row () =
  let dir = Filename.concat temp_dir "underfilled-row" in
  Sys.mkdir dir 0o755;
  let _ = write_temp dir "findings.tsv" "QGS-001\n" in
  let _ = write_temp dir "residue.md" "## 1. The residue\n" in
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n"
  in
  let _ =
    synth_manifest dir
      "{:name \"findings\" :path \"findings.tsv\" :columns [\"id\" \"surface\" \
       \"disposition\" \"constructs\"]}"
      ":residue \"residue.md\""
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the under-filled-row manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md" ~charter
      ~residue_name:"residue.md" ~residue:"" ~registry ~manifest
  in
  Alcotest.(check int)
    "the under-filled row records one problem" 1
    (check_count c "cells for 4 declared columns");
  Alcotest.(check int)
    "the under-filled row fires no coverage check" 0
    (check_count c "is a survey finding and no capability row")

(* One scope fill row against one section 8 sentence. *)
let scope_charter scope s8 =
  Printf.sprintf
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     | GOT-S21 | scope: %s | agent; section 1 | FILLED |\n\n\
     ## 8. The exclusions\n\n\
     %s\n"
    scope s8

(* The section-8 clause cell: the clause split of the scope value (QCI-002)
   governs every claim reader (QCK-001). A later clause's status phrase
   attaches to its own subject, not to the sentence's first subject. *)
let clause_split_s8 () =
  let scope = "the showcase order is deferred with owner the project owner" in
  let sentences =
    [
      "The showcase order is not deferred; the fallback is out of scope.";
      "The showcase order is deferred and the fallback is out of scope.";
      "The showcase order is deferred; the fallback is out of scope.";
    ]
  in
  List.iteri
    (fun i s8 ->
      let dir = Filename.concat temp_dir (Printf.sprintf "clause-s8-%d" i) in
      Sys.mkdir dir 0o755;
      let c = synth_checks dir (scope_charter scope s8) (synth_residue ()) in
      Alcotest.(check int)
        (Printf.sprintf "the later clause names no conflict in %d" (i + 1))
        0
        (check_count c "two dispositions"))
    sentences

(* The inline-owner cell: a deferral whose value names its owner inline
   ("deferred with owner the project owner") is not "no sentence names its
   owner" (QCK-002). The axis-list form with no owner prose stays flagged. *)
let owner_inline () =
  let dir = Filename.concat temp_dir "owner-inline" in
  Sys.mkdir dir 0o755;
  let c =
    synth_checks dir
      (scope_charter
         "the showcase order is deferred with owner the project owner"
         "The showcase order is out of scope.")
      (synth_residue ())
  in
  Alcotest.(check int)
    "the inline owner form names no owner check" 0
    (check_count c "no sentence names its owner");
  let dir2 = Filename.concat temp_dir "owner-inline-axis" in
  Sys.mkdir dir2 0o755;
  let c2 =
    synth_checks dir2
      (scope_charter
         "in scope, non-goal, deferred with owner; routing: named owner. \
          The           capability stack is in scope."
         "The showcase order is out of scope.")
      (synth_residue ())
  in
  Alcotest.(check int)
    "the axis list with no owner prose stays flagged" 1
    (check_count c2 "no sentence names its owner")

(* The preposition cell: the derived multi-word form covers the closed
   class of English prepositions (QCK-003). "amid no consensus deferred"
   is a negation, not a claim. *)
let prep_forms () =
  let forms =
    [ "amid no consensus"; "despite no mandate"; "absent no ruling" ]
  in
  List.iteri
    (fun i form ->
      let dir = Filename.concat temp_dir (Printf.sprintf "prep-%d" i) in
      Sys.mkdir dir 0o755;
      let scope = Printf.sprintf "the showcase order is %s deferred" form in
      let c =
        synth_checks dir
          (scope_charter scope "The showcase order is out of scope.")
          (synth_residue ())
      in
      Alcotest.(check int)
        (Printf.sprintf "the %s form makes no conflict" form)
        0
        (check_count c "two dispositions"))
    forms

(* The second-hedge cell: the window drops every hedge word, so the
   recorded one-hedge boundary form reads negated (QCK-004;
   "under no circumstances whatsoever deferred" is a negation). *)
let hedge_whatsoever () =
  let forms =
    [ "under no circumstances whatsoever"; "by no means whatsoever" ]
  in
  List.iteri
    (fun i form ->
      let dir = Filename.concat temp_dir (Printf.sprintf "hedge-%d" i) in
      Sys.mkdir dir 0o755;
      let scope = Printf.sprintf "the showcase order is %s deferred" form in
      let c =
        synth_checks dir
          (scope_charter scope "The showcase order is out of scope.")
          (synth_residue ())
      in
      Alcotest.(check int)
        (Printf.sprintf "the %s form makes no conflict" form)
        0
        (check_count c "two dispositions"))
    forms

(* The non-path-root cell: a root value that is not a path records one
   problem (QCI-007; probe D11). *)
let non_path_root () =
  let dir = Filename.concat temp_dir "non-path-root" in
  Sys.mkdir dir 0o755;
  let _ = write_temp dir "residue.md" "## 1. The residue\n" in
  let _ =
    write_temp dir "sources.jdn"
      "{:root 7 :documents {:residue \"residue.md\"} :tables []}"
  in
  let manifest =
    match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
    | Some m -> m
    | None -> failwith "the non-path-root manifest did not load"
  in
  let c =
    Consistency.run ~charter_name:"synthetic-charter.md"
      ~charter:(synth_charter ()) ~residue_name:"residue.md" ~residue:""
      ~registry ~manifest
  in
  Alcotest.(check bool)
    "a root value that is not a path is named" true
    (has c "citation-resolution" "root value is not a path")

let render () =
  let check =
    {
      Report.ch_class = "coverage-completeness";
      ch_slot = "tuples";
      ch_source = "charter.md";
      ch_line = 7;
      ch_message = "a census item is not carried";
    }
  in
  let text =
    Report.report_text_checks
      { Report.slots = []; findings = []; witnesses = []; refusal = None }
      [ check ]
  in
  Alcotest.(check bool)
    "the check line renders" true
    (Option.is_some
       (Config.find_sub "CHECK coverage-completeness charter.md:7" text));
  Alcotest.(check bool)
    "the summary counts checks" true
    (Option.is_some (Config.find_sub "check=1" text));
  Alcotest.(check bool)
    "the summary is not doubled" false
    (Option.is_some (Config.find_sub "SUMMARY SUMMARY" text))

let suite =
  ( "consistency",
    [
      Alcotest.test_case "ab31590, the nine catchable TCA findings" `Quick
        ab31590;
      Alcotest.test_case "a988d98, the TCB findings" `Quick a988d98;
      Alcotest.test_case "63fa010, the TCC findings" `Quick f63fa010;
      Alcotest.test_case "cba8ca8, the TCD findings" `Quick cba8ca8;
      Alcotest.test_case "059701d, the precision leg" `Quick settled;
      Alcotest.test_case "every class reproduces a recorded finding" `Quick
        class_sweep;
      Alcotest.test_case "the CHECK line and the summary" `Quick render;
      Alcotest.test_case "an unknown id cited twice resolves once" `Quick edges;
      Alcotest.test_case "a long id is not credited to its prefix" `Quick
        truncation;
      Alcotest.test_case "a two-digit pin form reads as a pin reference" `Quick
        pin_guard;
      Alcotest.test_case "not a non-goal is not an exclusion" `Quick negation;
      Alcotest.test_case "vanished sources are named" `Quick load_problems;
      Alcotest.test_case "the negated scope forms make no conflict" `Quick
        negation_family;
      Alcotest.test_case "a malformed table entry names one problem line" `Quick
        malformed_entry;
      Alcotest.test_case "two mentions in one row count as one row" `Quick
        duplicate_row_count;
      Alcotest.test_case "a compound negation makes no conflict" `Quick
        negation_compounds;
      Alcotest.test_case "a negated pin claim fires no pin check" `Quick
        pin_negation;
      Alcotest.test_case "a wrong-shape manifest section names one problem"
        `Quick manifest_shapes;
      Alcotest.test_case "a vanished decls table fires no attribution check"
        `Quick decls_vanished;
      Alcotest.test_case "a multi-word negation makes no conflict" `Quick
        negation_multiword;
      Alcotest.test_case
        "the unnegated claim survives a trailing negated phrase" `Quick
        negation_after;
      Alcotest.test_case "the affirmative clause survives a negated clause"
        `Quick negation_per_clause;
      Alcotest.test_case
        "the unnegated pin claim survives an unpinned neighbour" `Quick
        pin_neighbor_claim;
      Alcotest.test_case "ids inside longer tokens name nothing" `Quick
        token_boundaries;
      Alcotest.test_case
        "a broken column names one problem and no consumer reads the table"
        `Quick column_shift;
      Alcotest.test_case "an unnamed table entry skips the decls consumers"
        `Quick decls_unnamed;
      Alcotest.test_case
        "an under-filled row names one problem and no consumer reads the table"
        `Quick underfilled_row;
      Alcotest.test_case "a non-path root is named" `Quick non_path_root;
      Alcotest.test_case "the derived negation covers the preposition class"
        `Quick prep_forms;
      Alcotest.test_case "the window drops a second hedge word" `Quick
        hedge_whatsoever;
      Alcotest.test_case
        "a deferral that names its owner inline fires no owner check" `Quick
        owner_inline;
      Alcotest.test_case "a section 8 later clause attaches to its own subject"
        `Quick clause_split_s8;
      Alcotest.test_case
        "the pin class reads every contraction as its spelled form" `Quick
        pin_contraction_differential;
      Alcotest.test_case
        "the pin class reads the six missing contractions as spelled" `Quick
        pin_missing_contraction_differential;
    ] )
