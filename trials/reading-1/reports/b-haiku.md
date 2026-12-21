**P1. What a viewer would see**

- **Viz 1, "Who does what, in order":** Five vertical columns, each with its name at the top. Customer, counter staff and mechanic have rounded tops; customer book and job sheet have square tops. Ten horizontal arrows are stacked top to bottom in step order, each from the acting column to the addressed column, with the step's words along it. One frame encloses the single arrow "counter staff tells customer: welcome back", with a condition label in its corner.
- **Viz 2, "Who deals with whom":** Five boxes, named inside, rounded or square as above. Five lines join pairs of boxes, and their thickness varies. Nothing else is specified: no arrows, no labels on lines, and no overall layout.

**P2. Purpose**

- Viz 1 shows the order of the activity's steps, who acts and who is addressed in each, and the one branch.
- Viz 2 shows which participants interact and how much.

**Q1.** Rounded: customer, counter staff, mechanic. Square: customer book, job sheet. The .vis file does not name the participants or their sorts. I took them from the activity's actors and addressees and looked up the sorts in repairs.system.

**Q2.** The framed arrow runs from counter staff to customer, the "welcome back" step. The frame's corner says the branch condition. The text does not give the exact wording. The block is `when known`, so the label is probably "known", but that is my inference.

**Q3.** The text does not settle this. "A frame for each branch" would frame all four `when` blocks (known, already in the workshop, already started, nothing done). But `expect` says "frames: 1, around 1 arrow". The other three blocks contain only "stops" and no arrows, so a frame "around the arrows of the branch's steps" would enclose nothing. Either empty branches get no frame, or the rule and the expectation disagree.

**Q4.** Counter staff–customer book and mechanic–job sheet tie at three steps each. Counter staff–customer book is "is the phone known", "register", "enter". Mechanic–job sheet is "start", "log", "finish". The count assumes each arrow is one step, which the expected total of 10 supports.

**Q5.** Pairs with a line: customer–counter staff (2), counter staff–customer book (3), counter staff–job sheet (1), counter staff–mechanic (1), mechanic–job sheet (3). Pairs with no line: customer–customer book, customer–job sheet, customer–mechanic, customer book–job sheet, customer book–mechanic.

**Q6.** Crossing lines: acceptable. "Should: lines do not cross" is a preference, and the text gives no threshold. A line behind a box it does not join: not acceptable on my reading, because "must: no line passes through a box it does not join" still applies to a line hidden under a box. The text does not say whether "through" includes "behind".

**P3. Lines I am unsure of**

- Q3: whether branches with no arrows get a frame (frame for each branch vs. frames: 1).
- Whether "stops" is a step, a marker, or nothing. The text never says how it is drawn.
- Whether `ends:` outcomes and `gives:` results are drawn at all.
- Whether the branch arrow counts toward the customer–counter staff line. It makes that line 2 rather than 1, which does not change the thickest line.
- Whether "the step's words" includes the prefix "counter staff sets in customer book:" or only the text after the colon.
- Whether arrow labels may wrap or must sit on one line.
- The corner label's exact wording (Q2).
- "Thickness shows how many steps": no scale is given.
- "Nearer" in "boxes joined by thicker lines are nearer": undefined.
- "Each participant" and "step" are never defined in the .vis file.

**P4. What I would have to decide**

- The participant set and their sorts (linked only through "of system Repair shop", with no path given).
- Column and box order: users left of components is the only rule, so the order within each group is mine.
- Arrow length, weighed against "no text overlaps" (a must) and "arrows are short" (a should).
- Frame geometry, its corner label, and how stops, ends and gives appear.
- Line stroke widths, line shape (straight or curved), and where lines attach to boxes.
- Whether the sort shapes in viz 2 match viz 1.

**P5. The intent, reader-can and message entries**

- `intent:`: none in the file.
- `message:`: none in the file.
- `reader can:`: two lines for viz 1 and one for viz 2. They restate the visualization titles and add no constraint I did not already have. "See who acts in each step" points at the acting column, which the arrow rule already implies.

**P6. What was hardest, and what I would change**

The hardest part was that the participants and their sorts live only in the system file, and that the frame rule contradicts `expect`. The undrawn items (stops, ends, gives) and the "through" versus "behind" question also made the constraints hard to apply.

I would:
- list the participants and their sorts in the .vis file, or give the path to the system file;
- define "participant" and "step";
- resolve the frame rule for empty branches;
- state how stops, ends and gives are shown;
- define the thickness scale and "nearer";
- state whether "through" includes "behind";
- say whether arrow labels may wrap;
- give intent and message entries, or remove the reader-can lines that only repeat the titles.
