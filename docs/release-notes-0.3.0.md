# Trace Charter 0.3.0 release notes

Release date: 2026-12-08.

## The headline: the checker reads the English

Before this release, the checker verified the structure of a charter. It checked the tables, the pins, the ids and the arithmetic. It could not read the prose, so it could not report a contradiction between two sentences. It reads the prose now.

## What is new

**A contradiction reader.** The checker reads the charter's sentences and reports problems. It reports a claim and its later denial. It reports two sections that disagree about one fact. It reports a statement with no source behind it. It reports a quoted remark read as a decision. Each finding names its fault and the place in the charter.

**A locked word knowledge base.** The reader needs to know which words flip meaning ("not", "never", "cannot"). It needs to know which words soften a sentence ("somewhat" and the degree words: "not quite ready" means not ready). It needs to know which words signal ownership and which words connect sentences.

These lists were hidden constants in the code. They are data files now. Each entry records why it is present. The set carries a checksum, so a silent edit breaks the build. A change to the word lists is a reviewed change.

**Speech quirks.** The checker reads contractions ("isn't" means "is not"). It reads quoted text as an example, not a claim. It reads a possessive apostrophe as part of the word. It reads curly quotes and apostrophes as their straight forms. It reads capital letters and punctuation in odd places.

**A self-checking test oracle.** An independently written copy of the word lists cross-checks the shipped lists. A disagreement fails the build.

**A stability proof.** The checker's output on five historical states of one measured charter is recorded byte-identical. Every change to the checker re-runs against those states and must reproduce the same verdicts. A fix to one bug cannot change an old answer silently.

## What it costs

The reading pass adds about 0.02 seconds per line.

## Notes for maintainers

- The word lists live in `lexicons/` as data files. Each lexeme carries a provenance note, and the set's digest is pinned. A lexicon edit is a contract change. It goes through review with the digest re-pinned in the same commit.
- The consistency reader is a library module (`Consistency`). The command line exposes it as a stage beside the existing structural checks. The `run --sources <file>` form enables the eight warning classes.
- The calibration corpus under `tests/calibration` replays five states of one charter. The suite runs the cells with the rest of the tests.
