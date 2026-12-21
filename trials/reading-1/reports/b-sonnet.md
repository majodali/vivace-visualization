**P1. What a viewer sees**

*Visualization 1 (sequence-style).*
- There are five vertical columns. Each has a name at the top.
- The three users have rounded tops: customer, counter staff and mechanic. The two components have square tops: customer book and job sheet.
- The users sit left of the components. The text doesn't fix the order among the users or among the components.
- Ten horizontal arrows run down the page in step order. Each has its words along it.
  1. customer to counter staff: "my bicycle needs repairing"
  2. counter staff to customer book: "is the phone known"
  3. counter staff to customer: "welcome back". This one sits inside a labelled frame.
  4. counter staff to customer book: register
  5. counter staff to customer book: enter the bicycle
  6. counter staff to job sheet: book a job
  7. mechanic to job sheet: start
  8. mechanic to job sheet: log 30 minutes
  9. mechanic to job sheet: finish
  10. mechanic to counter staff: "the job is finished"
- I derived the arrow list from the activity text. Only the `expect: arrows: 10` line confirms it.

*Visualization 2 (node-link).*
- Five boxes, one per participant. Users are rounded and components are square.
- Five lines join these pairs, with thickness set by step count:

| Pair | Steps |
|---|---|
| counter staff and customer book | 3 |
| mechanic and job sheet | 3 |
| customer and counter staff | 2 |
| counter staff and job sheet | 1 |
| mechanic and counter staff | 1 |

- Layout is free. Boxes must not overlap, and no line may pass through a box it doesn't join.

**P2. Purpose**
- Visualization 1 shows who does what, in order. It reads as a sequence diagram of the activity.
- Visualization 2 shows who deals with whom, and how heavily. It reads as an interaction overview.
- Both purposes come only from the `reader can:` lines and the titles.

**Q1.**
- Rounded tops: customer, counter staff, mechanic.
- Square tops: customer book, job sheet.
- "Shape of the top" is unclear. It could be the name box or the column's end. I assumed a header box.

**Q2.**
- The framed arrow is "welcome back", from counter staff to customer.
- The frame's text is the "branch's condition". The only candidate is the `when known:` label, which gives "known".
- It could also be "when known" or "the phone is known". The text doesn't settle which.

**Q3.**
- The text does not settle it.
- The other `when` blocks ("already in the workshop", "already started", "nothing done") contain only `stops`, which is not an arrow. Arrows are counted as 10.
- A frame goes "around the arrows of the branch's steps", and these branches have none. A frame around nothing is undefined.
- `frames: 1, around 1 arrow` suggests they are not framed. That is an expectation, not a rule.
- It's also unclear whether "branch" means every `when`, or only those with steps.

**Q4.**
- Two lines tie as thickest: counter staff to customer book, and mechanic to job sheet. Each has 3 steps.
- This assumes steps are counted per pair regardless of direction. It also assumes the "welcome back" step counts toward customer and counter staff, which makes 2.
- If direction mattered, there would be more than five lines. That contradicts `lines: 5`.
- The text doesn't say whether thickness is proportional, or what the unit is.

**Q5.**
- Five pairs have no line:
  - customer and mechanic
  - customer and customer book
  - customer and job sheet
  - mechanic and customer book
  - customer book and job sheet

**Q6.**
- Crossing lines are acceptable but discouraged. That rule is `should`, so it is soft.
- A line passing behind a box it doesn't join is not acceptable. That rule is `must`.
- A crossing-free drawing exists, because the graph is planar. "Behind" counts as "through".

**P3. Lines I'm unsure of**
- "shape of the top shows sort": header box, or the column itself.
- "a text at the top says the participant's name": placement relative to the top shape.
- "the step's words": the text after the colon, or the whole line including the actor? Placeholders like "the name" and "the frame number" could be shown literally or substituted. I assumed literal.
- "a frame for each branch": what a branch is (see Q3).
- "says the branch's condition": see Q2.
- "around the arrows": a frame crossing intermediate columns would enclose them. The text is silent on that.
- "arrows are short": measured how, and against what?
- "no text overlaps another": does this include text on frames?
- "a step between them": either direction, summed (assumed).
- "thickness shows how many": proportional, stepped, or ranked.
- "boxes joined by thicker lines are nearer": nearer than what, and by how much?
- "down shows the order": do steps need equal spacing?
- `gives:` and `ends:` lines in the activity are not mentioned by the visualization, so I assumed they are not drawn.
- The relation between the `subject:` line and the system file is stated, but not what the `of system` clause does.

**P4. What I'd have to decide**
- The left-to-right order of the users and of the components.
- Arrowhead style, and line and arrow styling.
- Where text sits along arrows: above, on, or beside.
- Whether a frame bounds only the two end columns of its arrow or extends further.
- Frame label wording, and whether other branches get frames.
- Thickness scale, and whether to label the lines with counts.
- Box positions, and how to resolve ties.
- Colours, fonts and sizes.
- Spacing, canvas size and the header shape.
- How to handle `stops`: drop it, or mark it.

**P5. Entries on intent**
- There are no `intent:` or `message:` entries in the text. There are only `reader can:` entries.
- Visualization 1:
  - "follow the steps in order" repeats "down shows the order".
  - "see who acts in each step" repeats the column and arrow structure.
  - Both told me nothing new, apart from confirming what the diagram is for.
- Visualization 2: "see which participants deal with each other" told me the purpose. It adds nothing about layout. I could not use it to choose between layouts, such as whether thickness should be proportional.

**P6. Hardest to read, and what I'd change**
- The hardest part was the frame and "branch". The terms are loose, and `expect` carries the real rule.
- "Step" versus "arrow" versus "branch" are not tied to the activity's keywords (`when`, `ends`, `stops`).
- Deriving the ten steps means mentally parsing the activity's grammar in a second file. The visualization could say which statements count as steps.
- I would change four things:
  - Define "branch", and say whether branches with no steps are framed.
  - Give the frame text explicitly.
  - Say whether thickness is proportional, and whether pairs are directional.
  - Give an ordering rule within users and components.
- The soft rules ("short", "nearer") need measures.
- The `reader can:` entries should give a reason or priority if they are meant to guide layout.
