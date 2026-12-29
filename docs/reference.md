# What the prototype reads

The part of the [core model](model.md) that is built, stated exactly.
A line outside it is reported as one this version cannot read, and is
never passed over. That includes a line beneath one that takes nothing
beneath it, and a part of a description where it would have no effect,
such as `expect:` in a template.

```bash
eval $(opam env --switch=5.3.0)   # if dune is not on the PATH
dune build
dune test
dune exec vis -- check examples/shop-overview.vis
dune exec vis -- draw examples/shop-overview.vis "Shop overview" -o overview.svg
dune exec vis -- draw examples/shop-overview.vis "Shop overview" \
  --after "a point in Q3 is pressed" -o q3.svg
dune exec vis -- check examples/steps-to-strip.vis
dune exec vis -- draw examples/binary-search.vis "How binary search works" \
  --step "Drop the right" -o drop.svg
dune exec vis -- draw examples/steps-to-strip.vis "Binary search, printed" -o strip.svg
```

All seven examples are read: Repairs by quarter, Shop overview, How binary
search works, Steps to strip with Binary search, printed, the two
diagrams of Shop activity, Book a repair, and Where a repair hour goes.

## 1. From a description to a drawing

| Step | Gives | Code |
|---|---|---|
| Outline | Lines, with those indented beneath each | `source.ml`, from Vivace |
| Model | Templates and visualizations, with their elements | `model.ml`, `reader.ml` |
| Scene | Every mark, with the values its properties show, for one view state. No positions or colours | `scene.ml` |
| Check | Problems, remarks, the tool's choices, expectations | `check.ml` |
| Layout | For a diagram, where each mark goes, looked for so as to meet `must:` and `should:` | `layout.ml` |
| Tasks | Whether the marks let a reader do what `reader can:` says | `tasks.ml`, and `form.ml` for a form |
| Message | Whether what `message:` claims is so | `claim.ml` |
| Drawing | Positions, colours, SVG | `svg.ml` |
| Ring | Both of these for a ring with notes around it, with `pictures.ml` | `ring.ml` |

Everything but the drawing, and rules about places, is worked out on the scene, so a description
is checked without being drawn (R10), and another renderer would replace
only the last step (R11).

## 2. Subject

```
subject:
  repairs done: repairs for each kind and quarter
    | kind \ quarter | Q1 | Q2 |
    | road           | 40 | 62 |
```

One record for each cell, with three fields: `kind`, `quarter` and
`repairs`. The field across the top has an order, the one it is written
in. The field down the side has none. `subject: that of NAME` takes
another visualization's.

```
subject:
  numbers: 2, 5, 8, 12
  target: 23
```

A list gives one record for each item, with two fields: the item, under
the list's name less its last s (`number`), and its `position`,
counted from 1. A single value (`target`) is named like a field and is
one value everywhere.

```
subject:
  activities, in order:
    | activity      | minutes | picture |
    | Fitting parts | 30      | spanner |
```

One record for each row, with the fields named across the top. A column is of
numbers if all of it is, and otherwise of words; one with both is a problem,
and so is an empty place. `in order` says that the rows are in order, which
gives the first field that order. No two rows may then begin alike.

A number is written with digits, a sign and a decimal point: `0x3E`,
`1_000` and `1e5` are words.

### An activity of a system

```
subject: activity Bring a first bicycle in, of system Repair shop
```

A subject in another model: an activity in a Vivace system, found in a
`.system` file beside the description. A `subject:` that stands at the
start of a line is that of every visualization in the file that gives
none and is not made from another.

Of the system, the names under `users:`, `components:`, `external
systems:` and `entities:` are read, and the one activity. In the activity:
steps, `WHO asks WHOM: WORDS`, with `asks`, `tells`, `calls`, `gets from`,
`sets in` or `updates`; `gives:`; and `when CONDITION:` with its steps,
ending in `stops`, `continues` or `goes to: ACTIVITY`. `started by:`,
`goal:`, `about:`, `achieves:`, `needs:`, `concerns:`, `ends:` and
`carries:` are allowed and not looked into. Any other line of the activity
(`chooses:`, `repeats until`, `in any order:`, `does:`) is reported. The rest
of the system is not looked into.

