The fifth example: an infographic, with its content written in place.

  $ vis check ../examples/repair-hour.vis
  Where a repair hour goes (a visualization)
  
  Remarks (1)
    - The style "friendly" is not followed: this version does not know it. It knows: hand-drawn.
  
  Chosen by the tool (8)
    - no key to the colours: the labels say activity
    - colours: Talking it through blue, Finding the fault green, Fitting parts orange, Test ride purple, Paperwork brown
    - each tick in the middle of its place, the first just after the top
    - like a clock face: 15, 30, 45 and 60 inside the ring
    - each note by the middle of its ticks or as near as there is room, with a line to them in their colour
    - each picture is a drawing in lines, in the colour of its ticks
    - hand-drawn: slightly uneven lines, and letters as if written by hand
    - strong is a longer and thicker tick, a bold note and a thicker picture; quiet is thinner
  
  Sound. 3 expectations came out as written.
  $ vis draw ../examples/repair-hour.vis "Where a repair hour goes" -o hour.svg
  $ sed -n 's/.*<text[^>]*>\(.*\)<\/text>.*/\1/p' hour.svg | tr '\n' '|'; echo
  Where a repair hour goes|15|30|45|60|30 of 60|minutes are|fitting parts|Talking it|through 8 min|Finding the|fault 12 min|Fitting parts|30 min|Test ride 6 min|Paperwork 4 min|

A tick for each minute, in five colours; one bold note, of two lines:

  $ sed -n '/<path d="M[^"]*" fill="none" stroke="#[0-9a-f]*" stroke-width="[58].0"/s/.*stroke="\(#[0-9a-f]*\)" stroke-width="\([58]\).*/\1 \2/p' hour.svg | uniq -c | sed 's/^ *//'
  8 #3b6ea5 5
  12 #2e7d5b 5
  30 #c2410c 8
  6 #7a4fa3 5
  4 #8a6d1f 5
  $ grep -c 'font-size="14" font-weight="bold"' hour.svg
  2

Drawn twice, it is the same:

  $ vis draw ../examples/repair-hour.vis "Where a repair hour goes" | cmp - hour.svg

