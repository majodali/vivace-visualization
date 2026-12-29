# Status and next steps

Where the project stands on 2026-12-29, and what a new session needs in
order to carry on. Read this first, then the documents it points to.

## 1. What this is

A language for describing visualizations: charts, diagrams, user
interfaces, infographics, instructional media, and some interaction. It
is a spinoff of [majodali/vivace](https://github.com/majodali/vivace),
which describes systems in words. This project reuses Vivace's way of
working, and one file of its code (`lib/source.ml`). It is not
integrated with Vivace and does not need to be.

The maintainer's purposes, in order (see [charter.md](charter.md)):

1. **That agents communicate with people more visually, effectively,
   efficiently and engagingly, with useful novelty** (V16). A formal model of
   visual communication serves this.
2. A shared language that people find efficient to read, for generating visualizations,
   templates with parameters, checking, reasoning, combining and transforming.
3. Later, only to be tracked for now: describing patterns and standards,
   so that good visualizations can be generated for given models (V2,
   [model.md §6](model.md#6-tracked-patterns-and-standards)).

The approach is specification and examples first, trials with agents as
readers and drawers, then a prototype in OCaml that works for the
examples. Five slices of the prototype are
built, and it reads and draws all seven examples.

## 2. How the maintainer works

- **Decisions on goals, meaning and notation are the maintainer's.**
  Propose, recommend one option, and ask. Rulings are logged in
  [decisions.md](decisions.md) as V1, V2, and so on, with the date and
  the maintainer's words where they matter.
- **Choices made while building are listed as open to correction** in
  [reference.md §7](reference.md#7-chosen-in-building), not presented as
  settled.
- **Strict, as in Vivace.** Text with more than one reading is refused
  with a reason, never guessed at (V6). A line the tool cannot read is
  reported as such, never passed over.
- **Report results as they are.** What the tool found and what a person
  found are kept apart ([findings.md](findings.md)). Trials state what
  they cannot show, for example that agent readers are not evidence
  about people.
- The maintainer reviews in depth as work goes on, and asks for
  examples and trials before code.
- Commit or push only when asked. Branch first when on `main`.

## 3. The documents

| File | Holds |
|---|---|
| [charter.md](charter.md) | Purpose, scope, requirements R1 to R14, approach |
| [facets.md](facets.md) | What to try the core on: needs, conduct and means, and where 3D belongs |
| [decisions.md](decisions.md) | Rulings V1 to V17 |
| [model.md](model.md) | The core model, its rules (§3.1), the three forms of intent (§4), open questions (§5), patterns tracked (§6), layers proposed (§7) |
| [reference.md](reference.md) | Exactly what the prototype reads and checks, the commands, choices made in building (§7), what is not built (§8) |
| [findings.md](findings.md) | What building taught, B1 to B16 |
| [review.md](review.md) | The review tool: what is asked of people about pictures, what is kept, how to make a study. The tool is in `review/` |
| [../examples/](../examples/README.md) | Seven example descriptions (`.vis`) |
| [../trials/](../trials/) | Three trials with agents: `reading-1`, `drawing-1`, `intent-1`; each has `task.md`, `results.md` and the raw reports. `people-1` is a draft of the first with people. `comparison-1` compares agents with the language and without it: its [results](../trials/comparison-1/results.md) put the direction in question, and its [feedback](../trials/comparison-1/feedback.md) holds what the maintainer said of the pictures |

## 4. The prototype

### Setting up

OCaml 5.3 or later, dune 3.16 or later, and ocamlformat (the project's
`.ocamlformat` holds `profile = default`). No other libraries.

```bash
# where OCaml is not installed
opam init -y --bare
opam switch create 5.3.0
eval $(opam env --switch=5.3.0)
opam install -y dune ocamlformat

dune build
dune test                          # cram tests in test/; no output means they pass
dune build @fmt --auto-promote     # format before committing
```

On the machine the work began on, `eval $(opam env --switch=5.3.0)` was
needed before dune. Run dune commands one at a time: two at once fail on
the build lock.

### Using it

```bash
dune exec vis -- check examples/shop-overview.vis
dune exec vis -- draw examples/shop-overview.vis "Shop overview" -o out.svg
dune exec vis -- draw examples/shop-overview.vis "Shop overview" --after "a point in Q3 is pressed" -o q3.svg
dune exec vis -- draw examples/binary-search.vis "How binary search works" --step "Drop the right" -o drop.svg
dune exec vis -- draw examples/steps-to-strip.vis "Binary search, printed" -o strip.svg
```

Exit codes: 0 well, 1 problems, 2 something could not be read, or cannot
be drawn by this version.

The drawings were looked at by rendering the SVG with headless Firefox
using a profile of its own (`firefox --headless --no-remote --profile
DIR --screenshot out.png --window-size=W,H file:///path/x.svg`). Any SVG
viewer will do. Look at the drawings after changing the renderer: the
tests check only the words in them and a few attributes.

### How the code is laid out

A pipeline, each step in its own file under `lib/`:

| Step | File | Gives |
|---|---|---|
| Outline | `source.ml` (from Vivace) | Lines and what is indented under them |
| Words | `words.ml` | Cutting lines into words, quotes kept whole |
| Model | `model.ml`, `reader.ml` | Templates, visualizations, transformations |
| Subject elsewhere | `system.ml` | One activity of a Vivace system, as things with fields |
| Records elsewhere | `records.ml` | A Vivace data model: record types, operations' endings, example records |
| Form | `form.ml` | A form, all of it: read, checked, tried and drawn |
| Library | `library.ml` | Descriptions in the file and in the `.vis` files beside it, read when named |
| Scene | `scene.ml` | Every mark and the values it shows, for one view state. No positions, no colours |
| Check | `check.ml` | Problems, remarks, what the tool chose, expectations, refusals |
| Layout | `layout.ml` | For a diagram, places that meet its rules, and what they break |
| Drawing | `svg.ml` | Positions, colours, SVG |
| Ring | `ring.ml`, `pictures.ml` | A ring with notes around it: places, rules and drawing |
| Command | `bin/main.ml` | `vis check`, `vis draw` |

Conventions in the code:

- A problem is recorded in a sink for its file (`Reader.problem`,
  `Scene.in_file`). The exception `Told` stops work that follows from
  a problem already reported, so that one fault is not reported many
  times over.
- A problem has a `text` and a bare `reason`. A `because:` in
  `refused:` is compared with the reason (`Reader.refuse` sets them
  apart).
- A problem whose text contains "cannot be read" marks a line this
  version does not read. The report then says "Not checked in full"
  and not "Not sound". "This version cannot draw" does the same, with
  "Not drawn".
- A line that takes nothing beneath it is given to `Reader.leaf`. A key
  that has no effect in some kind of description is listed in
  `misplaced`, in `Reader.read`.
- What the renderer passes over must be named by `Svg.undrawn`. Change the
  two together.
- Expectations and refusals are tried only when there are no problems.
- Everything the renderer decides that a description leaves open must
  appear under "Chosen by the tool" (`Check.chosen`), as V5 requires.
- The messages are written in plain words, as a person would say them.
  Keep to that.

### Tests

Cram tests in `test/`: `overview.t` and `steps.t` check the examples
and the words of their drawings. `broken.t` and the end of `steps.t`
break an example in one way each, with `sed` on a copy, and show what
is reported. `strict.t` puts in what would have no effect, and shows that
it is not passed over. `diagrams.t` is for the activity diagrams, `form.t` for the form, `ring.t` for the infographic. Cram runs under `sh`, so there is no `<( )`. After a change,
`dune test --auto-promote` and read the whole diff before accepting it.

### What it reads

All seven examples. All are sound, and every expectation in them comes out as
written.
[reference.md](reference.md) is the exact statement of what is read.
Keep it exact when extending.

## 5. Open questions for the maintainer

Ask before building on any of these.

1. **Layers** ([model.md §7](model.md#7-proposed-layers)). The
   maintainer suggested that visualization has layers: explicit layout
   and representation at one level, inferred relationships at the next.
   A first cut is written up as a proposal. Open: whether inferred
   relations are one layer or several, whether interaction is a layer
   or cuts across the others, and whether checks and rules should be
   tagged by layer.
2. **B6.** Should a narration count as a label, so that no key is added
   beside it?
3. Proposals from the first reading trial that were never put: M2, M6,
   M8, M9 ([trials/reading-1/results.md](../trials/reading-1/results.md)
   §3). M5 is ruled (V9). The prototype assumes M6 (`guides: colour: none`
   means no key).
4. Reference §7, items 1 to 48: choices made in building, open to
   correction.
5. **What the core is.** In comparison 1 the pictures the maintainer chose came
   from saying what must be true, and not from describing the form. Proposed: that
   what to say, what a viewer can do, what must be true and how sure it is become
   the core, and the notation for form optional
   ([results §6](../trials/comparison-1/results.md#6-proposed)). **Not ruled**: the maintainer found
   the comparison useful, "but perhaps least for making this decision" (V17).
6. Whether the limits of the trial with people (V12) still fit the wider purpose
   (V16), and the wording of the charter and of facets.md.
7. What the maintainer's remarks on comparison 1 should change in the model
   ([feedback §3](../trials/comparison-1/feedback.md#3-what-each-remark-could-change)),
   and what the workspace asks of it ([facets §6](facets.md#6-the-workspace)).
8. Everything in [review.md](review.md): what is asked, what is kept, and how free
   words are taken in. Who the reviewers will be also decides how answers are saved (§3 there).

## 6. Next steps

Recommended order. Propose each to the maintainer before starting it.

1. The maintainer tries [the review tool](review.md) on comparison 1, and it is
   corrected from that before anyone else uses it.
2. Parts of the prototype's own drawings, named for the review tool, so that a
   remark is tied to the model and not to a box drawn by hand.
3. If question 5 above is ruled as proposed: an exact notation for the three
   claims documents of comparison 1, then a comparison on real cases, with the
   finished picture checked against its claims by another agent.
4. Trials with people, not only agents. The agent trials could not tell how
   efficient the language is for people. The first
   is drafted and not run ([people-1](../trials/people-1/plan.md)). It
   compares the notation with English (V11), and its limits are accepted
   (V12). The maintainer runs the two try-outs (V15). Who takes part, and who
   runs the sessions that count, is still to be decided.

Tracked for later, not to start without the maintainer: patterns and
standards (V2), and presses inside a drawing (now simulated with
`--after` and `--step`).

## 7. History in brief

1. Read Vivace. Agreed purpose and requirements ([charter.md](charter.md), V1).
2. Wrote the core model and seven examples. Added combining and
   transforming on request (V2). Combining is unrestricted for now (V3).
3. Reading trial: ten agents, faults X1 to X5 in the examples fixed, four
   rules (V4).
4. Drawing and intent trials: five rules (V5). Intent keeps three forms.
5. First slice: Repairs by quarter and Shop overview. The checker found a
   looseness that four agent readers missed (B1). "kind and repairs"
   stays refused (V6).
6. Second slice: Binary search and Steps to strip. The maintainer
   suggested layers, written up as a proposal in model.md §7.
7. Moved to cloud sessions. A review found lines passed over and called
   sound; closed (B8).
8. Third slice: the activity diagrams, after three rulings (V7). Places are
   found by a layout and checked, apart from the scene (B9).
9. Every ending of the shop's activity shown (V8). Fourth slice: the booking
   form, after three rulings (V9).
10. Fifth slice: the infographic, after four rulings (V10). All seven examples
    are read.
11. What a reader can do is checked (V13, B16). First trial with people drafted
    (V11, V12).
12. More kinds of message are checked, and whether the picture stresses them
    (V14).
13. The purpose was widened (V16). Comparison 1 set the language against plain
    English and against saying what must be true. The review tool followed (V17).