What it holds, with the words that name each field:

| For each | Fields |
|---|---|
| `participant` | `name`, `sort` (`user`, `component`, `external system`, `entity`), `description` |
| `step` | `who acts`, `who is addressed`, `words`, `verb`, `order of the steps`, `answer` |
| `branch` | `condition`, `ending` (`stops`, `continues`, `goes to ACTIVITY`) |
| `pair of participants with a step between them` | `how many steps are between them` |

`the participant's name` is a field of what the mark, or the mark it is
within, is for.

## 3. Elements

| Line | Draws |
|---|---|
| `a line for each F` | A line for each value of F |
| `through a point for each record of the F, in order of T` | Its points |
| `a bar for each F, top to bottom, in order of T, most first` | Bars. `least first` is the other order |
| `an upright line` | One, at a place across |
| `a text at the top`, `at the last point`, `beside it` | A text. `its title` marks the title |
| `a row of cells, one for each F, in order` | A cell for each item of a list |
| `a text inside`, `above the row`, `below the row` | A text |

Beneath an element, `PROPERTY shows T`:

| Property | Takes |
|---|---|
| `across` | Words that have an order |
| `up`, `length` | A number, `from 0` |
| `colour` | One of a list of words |
| `strength`, `outline`, `fill` | A view state, in levels |

For an infographic:

| Line | Draws |
|---|---|
| `a ring`, `a ring, like a clock face` | A ring of the ticks beneath it. Like a clock face, it has 60 ticks, or it is a problem, and 15, 30, 45 and 60 are written inside |
| `a tick for each U of each F, in order, clockwise from the top` | As many ticks for each F as its `Us` say (`minute`, `minutes`), a whole number. F must have an order. `colour` may show something |
| `a note for each F` | `beside its ticks, outside the ring`, with `its picture`, `a text`, or both |
| `its picture` | A drawing of what the field `picture` names: speech bubbles, magnifier, spanner, bicycle, pencil |
| `a text in the centre of the ring` | A text |
| `a text at the top, large` | A larger text, only with a ring |

For an activity:

| Line | Draws |
|---|---|
| `a column for each participant` | A top, and a line down from it. `a text at the top` |
| `an arrow for each step` | An arrow. `from the column of who acts`, `to the column of who is addressed`, `a text along it` |
| `a frame for each branch that has steps` | A frame `around the arrows of the branch's steps`. `a text in its corner`, `a text at its foot` |
| `a text for each branch that has no steps` | A note `beneath the arrow of the branch's step`, the step whose ending it is |
| `a box for each participant` | A box. `a text inside` |
| `a line for each pair of participants with a step between them` | A line that `joins their two boxes` |

| Property | Of | Takes |
|---|---|---|
| `down` | An arrow | A number |
| `thickness` | A line that joins | A number |
| `shape`, `shape of the top` | A box, a column | One of a list of words, each given `rounded` or `square`: `user is rounded, component is square` |

Levels say what each mark looks like, in words the tool knows: strength
is `full` or `faint`, outline `heavy` or `thin`, fill `filled` or
`empty`.

| Levels | For a view state that is |
|---|---|
| `inside is full, outside is faint` | A range: the mark's position is in it or not |
| `that cell is heavy, others are thin` | One value: the mark that has it |
| `the looked-at cell is filled when found is yes` | Shown, with another state naming the mark; otherwise the other level |

`says T` gives a text its words. Terms after a comma are run together,
and `and` puts a space between two.

**A term** is a field, a parameter or a view state; `F in the P`, the
field where P has its value; `the sum of F`, also `in the P`; `the F of V`, as `the minutes of Fitting
parts`, the field of the record that has the value V in another field; or
words in quotes. Only a text says anything: `says` beneath another mark is a
problem. A term must come to **one** value for the mark it is for. "road
has 4 values of repairs" is a problem, not a guess.