Broken in one way each:

  $ try() { rm -rf w; mkdir w; cp ../examples/repair-hour.vis w/; chmod u+w w/*; sed -i "$1" w/repair-hour.vis; cmp -s w/repair-hour.vis ../examples/repair-hour.vis && echo "NOTHING CHANGED"; vis check w/repair-hour.vis > out; code=$?; sed '/^Chosen/,/^$/d' out | grep '  - ' | grep -v 'friendly\|was not tried'; echo "exit $code"; }

The message, and what the numbers come to:

  $ try 's/| 30      |/| 32      |/; s/, like a clock face//'
    - The message does not hold: Fitting parts is 32 of 62 minutes, which is not half. [line 4]
  exit 1
  $ try '/message/d; s/| 30      |/| 32      |/'
    - A clock face has 60 ticks, and there are 62. [line 17]
  exit 1
  $ try 's/is half of/is a third of/'
    - The message does not hold: Fitting parts is 30 of 60 minutes, which is not a third. [line 4]
  exit 1
  $ try 's/message: Fitting parts/message: Fitting pats/'
    - The message does not hold: there is no "Fitting pats" in the subject. [line 4]
  exit 1
  $ try 's/is half of the minutes/takes long/'
    - The message is not of a form this version can check. [line 43]
    - The message "Fitting parts takes long" is not checked. This version checks: "in WHEN, A passes B", "A is half of the F", "A is 38% of the F", "A has the most F", "A has more F than B", "A rises in every WHEN", "A rises from 12 to 41 F", "A rises from 15% to 38% of the F".
  exit 1
  $ try 's/| 30      |/| 30.5    |/'
    - There is a tick for each minute, and Fitting parts has 30.5 minutes. [line 19]
    - There is no tick of Fitting parts to emphasise. [line 32]
    - The message does not hold: Fitting parts is 30.5 of 60.5 minutes, which is not half. [line 4]
  exit 1
  $ try 's/| 30      |/| -3      |/'
    - There is a tick for each minute, and Fitting parts has -3 minutes. [line 19]
    - There is no tick of Fitting parts to emphasise. [line 32]
    - The message does not hold: Fitting parts is -3 of 27 minutes, which is not half. [line 4]
  exit 1
  $ try 's/| 30      |/| 9000    |/'
    - This version cannot draw 9000 ticks for Fitting parts. [line 19]
    - There is no tick of Fitting parts to emphasise. [line 32]
    - The message does not hold: Fitting parts is 9000 of 9030 minutes, which is not half. [line 4]
  exit 2
  $ try 's/| 30      |/| long    |/'
    - minutes is "8" here and words elsewhere. This version reads a column of one or the other. [line 9]
    - "each minute" is for a number of them, and minutes is one of 8, 12, long, 6, 4. [line 19]
    - A sum is of numbers, and minutes is one of 8, 12, long, 6, 4. [line 28]
    - There is no tick of Fitting parts to emphasise. [line 32]
    - The message "Fitting parts is half of the minutes" is not checked. This version checks: "in WHEN, A passes B", "A is half of the F", "A is 38% of the F", "A has the most F", "A has more F than B", "A rises in every WHEN", "A rises from 12 to 41 F", "A rises from 15% to 38% of the F".
  exit 1

The texts:

  $ try 's/says the minutes of Fitting parts/says the minutes of Fitting/'
    - There is no "minutes of Fitting" here. There is: activity, minutes, picture. [line 28]
  exit 1
  $ try 's/says the minutes of Fitting parts/says minutes/'
    - the subject has 5 values of minutes. Say which, as in "minutes in the ...". [line 28]
  exit 1
  $ try 's/activity            | minutes/activity | minutes of Test ride | minutes/; s/| 8       |/| 1 | 8 |/; s/| 12      |/| 1 | 12 |/; s/| 30      |/| 1 | 30 |/; s/| 6       |/| 1 | 6 |/; s/| 4       |/| 1 | 4 |/; s/the minutes of Fitting parts/the minutes of Test ride/'
    - "minutes of Test ride" can be read in more than one way. [line 28]
  exit 1
  $ try 's/"minutes are fitting parts"/"minutes are taken up by fitting parts, and it is worth asking whether it could be fewer than that"/'
    - This version cannot draw "30 of 60 minutes are taken up by fitting parts, and it is worth asking whether it could be fewer than that" in the centre of the ring: it is too long. [line 3]
  exit 2

The table:

  $ try 's/activities, in order:/activities:/'
    - The ticks are in order, and activity has none. Say so above the table, as in "activities, in order:". [line 19]
    - There is no tick of Fitting parts to emphasise. [line 32]
  exit 1
  $ try 's/| Test ride    /| Fitting parts/'
    - The rows are in order, and "Fitting parts" begins two of them. [line 7]
    - Fitting parts has 2 values of picture. Say which, as in "picture in the ...". [line 24]
    - Fitting parts has 2 values of minutes. Say which, as in "minutes in the ...". [line 25]
    - the subject has 2 values of minutes. Say which, as in "minutes in the ...". [line 28]
    - The message does not hold: Fitting parts is 36 of 60 minutes, which is not half. [line 4]
  exit 1
  $ try 's/| 6       | bicycle        |/| 6       |/'
    - This row has 2 values for 3 columns. [line 12]
    - The message does not hold: Fitting parts is 30 of 54 minutes, which is not half. [line 4]
  exit 1
  $ try 's/| 6       | bicycle        |/| 6       |         |/'
    - This row has no picture. [line 12]
  exit 1
  $ try 's/| minutes | picture        |/| minutes | minutes |/'
    - "minutes" heads two columns of the table. [line 8]
    - There is no "picture" here. There is: activity, minutes, minutes. [line 24]
    - "minutes of Fitting parts" can be read in more than one way. [line 28]
  exit 1

Pictures and style:

  $ try 's/| bicycle        |/| tandem         |/'
    - This version cannot draw a picture of "tandem". It can draw: speech bubbles, magnifier, spanner, bicycle, pencil. [line 22]
  exit 2
  $ try 's/picture        |/image |/'
    - There is no "picture" here. There is: activity, minutes, image. [line 24]
  exit 1
  $ try 's/friendly, hand-drawn/hand-drawn, hand-drawn/'
    - Two wishes of style are called "hand-drawn". [line 35]
  exit 1
  $ try 's/friendly, hand-drawn/bold/'
    - The style "bold" is not followed: this version does not know it. It knows: hand-drawn.
  exit 0

The ring and the notes:

  $ try 's/, clockwise from the top//'
    - Say how the ticks are placed. This version reads "in order, clockwise from the top". [line 19]
  exit 1
  $ try 's/for each minute of/for each hour of/'
    - There is no "hours" here. There is: activity, minutes, picture. [line 19]
    - There is no tick of Fitting parts to emphasise. [line 32]
  exit 1
  $ try 's/for each minute of/for each picture of/'
    - There is no "pictures" here. There is: activity, minutes, picture. [line 19]
    - There is no tick of Fitting parts to emphasise. [line 32]
  exit 1
  $ try '/beside its ticks/d'
    - This version cannot draw a note when nothing says what it is beside. [line 22]
  exit 2
  $ try 's/a note for each activity/a note for each picture/'
    - There is no note of Fitting parts to emphasise. [line 32]
  exit 1
  $ try '/a ring, like/,/colour shows/d'
    - There is no tick of Fitting parts to emphasise. [line 29]
    - "no note overlaps another" cannot be read as a rule by this version. [line 35]
  exit 2
  $ try 's/^    its picture/&\n&/'
    - This version cannot draw a note with two texts or two pictures. [line 22]
  exit 2
  $ try 's/^  a note for each activity/  a bar for each activity, top to bottom\n    length shows minutes\n\n&/'
    - This version cannot draw a bar in a drawing with a ring. [line 22]
  exit 2
  $ try 's/^  a ring, like/  a ring\n    a tick for each minute of each activity, in order, clockwise from the top\n\n&/'
    - This version cannot draw a second ring. [line 21]
  exit 2
  $ try 's/in the centre of the ring/in the centre of the ring, large/'
    - This version cannot draw a large text in the centre of the ring in a drawing with a ring. [line 28]
  exit 2
  $ try 's/^      says activity and.*/      says minutes and "min"/'
    - Nothing says which activity a note is for.
  exit 0

Emphasis and rules:

  $ try 's/ticks and note of Fitting parts/ticks and note of Lunch/'
    - There is no tick of Lunch to emphasise. [line 32]
    - There is no note of Lunch to emphasise. [line 32]
  exit 1
  $ try 's/the ticks and note of/the tick of/'
    - "the tick of Fitting parts, strong" cannot be read as emphasis by this version. [line 32]
  exit 2
  $ try 's/ticks and note of/ring of/'
    - There is no ring of Fitting parts to emphasise. [line 32]
  exit 1
  $ try 's/^    the ticks and note of.*/&\n    other ticks, quiet/'
  exit 0
  $ try 's/no note overlaps another/lines do not cross/'
    - "lines do not cross" speaks of what this drawing does not have. [line 38]
  exit 1
  $ try 's/no note overlaps another/no text overlaps another/'
  exit 0
  $ try 's/ticks: 60/ticks: 59/'
    - ticks: expected 59, and there is 60. [line 41]
  exit 1

A key when no note says which colour is which:

  $ sed '/a note for each/,/and "min"/d; s/ticks and note of/ticks of/; /must:/,/overlaps/d; /notes: 5/d' ../examples/repair-hour.vis > nokey.vis
  $ vis check nokey.vis | grep 'key\|Sound\|Nothing\|exp'
    - Nothing shows picture, a field of the subject "activities".
    - a key to the colours, for activity
  Sound. 2 expectations came out as written.
  $ vis draw nokey.vis "Where a repair hour goes" | sed -n 's/.*<text[^>]*>\(.*\)<\/text>.*/\1/p' | tail -5
  Talking it through
  Finding the fault
  Fitting parts
  Test ride
  Paperwork

Notes with little room beside their ticks are moved apart, and with none it is said:

  $ cat > many.vis <<'END'
  > visualization Many
  >   subject:
  >     things, in order:
  >       | thing  | parts |
  >       | first thing in a long name  | 57 |
  >       | second thing in a long name | 1 |
  >       | third thing in a long name  | 1 |
  >       | fourth thing in a long name | 1 |
  >   a ring
  >     a tick for each part of each thing, in order, clockwise from the top
  >       colour shows thing
  >   a note for each thing
  >     beside its ticks, outside the ring
  >     a text
  >       says thing
  >   must:
  >     no note overlaps another
  > END
  $ vis check many.vis | grep 'Sound\|cannot\|overlap'
  Sound.

  $ mkdir most; awk 'BEGIN { print "visualization Most\n  subject:\n    things, in order:\n      | thing | parts |"; for (i = 1; i <= 60; i++) print "      | thing number " i " | 1 |" }' > most/most.vis
  $ sed -n '/^  a ring/,$p' many.vis | sed '/colour shows/d' >> most/most.vis
  $ vis check most/most.vis | grep 'Sound\|cannot\|overlap'
    - This version cannot draw it so that no note overlaps another: the note of thing number 1 overlaps that of thing number 2. [line 72]
  Not drawn: some of it cannot be drawn by this version.
