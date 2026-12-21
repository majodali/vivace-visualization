# vivace-visualization

A language for describing visualizations, with a prototype in OCaml that
reads, checks and draws the examples. **Start with
[docs/status.md](docs/status.md):** where things stand, how the
maintainer works, open questions, and next steps.

- Build and test: `dune build`, `dune test`, then `dune build @fmt
  --auto-promote` before committing. Needs OCaml 5.3 or later and dune.
  Setup is in status.md §4.
- Decisions on goals, meaning and notation are the maintainer's.
  Propose with a recommendation, ask, and log rulings in
  `docs/decisions.md`.
- Keep `docs/reference.md` exact about what the prototype reads, and
  list choices made in building in its §7.
- Strict: ambiguous text is refused with a reason, never guessed at.