`the step's X` is the current step's `number`, `name`, or a value the
step gives itself, in quotes. In `the step's number and name`, `name` is
the step's too, unless something else is called `name`, when the tool
asks which.

`and` beside words in quotes that begin or end with a space is a
problem: it would put two spaces.

A parameter or view state hides a field of the same name.

## 4. Templates, parts and view state

A template's parameter takes `a list of records`, `an ordered field of
the records`, `a number field of the records` or `a field of the
records`. A visualization's takes one value, `a quarter`.

View state takes four forms: `NAME: a F, at first V`; `a F, if any`
(at first none); `a range of Fs, at first A to B`; `yes or no, at first
V`.

`steps:` names each step, with what changes beneath it. A line that
names a view state changes it, and the change carries over (V4). Any
other line is the step's own value, in quotes, and does not. A value not
in quotes under a name that is no view state is a problem. `viewer can:` takes
`go to the next step`, `go back`, `play all` and `go to the first
step`.

`side by side:` places visualizations as named parts. `added to PART:`
adds elements, and `when a SHAPE is pressed: STATE becomes the SHAPE's
F`. `view state:` holds `NAME: a F, at first V`. `shared: colour shows F,
the same in A and B` requires it.

### Transformations

```
transformation Steps to strip
  from: a visualization with steps
  to: a visualization with no view state
  a panel for each step, in order, left to right, wrapping
    a text at the top
      says the step's number and name
    the source's elements, with view state as it is at that step
  kept: subject, intent, message, what each property shows
  left out:
    what the viewer can do
      because: every step is already in view
  must:
    each panel has the same size and layout
