**P1. What a viewer would see**
A single horizontal row of 10 cells, each showing a number in order: 2, 5, 8, 12, 16, 23, 38, 56, 72, 91. Above the row: "Looking for 23". Below the row: the current step's narration. Cells in play are at full strength and the rest are faint. The looked-at cell has a heavy outline. The found cell is filled. There are six steps: Start, First look, Drop the left, Second look, Drop the right, Third look.

**P2. What each is for**
- *How binary search works*: explains why each look removes half of what is left. The intent says so, and the messages say 23 is found in 3 looks among 10 numbers.
- *Steps to strip* (a transformation): turns a visualization with steps into a static print strip, one panel per step, so nothing needs pressing. *Binary search, printed* is its output.

**Q1. "Drop the left"**
- Full strength: positions 6 to 10 (23, 38, 56, 72, 91).
- Faint: positions 1 to 5 (2, 5, 8, 12, 16).
- Heavy outline: 16, at position 5. This is inferred. The step does not mention looked-at, and "says only what changes" implies it persists from First look. The text never says so outright.

**Q2. "Third look"**
- Full strength: 23 and 38 (positions 6 and 7). "In play" is not changed by this step, so it carries over from Drop the right. This is inferred.
- Outlined: 23 (position 6).
- Filled: 23. Found is yes at this step.

**Q3. Binary search, printed, panel 4**
Panel 4 is the "Second look" state, titled with its number and name.
- Cells 6 to 10 at full strength (23, 38, 56, 72, 91); cells 1 to 5 faint.
- Position 8 (56) heavy-outlined, nothing filled (found is still no).
- "Looking for 23" above the row, and the narration "The middle of what is left: 56. Too big." below. Whether the narration is copied into panels is not settled. The text says "the source's elements" but does not list them.

**Q4. Is "Looking for 23" in every panel?**
Probably yes. It is a fixed element of the visualization, not tied to any step, and the target never changes. The text does not state this directly.

**Q5. Next step at the last step**
Not settled. The viewer can "go to the next step, go back, play all". Nothing says what happens at either end, or whether "play all" stops at the end, loops, or disables the control.

**Q6. Steps to strip on a form with view state and no steps**
No, per the text. The transformation's "from" requires "a visualization with steps". The refused example, Repairs by quarter, is refused "because it has no steps", which is the same condition.

**P3. Lines I am unsure of**
- `looked at: a position, if any` vs. `looked at: 5`. Steps give values as positions. The text never states the index base. 1-indexing is inferred from the narration ("16", "56") and the expectations, not stated.
- `in play: a range of positions, at first 1 to 10`. Same index-base question.
- `looked at` and `found` persistence. "Says only what changes" implies they carry over, but no rule says so. Possible readings: persist, or reset at Drop steps.
- `strength shows in play: inside is full, outside is faint`. "Inside" and "outside" refer to the range. This is clear only from context.
- `fill shows found: the looked-at cell is filled when found is yes`. Fill is tied to the looked-at cell only. It is unclear whether a found cell that is not looked at would be filled.
- Start has no `in play` line. The default is presumed to be 1 to 10.
- `intent:` and `message:` are kept in Steps to strip, but the text never says where they render.
- "Panel layout" and "wrapping": panels per row and panel size are unspecified.
- Steps to strip output is "a visualization with no view state", yet each panel shows "view state as it is at that step". The output has no view-state property, but its look still reflects the state. That reading is unclear.
- Whether the "Looking for" and narration text are copied into each panel, and whether the step title sits above them.

**P4. What I would have to decide to draw or build it**
- Index base (1-indexed, inferred) and whether looked-at and found persist across steps.
- What "faint" and "heavy outline" look like: opacity, stroke width.
- Row geometry: cell size, spacing, the text positions above and below.
- The Start state, including whether anything is outlined or filled.
- Which elements are copied into each panel, including narration.
- Panel size, panels per row, and the panel title format.
- Behavior at the ends of navigation, and what "play all" does.
- Whether intent and message are drawn at all.

**P5. What each intent, reader-can and message entry told me beyond the rest of the text**
- Visualization `intent:` (binary search): tells me the point is the halving, not the search result. The rest of the text does not say this. It is new information, but it has no visual effect.
- Visualization `message:` (binary search): "23 is found in 3 looks among 10 numbers". Mostly a restatement of the subject and the step count, which the expectations already confirm. Mostly nothing new.
- Visualization `viewer can:`: the only place interaction is listed. It gives the three controls but nothing about their edge behavior.
- Steps to strip `kept: subject, intent, message`: tells me the intent and message carry over to the output. No rendering is described, so this is nothing new visually.
- Steps to strip `left out: what the viewer can do, because every step is already in view`: confirms that the controls are dropped, and gives the reason. Nothing new beyond that.

**P6. Hardest to read, and what I would change**
The hardest part was that "looked at" is described as a position but written as a value ("looked at: 5"). Persistence is only implied, and the index base is only inferred. Those two gaps drive most of Q1 to Q3, so I would:
1. State the index base once and use position in all steps.
2. State whether each view-state property persists unless a step changes it, or give a reset rule.
3. Define what happens at the first and last step for navigation.
4. List which elements a transformation copies into each panel.
5. Say where intent and message render, or mark them as not rendered.
