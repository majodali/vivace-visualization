**Part A**

**Title:** "Each kind's share of repairs, by quarter"

**What is drawn:** Four columns, one per quarter, each scaled to the same height (100%). Each column is split into three stacked segments for road, city and cargo. Cargo is at the bottom, city is in the middle and road is on top. Each segment's percentage is printed inside it. Under each column is the quarter's total repair count (82, 121, 127, 107). Thin bands join the same kind's segments in neighbouring columns, so each kind reads as a flowing ribbon.

**Visual properties:**
- Horizontal position shows the quarter.
- Segment height shows the kind's share of that quarter's work.
- Colour shows the kind. The three colours differ in lightness, so they stay distinct in greyscale print. They are named by direct labels on the first column, with no legend.
- The printed totals show volume, so the reader knows the shares come from different amounts of work.

**What stands out:** Cargo's ribbon widens from 15% to 38%. Road's ribbon narrows from 51% in Q2 to 33% in Q4. City stays at about 26 to 37%.

**Why this design:** A 100% stacked column fits the reader's task, which is comparing shares between quarters. Raw stacked counts would mix share with volume, and grouped bars would make shares hard to compare. The ribbons help the eye follow the segments that don't start at a common baseline.

**Part B**

1. **Show the order of the steps.** The reader's goal is to tell which step comes after which, and nothing in the design shows that. Thickness only counts steps per pair. The reader cannot tell sequence, direction or content. Draw one arrow per step instead. Number each arrow in order and label it with its text, such as "register the customer". The arrows then carry both order and direction.

2. **Drop the thickness encoding, or demote it.** The number of steps between a pair of participants does not help the stated goal. It also merges several steps into a single line, which destroys the information the reader needs. Counting is a different task from sequencing.

3. **Lay the boxes out as a sequence diagram.** Put the participants in a row and run time downward, so that the vertical position of an arrow gives its order. Add a faint lifeline under each box. This shows order directly. It also makes the two "must" rules, no overlapping boxes and no lines through other boxes, hold by construction. The notation should state that rule as a layout choice, such as "steps run top to bottom", rather than leave positions unspecified.

The shape encoding (rounded for users, square for components) and the name text are fine and can stay.
