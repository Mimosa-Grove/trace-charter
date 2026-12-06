(lang dune 3.17)
(name trace-charter)
(version 0.1.0)
(generate_opam_files true)

(package
 (name trace-charter)
 (synopsis "A checker for charters written under the Trace Charter grammar")
 (description
  "A dependency-free checker for Trace Charter documents.")
 (depends
  (ocaml (>= 5.3))
  dune
  (alcotest :with-test)
  (odoc :with-doc))
 (authors "Phill Clarke <phill@mimosadev.org>")
 (maintainers "Phill Clarke <phill@mimosadev.org>")
 (license "AGPL-3.0-or-later")
 (homepage "https://github.com/Mimosa-Grove/trace-charter")
 (bug_reports "https://github.com/Mimosa-Grove/trace-charter/issues"))
