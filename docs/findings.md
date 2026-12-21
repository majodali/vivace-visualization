# Findings

What building has taught. Trials have their own records under
[trials/](../trials/).

### B1. The checker found a fault that its four readers did not

*Found.* In Shop overview a bar's text said "kind and repairs". A bar is
for a kind, and a kind has four values of repairs. The two agents who
read it and the two who drew it took it as the chosen quarter's. The tool asks which.
*So.* A description can be clear to every reader and still be loose. The
example now says "repairs in the quarter". Whether the tool should
accept the shorter form where only one reading makes sense is a
question of notation.

### B2. A change to an included visualization is caught by the one that includes it

*Found.* Changing one number in Repairs by quarter makes Shop overview
report two expectations that no longer come out (`test/broken.t`). With
combining unrestricted (V3), `expect:` is what guards it. Without
expectations, only structural breaks are found: a missing part, field,
point or value.
*So.* First guidance on combining: say with `expect:` what you rely on.

### B3. A scene without positions was enough for every check

*Found.* Counts, titles, the order of bars, what a press changes and
what nothing shows are all answered from marks and the values they show.
*So.* The split between description and drawing holds for this example.
Relations such as "no box overlaps another" will need positions, and
will test it.

### B4. Two spaces, found by reading the example to build it

*Found.* Binary search said `"Looking for " and the target`. `and` puts
a space between terms, so the text would read "Looking for  23". I found
it by reading, not the tool. The tool now reports it.
*So.* The example says `"Looking for" and the target`.

### B5. Carrying view state over keeps a dropped cell outlined

*Found.* By V4, `looked at` carries over. In "Drop the left" and "Drop
the right", the cell last looked at is faint and still has a heavy
outline (panels 3 and 5 of the strip). Nothing in the example says it
should lose it.
*So.* Either the author writes `looked at: none` in those steps, or a
look ends with its step. The example has not been changed. This is a
question for review.

### B6. The key rule adds a key to the explanation in steps

*Found.* By V5, strength, outline and fill each get a key: "faint: not
in play", "heavy: looked at", "filled: looked at, when found is yes".
The narration says much the same. The tool reports that it added the key.
*So.* The rule works as ruled. Whether a narration should count as a
label, as a text beside a mark does, is open.

### B7. What a transformation keeps can be checked; what it changes, so far, only by use

*Found.* The tool asks Steps to strip to account for each aspect of what
it takes (reference §7, item 15). Taking `message` out of `kept:` is
reported. That panels have the same layout is checked on the scene. That
they have the same size is true only because the renderer draws them so.
*So.* B3 holds half way for the first relation. The aspects listed are
close to the layers proposed in [model.md §7](model.md#7-proposed-layers).
