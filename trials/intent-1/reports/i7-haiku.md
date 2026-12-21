**Part A: proposed visualization**

A 100% stacked column chart with four columns, one per quarter (Q1 to Q4, left to right).

- **Column position** is the quarter. Each column is one quarter's total repairs, scaled to full height.
- **Segment height** is that kind's share of the quarter. Road, city and cargo stack from the bottom in that order.
- **Colour:** cargo is a strong accent colour and road and city are muted greys, so the eye goes straight to cargo.
- **Labels:** cargo segments are labelled with their percentage (about 15% in Q1, 38% in Q4). Road and city are labelled only in Q1 and Q4 to keep the page quiet.

Cargo sits at the bottom so it shares a baseline with the axis, and its growth reads as a change in length. What stands out: cargo grows from about 15% to 38% of the work, road falls from about 49% to 33%, and city stays near 30 to 37%.

Title: "Cargo repairs rose from 15% to 38% of quarterly work"

Why this design: the message is about share over time, and a 100% stacked column compares shares on a common scale. Absolute stacked columns or a line per kind would show totals or trends in the wrong quantity.

**Part B: review of the repair-job notation**

1. **Show step order on the lines.** The stated message is about order, namely that the bicycle is entered (step 4) before the job is booked (step 5). The picture encodes only how many steps lie between each pair, so the order is invisible. Number each step on its line, and show direction with an arrow. The reader could then check the message directly.

2. **Highlight the steps that carry the message.** Once the steps are numbered, mark steps 4 and 5 (or the message's own pair of steps) with a distinct style, such as a heavier outline or an accent colour. The figure then points at its own claim instead of leaving the reader to search.

3. **Fix the layout and define the thickness scale.** The "no line passes through a box" rule cannot be satisfied by default, because the notation says nothing about placement. Add a placement rule, for example boxes in order of first appearance from left to right (customer, counter staff, customer book, job sheet, mechanic), so that no pair's line has to cross a third box. Also state the thickness scale (for example, linear in step count, with 1 step as the minimum width). Otherwise thickness 3 against thickness 1 is readable but not measurable.
