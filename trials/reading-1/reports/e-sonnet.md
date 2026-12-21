**P1. What a viewer sees**
- The title "Where a repair hour goes" sits large at the top.
- Below it is a round clock-face ring of 60 ticks, one per minute. Ticks run clockwise from 12 o'clock in activity order: Talking 8, Finding 12, Fitting 30, Test ride 6, Paperwork 4.
- Each activity's ticks have their own colour. Fitting parts therefore fills the right and lower-right of the ring, from 4 o'clock to 10 o'clock.
- Outside the ring, beside each activity's ticks, is a note with a picture and a label. The pictures are speech bubbles, a magnifier, a spanner, a bicycle and a pencil. The labels read "8 min", "12 min", "30 min", "6 min" and "4 min", each with the activity name.
- The ring's centre reads "30 of 60 minutes are fitting parts".
- The Fitting ticks and note are drawn strongly (bolder, bigger or more saturated). The style is friendly and hand-drawn. Notes must not overlap.

The text doesn't say how the ticks are drawn: length, thickness, whether they point radially, or the ring's radius. It also doesn't say how the notes are laid out or how the label combines name and minutes. For example, "says activity, and minutes, as '30 min'" could mean "Fitting parts, 30 min" or only "30 min".

**P2. Purpose**
It is an infographic showing that half of a 60-minute repair goes to fitting parts. The rest of the time is split across four smaller activities. The `message:` line states this.

**Q1. Ticks per colour**
- There are 8 (Talking), 12 (Finding), 30 (Fitting), 6 (Test ride) and 4 (Paperwork). The total is 60, matching `expect: ticks: 60`.
- Colour identifies the activity ("colour shows activity").
- The actual colours are never given. There is no legend, so colour is tied to the notes only by position ("beside its ticks"). It is also unsaid whether the notes share the colour.

**Q2. Fitting parts on the clock**
- The activities before it total 8+12 = 20 minutes, so Fitting begins at minute 20 (4 o'clock position). It lasts 30 minutes, so it ends at minute 50 (10 o'clock position).
- Its ticks are the 21st to 50th in count. Whether a tick sits at the start or the end of its minute is unsettled. If "minute 20" means the tick at the 20-minute mark, the range would be 20 to 49. A reader should treat it as the span from 20 to 50.
- "Clockwise from the top" settles the direction and the origin.

**Q3. Note for Test ride**
- It has the bicycle picture and a text "6 min". The activity name is probably included ("says activity, and minutes"), but the format isn't fixed.
- It sits outside the ring beside ticks 50 to 56 (at about 10 to 11 o'clock), not overlapping other notes.
- The text doesn't say how the picture is drawn, or what size.

**Q4. Is the message true?**
- "Half the hour is spent fitting parts" is true. The minutes total 8+12+30+6+4 = 60, and 30 of 60 is one half.
- The centre text "30 of 60 minutes are fitting parts" matches. It is typed as a literal string, though, not computed.
- The ring is consistent too: Fitting's 30 ticks cover exactly half the ring.
- The `expect:` entries (60 ticks, 5 notes) also agree with the table.

**Q5. Information versus appearance**
- Information is the table (activity, minutes, order), plus the encoding rules: one tick per minute, clockwise from the top, colour as activity. The notes' text and the centre statement also carry information.
- The pictures are semi-informative: they are labels and don't change the data.
- Appearance is "large", "friendly, hand-drawn", the pictures' look, the ring's clock-face styling, and the specific colours (which are not given).
- "Strong" emphasis on Fitting is appearance, but it also carries the message, so it is partly informational.
- "Ring, like a clock face" is borderline. It is a form choice, but it implies the ordering and the 60-minute mapping.

**Q6. Where the pictures come from**
- Not stated. The table only names them ("speech bubbles", "magnifier", ...).
- There is no file, library or icon set. Someone has to draw or choose them, possibly in the "hand-drawn" style.
- It is also unclear whether "speech bubbles" is one picture of several bubbles or several pictures.

**P3. Uncertain lines**
- "a tick for each minute... in order": a tick at minute start or end (see Q2). A tick could also be a mark or a segment.
- "colour shows activity": the palette is unspecified, and there is no legend.
- "beside its ticks, outside the ring": beside the arc's middle or its start. The notes for the 4-minute and 6-minute arcs are adjacent, so the "no overlap" rule may force them away from "beside".
- "says activity, and minutes, as '30 min'": the template could apply only to minutes, or to the whole text.
- "the ticks and note of Fitting parts, strong": strong how? Larger, bolder or darker, or the others faded?
- "a text in the centre": whether it is typed text or derived from the data, and whether it wraps.
- "must: no note overlaps another": it covers notes only, not overlaps with the title, the ring or the ticks.
- "expect: the message holds": I can check it by arithmetic. It isn't clear whether the checker is supposed to do the same.
- "a text at the top, large": large relative to what, and whether it is centred.

**P4. Decisions I would have to make**
- Canvas size, ring radius, tick length and width, and font sizes.
- The colour palette, with enough contrast and thought for colour-blind viewers.
- The emphasis technique.
- Note positions and angles, how they avoid overlap, whether leader lines are needed, and the placement for the short 4- and 6-minute arcs.
- Whether the ring runs minute 0 to 60 or the tick marks the end of each minute.
- Hand-drawn rendering: jitter, fonts and stroke.
- The pictures' drawing and fallback.
- Whether the text has to be computed or typed, and how it behaves if the data changes.
- Accessibility (alt text), and how the picture and text are arranged within a note.

**P5. Intent entries**
- `message:` gave me something checkable and the purpose: that half the hour is fitting parts. The rest of the text implies this less directly, so the message was useful.
- There are no `intent:` or `reader can:` entries in this file. I can't answer for them.

**P6. Hardest to read and changes**
- The hardest part was the layout of notes and the vague "beside". There is no coordinate or angle logic. I would add a rule for note position, such as "at the arc's midpoint angle", and an overlap-resolution strategy.
- I would name the colours or a palette, and a legend or colour-to-note rule.
- I would define "tick" and the minute boundaries explicitly.
- I would say what "strong" means and give a source for the pictures.
- I would make the centre text derived from the data, with a number format, instead of a literal.
- I would also settle the note format (name plus minutes).
