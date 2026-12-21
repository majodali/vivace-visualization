**Part A: Proposed visualization (printed page)**

*Title: "Bicycle repair: from request to finished job"*

Three vertical lanes, one per participant (customer, counter staff, mechanic), with two narrower columns on the right for the customer book and the job sheet. Time runs top to bottom, and the nine steps are numbered in order.

- Each step is a horizontal arrow. A solid arrow between two lanes is a spoken message ("tells"). A short arrow from a person's lane into a component column is an action on that record ("sets", "asks", "updates"), labelled with the action.
- Arrows from the customer book to counter staff carry the answer to "is the phone known", so the lookup reads as a question and a reply.
- The job sheet column shows its three mechanic updates (start, log, finish) as a stacked run, so the job's progress is visible at a glance.
- Lane headers are bold; component headers are in a box to set them apart from people.

What stands out: the two handoints where the work changes hands. The first is the customer's request, which starts the counter steps. The second is the mechanic's "job is finished" message, which closes the loop back to the customer.

Why this design: a swimlane sequence diagram shows who does what and in what order, which is the question a reader of this process needs answered. A flowchart would hide who acts, and a plain numbered list would lose the handoffs.

**Part B: Review of "Repairs by quarter"**

1. **End-of-line labels will collide.** The last-quarter values are city 31, road 35 and cargo 41. Road and city sit only 4 units apart, so their "at the last point" text will overlap on a normal-sized chart. Fix: offset the labels vertically with a minimum gap, or put the kind name and its value in a legend beside the chart.

2. **Axes are unlabelled and the period is unstated.** "Across shows quarter" and "up shows repairs" give the meaning but not the title or units shown to the reader. The year is never stated, so Q1 to Q4 is ambiguous. Fix: add axis titles ("Quarter", "Repairs done") and put the year in the visualization title, for example "Repairs by quarter, 2026".

3. **Colour and labels both encode kind, with no rule for the reader.** Colour is a valid encoding, but the spec does not say which is primary. The labels are the more readable choice, since colour alone is hard to tell apart on a printed page or for colour-blind readers. Fix: state that the end labels are the key and colour is a secondary cue, or drop colour when the labels are present.

The data table itself and the choice of a line chart for ordered quarters are sound, so no further changes are needed there.
