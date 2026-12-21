# Charter

> Goals and scope follow the maintainer's answers of 2026-12-20
> ([decisions.md](decisions.md)). The requirements in §3 are proposed.

## 1. Purpose

A shared language for describing visualizations that is efficient for
humans to understand. People and agents use it to say what a
visualization shows, how, and to what end.

Everything else rests on that description: generating the
visualization, parameterizing it as a template, checking it, reasoning
about it, and combining and transforming visualizations.

In the longer term the language is also to describe visualization
patterns and standards, so that high-quality visualizations can be
generated for specific input models and instances (V2). This is tracked
and does not drive early work.

When these pull apart, the reader of the description comes first.

## 2. Scope

**In:** charts, diagrams, user interfaces, infographics, instructional
media, and mixtures of them.

**Interaction** is in where it makes information easier to present,
navigate or understand. That includes selecting, filtering, zooming,
stepping, playing, and collecting simple information from a viewer.
A visualization may ask for an operation defined elsewhere. It does
not define what the operation does. The line may look arbitrary in
some cases; those cases are recorded when met.

**Out:** application behaviour, and freehand illustration as such. A
picture made elsewhere may be placed and labelled.

## 3. Requirements (proposed)

| # | Requirement | Shown by |
|---|---|---|
| R1 | Someone who has not seen the notation can say what a described visualization would look like and what it is for | A reading trial on each example |
| R2 | One small core describes all the kinds in §2. A chart or a form is a vocabulary over the core, not a separate language | The same core elements in every example |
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

## 4. Approach

1. Specification and examples, with no code.
2. A functional prototype in OCaml that works for the given examples.
   It may reuse Vivace's code and need not integrate with it.

Taken from Vivace's practice: a concept enters the core when an example
needs it and stays when a second uses it; a text with two readings is
refused; a layout found by a solver is checked; decisions on goals,
meaning and notation are the maintainer's and are logged.