```

This is the one form read. A visualization made by it says `from: NAME`
and `by: NAME`, and gets a panel for each step of its source.

## 5. What is checked

- Every view that presses can reach, and every value a parameter can
  take.
- The message, as below.
- `reader can:`, as below.
- `expect:`, in order, each press following from the view before.
- `refused:`, by making the change. It must be a problem, and the
  reason is compared with `because:`. A transformation's `from:` is
  refused by applying it.
- Every step, as a view. What each step sets must be a value its view
  state can hold. A visualization with steps must let the viewer go
  forward.
- That a transformation says what becomes of each aspect of what it
  takes: subject, intent, message, what each property shows, view state,
  steps, and what the viewer can do. Each is kept, left out with a
  reason, or made into something (`a panel for each step` makes steps,
  `with view state as it is at that step` makes view state). That what
  it keeps fits what it gives.
- `must: each panel has the same size and layout`: the panels' marks
  have the same shapes, places and nesting. The size is the renderer's,
  which draws every panel the same size.
- That the renderer can draw all of it. What it would leave out is a
  problem that begins "This version cannot draw", as in §8. This check
  and the next depend on the renderer or the layout.
- The rules of a diagram or a ring, by the places its layout found:

  | Rule | For | Under |
  |---|---|---|
  | `no text overlaps another` | Any diagram, a ring | `must:` or `should:` |
  | `SORTs are left of SORTs`, as `users are left of components` | Columns | Either |
  | `arrows are short` | Columns | `should:` only |
  | `no note overlaps another` | A ring | Either |
  | `no box overlaps another` | Boxes | Either |
  | `no line passes through a box it does not join` | Boxes | Either |
  | `lines do not cross` | Boxes | Either |
  | `boxes joined by thicker lines are nearer` | Boxes | `should:` only |

  One under `must:` that the places break is a problem, "This version
  cannot draw it so that". One under `should:` is a remark. `arrows are
  short` is neither: the tool says how many columns arrows pass over. A
  rule about what the diagram does not have is a problem.
- That two parameters, view states or parts do not have one name, and
  that a step does not give one thing twice.

`expect:` reads, besides the forms of the first slice: `steps: N`,
`panels: N`, `at STEP, ...`, `in panel N, ...`, `cells in play say:
23, 38` (a view state), `cells at full strength say: ...`, `every cell
is full strength`, `the filled cell says 23`, `frames: 1, around 1 arrow`.

`expect:` and `refused:` are tried only when there are no problems.

`emphasis:` takes `the SHAPE of V` and `other SHAPEs`, each `strong` or
`quiet`. It is drawn on lines, ticks and notes: `the ticks and note of
Fitting parts, strong`.

`style:` takes any words, with commas between. `hand-drawn` is followed around
a ring. Every other wish is remarked on as not followed.

### What a message claims

A is a value, such as `cargo`, F a number field, such as `repairs`.

| Form | Is so when |
|---|---|
| `in WHEN, A passes B` | A is above B then, and was not just before |
| `A is SHARE of the F` | It is exactly that: half, a third, two thirds, a quarter, three quarters, a fifth or a tenth |
| `A is 38% of the F`, `A is 38.3% of the F` | It is that when rounded to the digits written, a half upwards |
| `A has the most F`, `the fewest`, `the least` | Every other is less, or more. A tie will not do |
| `A has more F than B`, `fewer`, `less` | |
| `A rises in every T`, `falls` | Each T is above the one before |
| `A rises from 12 to 41 F`, `falls` | Those are the first and the last. What is between is not looked at |
| `A rises from 15% to 38% of the F`, `falls` | The same, each a share of all the F then |

`in WHEN, ` may come before all but the last three. Without it, a share is of
the whole subject, and the others need A to have one number.

A message that is not so is a problem, and so is one in these forms that names
what is not there. Another form is remarked on as not checked, and so is a
share in words of what is no number, such as `half of the battle`. A remark is
made when A does not stand out from the rest, on lines, ticks and notes. On
other marks this version cannot draw emphasis, and says nothing of it.

### What a reader can do

One line, or several beneath `reader can:`. Each is looked for in the views that
can be reached. A template's are checked where it is used.

| Form | Is so when | Poorly so when |
|---|---|---|
| `follow M of one S over T` | A line for each S goes through points with T across and M up | M is there for one T at a time |
| `compare M between Ss` | Bars, points on lines or ticks show M for every S | M is only written, or shown in another way |
| `compare the share of M between Ss` | The ticks of a ring do | |
| `read M of each S` | A text says M for every S | M is only read off a scale, or written for one of several times |
| `follow the steps in order` | Down shows the order, or the visualization has steps | The order is only written |
| `tell F in each THING`, of a subject in another model | A text says F, or a property with a key shows it, or an arrow joins named columns | Only thickness shows it |
| `tell which participants have a step between them` | Lines join named boxes | Arrows join named columns |

The two that begin with `compare`, and `read`, may end in `in one T` or `in the
T`. `read` may also end in `in any T`, for which every T must be reachable. `at` does as well
as `in`. In all but the last three, a reader must also be able to know which S a
mark is for, by a label or a key. In a form:

| Form | Is so when |
|---|---|
| `choose a NAME`, `choose a NAME of the OTHER` | A choice offers it |
| An operation, in the words the button asks for it | The button asks for it |
| `tell how the ASKING ended` | A text says so, and no two endings alike |

One that is not so is a problem, and one poorly so a remark. A line in another
form is remarked on as not checked (V13). A line in one of these forms that
names what is not there is a problem.

### Forms

```
subject: data Shop records
view state:
  customer: a customer, if any
  bicycle: a bicycle of the customer, if any
  result: an ending of the booking, if any
  job: the repair job booked, if any
a column, top to bottom:
  a choice of customer
    offers customers, in order of name
    each says name and phone
  a button
    says "Book a repair"
    enabled when bicycle is chosen
    when pressed:
      ask for: book a job for the bicycle
        gives: the job
      result becomes how it ended
