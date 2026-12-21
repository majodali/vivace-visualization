**Answers to the binary-search and steps-to-strip notation exercise (read from the two .vis files only)**

I numbered cell positions 1 to 10 as 2, 5, 8, 12, 16, 23, 38, 56, 72, 91. No manual was given, so everything below is inferred from the text.

**P1. What a viewer sees**

*How binary search works.* The viewer sees one screen with three parts.
- Above the row, a line reads "Looking for 23".
- In the middle is a row of 10 cells in order, each holding its number.
- Below the row is a narration line that changes with each step.

Six steps change three properties.
- **Strength:** cells inside the "in play" range are full strength and the rest are faint.
- **Outline:** the looked-at cell has a heavy outline and the others a thin one.
- **Fill:** the looked-at cell is filled once found is yes.

The viewer can go next, go back, or play all.

*Binary search, printed.* This is a static page of 6 panels in a left-to-right wrapping grid. All panels are the same size.
- Each panel has a heading such as "3 Drop the left".
- Under the heading is a copy of the row, with the view state as it is at that step.
- The "Looking for" line and the narration are probably in each panel, but see Q4.
- There are no controls.

**P2. What each is for**
- The first is an animated, stepped explanation of why each look halves what is left.
- The second is a print version of the same content. It spreads the steps over the page so nothing needs pressing.
- Transformation: the second file defines a reusable rule, "Steps to strip". It also applies the rule to the first file.

**Q1. Drop the left**
- Full strength: 23, 38, 56, 72, 91 (in play 6 to 10).
- Faint: 2, 5, 8, 12, 16.
- Heavy outline: the cell for 16 (position 5).

This reading assumes that properties not mentioned in a step carry over from earlier steps. The header comment, "Each step says only what changes," supports that, but the text never states it as a rule for `looked at`. If looked-at resets after each step, no cell would have a heavy outline. A heavy outline on a faint cell is odd but follows from the carry-over reading.

**Q2. Third look**
- Full strength: 23 and 38. In play carries over from "Drop the right" as 6 to 7.
- Outlined: 23 (position 6).
- Filled: 23. The rule is "the looked-at cell is filled when found is yes."

**Q3. Panel 4 of the printed version**
- Heading: "4 Second look". The numbering is inferred from step order, with Start as panel 1.
- Full strength: 23, 38, 56, 72, 91.
- Faint: 2, 5, 8, 12, 16.
- Heavy outline: 56.
- No cell is filled, because found is still no.
- Narration: "The middle of what is left: 56. Too big."
- "Looking for 23" above the row, if it is repeated (see Q4).

**Q4. Is "Looking for 23" in every panel?**
Probably, but the text does not settle it. The text says the panel contains "the source's elements". The expected 60 cells means the row is repeated per panel. The "Looking for" text is one of the source's elements, so by the same rule it should repeat. Nothing says whether it appears once in a shared header instead. The narration text is the same kind of case, but is clearly meant to differ per panel.

**Q5. Next step at the last step**
Not specified. The viewer can "go to the next step", but no text covers the last step. It could do nothing, be disabled, or wrap to Start. The wording also doesn't say what "play all" does at the end.

**Q6. Steps to strip on a form with view state but no steps**
By the text, no. `from:` says "a visualization with steps", and the refusal of "Repairs by quarter" is stated "because it has no steps".

Two things are unsettled.
- Whether "has no steps" would also exclude a form that has view state and no steps. Its view state could in principle be enumerated into panels, but nothing says how.
- How a refusal is shown, or whether `refused:` is a list of examples or a rule.

**P3. Lines I am unsure of, with readings**
1. `in play: a range of positions, at first 1 to 10`. "Positions" are 1-based indices. "6 to 7" could be inclusive (cells 6 and 7) or half-open. The expect line "23, 38" confirms inclusive.
2. `looked at: a position, if any`. It could persist or reset between steps (Q1).
3. `strength shows in play: inside is full, outside is faint`. How faint is not said, and neither is whether the number text fades too or only the cell.
4. `fill shows found: the looked-at cell is filled when found is yes`. Nothing says what happens if found is yes and nothing is looked at.
5. `a text above the row` and `a text below the row`. "Above" and "below" in the printed panels are not specified. The panel's own top text, "step's number and name", sits above them.
6. `says the step's narration`. The Start step has narration, but it is not stated whether narration persists when a step omits it.
7. `play all`. This could mean autoplay with a timer (the interval is unspecified), or showing everything at once.
8. `expect: at Drop the right, cells in play say: 23, 38`. This is a test assertion, not a display rule. It is not stated whether the check is automatic.
9. `to: a visualization with no view state`. It is unclear whether "no view state" means the output declares none, or only that it is static.
10. `a panel for each step, in order, left to right, wrapping`. Panels per row are unspecified. Is the page width a parameter?
11. `kept: subject, intent, message, what each property shows`. Where do intent and message appear in the printed output, if anywhere? Is the title kept, or "Binary search, printed" used instead?
12. `must: each panel has the same size and layout`. Same as what? There is no size value, so it could be absolute or relative.
13. `by: Steps to strip` and `from:` on the second visualization. Does it inherit the `subject` (numbers)? Presumably yes through "kept", but it is not stated.
14. In `expect: in panel 1, every cell is full strength`, the Start step doesn't set `in play`, so this relies on the initial value 1 to 10.

**P4. What I would have to decide myself to draw or build it**
- Fade level, line weights and fill colour.
- Cell size, spacing and fonts.
- Panel size, panels per row and page margins.
- Where the panel heading goes relative to the "Looking for" text.
- Whether looked-at carries over (Q1) and whether found carries over after the Third look.
- Behaviour at the first and last step.
- What "play all" does and how fast.
- Whether intent and message appear in the printed version.
- How to show the "refused" case.
- How "go back" handles view state. It could restore the previous step's state, or undo the last change.

**P5. What intent, reader can and message added**
- `intent: understand why each look removes half of what is left`. It tells me the purpose, which I had inferred from the title. It is not testable and doesn't change any drawing decision.
- `message: 23 is found in 3 looks among 10 numbers`. It repeats what the Third look narration says, but states the point in one line. It is not displayed anywhere I can see.
- `viewer can: go to the next step, go back, play all`. This is the only place the controls are described. It added the interaction list, but no detail on controls, the end of steps or play behaviour.
- In the printed version, "left out: what the viewer can do because: every step is already in view" explains the dropped controls. The `kept:` line says intent and message survive, but not where.
- There is no `reader can:` entry in these files, so I can't say anything about that form.

**P6. Hardest to read, and what I would change**
- The carry-over rule was the hardest. "Each step says only what changes" sits in a comment on line 1. It decides Q1, Q2 and Q3, so it should be a stated rule in the file body.
- The cell rules ("strength shows in play...") read well, but the abstract terms ("in play", "looked at") need a stated link to cell positions.
- Panel numbering and whether "Start" counts as a panel is implicit. I'd state it.
- `refused:` is not obviously part of the transformation, and its placement under the second visualization is odd. I'd put it on the transformation.
- I'd add end-of-steps behaviour, a unit for "faint" and a statement of which elements repeat in each panel.
