(** Copyright 2026, Phill Clarke and contributors. *)

(** SPDX-License-Identifier: AGPL-3.0-or-later *)
(* lexicon_cells - the generated adversarial corpus over the locked lexicons.
   Licence: AGPL-3.0-or-later. README pointer: the consistency checks section.
   Why: every lexeme is exercised in every position class the grammar defines,
   so the checker's closed word classes decide the verdicts. The nine finding
   cells of the fix round are the named members of this corpus. *)

open Trace_charter

let rec find_root dir fuel =
  if fuel = 0 then failwith "lexicon_cells: repository root not found"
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

let registry =
  Config.registry (read (Filename.concat cal_dir "grammar-0.1.0.md"))

let dir =
  let path = Filename.temp_file "trace-charter-lexicon" "" in
  Sys.remove path;
  Sys.mkdir path 0o700;
  path

let write name content =
  let path = Filename.concat dir name in
  let oc = open_out_bin path in
  output_string oc content;
  close_out oc

let manifest =
  write "findings.tsv" "QGS-001\tthe surface\tinstrument\tcon\n";
  write "sources.jdn"
    "{:root \".\" :documents {} :tables [{:name \"findings\" :path \
     \"findings.tsv\" :columns [\"id\" \"surface\" \"disposition\" \
     \"constructs\"]}]}";
  match Consistency.load_manifest (Filename.concat dir "sources.jdn") with
  | Some m -> m
  | None -> failwith "lexicon_cells: the synthetic manifest did not load"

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

let run charter =
  Consistency.run ~charter_name:"synthetic-charter.md" ~charter
    ~residue_name:"synthetic-residue.md" ~residue:"" ~registry ~manifest

let count checks fragment =
  List.length
    (List.filter
       (fun (c : Report.check) ->
         Option.is_some (Config.find_sub fragment c.Report.ch_message)
         || Option.is_some (Config.find_sub fragment c.Report.ch_slot))
       checks)

let conflicts checks = count checks "two dispositions"

let expect_conflict ?(want = 0) label scope s8 =
  let got = conflicts (run (scope_charter scope s8)) in
  Alcotest.(check int) label want got

let separator connective =
  if connective = ";" || connective = "," then connective ^ " "
  else " " ^ connective ^ " "

let negator_window () =
  List.iter
    (fun word ->
      expect_conflict
        (Printf.sprintf "negator window %s" word)
        (Printf.sprintf "the showcase order is %s deferred" word)
        "The showcase order is out of scope.")
    Lexicon.negators

let negator_subject () =
  List.iter
    (fun word ->
      expect_conflict
        (Printf.sprintf "negator subject %s" word)
        (Printf.sprintf "%s showcase order is deferred" word)
        "The showcase order is out of scope.")
    Lexicon.negators

let hedge_window () =
  List.iter
    (fun word ->
      expect_conflict
        (Printf.sprintf "hedge window %s" word)
        (Printf.sprintf "the showcase order is not %s deferred" word)
        "The showcase order is out of scope.")
    Lexicon.hedges

let negation_prep () =
  List.iter
    (fun word ->
      expect_conflict
        (Printf.sprintf "negation prep %s" word)
        (Printf.sprintf "the showcase order is %s no circumstances deferred"
           word)
        "The showcase order is out of scope.")
    Lexicon.negation_preps

let copula () =
  List.iter
    (fun word ->
      expect_conflict ~want:1
        (Printf.sprintf "copula %s" word)
        (Printf.sprintf "the showcase order %s deferred" word)
        "The showcase order is out of scope.")
    Lexicon.copulas

let clause_connective () =
  List.iter
    (fun word ->
      expect_conflict ~want:1
        (Printf.sprintf "clause connective %s" word)
        (Printf.sprintf
           "the fast path is in scope%sthe showcase order is out of scope"
           (separator word))
        "The showcase order is deferred.")
    Lexicon.connectives

let status_phrase () =
  List.iter
    (fun (phrase, status) ->
      let want = if status = "excluded" then 1 else 0 in
      expect_conflict ~want
        (Printf.sprintf "status phrase %s" phrase)
        (Printf.sprintf "the showcase order is %s" phrase)
        "The showcase order is deferred.")
    Lexicon.status_phrases

let compound_subject () =
  expect_conflict ~want:1 "a compound subject keeps its predicate"
    "the showcase order and the fast path are deferred"
    "The showcase order is out of scope."

