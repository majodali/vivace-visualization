# Reading trial 1: results (2026-12-20)

Ten fresh readers, one Sonnet and one Haiku for each of five groups.
The task and the expected answers are in [task.md](task.md), written
first; the readers' full reports are in [reports/](reports/).

## 1. Were they understood?

**No answer to the 60 graded (30 questions, two readers each) was
wrong.** Every reader also said correctly what each visualization is
for. One reader would not commit on A6 (does adding to an included
visualization change the original?). Both readers hedged on D1 and D4
(what carries over between steps; what each printed panel repeats) and
E3 (what a note says), and reached the expected answer.

**What this does not show.**

- The questions were too easy to separate good notation from adequate
  notation. Nothing can be concluded about which parts read *better*.
- Language models are practised at near-English notations. This is not
  evidence about people.
- Comments and `expect:` blocks helped: D's readers needed the opening
  comment for D1, and B's needed `expect:` for the frames.
- Two slips occurred outside the graded questions. A-haiku listed as
  unstated that bars start at 0, which is stated. E-sonnet placed the
  30 fitting minutes at the right and lower right; they run through
  the bottom to the left.

## 2. Faults found in the examples

| # | Fault | Found by |
|---|---|---|
| X1 | `repairs-by-quarter`: the table has a column for each quarter, and the template wants one record for each point with fields `quarter` and `repairs`. Nothing says how one becomes the other | A-sonnet |
| X2 | `shop-activity`: "a frame for each branch" gives four frames; `expect:` says one. Three branches have no arrows | Both B |
| X3 | `repairs-by-quarter`: the intent speaks of the *mix*, which is shares; the chart shows counts | A-sonnet |
| X4 | `steps-to-strip`: `refused:` tests the transformation and stands under its use | D-sonnet |
| X5 | `book-a-repair`: "the job number" comes from the operation's answer, which the form never names | Both C |

## 3. Meanings the notation leaves open

| # | Question | Met in | Proposed rule |
|---|---|---|---|
| M1 | Does view state last from step to step? | Both D | Yes, until a step changes it. Said in the language, not a comment |
| M2 | What is drawn around or for nothing? | Both B | Nothing |
| M3 | Is a `message:` shown to the viewer? | Both A, both D | No, unless an element says it |
| M4 | Does `added to` change the included visualization? | Both A | No. The addition belongs to the combination |
| M5 | Does each `when` in `expect:` follow from the one before? | C-sonnet, A-sonnet | Yes, in order from "at first" |
| M6 | Does `guides: colour: none` mean no colour? | A-haiku | Rename: `key: none` |
| M7 | What happens at an ending the form does not list? | Both C (asked) | A problem, reported when the form is checked |
| M8 | What happens at the first and last step? | Both D (asked) | Nothing further; the control is not enabled |
| M9 | What does a press do where none is stated? | Both A (asked) | Nothing |

## 4. What every reader had to decide

Palette, sizes, line weights, spacing, fonts, where labels sit, what
`strong` and `quiet` look like, the kind of control, the order within a
group. These were left out on purpose. The lists support the position
in model.md §5 (3): the tool chooses, and reports what it chose. Vague
preferences (`nearer`, `short`, `beside`) were named as gaps by B and E.

## 5. Intent

| Form | What readers said it added |
|---|---|
| `message:` | Both A: the most useful, says where to look and can be checked. E-sonnet: useful. E-haiku and both D: mostly restates the content |
| `intent:` in words | D-haiku: the only place the point (halving) is stated. D-sonnet and both A: little or nothing new |
| `reader can:` | Mostly a restatement (A, B, C). In Shop overview, both A: explains why the second view is there |

**Read with care.** Readers had the finished representation in front of
them, so intent had little left to tell. Its use in *choosing* a
representation, and in catching a poor one, was not tested. X3 is a
hint of the second: a stated intent let a reader see that the chart did
not quite serve it.

## 6. Combining

Nothing broke, and little was tried. The one uncertainty is M4. What
happens when an included visualization changes was not tested.

## 7. Next trials, proposed

1. **Drawing.** Two readers each draw the same description, apart.
   Where the drawings differ in what they *say*, the description is
   not finished; where they differ in looks, that is style.
2. **Intent.** Give a subject and an intent with no representation, in
   each of the three forms, and compare what is proposed. Separately,
   plant a representation that does not serve its intent.
3. **Change.** Alter an included visualization and ask what breaks.
