# Reading trial 1: the examples as they are

**Asks:** can a reader who has never seen the notation say what a
visualization looks like and what it is for (R1)? Where do readers
guess? Which form of intent tells them anything?

**Subjects.** Ten fresh agents: for each group, one on Sonnet and one
on Haiku. Each is given the group's files and the task, and no manual.

**Known weakness.** The files are as they stand, so their opening
comments and `expect:` blocks help the reader. Questions avoid what
those state outright where they can.

The answers below were written before any subject ran.

## The task

> You are given a description, in a notation you have not seen, of one or
> more visualizations. There is no manual. Open only the files in this
> folder. Do not search elsewhere, do not change anything, and do not
> write files. There is nothing to run.
>
> Answer from the text. Where the text does not settle something, say so;
> do not fill the gap silently. Be blunt: your difficulties are the result
> we want.
>
> Part 1
> P1. Describe what a viewer would see, well enough for someone to sketch it.
> P2. What is each visualization for?
>
> Part 2: questions
> (the group's questions, below)
> Part 3
> P3. List each line you are unsure of, with the readings it could have.
> P4. List what you would have to decide for yourself in order to draw or build it.
> P5. For each `intent:`, `reader can:` and `message:` entry, what did it tell you that the rest of the text did not? "Nothing" is a fine answer.
> P6. What was hardest to read, and what would you change?
>
> Your final message is the record of your answers. Number them P1 to P6 and
> by question. Keep it under 900 words.
>

## Questions and expected answers

### Group A: repairs-by-quarter.vis, shop-overview.vis

| # | Question | Expected |
|---|---|---|
| A1 | In which quarters is cargo the highest of the lines? | Q4 only |
| A2 | How does a viewer tell which line is cargo? Is there a legend? | Its name at its last point, and its colour; no legend |
| A3 | What would you write to plot different records with the same design? | A visualization that uses Change over time, with its four parameters and a subject |
| A4 | In Shop overview, a viewer presses the point for road in Q1. What changes, and what do the title and the bars now say, in order? | Chosen quarter becomes Q1; the upright line moves to Q1; "Q1: 82 repairs"; road 40, city 30, cargo 12 |
| A5 | What happens when a viewer presses a bar? | Nothing is stated, so nothing |
| A6 | Was Repairs by quarter itself changed by being used in Shop overview? | No; the additions belong to the overview |

### Group B: shop-activity.vis, repairs.system (the subject)

| # | Question | Expected |
|---|---|---|
| B1 | In the first visualization, which columns have a rounded top and which a square one? | Rounded: customer, mechanic, counter staff. Square: customer book, job sheet |
| B2 | Which arrow is in a frame, from whom to whom, and what does the frame say? | "welcome back", counter staff to customer; known |
| B3 | The activity has other `when ...:` blocks. Are they framed? Does the text settle it? | Only through `expect:` (1 frame). "A frame for each branch" alone does not settle it |
| B4 | In the second visualization, which line or lines are thickest? | Counter staff with customer book, and mechanic with job sheet: 3 steps each |
| B5 | Which pairs of participants have no line? | Customer with customer book, job sheet, mechanic; mechanic with customer book; customer book with job sheet |
| B6 | Is a drawing acceptable in which two lines cross? In which a line passes behind a box it does not join? | Yes, though less good; no |

### Group C: book-a-repair.vis, repairs.data (the subject)

| # | Question | Expected |
|---|---|---|
| C1 | Starting from the example set "a week in March", a viewer chooses Ana Lima, then WTU123, then presses the button. What does the text say? | "Booked. The job is J-6" |
| C2 | The viewer presses the button again, changing nothing. What happens? | Still enabled; asks again; "This bicycle is already in the workshop." |
| C3 | The viewer then chooses Mei Chen. What is on the screen, and can the button be pressed? | Bicycle choice offering BF31007 and TK44410, none chosen; no result text; button not enabled |
| C4 | What decides that a bicycle is already in the workshop? | The operation in the data model, not the form |
| C5 | If the operation gained a third ending, what would the form show? | Not settled: a text is present with nothing stated to say |
| C6 | In what order are the customers offered? | By name: Ana Lima, Mei Chen, Sam Reid, Tom Okafor |

### Group D: binary-search.vis, steps-to-strip.vis

| # | Question | Expected |
|---|---|---|
| D1 | At the step "Drop the left", which numbers are at full strength, which are faint, and which cell has a heavy outline? | Full: 23, 38, 56, 72, 91. Faint: 2, 5, 8, 12, 16. Heavy: 16, carried over from the step before |
| D2 | At "Third look", which cells are at full strength, which is outlined, which is filled? | Full: 23, 38; outlined and filled: 23 |
| D3 | In Binary search, printed, what is in panel 4? | Its number and name, 4 Second look; "Looking for 23"; the row with 23 to 91 at full strength and 56 outlined; its narration |
| D4 | Is "Looking for 23" in every panel? | Yes: the source's elements are in each panel |
| D5 | What happens when a viewer asks for the next step at the last step? | Not settled |
| D6 | Could Steps to strip be applied to a form that has view state and no steps? | No: it is from a visualization with steps |

### Group E: repair-hour.vis

| # | Question | Expected |
|---|---|---|
| E1 | How many ticks are there of each colour, and what does colour mean? | 8, 12, 30, 6, 4; the activity |
| E2 | Reading the ring as a clock, at which minute do the ticks of Fitting parts begin and end? | From 20 to 50 |
| E3 | What exactly is in the note for Test ride? | A picture of a bicycle, and the text Test ride and 6 min (layout not settled) |
| E4 | Is the message true of the content? Show why. | Yes: 30 of 60 |
| E5 | Which parts of the description carry information and which are only appearance? | Information: tick count, order, colour, texts. Appearance: friendly, hand-drawn; large. Emphasis serves the message |
| E6 | Where do the pictures come from? | Not settled; only named |
