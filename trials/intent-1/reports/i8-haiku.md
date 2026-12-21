**Part A: repair visualization**

*Title:* "Bicycle repair: the work changes hands twice"

*What is drawn:* A swimlane sequence diagram on a printed page. Three vertical lanes, one each for customer, counter staff and mechanic. Two narrow columns on the right stand for the customer book and the job sheet. Time runs top to bottom, and the nine steps are numbered arrows in that order. A message arrow crosses lanes (customer to counter staff, mechanic to counter staff). An operation arrow runs from a person's lane into a component column (for example, counter staff to customer book for "register the customer", mechanic to job sheet for "log the work").

*Visual properties:* Vertical position is time order. Lane is who acts. Arrow direction is who acts on whom. The number is the step index, so the text of each step can be short. Colour is used once: the two hand-off arrows (step 5 to step 6, where the job passes to the mechanic, and step 9, where it returns) are drawn in a strong accent colour, and everything else is grey.

*What stands out:* The accent-coloured hand-offs, and the long run of mechanic-to-job-sheet arrows in the middle, which show the repair is done in one place.

*Why this design:* A lane diagram shows who holds the work at each moment, which a flowchart of the same steps would hide.

**Part B: review of the Repairs by quarter notation**

1. **Show the share, not the counts.** The message is "cargo grew from 15% of the work to 38%", but the drawing plots raw repair counts. The reader cannot see the 15% or 38% without working it out. The figures do check out (12 of 82 in Q1 is about 15%; 41 of 107 in Q4 is about 38%), so plotting each kind's share of the quarter's total would show the claim directly.

2. **Emphasise cargo.** The three lines get equal weight and colour, so the eye has no reason to go to cargo, even though the message is about cargo. Draw cargo in the accent colour and mute road and city.

3. **Make the title state the message, and check the end labels.** "Repairs by quarter" is a topic, not a conclusion, so the message appears nowhere in the output itself. Retitle it with the finding. Also, the end labels sit at Q4 values of 35 (road), 31 (city) and 41 (cargo), which are close together on a 0 to 70 scale and may collide. Offset them or check the spacing when the chart is drawn.
