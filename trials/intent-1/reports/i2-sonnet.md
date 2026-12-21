**Part A**

Title: "Bicycle repair: who asks whom, step by step"

This is a sequence diagram on one portrait page.

- **Columns:** five vertical lifelines, left to right: customer, counter staff, mechanic (the users), then customer book and job sheet (the components). A gap separates the users from the components. Each column has a header box, and the user boxes are filled differently from the component boxes.
- **Position down:** the steps run top to bottom in order. Each step is a row, numbered 1 to 9 in the left margin. Equal spacing between rows keeps the order easy to read.
- **Arrows:** each step is a horizontal arrow from the actor to the target. Arrow style shows the verb.
  - Solid arrow: "tells".
  - Open arrow with a dashed return: "asks".
  - Heavy arrow: "sets", which changes data.
  - Heavy arrow with a hollow head: "updates".
- **Labels:** the step's words sit on the arrow.
- **Colour:** the colour of each arrow shows the subject it concerns: customer, bicycle or job. The page is also readable in black and white, because the line styles carry the verbs.
- **What stands out:** the two heavy arrows into the job sheet, "book a job" and "start the repair", mark where the job begins. The mechanic's three updates form a visible block, and the final "tells" arrow returns to the counter staff at the bottom. A light shaded band behind steps 2 to 5 is labelled "at the counter", and another behind steps 6 to 8 is labelled "in the workshop".

Why this design: a sequence diagram shows who acts on whom in order better than a table or a flow chart does, and it prints well.

**Part B**

1. Direct labels sit at the last point, but the colour is the only other cue for the kind. Add a dot or marker at each point, or vary the dash style per kind. This keeps the lines apart in black and white and when printed. Add the data values or the points so readers can read the quarter values exactly.

2. State what the up scale is, with a title or unit: "repairs per quarter, count". Add a title to the visualization. "Repairs by quarter" is the name, but it should also be drawn, and the axes need labels. Say that the line joins points that are not continuous in time, or confirm that quarters are ordered as a time series. If they are, say so, so the lines are justified.

3. Fix the label overlap. Q4 values are 35, 31 and 41, which are close, so the labels "road" and "city" will collide. Say how to nudge labels apart. Cargo's rise (12 to 41) is the main story, but the design does not stand it out. Consider emphasising the cargo line, for example with a heavier weight or a note, if that is the point. Otherwise the design is sound.
