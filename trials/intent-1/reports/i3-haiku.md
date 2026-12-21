**Part A: proposed visualization**

A 100% stacked column chart with one column per quarter (Q1 to Q4). Each column is split into three segments, one per repair kind (road, city, cargo), and each segment's height is that kind's share of the quarter's total repairs. Colour identifies the kind, with a legend. Column height is always 100%, so the chart shows only the mix, not volume.

Shares, computed from the table:
- Q1 (total 82): road 49%, city 37%, cargo 15%
- Q2 (total 121): road 51%, city 28%, cargo 21%
- Q3 (total 127): road 46%, city 26%, cargo 28%
- Q4 (total 107): road 33%, city 29%, cargo 38%

What stands out: cargo's share more than doubles, from 15% to 38%, and it is the only kind that grows every quarter. City's share falls steadily. Road peaks in Q2 and then declines.

Title: "Cargo repairs rose from 15% to 38% of quarterly work as road repairs fell after Q2"

Why this design and not another: the intent is to see how the mix changes, and quarter totals vary (82 to 127), so a clustered bar of raw counts would mix volume changes with mix changes. The 100% stacked column removes volume and makes the share shift the thing to read.

**Part B: review of the repair job diagram**

1. **Show the order of the steps.** The intent is "see how the job unfolds", but the design has no visual for sequence. The steps are not numbered, and each pair of participants is drawn as one line, so steps between the same pair (for example, staff and customer book have steps 3 and 4) merge and their order is lost. Number each step and place the number on its line, or use a lifeline layout with steps running top to bottom. Reason: order is the point of the intent, and the current design drops it.

2. **Show what each line says and which way it points.** Lines have no labels and no direction, yet the steps are directional and carry meaning: "customer tells counter staff" and "counter staff asks customer book" are different actions. Label each line with its step's action and draw an arrow from actor to target. Reason: without labels and direction, the reader can see that two boxes are linked but not what happens between them.

3. **Make thickness mean something the intent needs, or drop it.** Thickness counts steps per pair, but a count does not help someone following the job from start to finish, and it makes the mechanic's three updates to the job sheet look like a single heavy link. If the count matters for the purpose, keep it as a secondary cue; otherwise use the space for ordering. Reason: the visual weight goes to a quantity the intent does not ask about.
