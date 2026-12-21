**Part A**

**Title:** "Cargo's share of repairs rose from 15% to 38% in a year"

**What is drawn:** Four 100% stacked columns, one per quarter, Q1 to Q4 from left to right. Each column is split into three bands, with cargo at the bottom, then city, then road at the top. Because cargo sits on the baseline, its growth is read against a common line.

- **Position (horizontal):** the quarter, in time order.
- **Length (vertical):** each band's share of that quarter's repairs. Every column is the same total height, so the length shows share rather than count.
- **Colour:** the kind of repair. Cargo is a strong accent colour (deep orange). City and road are two light greys, so the eye goes to cargo.
- **Labels:** Bands are labelled directly with their percentages, so there is no legend. Cargo reads 15%, 21%, 28% and 38%. The kind names sit beside the Q4 column. Each quarter's repair total (82, 121, 127, 107) is printed under its column, because the equal heights hide it.

**What stands out:** The orange band thickens steadily from a sliver to more than a third of the column. A thin line joins the tops of the cargo bands, and one annotation marks the 15% and 38% endpoints.

**Why this design:** I chose 100% stacked columns because the message is about share, which a plain grouped bar chart makes the reader work out. A stacked chart of raw counts would also hide it, because road's growth would move the cargo band around.

**Part B**

1. **Show the steps in order, for example as a sequence diagram.** The message is about the order of two steps ("enter the bicycle" comes before "book a job"). The current design is a graph of boxes joined by lines whose thickness counts the steps between each pair. It discards order completely, so the message can't be seen. Each participant should get a vertical lifeline, with the steps as horizontal arrows from top to bottom in sequence.

2. **Highlight the two steps the message names.** Give "enter the bicycle" and "book a job for the bicycle" a contrasting colour, and mark which comes first. The rest stay neutral. Without this, the reader has to find the point in nine similar steps.

3. **Label each step with its text and show its direction.** The notation has no property for this, so a line only says "3 steps happen here". Each step needs its wording and an arrow showing who acts on whom (asks, sets, updates, tells). If the graph form is kept, the `must` rules (no overlaps, no line through a box) may also be hard to satisfy with five boxes and several joining lines. A lifeline layout makes them hold by construction.