let quoted_text () =
  expect_conflict "a quoted claim is not the outer subject's claim"
    "the note is \"the policy is deferred\"" "The note is out of scope.";
  expect_conflict "a quoted negation suppresses nothing"
    "the showcase order is \"not deferred\""
    "The showcase order is out of scope."

let interposed_adjective () =
  expect_conflict "an adjective between no and the noun keeps the negation"
    "the showcase order is by no conceivable means deferred"
    "The showcase order is out of scope."

let subject_negation_aux () =
  expect_conflict "a subject negator with an auxiliary copula carries no claim"
    "no showcase order has been deferred" "The showcase order is out of scope."

let owner_inline () =
  let owners scope =
    count
      (run (scope_charter scope "The showcase order is out of scope."))
      "no sentence names its owner"
  in
  List.iter
    (fun (form, mark) ->
      Alcotest.(check int)
        (Printf.sprintf "the inline owner form %s fires no owner check" form)
        0
        (owners
           (Printf.sprintf "the showcase order is deferred with owner %s" mark)))
    [
      ("dash", "- the project owner");
      ("colon", ": the project owner");
      ("semicolon", "; the project owner owns it");
    ];
  Alcotest.(check int)
    "the axis list with no owner prose stays flagged" 1
    (owners "the showcase order is deferred with owner; routing: named owner.")

let pin_range () =
  let charter =
    "## 2. The stack\n\n\
     | capability | admits | evidence |\n\
     | --- | --- | --- |\n\
     | cap a | text | none |\n\n\
     ## 13. The pins\n\n\
     | id | decision | axis | criterion | verdict | citation |\n\
     | --- | --- | --- | --- | --- | --- |\n\
     | D1 | the layer is a non-goal | x | none | none | P1-P5 |\n"
  in
  Alcotest.(check int)
    "a pin range declares its pins" 0
    (count (run charter) "does not declare")

let lock () =
  let root = find_root (Sys.getcwd ()) 8 in
  let lexicons = Filename.concat root "lexicons" in
  match Config.parse_jdn (read (Filename.concat lexicons "pins.jdn")) with
  | None -> Alcotest.fail "the lexicon pins did not parse"
  | Some table ->
      let files =
        match Config.jfield table "files" with
        | Some (Config.JList xs) -> xs
        | _ -> []
      in
      Alcotest.(check int)
        "the lock names every lexicon file" 10 (List.length files);
      let lines =
        List.map
          (fun f ->
            let field key =
              match Config.jfield f key with
              | Some v -> (
                  match Config.jstring v with Some s -> s | None -> "")
              | None -> ""
            in
            let file = field "file" in
            let want = field "sha256" in
            let got = Digest.sha256 (read (Filename.concat lexicons file)) in
            Alcotest.(check string)
              (Printf.sprintf "the lock digest %s" file)
              want got;
            got ^ "  " ^ file)
          files
      in
      let frozen = Digest.sha256 (String.concat "\n" lines ^ "\n") in
      let want =
        match Config.jfield table "frozen" with
        | Some v -> ( match Config.jstring v with Some s -> s | None -> "")
        | None -> ""
      in
      Alcotest.(check string) "the frozen lexicon digest" want frozen

let non_empty () =
  let total =
    List.length Lexicon.negators
    + List.length Lexicon.hedges
    + List.length Lexicon.negation_preps
    + List.length Lexicon.copulas
    + List.length Lexicon.connectives
    + List.length Lexicon.status_phrases
  in
  Alcotest.(check bool)
    "the generator reads a non-empty lexicon" true (total > 80)

(* The contraction expansion (owner ruling 2026-12-08): a negation-bearing
   contraction normalises to its spelled form, so the closed word classes
   read the negation. The cells prove the equivalence in the position
   classes the grammar defines and pin the quoted-span order (QCJ2-007):
   the expansion runs after the blanking. *)

let contraction_spelled = function
  | "isn't" -> "is not"
  | "aren't" -> "are not"
  | "wasn't" -> "was not"
  | "weren't" -> "were not"
  | "don't" -> "do not"
  | "doesn't" -> "does not"
  | "didn't" -> "did not"
  | "can't" -> "can not"
  | "won't" -> "will not"
  | "shouldn't" -> "should not"
  | "wouldn't" -> "would not"
  | "couldn't" -> "could not"
  | "mustn't" -> "must not"
  | "hasn't" -> "has not"
  | "haven't" -> "have not"
  | "hadn't" -> "had not"
  | "needn't" -> "need not"
  | "mightn't" -> "might not"
  | "oughtn't" -> "ought not"
  | "daren't" -> "dare not"
  | "shan't" -> "shall not"
  | "ain't" -> "am not"
  | c -> failwith ("no spelled form for " ^ c)

