# Charter

> Revised 2026-12-29, as the maintainer asked (V16). The purpose follows their
> words. The wording here, and the requirements in §4, are proposed.

## 1. Purpose

**That agents communicate with people more visually, more effectively, more
efficiently and more engagingly, and with useful novelty.**

People and agents are taking on richer work together, and one of its greatest
risks is poor communication, and the fatigue that comes of it. What the work
produces is often complex, and arrives as more text than anyone can take in.

This project's part is a formal model in which visual communication and
interaction of every kind can be specified, analysed and improved: what is
shown, how, to whom, and to what end. From such a description a visualization
can be generated, made into a template, checked, reasoned about, combined and
transformed.

**Who comes first,** when these pull apart:

1. The one who looks at the picture.
2. The one who reviews its description, person or agent.
3. The one who writes it, which will mostly be an agent.

A description is still to be efficient for people to read. That now serves the
first of these, and is not the end in itself.

## 2. How it is approached

**A visualization is a claim: this form lets this reader do this.** The model is
built around how well such claims are supported.

| Support | What it means | Now |
|---|---|---|
| Possible | What the reader needs is there to be seen | Checked by the tool, for some tasks and messages |
| Predicted | Research on perception, or agents as readers, say it will work | Trials, by hand |
| Observed | People did it | None yet |

Three difficulties, and what is proposed for each:

- **The domain is very broad.** It is not mapped first. The core stays small and
  is tried on one facet at a time ([facets.md](facets.md)).
- **What works depends on what is within a person:** what they know, have seen
  and like. That is not modelled. What is kept is evidence of what worked, and
  what a reader has chosen to say of themselves, which they can see and change.
- **Agents have abilities of their own,** and they grow. A description fixes what
  is shown, why, what must be true and what a reader must be able to do. It can
  say more of the form, and need not. In a first, small comparison saying more
  did not help ([comparison 1](../trials/comparison-1/results.md)).

**Engaging is measured apart from effective.** People may like best what serves
them worse. A new form is useful when it still serves better once it is no
longer new.

## 3. Scope

**In:** charts, diagrams, user interfaces, infographics, instructional media,
and mixtures of them, in any medium. What is built so far is flat, for a screen
or paper, and mostly still.

**Interaction** is in where it makes information easier to present,
navigate or understand. That includes selecting, filtering, zooming,
stepping, playing, and collecting simple information from a viewer.
A visualization may ask for an operation defined elsewhere. It does
not define what the operation does. The line may look arbitrary in
some cases; those cases are recorded when met.

**Out:** application behaviour, and freehand illustration as such. A
picture made elsewhere may be placed and labelled.

## 4. Requirements (proposed)

| # | Requirement | Shown by |
|---|---|---|
| R1 | Someone who has not seen the notation can say what a described visualization would look like and what it is for | A reading trial on each example |
| R2 | One small core describes all the kinds in §3. A chart or a form is a vocabulary over the core, not a separate language | The same core elements in every example |
| R3 | What is shown may come from a separate subject model, be authored in place, or both | Shop activity; Repair hour |
| R4 | Every visual property that carries information says what it shows. The rest is style, and is kept apart | All |
| R5 | Intent can be stated, and is optional | All; its form is an experiment (model.md §4) |
| R6 | Placement is stated as relations. Coordinates are possible and never required | Shop activity |
| R7 | A visualization can have parameters, and be used with different subjects | Repairs by quarter |
| R8 | Visualizations can be combined and can share state | Shop overview |
| R9 | A transformation from one visualization to another can be described | Steps to strip |
| R10 | A description can be checked without rendering it, and a failure is written in its author's terms | `expect:` and `refused:` in examples |
| R11 | The description does not depend on an output format | Checked when there is a second renderer |
| R12 | *Later.* Patterns and standards can be described, and used to generate a good visualization for a given model or instance | Tracked in model.md §6 |
| R13 | An agent communicates better with the language than without it, or the language has no claim to be used for that | Comparison 1, then trials with people |
| R14 | What is known, inferred and guessed can be told apart, in the description and in the picture | No example yet |

## 5. Approach

1. Specification and examples, with no code.
2. A functional prototype in OCaml that works for the given examples.
   It may reuse Vivace's code and need not integrate with it.
3. Facets, one at a time: a real need to communicate, a few quite different
   designs, predictions written beforehand, a trial, and what the core could not
   say.

Taken from Vivace's practice: a concept enters the core when an example
needs it and stays when a second uses it; a text with two readings is
refused; a layout found by a solver is checked; decisions on goals,
meaning and notation are the maintainer's and are logged.
