**Part A: Visualization**

**Title:** Bicycle repair: who acts next, from request to finished job

**What is drawn:** A swimlane timeline. There are three horizontal lanes, one each for customer, counter staff and mechanic. The nine steps run left to right in order, numbered along the top. Each step is a dot in the lane of the person who does it. Below the lanes are two thin tracks, one for customer book and one for job sheet. A step that touches a record gets a short tick on that record's track, in its column. Arrows join consecutive steps.

**What each property shows:**
- Horizontal position: order of steps.
- Lane (vertical position): who acts.
- Tick on a track: which record is touched.
- Arrow colour: grey when the same person continues, accent colour when the next step belongs to someone else.

**What stands out:** Only two accent arrows appear. Step 1 to 2 is the customer handing over to counter staff, and step 5 to 6 is counter staff handing the job to the mechanic. Counter staff's steps cluster on the left, the mechanic's on the right, and the customer appears only at step 1. The mechanic's final message to staff (step 9) has no following step.

**Why this design:** Lane-crossing arrows make each handoff visible at a glance, which a flat numbered list would not show.

**Part B: Review of "Repairs by quarter"**

1. **The design does not match the stated purpose (most important).** The reader is meant to compare each kind's share of the work between quarters, but the lines plot absolute counts. Quarter totals differ (Q1 82, Q2 121, Q3 127, Q4 107), so the picture misleads. Road falls from 40 to 35 in raw counts, but its share drops from about 49% to about 33%. Cargo rises from 12 to 41, which is about 15% to 38% of the total. Change: plot each kind's percentage of its quarter's total, with the y-axis from 0 to 100%, or use a 100% stacked column per quarter. Keep the absolute counts only if the reader's goal changes to comparing volumes.

2. **Kinds are hard to tell apart without the legend.** Kinds are identified by colour alone, and the label appears only at the last point. Where the lines converge, as city and cargo do around Q3 and Q4, readers must trace back through the colours to match a line to its kind. Change: add the kind label at the first point as well, so each line is named at both ends and the reader does not depend on colour.

No third change is needed.
