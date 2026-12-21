**Part A: Proposed visualization**

A 100% stacked column chart with one column per quarter (Q1 to Q4). Each column is the full height of the page area and is split into three segments: road at the bottom, city in the middle, cargo at the top. Segment height is that kind's share of the quarter's repairs. Each segment is labelled with its percentage, and each column has its total repair count above it.

Visual properties:
- **Column position** gives the quarter, in order.
- **Segment height** (vertical length on a common 0 to 100% scale) gives each kind's share of that quarter's work. The reader's task is comparing shares, so this is the main encoding.
- **Colour** identifies the kind. Three distinct, colour-blind-safe hues, with the same colour-to-kind mapping in every column.
- **Totals above columns** (82, 121, 127, 107) give the absolute workload without distorting the shares.

What stands out: road's share falls from about 49% in Q1 to 33% in Q4, while cargo rises from 15% to 38%. City stays between roughly 26% and 37%.

Title: "Share of repairs by kind, per quarter"

Why this design: a stacked absolute-count chart would make the shares hard to compare because the column totals differ (82 to 127). Normalising to 100% makes the shares directly comparable.

**Part B: Review of the repair-job notation**

1. **The diagram does not show the order of steps, which is the stated purpose.** The steps are listed in order in the subject, but the visual is a box per participant with lines weighted by step count. Nothing in the drawing conveys sequence, so a reader cannot tell which step comes after which. Fix: number the steps 1 to 9 and place each number on its line, or use a sequence layout (participants as lanes, steps as arrows from top to bottom). The sequence layout gives order directly.

2. **The steps have no visible content.** Lines show only how many steps lie between a pair, so the reader cannot see what any step is. For example, the counter staff to customer book line carries three steps (ask, register, enter) but shows only a thickness. Fix: label each line with its step numbers and short text, and let thickness remain as a secondary cue.

3. **The lines have no direction.** Steps such as "customer tells counter staff" or "mechanic updates job sheet" have an actor and a target, but undirected lines lose who acts on whom. Fix: add arrowheads, which also clarifies the "tells" versus "updates" distinction.
