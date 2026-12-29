# Findings

What building has taught. Trials have their own records under
[trials/](../trials/).

### B1. The checker found a fault that its four readers did not

*Found.* In Shop overview a bar's text said "kind and repairs". A bar is
for a kind, and a kind has four values of repairs. The two agents who
read it and the two who drew it took it as the chosen quarter's. The tool asks which.
*So.* A description can be clear to every reader and still be loose. The
example now says "repairs in the quarter". Whether the tool should
accept the shorter form where only one reading makes sense is a
question of notation.

### B2. A change to an included visualization is caught by the one that includes it

*Found.* Changing one number in Repairs by quarter makes Shop overview
report two expectations that no longer come out (`test/broken.t`). With
combining unrestricted (V3), `expect:` is what guards it. Without
expectations, only structural breaks are found: a missing part, field,
point or value.
*So.* First guidance on combining: say with `expect:` what you rely on.

### B3. A scene without positions was enough for every check

*Found.* Counts, titles, the order of bars, what a press changes and
what nothing shows are all answered from marks and the values they show.
*So.* The split between description and drawing holds for this example.
Relations such as "no box overlaps another" will need positions, and
will test it.

### B4. Two spaces, found by reading the example to build it

*Found.* Binary search said `"Looking for " and the target`. `and` puts
a space between terms, so the text would read "Looking for  23". I found
it by reading, not the tool. The tool now reports it.
*So.* The example says `"Looking for" and the target`.

### B5. Carrying view state over keeps a dropped cell outlined

*Found.* By V4, `looked at` carries over. In "Drop the left" and "Drop
the right", the cell last looked at is faint and still has a heavy
outline (panels 3 and 5 of the strip). Nothing in the example says it
should lose it.
*So.* Either the author writes `looked at: none` in those steps, or a
look ends with its step. Ruled (V7): the author writes it, and the example
now does.

### B6. The key rule adds a key to the explanation in steps

*Found.* By V5, strength, outline and fill each get a key: "faint: not
in play", "heavy: looked at", "filled: looked at, when found is yes".
The narration says much the same. The tool reports that it added the key.
*So.* The rule works as ruled. Whether a narration should count as a
label, as a text beside a mark does, is open.

### B7. What a transformation keeps can be checked; what it changes, so far, only by use

*Found.* The tool asks Steps to strip to account for each aspect of what
it takes (reference §7, item 15). Taking `message` out of `kept:` is
reported. That panels have the same layout is checked on the scene. That
they have the same size is true only because the renderer draws them so.
*So.* B3 holds half way for the first relation. The aspects listed are
close to the layers proposed in [model.md §7](model.md#7-proposed-layers).

### B8. "Sound" was said of lines that had been passed over

*Found.* In a review on 2026-12-23, by putting faults into copies of the
examples, and not by the tool or its tests. Lines beneath a line that
takes none, `expect:` in a template, a misspelled view state in a step, a
text with no place in a chart, and a chart beside a row of cells were
all called sound, and had no effect. The tests had tried only faults the
tool already looked for.
*So.* The reader now reports each, and the renderer names what it would
leave out (`test/strict.t`). When a form is added, test also what stands
beneath it and where it does not belong.

### B9. Relations need places, and the scene still does not

*Found.* `no box overlaps another` cannot be answered from the scene, as B3
expected. The scene was left as it is. A step of its own, `layout.ml`,
looks for places that meet `must:` and `should:`, and the places it found
are then tried against each rule. Charts did not need it.
*So.* The split of B3 holds with one more layer, arrangement, between
representation and drawing, as in [model.md §7](model.md#7-proposed-layers).
A rule about places is checked without drawing, but not without a layout,
so another renderer must use this layout or check its own.

### B10. Some relations are true or false, and some are more or less

*Found.* "no text overlaps another" is met or not. "arrows are short" and
"boxes joined by thicker lines are nearer" are only met more or less.
*So.* The second sort can be wanted and not required: under `must:` it is
refused. What is wanted and not met is a remark that names a case.

### B11. The remark on what nothing shows finds the drawing trial's fault

*Found.* The trial's two drawings hid that four branches end the
activity. The example then showed it for the one that has steps. For the
rest the tool said "Nothing shows these branches: already in the workshop,
already started, nothing done", and that the step's verb and answer are
lost.
*So.* The remark of V5 does the work it was proposed for. The
maintainer had the example show those three as well, as a text beneath the
arrow each belongs to, and the tool then no longer said so.

### B12. What a form must cover can be checked without running anything

*Found.* The endings of the operation, what it gives and what it takes are
in the first lines of its definition. With them alone the tool finds an
ending nobody is told of, a button that can be pressed with nothing chosen,
a bicycle that stays chosen when its owner is changed, and a text that
speaks of a job when none was made.
*So.* A description of a user interface can be held to V4 while the
operation stays the data model's (V9). Whether GX99817 really is in the
workshop is a question for Vivace, which can run it.

### B13. The booking form was read by ten agents and had a double space

*Found.* The example said `"Booked. The job is " and the job's job number`.
`and` puts a space there itself, so that is two. The tool refused it. The
example also never tried the ending "booked".
*So.* Both are put right in the example. That `and` adds the space
is easy to forget when writing, as the words in quotes look complete.

### B14. Words given to a mark that is not a text were lost

*Found.* `says "..."` beneath a line, a bar or a cell was read and then
never drawn, and the description was called sound. The review behind B8
missed it.
*So.* It is a problem now: "A line says nothing itself. Its words go in a
text beneath it." (`test/strict.t`).

### B15. Words that fit a person need a choice to fit a checker

*Found.* The reading trial's readers asked of the infographic where a tick
stands in its minute, whether a note says its activity's name, and where the
pictures come from. Each had to be settled before a line could be drawn, and
two of the three by a ruling (V10).
*So.* What readers hedge on is a good list of what to ask before building.
"Half the hour is spent fitting parts" became plainer and duller to be
checked. Whether an author would accept that is for a trial with people.

### B16. Eleven reader tasks, and seven had to be reworded to be checked

*Found.* The reading trial's readers called most of `reader can:` a
restatement. As words, nothing could go wrong with it. "See how the work of
each kind changes" did not say what is seen, or by what. Four of the eleven
could be checked as they stood. Once they were, taking the labels off the
lines of Repairs by quarter became a problem and not a remark: its
template promises that series can be compared, and nothing said which line is
which.
*Also found,* by trying to break it: the first version refused "compare loans
between months" of a line chart, whose points show just that. A check of what
a reader can do may be wrong in both directions, and only the examples and
some changes to them have been tried.
*So.* The forms are few and exact, and other words are remarked on (V13). They
are plainer than what they replace, as in B15.
