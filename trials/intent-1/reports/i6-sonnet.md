**Part A**

Title: "Who does the next step: repairing a bicycle"

A sequence diagram on one portrait page. Five vertical lanes run left to right: customer, counter staff, mechanic (users), then customer book and job sheet (components). Users and components sit in separate bands, and each lane has a header and a thin grey lifeline. Time runs down the page. The nine steps are horizontal arrows, evenly spaced and numbered 1 to 9.

Visual properties:
- Vertical position is step order.
- Horizontal span shows who acts and what receives the action. The arrow starts at the actor's lane and ends at the target's lane.
- Line style shows the kind of step. A solid arrow with a filled head is "tells". A dashed arrow is "asks". A solid arrow with an open head is "sets" or "updates". The legend is printed on the page, so it also works in black and white.
- Each label sits above its arrow.
- Colour only marks the actor, with one hue per user. It is never the only cue.

What stands out: at each handover, where the actor of the next step differs from the actor of the current one, a thick bar sits in the left margin and a small tag reads "hand-over: counter staff to mechanic". The handovers are step 1 (customer to counter staff), step 5 to 6 (counter staff to mechanic) and step 9 (mechanic back to counter staff). A shaded band marks each actor's run of consecutive steps, so the three handover points show as band boundaries.

Why this design: a sequence diagram puts the actors in fixed lanes and the steps in order, so a change of actor shows as a jump between lanes and the reader can scan for it. A table or flowchart would hide that jump.

**Part B**

1. The chart does not fit the reader's goal of comparing each kind's share. The y-axis shows raw counts, so it compares totals. Quarterly totals differ (82, 121, 127, 107), which hides share. Plot the share of each quarter's total, for example a 100% stacked area or lines of percentages. If both counts and shares matter, state which one is the main view.

2. The "from 0" baseline is stated, but the y-axis has no unit or title. Say what up shows (repairs, or share in percent) and label the axes, because a printed chart needs them. Also put direct value labels on the endpoints, since the single last-point label gives only the kind's name.

3. Colour is the only thing that tells the kinds apart, apart from the end label. Add a second cue, such as a different line style or marker shape per kind, so the chart still reads in greyscale or for colour-blind readers. Also name the colour mapping, or at least state that the palette is categorical and not ordered.