let copula_fused = [ "isn't"; "aren't"; "wasn't"; "weren't"; "ain't" ]

let aux_do =
  [
    "don't";
    "doesn't";
    "didn't";
    "won't";
    "can't";
    "shouldn't";
    "wouldn't";
    "couldn't";
    "mustn't";
    "needn't";
    "mightn't";
    "oughtn't";
    "daren't";
    "shan't";
  ]

let aux_have = [ "hasn't"; "haven't"; "hadn't" ]

let contractions_expected =
  List.map
    (fun c -> (c, contraction_spelled c))
    (copula_fused @ aux_do @ aux_have)

let negator_carrying () =
  List.iter
    (fun (c, expansion) ->
      Alcotest.(check bool)
        (Printf.sprintf "the expansion of %s carries the negator" c)
        true
        (String.length expansion >= 4
        && String.sub expansion (String.length expansion - 4) 4 = " not"))
    contractions_expected

(* The expansion table's shape: one row per contraction and the checker
   reads the same table the lock pins. *)
let contraction_table () =
  Alcotest.(check int)
    "the expansion table carries one row per contraction" 22
    (List.length Lexicon.contractions);
  List.iter
    (fun (c, spelled) ->
      let got =
        match List.assoc_opt c Lexicon.contractions with
        | Some e -> e
        | None -> failwith ("the expansion table misses " ^ c)
      in
      Alcotest.(check string)
        (Printf.sprintf "the expansion of %s" c)
        spelled got)
    contractions_expected

