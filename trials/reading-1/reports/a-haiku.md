**Part 1**

**P1. What a viewer sees**

*Repairs by quarter:* a line chart titled "Repairs by quarter". Quarters Q1 to Q4 run across the horizontal axis, and the vertical scale starts at 0. There are three lines, one per kind (road, city, cargo), each with a point at every quarter. Cargo is drawn strong and the other two quiet. Each line is named by a text at its Q4 point. There is no legend. The message "in Q3, cargo passes city" is written down, but the text does not say it is drawn.

*Shop overview:* two panels side by side. The left panel is the Repairs by quarter chart, with an upright vertical line at the chosen quarter, which starts at Q4. The right panel is "Counts in a quarter". Its title reads "Q4: 107 repairs". Below it are three bars, most first: cargo 41, road 35, city 31. Each bar is labelled with its kind and number, and the colours match the left panel. The bars are probably horizontal, since the text uses "length" and "top to bottom", but this is not stated.

*Counts in a quarter* on its own is the same right-hand panel, parameterised by a quarter.

**P2. What each is for**

- Repairs by quarter: to see how the mix of work is changing. Its message is that cargo passes city in Q3.
- Shop overview: to see the mix change and read the exact counts for one quarter.
- Counts in a quarter: to compare repairs between kinds within one quarter.

**P3. Lines I am unsure of**

- `colour shows series` together with `guides: colour: none`. Either the lines are coloured with no key, or colour is not used at all. The colour values are not given.
- `emphasis: strong` and `quiet`. How much heavier or fainter, and in what hue, is not stated.
- `across shows when`. Are quarters evenly spaced, or is spacing by real time? Not stated.
- `up shows measure, from 0`. The top of the scale is not given. It could be fixed or fitted to the data.
- `through a point for each record`. Are point markers drawn, or only the line?
- `a text at the last point`. Its position relative to the point, and how it avoids overlap, are not given.
- `message:`. Is it printed on the chart, or is it only a claim to check?
- Bars: orientation, and whether the axis starts at 0, are not stated.
- The upright line: its extent and style are not given.
- Whether the composite course keeps Repairs' emphasis and message is an assumption.
- `refused:`. I read these as cases the design must reject. The text does not say so.

**P4. What I would have to decide**

Palette, and the line weights and opacities for strong and quiet. Marker shape and size. Axis ticks and titles (none are specified). Scale maximum. Font, and placement of the end labels and bar labels. Panel sizes. The upright line's style. How a press is detected, meaning the hit area and what counts as a press. What visible feedback a press gives. Bar orientation. Whether the message is printed. The initial state. The data format for inline tables.

**P5. Entries that gave me something**

- Repairs `intent`: a purpose statement, nearly redundant with the template. Nothing new visually.
- Repairs `message`: the only entry that tells me where to look. I checked it against the table: cargo 36 and city 33 in Q3, and cargo 25 and city 34 in Q2, so the claim holds in Q3 and fails in Q2, as the `refused` block says. It does not say whether it is displayed.
- Template `reader can`: the intended comparisons, following one series over time and comparing series at one time. Slightly new, but a goal rather than a rule.
- Shop overview `reader can` ("see the exact counts"): explains why the detail panel exists. Mostly redundant.
- Shop overview `reader can` ("see how the mix changes") and Counts `reader can`: redundant with the rest.

Honestly, most of these restate the structure. Only the message adds a checkable claim.

**P6. Hardest, and what I would change**

The hardest part was the colour contradiction, the undefined bar press, and whether the `added to course` block changes Repairs itself. The `expect` and `refused` blocks sit inside the spec, so it is unclear whether they are specification or test cases.

Changes I would suggest: one line stating the colour rule and whether a key exists. Define bar orientation and what a bar press does. State what a press is on and what shows it. Say where added elements live. Separate examples (`expect`, `refused`) from specification. Give the scale maximum and quarter spacing, and say whether the message is printed.

**Part 2**

**Q1.** Cargo is highest of the three lines only in Q4 (41, against road 35 and city 31). In Q3 cargo is second: road is 58, cargo 36, city 33. The text does not say "highest", so this comes from the table.

**Q2.** There is no legend, since `guides: colour: none` and the lines are labelled. A viewer can tell cargo from its heavier, strong line and from the text "cargo" at its Q4 point. Colour is also said to show series, but its values are not given, so I cannot say whether a viewer can match colours.

**Q3.** I would write something like:

```
visualization <name>
  uses: Change over time
    records: <a record set>
    when: <an ordered field>
    measure: <a number field>
    series: <a field>
  subject:
    <a table with those fields, as in Repairs>
```

The text does not say how record sets are named or declared, beyond the inline table under `subject:`. It also does not say whether `intent`, `message` and `emphasis` are optional.

**Q4.** Pressing the road point in Q1 sets the chosen quarter to Q1. Then, as I read the rules:
1. The upright line in the course moves to Q1.
2. The detail title becomes "Q1: 82 repairs".
3. The bars re-sort to road 40, city 30, cargo 12.

The course is otherwise unchanged. The text only gives the Q3 example, so Q1 is derived from the rules. It does not say whether the title and bars update together, or whether the pressed point gets any highlight.

**Q5.** The text does not say. The press rule applies to points in the course, and Counts in a quarter has no press rule. Most likely nothing happens, but the text does not settle it.

**Q6.** The text does not show Repairs by quarter itself changing. Its own block is unchanged, and the upright line and press rule are listed under Shop overview's `added to course`. However, "added to course" could mean an added copy inside the composite, or a change to the Repairs definition. The text does not say which.
