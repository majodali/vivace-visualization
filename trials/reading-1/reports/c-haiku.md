**P1. What a viewer would see**

One visualization, "Book a repair", laid out as a single vertical column:

1. A choice of customer, always shown. It lists customers in name order, each showing name and phone.
2. A choice of bicycle, shown only after a customer is chosen. It lists that customer's bicycles, each showing make and frame number.
3. A button, "Book a repair". Always shown, but enabled only when a bicycle is chosen. Pressing it runs "book a job for the bicycle" and sets the result to how it ended.
4. A text, shown only when there is a result. It reads "Booked. The job is " plus the job number, or "This bicycle is already in the workshop."

The text does not give widget kinds (dropdown, list, radio, search), spacing, styling, or whether there is a visible title.

**P2. Purpose**

One visualization: a form that lets a reader pick a customer's bicycle, book a repair job for it, and see whether that worked. The file's own first line says it "asks for an operation of the records and does not define it." "A week in March" and "the week after" are examples, not visualizations.

**Q1.** Ana Lima (555 0101) owns WTU123, GX99817 and BB70022. Choosing WTU123 enables the button. Its jobs are J-1 and J-5, both done, so no waiting or in-progress job exists and the ending is "booked". The text says **"Booked. The job is J-6"**. There is no final full stop, because the literal ends after the number.
- The number J-6 is inferred. The data file says "numbered from J-1" but gives no rule for continuing the sequence. The "week after" example, which adds one job, expects J-6, which supports the inference.

**Q2.** The second press finds J-6 (waiting) for WTU123, so the ending is "already in the workshop". No job is added. The text is replaced with "This bicycle is already in the workshop." The button stays enabled because a bicycle is still chosen.

**Q3.** Choosing Mei Chen (555 0103) clears the bicycle and the result. The screen shows:
- the customer choice with Mei Chen;
- the bicycle choice with nothing selected, offering BF31007 (Bakfiets) and TK44410 (Trek);
- no text.

The button is shown but not enabled, so it cannot be pressed. The order in which the bicycles are offered is not stated.

**Q4.** The "already in the workshop when" clause of the operation: a repair job exists for that bicycle with status waiting or in progress. Done and collected do not count. For example, GX99817 has J-4 waiting, so it is already in the workshop. The text does not say whether "waiting" means physically in the shop; that is my reading. The check is per bicycle, not per customer.

**Q5.** The text is keyed "by result" and has lines only for "booked" and "already in the workshop". A third ending would have no line. The text is present whenever there is a result, so the form would show an empty text or nothing. The file does not say which.

**Q6.** Offered in name order: Ana Lima, Mei Chen, Sam Reid, Tom Okafor. This assumes sorting on the full name string. Sorting by surname would give Chen, Lima, Okafor, Reid. The file does not say which, nor how case and collation are handled. The table order (Ana, Tom, Mei, Sam) is not the offered order.

**P3. Lines I am unsure of**
- "a choice of customer" / "a choice of bicycle": the widget kind, and whether a choice can be cleared to empty.
- "present" vs "enabled": I read present as shown or hidden, and enabled as clickable while shown.
- "ask for: book a job for the bicycle": could mean run the operation, or ask the viewer for something. I read it as run.
- "the job number": which job's number. The file implies the job the operation gives, but does not say so.
- "result becomes how it ended": I read this as the ending replacing the previous result.
- "when customer changes" / "when bicycle changes": does re-selecting the same item count as a change? Not stated.
- "booked in = today": which date, and which time zone. The examples do not fix today.
- "numbered from J-1": the rule for the next number (max plus one, or count plus one) is not stated.
- The order of bicycles in the choice is not stated.

**P4. What I would have to decide to draw or build it**
- Widget kinds, styling, spacing, and whether the title shows.
- Labels for the choice entries beyond the fields named.
- Name sort collation.
- Bicycle ordering.
- The source of "today".
- The job numbering rule.
- What to show for an unknown or third ending, and for an operation that fails with no ending.
- Whether clearing a choice also clears it visually.
- Whether the button shows any busy state while the operation runs.

**P5. Entries of each kind**
- `reader can:` (one entry, three items). It confirms the viewer's role and that the outcome is seen through the text. Otherwise it repeats the form.
- `intent:` and `message:`: none appear in the file. Nothing to report.

**P6. Hardest to read, and what I would change**
- Working out what each clearing rule resets. The "when ... changes" lines sit apart from the widgets, so I had to infer the widget state from them.
- "ask for", which is an unclear verb for running an operation.
- The source of "the job number" in the text.
- The "numbered from J-1" comment, which points to a rule I had to infer from the "week after" example.

I would change the following:
- State the numbering rule.
- State for each widget whether it is shown, enabled, or selected, and when that changes.
- Add an entry for an ending with no text line.
- Write the text output as a literal, including the full stop.
- State the sort order explicitly.

The data file also has oddities that do not affect these answers: J-2 has two identical P-001 lines and an empty parts list on its second piece of work, and J-3's parts are in table form, not the "a part:" form used elsewhere.
