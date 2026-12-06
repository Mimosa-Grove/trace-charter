#!/bin/sh
# run_tests.sh - the trace-charter OCaml suite; runs from the repo root.
# Licence: AGPL-3.0-or-later. README pointer: the tests section.
# Why: one command proves the port green; the runner keeps the as-built
# name and marker.
# Usage: ./run_tests.sh   Environment: TRACE_CHARTER_SWITCH (default: the active opam
# switch).
set -u

DIR=$(cd "$(dirname "$0")" && pwd) || exit 1
cd "$DIR" || exit 1
SWITCH=${TRACE_CHARTER_SWITCH:-}
if [ -n "$SWITCH" ]; then
  OPAM="opam exec --switch=$SWITCH --"
else
  OPAM="opam exec --"
fi

if ! command -v opam >/dev/null 2>&1; then
  echo "FAIL opam: not on PATH"
  echo "RESULT: fail"
  exit 1
fi

echo "== build"
if ! $OPAM dune build; then
  echo "FAIL dune build"
  echo "RESULT: fail"
  exit 1
fi
echo "PASS dune build"

echo "== fixtures"
GEN_DIR=_build/fixture-regen
rm -rf "$GEN_DIR"
if ! $OPAM dune exec -- maintenance/build_fixtures.exe fixtures "$GEN_DIR" >/dev/null 2>&1; then
  echo "FAIL fixture generator"
  echo "RESULT: fail"
  exit 1
fi
if ! diff -r fixtures/mutants "$GEN_DIR" >/dev/null 2>&1; then
  echo "FAIL fixture regeneration"
  echo "RESULT: fail"
  exit 1
fi
echo "PASS fixture regeneration"

echo "== tests"
if ! $OPAM dune runtest --force; then
  echo "FAIL dune runtest"
  echo "RESULT: fail"
  exit 1
fi
echo "PASS dune runtest"

echo "RESULT: pass"
echo "TEST END-MARKER"
