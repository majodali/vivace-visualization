**Part A: Visualization of the bicycle repair handoffs**

**Title:** Bicycle repair: where the work passes between people

**What is drawn:** Three horizontal swimlanes, one per participant: customer (top), counter staff (middle), mechanic (bottom). Each of the nine steps is a numbered box, placed left to right in the order the steps occur. A step sits in the lane of the person who acts in it, so "customer tells counter staff" is in the customer lane and "mechanic tells counter staff" is in the mechanic lane. Below the lanes is a component band with two bars: customer book (spanning steps 2 to 4) and job sheet (spanning steps 5 to 8). Short ticks link each step to the component bar it touches.

**What each visual property shows:**
- Horizontal position shows sequence. Left to right is time.
- Vertical position (lane) shows who acts.
- Arrows between consecutive boxes show a change of lane. Each arrow is a handoff.
- Bar length in the component band shows how long each component is in use.
- Box fill is a single neutral colour, except handoff arrows, which are a stronger accent colour. This keeps attention on transfers rather than on every step.

**What stands out:** Three handoffs. Customer to counter staff (steps 1 to 2) starts the job. Counter staff to mechanic (step 5 to 6) is the only transfer of work into the workshop, and it is the point where the job sheet changes hands. Mechanic back to counter staff (step 9) closes the loop.

**Why this design:** A sequence diagram would give each participant equal weight and make the transfers harder to find. Swimlanes make the handoffs the dominant visual feature, which matches the stated intent.

**Part B: Review of the "Repairs by quarter" notation**

1. **Show the mix, not the volume.** The stated intent is "see how the mix of work is changing", but the lines plot raw repair counts. If all kinds grow together, the mix can look unchanged, and a shift between kinds can be hidden by overall growth. Plot each kind's share of that quarter's total (for example, road is 40 of 82 in Q1, or 49%). The intent is then answered directly. Raw counts can stay as a secondary view if the volume matters too.

2. **Add a quarter axis with labels and a value scale.** The spec says "across shows quarter" and "up shows repairs, from 0", but it has no tick labels for Q1 to Q4 and no scale with units. A reader cannot tell which point is which quarter or how large a difference is. Add labelled ticks for each quarter and gridlines or ticks for the value axis.

3. **Check the end labels for collisions.** The text at the last point gives the kind name. At Q4 the values are 41 (cargo), 35 (road) and 31 (city). The gaps are 4 and 6 units, which may overlap on a short chart. Either make the chart tall enough that the gaps are clear, or put the labels in a fixed column to the right with leader lines where needed. Colour alone is not enough because the spec has no legend, so the labels must remain readable.