when customer changes: bicycle, result and job are cleared
```

The subject is a `.data` file of Vivace's, beside this one, found by the name
in its first line. Read from it: record types, their fields and
`identified by:`; of each operation, its sentence, `ends:` and `gives:`; and
example records in tables. The rest of the file is the model's own and is
passed over without remark. The operation is never run (V9).

| Line | Meaning |
|---|---|
| `NAME: a RECORD, if any` | A record the viewer chooses |
| `NAME: a RECORD of the OTHER, if any` | One that a field ties to the record `OTHER` holds. One field must |
| `NAME: an ending of the ..., if any` | How the operation ended. The words after `of the` are not looked into |
| `NAME: the RECORD ENDING, if any` | What the operation gives when it ends the ordinary way, its first |
| `a choice of NAME` | `offers RECORDS`, or `RECORDS of the OTHER`, and `, in order of FIELD`; `each says` fields and words in quotes |
| `a button` | `says "..."`; `when pressed:` with `ask for:` one operation, `gives: the NAME`, `NAME becomes how it ended` |
| `a text` | `says` words in quotes and `the NAME's FIELD`; or `says, by result:` with a line `ENDING: WORDS` for each |
| `present when`, `enabled when` | `NAME is chosen`, or `there is a NAME`: the view state has a value |
| `when NAME changes: ... are cleared` | View state taken away |

In `ask for:`, `the NAME` stands in a slot, and the rest is the operation's
sentence. A form is held to these, each a problem if not met:

- every ending of the operation is covered (V4), and none it does not have;
- the button is enabled only when what the operation takes is chosen, and it
  is of the right type;
- nothing speaks of, or offers from, what may not be there;
- a choice within another is cleared when the other changes;
- each view state has something that gives it a value.

`expect, with EXAMPLES:` names the records, or the first set is used. Beneath:

| Line | Holds when |
|---|---|
| `when NAME is VALUE:` | Chosen by what the choice says of it, or what identifies it. It must be offered |
| `when the button is pressed, ending E, giving ID:` | `ending` is needed where there is more than one, `giving` never. `NAME is VALUE and the button is pressed, ...` does both |
| `present: ...` | These controls and no others are there |
| `choice of NAME offers: ...` | What identifies each record, or `nothing` |
| `button is enabled`, `button is not enabled` | |
| `the text says "..."` | |

What a viewer cannot do, such as pressing a button that is not enabled, is a
problem, and the lines after it are not tried. `vis draw` takes the same
words after `--after`.

## 6. What is reported

**Problems** make a description unsound. **Remarks** do not: a field that
nothing shows, a mark or colour that nothing explains, a step's value that
nothing says, a guide left out that there would not have been, a message
not checked, what a reader can do poorly or in words not checked, a refusal
for another reason. **Chosen by the tool** lists
guides, scales, colours and what emphasis looks like.

A problem that is this version's and not the description's, a line it
cannot read or something it cannot draw, is not called unsound. The report
ends "Not checked in full" or "Not drawn", and the exit code is 2, for
`check` and for `draw`.

## 7. Chosen in building

Open to correction.

1. The field across a table's top has an order and the one down its
   side has none.
2. A parameter hides a field of the same name.
3. "Passes" means above now and not above just before.
4. A scale covers the subject's largest value, so it does not change
   when the view does, and lengths in two views can be compared.
5. A field has one colour for each value wherever it is shown, also
   without `shared:`.
6. Emphasis is thickness and a bold label. It never fades a colour.
7. Presses in `expect:` follow on from each other. Ruled (V9).
8. A pressable point does not look pressable.
9. `guides: colour: none` is read as no key, as the example means it (M6,
   not ruled).
10. A list gives each item a `position`, counted from 1.
11. A step's own values, such as its narration, do not carry over to the
    next step; view state does (V4).
12. In `the step's number and name`, `the step's` carries over to
    `name`, unless that is ambiguous.
13. The level words of strength, outline and fill are fixed.
14. A visualization with steps and no way forward is a problem.
15. A transformation accounts for each aspect of what it takes, or it is
    a problem. Ruled (V7).
