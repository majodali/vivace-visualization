**Part A**

Title: "Who does the work: one repair, passed between three people"

A swimlane sequence diagram on a portrait page. Five vertical lanes run left to right in this order: customer, counter staff, mechanic (the people, with a lightly shaded band behind them), then customer book and job sheet (the components, in a differently shaded band). Each lane has a labelled head and a thin vertical line down the page.

Vertical position is step order, from top to bottom, with the same spacing for every step. Each step is a horizontal arrow between lanes. Its label sits on the arrow, and a small number sits at its start.

Arrow style shows the kind of step:
- Solid arrows are "tells".
- Dashed arrows are "asks".
- Arrows with a filled dot at the target are "sets" or "updates".

Colour shows who acts. Each person has one hue, and their arrows and lane heads use it. Components stay grey.

Handovers are the focus. Only two arrows run directly from one person to another: step 1, customer to counter staff, and step 9, mechanic to counter staff. Each gets a heavy stroke and a bold label. The job sheet is where the work passes between counter staff and mechanic. Step 5 (counter staff writes) and step 6 (mechanic reads and updates) are the pair that matters. Join them with a bracket marked "handover". Step 5 is the last counter staff action before the mechanic acts, so it also gets a heavy stroke.

What stands out are those three heavy marks and the bracket. The rest is light grey and coloured thin lines.

Why this design and not another: a swimlane sequence shows both who acts and in what order, so the point where one person's step follows another's is visible. A plain flowchart would lose the order and the lanes.

**Part B**

1. Put the direct labels in the same colour as their lines, and say which kind is which only once. The colour is already assigned to kind, so the end-of-line text adds a second, duplicate legend. That is fine and useful, but make sure the labels don't collide, because road (35) and city (31) end close together at Q4. Nudge them apart or the labels will overlap.

2. Consider showing the share of each kind, not just the count. The intent is "how the mix is changing", and the raw counts mix two things: total volume and mix. Total repairs rise and fall (82, 121, 127, 107), which makes the mix harder to read. A stacked share view, or a second panel showing percent of each quarter, would answer the stated intent directly. The current line chart is better for volume trends. As written, the design shows counts but claims to show mix.

3. Add a title and a y-axis label with units ("repairs per quarter"), since the notation has neither. The description gives "up shows repairs, from 0", but it doesn't say there are labelled axis ticks or a heading. A reader of a printed page needs both.
