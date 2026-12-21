**P1. What a viewer sees**

This is a form with one column, top to bottom.

1. A "choice of customer" control, with one entry per customer. Each entry shows name and phone. The order is by name: Ana Lima, Mei Chen, Sam Reid, Tom Okafor in the March data. Nothing is selected at first.
2. A "choice of bicycle" control. It is hidden until a customer is chosen. It then lists that customer's bicycles, each showing make and frame number.
3. A button labelled "Book a repair". It is visible from the start, and greyed out until a bicycle is chosen.
4. A line of text under the button. It is hidden until there is a result. It then reads either "Booked. The job is J-n" or "This bicycle is already in the workshop."

The text does not say whether "choice" means a dropdown, a radio list or something else. It gives no styling, spacing, labels for the two choice controls, or placeholder text.

**P2. Purpose**

There is one visualization, and it is a booking form. A shop worker picks a customer and one of their bicycles, books a repair job, and learns whether it worked. The text never says who the reader is, though "reader can" suggests staff. It also doesn't say why the viewer is doing this.

**Q1.** The text says "Booked. The job is J-6."

- WTU123 has J-1 and J-5, both done. Neither is waiting or in progress, so the ending is "booked".
- The job number is not stated anywhere in the .vis file. "Numbered from J-1" in the data file, plus five existing jobs, suggests J-6. The "week after" example also uses J-6.
- How "Booked. The job is " joins with the number is unspecified. I assume plain concatenation, with no final full stop.

**Q2.** Most likely the text changes to "This bicycle is already in the workshop."

- Pressing the button asks for the operation again. J-6 is now waiting, so the ending is "already in the workshop".
- The button stays enabled, because bicycle is still chosen. "Result becomes how it ended" replaces the old result.
- This relies on the first press having really added J-6 to the records. The text never says whether the form writes to the data or works on a throwaway copy.
- The "already in the workshop" text uses no job number, which is why it can work without one. But the result is described only as "how it ended". It is not stated that the result also carries the job.

**Q3.**

- Changing the customer clears the bicycle and the result.
- On screen: the customer choice shows Mei Chen. The bicycle choice is present, with nothing selected, and offers BF31007 Bakfiets and TK44410 Trek. The button is visible but disabled. There is no text.
- The button cannot be pressed, because no bicycle is chosen.
- The order of the two bicycles is unstated.

**Q4.** The operation "book a job for {bicycle}" decides it, in the data file. Its rule is "already in the workshop when: exists(repair jobs where bicycle = {bicycle} and (status = waiting or status = in progress))". The form only asks for the operation and shows the ending. So the form never decides this.

**Q5.** The text does not settle it.

- "Says, by result" lists only two cases.
- A third ending has no text. The text element is "present when there is a result", so it would be present but have nothing to say.
- It could be blank, an error, or a fallback. The text also doesn't say whether the list must cover every ending.
- The form has no link to the operation's `ends:` list, so nothing would warn about the gap.

**Q6.** The customers are offered in order of name.

- The sort is on the whole name string, so by first name. Ascending is my assumption, as are case and locale handling.
- Ties are unspecified. Phone is the identifier, so two customers could share a name.
- March: Ana Lima, Mei Chen, Sam Reid, Tom Okafor. After "the week after": Ana, Mei, Ravi, Tom.

**P3. Lines I am unsure of**

- `expect … choice of bicycle offers: WTU123, GX99817, BB70022`
  - The form states no bicycle order. This list matches neither frame-number order nor make order (Trek, Gazelle, Babboe). It looks like data-file order, or it is a set where order doesn't matter.
  - "Offers" could mean exact order, or just membership.
- `when bicycle is GX99817 and the button is pressed`
  - The bicycle choice only exists after a customer is chosen. Each "when" step could be independent, or each could build on the one before.
  - If independent, the step doesn't say which customer applies.
- `result becomes how it ended`
  - This could mean just the ending name, or the ending plus the job. The text uses "the job number", so it needs the job.
- `"…" and the job number`
  - The joining is unclear, and so is which job it refers to.
- `present when customer is chosen`
  - The meaning of "if any" and "chosen" is not defined. It's also unclear if the bicycle choice can be shown with nothing selected.
- `enabled when bicycle is chosen`
  - Can the button be pressed while a result is showing? By this rule, yes.
- `when customer changes: bicycle and result are cleared`
  - Does re-choosing the same customer count as a change?
- `each says name and phone`
  - The format and layout are unspecified.
- `subject: data Shop records`
  - The text doesn't say whether the form edits live records or a copy.
- `expect … at first: present: …`
  - Does this list only what is present, or also what is absent? The bicycle choice and text aren't listed.

**P4. What I would have to decide to draw or build it**

- Control types, widths, labels and placeholders.
- Typography, colours, spacing, and the look of disabled and selected states.
- Bicycle order.
- Separator and layout inside "name and phone", and how a missing value looks.
- Whether the text sits beside or below the button.
- Whether it is announced when it appears.
- How the job number reaches the text.
- Sort direction and case handling.
- Whether the first press changes the data and whether the form refreshes afterwards.
- What a third ending shows.
- Whether the "expect" steps chain.
- What the viewer sees while the operation runs, or if it fails.
- Whether a customer with no bicycles sees an empty choice.

**P5. `intent:`, `reader can:` and `message:`**

- There is no `intent:` or `message:` in the file.
- The one `reader can:` block is mostly "nothing new". It restates the three controls.
- Its one addition is the framing that the reader chooses "a customer's bicycle" and then books it.
- It does not tell me who the reader is, or why they book.

**P6. What was hardest to read, and what I would change**

- The hardest part was the gap between the form and the operation. The ending names, the job number and the "already in the workshop" rule all live outside the .vis file.
  - I would have the form list the endings it handles, and say what each ending carries.
- Ordering is thin. Add an explicit order for the bicycles and make the sort rule explicit.
- The `expect` steps need to say whether they chain.
- `makes true: {repair job} is for {bicycle}` uses a fact that the data file's `facts:` block never defines. Only "belongs to" is defined there. This is a gap in the data model, not the form.
- "Offers", "says" and "present" would read more clearly if defined once.