(* The red-first cell at 82ccef7: the unexpanded contraction leaves the
   clause split blind, so the negated exclusion conflates into the later
   claim's subject and fires a false conflict. *)
let contraction_clause_split () =
  expect_conflict
    "a negated exclusion with a contraction fires no false conflict"
    "the fallback isn't out of scope, the showcase order is deferred"
    "The fallback is out of scope.";
  expect_conflict "the spelled exclusion control fires no conflict"
    "the fallback is not out of scope, the showcase order is deferred"
    "The fallback is out of scope."

(* The copula-then-negator interaction cell (ruling condition 3): the
   expanded form reads the negation as governing its own clause, so the
   conflict names the later clause's subject and not the fused one. *)
let contraction_interaction () =
  let checks =
    run
      (scope_charter
         "the showcase order isn't deferred and the fallback is out of scope"
         "The fallback is deferred.")
  in
  Alcotest.(check int)
    "the contraction clause carries one conflict" 1 (conflicts checks);
  Alcotest.(check int)
    "the conflict names the later clause's subject" 1
    (count checks "two dispositions: the fallback")

let contraction_window () =
  List.iter
    (fun c ->
      let spelled = contraction_spelled c in
      let got =
        conflicts
          (run
             (scope_charter
                (Printf.sprintf "the showcase order %s deferred" c)
                "The showcase order is out of scope."))
      in
      let want =
        conflicts
          (run
             (scope_charter
                (Printf.sprintf "the showcase order %s deferred" spelled)
                "The showcase order is out of scope."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the contraction %s reads as %s" c spelled)
        want got)
    copula_fused;
  List.iter
    (fun c ->
      expect_conflict
        (Printf.sprintf "the copula-fused %s makes no claim" c)
        (Printf.sprintf "the showcase order %s deferred" c)
        "The showcase order is out of scope.")
    copula_fused

let contraction_auxiliary () =
  List.iter
    (fun c ->
      let spelled = contraction_spelled c in
      let scope c = Printf.sprintf "the showcase order %s stay deferred" c in
      let got =
        conflicts
          (run (scope_charter (scope c) "The showcase order is out of scope."))
      in
      let want =
        conflicts
          (run
             (scope_charter (scope spelled)
                "The showcase order is out of scope."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the auxiliary %s reads as %s" c spelled)
        want got;
      Alcotest.(check int)
        (Printf.sprintf "the auxiliary %s makes no claim" c)
        0 got)
    aux_do;
  List.iter
    (fun c ->
      let spelled = contraction_spelled c in
      let scope c = Printf.sprintf "the showcase order %s been deferred" c in
      let got =
        conflicts
          (run (scope_charter (scope c) "The showcase order is out of scope."))
      in
      let want =
        conflicts
          (run
             (scope_charter (scope spelled)
                "The showcase order is out of scope."))
      in
      Alcotest.(check int)
        (Printf.sprintf "the auxiliary %s reads as %s" c spelled)
        want got;
      Alcotest.(check int)
        (Printf.sprintf "the perfect auxiliary %s makes no claim" c)
        0 got)
    aux_have

let contraction_quoted () =
  expect_conflict
    "a quoted contraction is blanked before the expansion reads it"
    "the note is \"isn't deferred\"" "The note is out of scope."

(* QCJ2-007 and the QCK6-101 ruling: quoted text is attribution. Spans
   pair per class, each opening mark with the next mark of its class, so
   two same-class spans leave the text between them live. A nested
   same-class quote is two spans: the inner clause stays live. *)
let nested_quoted_span () =
  Alcotest.(check bool)
    "a nested same-class quote pairs per span and leaves the inner text live"
    true
    (let prepared =
       Consistency.prep_sentence
         (Config.trim
            "the note is \"the policy is \"the fallback is deferred\"\"")
     in
     Option.is_some (Config.find_sub "fallback" prepared)
     && Option.is_some (Config.find_sub "deferred" prepared));
  expect_conflict ~want:1
    "a nested same-class quote leaves the inner status live"
    "the note is \"the policy is \"the fallback is deferred\"\""
    "The note is out of scope."

(* The subject-position differential (QCK4-108): the expansion is not
   position-dependent, so a contraction in a relative-clause subject
   classifies as its spelled form. *)
let subject_class () =
  let claims scope =
    conflicts (run (scope_charter scope "The fallback is deferred."))
  in
  List.iter
    (fun (c, spelled) ->
      let form x =
        if List.mem c copula_fused then Printf.sprintf "%s deferred" x
        else if List.mem c aux_have then Printf.sprintf "%s been deferred" x
        else Printf.sprintf "%s stay deferred" x
      in
      let scope x =
        Printf.sprintf "the fallback that %s is out of scope" (form x)
      in
      Alcotest.(check int)
        (Printf.sprintf "the subject class reads %s as %s" c spelled)
        (claims (scope spelled))
        (claims (scope c)))
    contractions_expected

let suite =
  ( "lexicon-corpus",
    [
      Alcotest.test_case "negator window" `Quick negator_window;
      Alcotest.test_case "negator subject" `Quick negator_subject;
      Alcotest.test_case "hedge window" `Quick hedge_window;
      Alcotest.test_case "negation preposition" `Quick negation_prep;
      Alcotest.test_case "copula" `Quick copula;
      Alcotest.test_case "clause connective" `Quick clause_connective;
      Alcotest.test_case "status phrase" `Quick status_phrase;
      Alcotest.test_case "compound subject" `Quick compound_subject;
      Alcotest.test_case "quoted text" `Quick quoted_text;
      Alcotest.test_case "interposed adjective" `Quick interposed_adjective;
      Alcotest.test_case "subject negation with an auxiliary" `Quick
        subject_negation_aux;
      Alcotest.test_case "inline owner" `Quick owner_inline;
      Alcotest.test_case "pin range" `Quick pin_range;
      Alcotest.test_case "the lexicon lock" `Quick lock;
      Alcotest.test_case "the generated corpus is non-empty" `Quick non_empty;
      Alcotest.test_case "every expansion carries the negator" `Quick
        negator_carrying;
      Alcotest.test_case "the expansion table's shape" `Quick contraction_table;
      Alcotest.test_case
        "a negated exclusion with a contraction fires no false conflict" `Quick
        contraction_clause_split;
      Alcotest.test_case
        "the copula-then-negator interaction reads its own clause" `Quick
        contraction_interaction;
      Alcotest.test_case "the copula-fused contractions read as spelled" `Quick
        contraction_window;
      Alcotest.test_case "the auxiliary contractions read as spelled" `Quick
        contraction_auxiliary;
      Alcotest.test_case "a quoted contraction is blanked before the expansion"
        `Quick contraction_quoted;
      Alcotest.test_case "a nested quoted span blanks to the outer mark" `Quick
        nested_quoted_span;
      Alcotest.test_case "the subject class reads contractions as spelled"
        `Quick subject_class;
    ] )