16. A strip has panels in rows of three, and one key for all of them.
17. What the viewer can do is drawn as buttons beneath, which cannot be
    pressed. A view at a step is drawn with `--step`.
18. A step's own value that no text says is a remark, not a problem, as
    a transformation may use it.
19. What is read and cannot be drawn stops the drawing. It is not drawn in
    part with a warning.
20. A subject at the start of a line serves the whole file.
21. An activity's participants are those its steps name, not all the
    system's.
22. `the step's` in an arrow is the activity's step. In a visualization
    that has steps of its own, it is refused as either.
23. A shape is given for each word there is, or it is a problem.
24. Rules of more and less (`arrows are short`) cannot be required.
25. What is not asked is still sought, last: columns stay near where
    arrows need them, and lines out of boxes, also when no rule says so.
26. Boxes stand on a grid. A width of text is a guess on the wide side, as
    nothing here measures a font.
27. Down, for the order of steps, gets a line beneath that says so, as V5
    gives every showing a guide.
28. A visualization with `a column, top to bottom:` is a form. It is read
    apart from charts and diagrams, by `form.ml`.
29. A choice is drawn as a list, all of it in view, headed by its view
    state's name.
30. A choice offers in the order the records have, unless `in order of` says
    otherwise, which is from least to greatest as text.
31. Where a choice says no order, `offers:` in `expect:` is compared
    without regard to order.
32. Clearing carries on: what is cleared has changed. Choosing the same again
    changes nothing. A press takes away what the press before it gave.
33. A choice that must follow another and does not is a problem. An answer
    that stays when what was asked about changes is a remark.
34. An ending is covered by a line for it in `says, by result:`, or by a text
    that says the same however it ends, `present when there is a result`.
35. Each tick stands in the middle of its place, so that Fitting parts is from
    20 to 50 on the clock.
36. `like a clock face` is held to 60 ticks.
37. Which field a tick counts is found by its plural: `each minute` is for
    `minutes`.
38. A share is exact. "Half" is not said of 31 of 60.
39. A note says which colour is which, so there is then no key. Its line and
    picture have the colour of its ticks.
40. A note is by the middle of its ticks, or turned or moved out where there is
    no room. A line goes from it to its ticks.
41. A picture that this version has no drawing of stops the drawing.
42. Strong is a longer and thicker tick, a bold note and a thicker picture.
43. Hand-drawn is uneven lines, the same each time, and the letters of whatever
    handwriting font the viewer's machine has.
44. The forms of `reader can:` in §5, and what counts as poorly so. No reader
    has been tried on them.
45. A share is found only in a ring of ticks. Bars side by side do not show
    their total.
46. A field may be named in the plural: `between kinds`, `between activities`.
47. `passes` and `rises in every` name no number field, so the subject must have
    just one.
48. What a message is compared with may stand out as much as what it is about,
    and not more.

## 8. Not built

**Read, and refused by the renderer:** a chart beside a row of cells;
buttons or panels for anything but a row of cells; the steps of a part;
bars and lines in one chart; emphasis on anything but a line; a text at a
place its mark has none for, such as `above the row` in a chart; an upright
line without lines to place it by; a property on a mark that does not
show it, such as the colour of a point; a diagram beside another
visualization, in steps or in panels; an arrow from a participant to
itself.

**Not read, or not checked:**

Marks per unit other than ticks in a ring; a ring beside another
visualization, or two rings; other pictures and styles. In a form: more than one button
or text, a second operation, a field that may be missing, a slot that takes a
plain value or an optional part, view state that is not a record, an ending
or what is given, a form beside another visualization, and an example set
that changes another.
Relations (`must:`, `should:`) other than those above. Subjects in other
models but an activity of a system. Any transformation but the one above. Presses
inside a drawing: a view is drawn with `--after`. Parts within parts. What a
transformation makes of `reader can:`, which is not among the aspects it
accounts for. Messages about steps, such as
"23 is found in 3 looks among 10 numbers".
