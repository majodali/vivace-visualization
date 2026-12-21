**P1. What a viewer sees**

*Repairs by quarter:* a line chart with three lines, one each for road, city and cargo.
- The horizontal axis runs Q1 to Q4. The vertical axis starts at 0.
- Each line passes through four points, which I take to be marked.
- Road goes 40, 62, 58, 35. City goes 30, 34, 33, 31 and is nearly flat. Cargo goes 12, 25, 36, 41 and climbs.
- Each line has a text label at its Q4 end: "road", "city" or "cargo".
- Colour differs by kind. Cargo is drawn strongly and the other two quietly. The text doesn't say what "strong" and "quiet" mean visually.
- There is no legend.
- The text doesn't say whether the axes have titles, ticks, gridlines or numeric labels, or what the chart's size or title placement are.

*Counts in a quarter:* a title line, then horizontal bars below it, one per kind.
- The title reads like "Q4: 107 repairs".
- The bars are sorted with the largest at the top. Their length is the count, starting from 0. Each bar is coloured by kind and has a text beside it giving "kind and repairs". The text doesn't say whether that is "road 58", "road, 58" or something else.

*Shop overview:* the line chart and the bar chart side by side, with the line chart on the left. I'm inferring the order from "course" being listed first. The line chart gets a vertical line at the chosen quarter, which starts at Q4. The bars show that quarter. Colours match between the two.

**P2. What each is for**
- *Repairs by quarter:* it shows how the mix of work changes over time. The message is that cargo passes city in Q3.
- *Counts in a quarter:* it lets a reader compare kinds within one quarter.
- *Shop overview:* it gives both views at once, linked by the chosen quarter.

**Q1.** Only Q4, where cargo is 41 against road 35 and city 31. In Q3 cargo is 36 but road is 58. The question says "of the lines", so I read it as the highest of all three. If it meant "highest of the others" in some sense I don't see, the text doesn't say. Cargo does pass city in Q3, which is the message.

**Q2.** Colour shows series, and a text at the last point says the series name. So the label sits at the Q4 end of each line. `guides: colour: none, the lines are labelled` states that there is no legend. Which colour goes to which kind isn't specified.

**Q3.** I would write a new `visualization` block with `uses: Change over time` and bind `records`, `when`, `measure` and `series`. `Repairs by quarter` is the model. I would add `subject:` with the new records. I'd put in `intent`, `emphasis` and `expect` as needed, and probably drop `message` unless it is true of the new data. Open questions: how a bound field is named (here `quarter` and `repairs` are fields of "repairs done"), and whether the table can be wide or must be long (one row per kind, one column per quarter).

**Q4.**
- The chosen quarter becomes Q1.
- The upright line moves from Q4 to Q1.
- The title changes to "Q1: 82 repairs" (40+30+12).
- The bars, top to bottom, read road 40, city 30, cargo 12.
- The title doesn't change in the order listed. The text only specifies the upright line, the title and the bars, so I give them in that order. The order the changes occur in isn't specified, and nothing says they animate.
- The line chart itself is unchanged.

**Q5.** The text doesn't say. Only "when a point is pressed" is defined. Nothing is defined for bars, so by default I'd say nothing happens. Whether that is deliberate isn't stated.

**Q6.** The definition of Repairs by quarter was not changed. `added to course` reads as additions to the instance used inside Shop overview, and the `expect` line says "course is unchanged but for the upright line". It isn't stated whether the standalone visualization is affected. I'd assume not, but the notation gives no rule.

**P3. Lines I'm unsure of, with readings**
- `through a point for each record of the series, in order of when`: points are drawn and joined by line segments (my reading), or a line passes through invisible points. Pressing needs visible or at least hit-testable points.
- `up shows measure, from 0`: the axis starts at 0 (my reading), or the 0 is only a lower bound.
- `a text at the last point`: beside, above or right of the point. Does it fit in the margin?
- `emphasis: strong / quiet`: thicker, darker, saturated or faded. Does colour still show series for the quiet lines?
- `message: in Q3, cargo passes city`: a claim to display, a claim to check, or both. Is it drawn on the chart? Nothing in the visuals shows it.
- `refused:`: inputs the visualization rejects, with reasons. I read it as a list of invalid uses that should be errors. It could also be a list of wishes not granted.
- `expect: the message holds`: a test that the message is true of the data.
- `subject: that of Repairs by quarter`: shares the data. Is it the same table, or the same shape? Is `quarter` the same field in both?
- `side by side`: left to right or top to bottom. How much space each gets.
- `quarter: chosen quarter`: passes the current value live. Is `quarter` a field name in `Counts in a quarter` or just a parameter?
- `an upright line across shows chosen quarter`: a vertical line at the Q position. Is it a rule, a band or a marker?
- `when a point is pressed`: pressed with click or tap. Can the chosen quarter be unset? Is the state kept between sessions?
- `the sum of repairs in the quarter`: the sum over all kinds, not just those shown.
- `colour shows kind, the same in course and detail`: the same colour per kind. There is no palette.
- `guides: colour: none`: a guide means a legend or axis. Does `none` also mean no axes?
- `at first:`: an initial state, then a transition. I assume tests run in sequence from the initial state.

**P4. What I'd have to decide to draw or build it**
- Sizes, fonts, palette, colours per kind, line widths, point shapes.
- Axis ticks, labels and titles.
- Where texts sit, and what happens when labels overlap.
- Whether bars have number labels inside or outside.
- Tie ordering in the bars.
- Number formats.
- Hit area and feedback for pressing.
- Whether the bars re-sort with an animation.
- How the chosen quarter is initialised and reset.
- How to compute `Q3: 127 repairs`, which is straightforward.
- Which field is the key when records are a table with columns Q1 to Q4. The data is wide, but the template wants one record per kind per quarter. Records in "repairs done" aren't defined: one per kind, or one per kind and quarter? The template treats a record as one point, so the table would have to be reshaped. That reshaping is not stated.

**P5. `intent`, `reader can`, `message`**
- `intent: see how the mix of work is changing`: nothing beyond the title and the emphasis on cargo. It slightly confirms that I should look at changing shares, not totals. The chart shows counts, not shares, so the word "mix" is only loosely served.
- `message: in Q3, cargo passes city`: it tells me which crossing to look for, and it is checkable in the data. I could not have known that from the chart, since the cargo emphasis only hints at it. It is the most useful of the three.
- Template `reader can` (follow one series, compare between series at one time): mostly nothing new. It is already implied by the line chart.
- Shop overview `reader can`: it adds that the exact counts are wanted, which explains the detail view.
- Counts in a quarter `reader can`: nothing new.
- Template `about`: nothing new.

**P6. Hardest to read and what I would change**
- Wide data against the one-record-per-point template. This is the biggest gap.
- Undefined terms such as strong/quiet, guides, refused, subject and view state. I'd add a short glossary or a manual.
- Reading `refused: measure: kind` took effort. A label such as "must be rejected" would help.
- No marker saying which entries are checked versus descriptive.
- Pressing a bar and unset states are not covered. I'd say explicitly what is not interactive.
- Indentation carries a lot of structure. A line like `a line for each series / through a point ...` is ambiguous about nesting.
- I'd state the axes, the legend and the point marks explicitly rather than leave them to inference.
