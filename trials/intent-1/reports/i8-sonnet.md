**Part A**

**Title:** "Repairs change hands twice: customer to counter, counter to mechanic"

I'd draw a sequence diagram down a portrait page. There are five vertical lifelines, with the three people on the left and the two records (customer book, job sheet) on the right. The records sit in grey boxes with square corners, and the people have rounded heads.

- **Position down** shows time. The nine steps run top to bottom in order, numbered 1 to 9.
- **Position across** shows who or what takes part. Each step is a horizontal arrow from the actor's lifeline to the target's lifeline.
- **Arrow style** shows the kind of step. A solid arrow is "tells", a dashed arrow is "asks", and a thick arrow into a record is "sets" or "updates". The step wording sits on the arrow.
- **Colour** shows who has the work. A pale band behind each stretch of steps is blue while the customer holds it, orange for counter staff and green for the mechanic.
- **What stands out** is the two band changes, steps 1 and 5 to 6. They get bold rules across the page, each with a small "handover" label. The job sheet is the object that carries the second handover.

Steps 2 to 4 stay light so that the handovers dominate. Step 9, the mechanic's reply, is drawn back to counter staff, so it is visible as a return, not a third handover.

**Why this design:** a sequence diagram keeps the order and the who-talks-to-whom that a table or flowchart would lose, and the colour bands make the message readable from across the page.

**Part B**

1. **Plot share of repairs, not counts.** The message is a percentage ("15% to 38%"), but the chart shows raw counts. The reader cannot see 15% or 38% anywhere, and cargo looks like a rise from 12 to 41 while road drops. Make "up" show each kind's share of the quarter's repairs (cargo 12/82 = 15%, 41/107 = 38%), or use a 100% stacked chart. The percentages are then readable and the quarterly totals no longer distort the picture.

2. **Make cargo the visual focus.** Colour currently shows kind, so all three lines compete equally. Draw road and city in muted grey, or thin, and cargo in a strong colour and thicker. The message is about one kind, and that kind should be what the eye finds first.

3. **State the endpoints and the message on the chart.** Add a title that carries the message ("Cargo grew from 15% to 38% of repairs"). Label cargo's first and last points with their values, and keep the kind label at the last point. Without these, the viewer has to read the values off the axis to check the claim.

Smaller point: if counts matter too, show them in a second small chart or in a table, so the claim and its evidence stay separate.
