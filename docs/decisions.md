# Decisions

## V1. Purpose, scope and approach (2026-12-20)

Ruled by the maintainer, in answer to five questions:

1. The main purpose, as with all Vivace models, is "creating a shared
   language that is efficient for humans to understand". Also
   important: generation, parametric visualization such as templates,
   checking, reasoning, combining and transforming.
2. Intent "figures strongly in visualization, but we'll have to
   experiment with how it is represented and used".
3. Content may come from a subject model or be authored. Both are
   allowed.
4. Interaction is there "to make information easier to present,
   navigate and understand", up to collecting simple information from
   viewers. The limit "may appear arbitrary in some cases".
5. Specification and examples first, then a functional prototype in
   OCaml for the given examples. Vivace's code may be reused; no
   particular integration is required.

## V2. Patterns and standards, in time (2026-12-20)

Stated by the maintainer as part of the purpose: the model "will
ultimately be used to describe visualization patterns and standards, so
high quality visualization solutions can be generated for specific input
models and instances". It "won't impact us early on, but good to track".
Tracked as R12 in the [charter](charter.md) and in
[model.md §6](model.md#6-tracked-patterns-and-standards).

Asked for at the same time: examples of combining and transforming.

## V3. Combining is unrestricted for now (2026-12-20)

A visualization may reach into any element of one it includes. The
maintainer: "allow everything. The trials should help us clarify what
rules or guidance are required to avoid 'breaking things'."

Approved at the same time: reading trials on the examples as they are.

## V4. Four rules after the first reading trial (2026-12-20)

Ruled, as recommended after [reading trial 1](../trials/reading-1/results.md):

1. View state carries over from step to step until something changes it.
2. A `message:` is not shown to the viewer unless an element says it.
3. An addition to an included visualization belongs to the combination
   and leaves the original alone.
4. A form that does not cover every ending of the operation it asks for
   is reported as a problem.

Approved with them: fixing the faults found in the examples (X1 to X5),
and trials of drawing and of intent. The other proposals in §3 of the
results (M2, M5, M6, M8, M9) were not put, and stand as proposals.

*Chosen in fixing, open to correction:* a table headed `kind \ quarter`
holds one record for each cell; `gives: the NAME` beneath `ask for:`
names what the operation answers with, as in Vivace.

## V5. Five rules after the second trials, and the prototype (2026-12-20)

Ruled, as recommended after the [drawing](../trials/drawing-1/results.md)
and [intent](../trials/intent-1/results.md) trials:

1. A visualization's name is not shown unless a text says it.
2. Axes and keys are added unless left out or replaced by labels, and
   the tool reports which it added.
3. Emphasis may not change a property that already shows something.
4. The tool remarks on parts of the subject that nothing shows. This is
   a remark, not a problem.
5. Intent keeps its three forms: words say why, reader tasks are for
   matching and checking, messages are claims that are checked and that
   guide emphasis.

Approved with them: a prototype in OCaml, beginning with Shop overview.

*Chosen in building, open to correction:* those listed in
[reference.md §7](reference.md#7-chosen-in-building).

## V6. Strict terms, and the second slice (2026-12-20)

Ruled, as recommended after the first slice:

1. A term must come to one value for its mark. "kind and repairs" stays
   refused where a kind has several values of repairs, even when only
   one reading makes sense to a person (B1).

Approved with it: the second slice, the explanation in steps and its
printed strip.

*Raised by the maintainer, not yet ruled:* visualization may have
layers, such as explicit layout and representation at one level and
inferred relationships at the next, and there may be other ways to
separate its concerns. This may help with rules and guidance for
composing and decomposing. Taken up as a proposal in
[model.md §7](model.md#7-proposed-layers).

*Chosen in building, open to correction:* items 10 to 17 of
[reference.md §7](reference.md#7-chosen-in-building). Item 15 is a rule
and needs a ruling.

## V7. Three rulings before the activity diagrams (2026-12-28)

Ruled, as recommended after the review of 2026-12-23:

1. A transformation accounts for each aspect of what it takes: kept, left
   out with a reason, or made into something. One that does not is a
   problem.
2. Binary search says `looked at: none` where a cell is dropped. View state
   carries over as in V4, with no exception for a look (B5).
3. `shop-activity.vis` shows that a known customer ends the activity.

Approved with them: the third slice, the activity diagrams.

*Chosen in building, open to correction:* the words of the third ruling,
`a text at its foot` that says `"the activity" and the branch's ending`;
and items 18 to 27 of [reference.md §7](reference.md#7-chosen-in-building).

## V8. Every ending of the shop's activity is shown (2026-12-28)

Ruled, as recommended: `shop-activity.vis` shows the three branches that
stop the activity and have no steps, as well as the one that has.

*Chosen in building, open to correction:* `a text for each branch that has
no steps`, `beneath the arrow of the branch's step`, saying "if already
started: the activity stops".

## V9. Three rulings before the booking form (2026-12-28)

Ruled, as recommended:

1. The prototype never runs an operation. An expectation says how it ends:
   `the button is pressed, ending already in the workshop`. That every
   ending is covered is checked against the data model (V4). A wrong claim
   about which records end which way is not caught here.
2. Each `when` in `expect:` follows from the view the one before it left,
   beginning at first (M5 of the first reading trial).
3. `present:` is the whole list of what is on the screen.

Approved with them: the fourth slice, the booking form.

*Chosen in building, open to correction:* `, giving J-6`, for what
identifies the record the operation gives; and items 28 to 34 of
[reference.md §7](reference.md#7-chosen-in-building).

## V10. Four rulings before the infographic (2026-12-28)

Ruled, as recommended:

1. A message may say that a thing is a stated share of a total, and is
   checked: `Fitting parts is half of the minutes`. The example's message
   is now that, and no longer "half the hour is spent fitting parts".
2. Numbers in the infographic's texts come from the subject. New for it:
   `the minutes of Fitting parts`, a field for the record that a value of
   another names. The notes say `activity and minutes and "min"`.
3. A picture's name says what is pictured. The renderer has drawings of its
   own, beginning with the five in the example, and says so when it has none.
4. `style:` is a wish. Any words are allowed, those the tool knows are
   followed, and the rest are remarked on. It never makes a description
   unsound.

Approved with them: the fifth slice, the infographic.

*Chosen in building, open to correction:* items 35 to 43 of
[reference.md §7](reference.md#7-chosen-in-building).

## V11. The first trial with people compares the notation with English (2026-12-28)

Ruled, as recommended: in [people trial 1](../trials/people-1/plan.md) the
notation is compared with plain English, which people use now and need not
learn.

Left open then: who takes part and who runs it, and the limits set beforehand
(its §4 and §6).

## V12. The limits of the first trial with people (2026-12-28)

Accepted as they stand: the results in
[people trial 1, §4](../trials/people-1/plan.md#4-what-would-change-the-language),
and what each would lead to. They are not changed once anyone has taken part.

Still open: who takes part, how many, and who runs it.

## V13. What a reader can do is checked (2026-12-28)

Ruled:

1. Tasks about data, diagrams and forms are all checked, in a few exact forms.
   (Recommended was data alone, the rules for the others being less certain.)
2. A task in other words is remarked on as not checked, as recommended.
3. A task that nothing serves is a problem, and one served poorly a remark, as
   recommended.

*Chosen in building, open to correction:* the forms and what serves each
([reference.md §5](reference.md#what-a-reader-can-do), and §7, items 44 to
46); and the parameter `when` of Change over time, now `time`, so that its task
reads "over time".

Accepted afterwards: the new wording of seven of the examples' eleven tasks.

## V14. More kinds of message are checked (2026-12-29)

Ruled, as recommended:

1. Four more kinds are checked: most and least, more and fewer, rise and fall,
   and percentages. "Cargo rises" alone could mean two things and is not read.
2. A percentage is true when it is right to the digits written: 38.3% may be
   called 38%, and not 39%. Shares in words stay exact.
3. "23 is found in 3 looks among 10 numbers" stays a remark. Claims about steps
   wait for a second case.
4. A remark is made when the picture does not make what its message is about
   stand out.

*Chosen in building, open to correction:* items 47 and 48 of
[reference.md §7](reference.md#7-chosen-in-building); no remark on emphasis
where this version cannot draw it, as on bars; and a misspelt name in `in Q3,
carga passes city` is now a problem, where it was a remark.

## V15. The maintainer runs the two try-outs of the trial with people (2026-12-29)

Ruled. Still open: who takes part, and who runs the eight sessions that count.

## V16. The purpose is widened (2026-12-29)

Stated by the maintainer: "to build a formal metamodel where all kinds of visual
communication and interaction can be specified, analyzed and optimized", so as
"to enable agents to communicate with humans more visually, more effectively,
more efficiently, more engagingly and with more novelty and imagination (useful
imagination)". "One of the greatest risks I see in human/agent collaboration is
poor communication and communication fatigue."

Agreed: to revise the [charter](charter.md) so, with the one who looks at the
picture first; to run a small comparison of an agent with the language and
without it; and that change, certainty and the other needs matter more than 3D,
which the maintainer had raised as an example.

This widens V1, whose main purpose was the shared language itself. The wording
of the charter, and [facets.md](facets.md), are proposed.

*To be looked at again:* the limits of the trial with people (V12) were set for
the older purpose. One says that notation slower to read than English, and no
more exact, is in question before anything more is built. If agents do most of
the writing, that weighs less.

## V17. A review tool, and the workspace as a facet (2026-12-29)

The maintainer, on [comparison 1](../trials/comparison-1/results.md): "This test
was very useful, but perhaps least for making this decision."

Ruled:

1. A review tool is to be built "for running these kinds of tests", for the
   maintainer's reviews and for other test subjects. It standardizes how feedback
   is gathered, takes in free text, and supports interaction, "either within the
   visualization or to select or highlight visual components" as part of the
   feedback.
2. The visualization as a **workspace** is a facet ([facets.md §6](facets.md#6-the-workspace)).

**Not ruled:** whether what must be true becomes the core and the notation for form
optional ([results §6](../trials/comparison-1/results.md#6-proposed)). The question
stays open.

Asked who the other reviewers will be: "mostly sitting with me". So a sitting can be
handed over at the maintainer's device ([review.md §4](review.md#4-sitting-with-someone)).

*Chosen in building, open to correction:* everything in [review.md](review.md)
about what is asked, in what order, and what is kept.
