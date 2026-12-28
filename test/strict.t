Nothing is passed over: what is not read or not drawn is said. Each change puts
one such thing in a copy of the examples.

  $ try() { rm -rf w; mkdir w; cp ../examples/binary-search.vis ../examples/steps-to-strip.vis ../examples/repairs-by-quarter.vis ../examples/shop-overview.vis w/; chmod u+w w/*; sed -i "$2" w/$1; cmp -s w/$1 ../examples/$1 && echo "NOTHING CHANGED"; vis check w/$1 > out; code=$?; grep '  - ' out | grep 'cannot\|There is no\|Two \|twice\|Nothing\|not a number' | sort -u; echo "exit $code"; }

A line beneath one that takes nothing beneath it:

  $ try repairs-by-quarter.vis 's/^      across shows when/&\n        nonsense/'
    - "nonsense" cannot be read beneath "across shows when" by this version. [line 18]
  exit 2
  $ try repairs-by-quarter.vis 's/^      says series/&\n        nonsense/'
    - "nonsense" cannot be read beneath "says series" by this version. [line 22]
  exit 2
  $ try repairs-by-quarter.vis 's/^    when: an ordered field of the records/&\n      nonsense/'
    - "nonsense" cannot be read beneath "when: an ordered field of the records" by this version. [line 8]
  exit 2
  $ try repairs-by-quarter.vis 's/^    when: quarter/&\n      nonsense/'
    - "nonsense" cannot be read beneath "when: quarter" by this version. [line 27]
  exit 2
  $ try repairs-by-quarter.vis 's/^    other lines, quiet/&\n      nonsense/'
    - "nonsense" cannot be read beneath "other lines, quiet" by this version. [line 36]
  exit 2
  $ try repairs-by-quarter.vis 's/^    colour: none.*/&\n      nonsense/'
    - "nonsense" cannot be read beneath "colour: none, the lines are labelled" by this version. [line 39]
  exit 2
  $ try repairs-by-quarter.vis 's/^      | road .*/&\n        nonsense/'
    - "nonsense" cannot be read beneath "| road           | 40 | 62 | 58 | 35 |" by this version. [line 44]
  exit 2
  $ try repairs-by-quarter.vis 's/^    points: 12/&\n      points: 99/'
    - "points: 99" cannot be read beneath "points: 12" by this version. [line 50]
  exit 2
  $ try repairs-by-quarter.vis 's/^      because: in Q2.*/&\n        nonsense/'
    - "nonsense" cannot be read beneath "because: in Q2 cargo is 25 and city is 34" by this version. [line 57]
  exit 2
  $ try shop-overview.vis 's/^    chosen quarter: a quarter.*/&\n      nonsense/'
    - "nonsense" cannot be read beneath "chosen quarter: a quarter, at first Q4" by this version. [line 12]
  exit 2
  $ try shop-overview.vis 's/^    when a point is pressed.*/&\n      nonsense/'
    - "nonsense" cannot be read beneath "when a point is pressed: chosen quarter becomes the point's quarter" by this version. [line 22]
  exit 2
  $ try shop-overview.vis 's/^    colour shows kind, the same.*/&\n      nonsense/'
    - "nonsense" cannot be read beneath "colour shows kind, the same in course and detail" by this version. [line 25]
  exit 2
  $ try shop-overview.vis 's/^      course is unchanged.*/&\n        nonsense/'
    - "nonsense" cannot be read beneath "course is unchanged but for the upright line" by this version. [line 33]
  exit 2
  $ try steps-to-strip.vis 's/^    each panel has the same.*/&\n      nonsense/'
    - "nonsense" cannot be read beneath "each panel has the same size and layout" by this version. [line 21]
  exit 2
  $ try steps-to-strip.vis 's/^      because: every step.*/&\n        nonsense/'
    - "nonsense" cannot be read beneath "because: every step is already in view" by this version. [line 18]
  exit 2

A part of a description where it would have no effect:

  $ try repairs-by-quarter.vis 's/^  about: One line.*/&\n  expect:\n    lines: 99/'
    - "expect:" cannot be read in a template by this version. [line 5]
  exit 2
  $ try repairs-by-quarter.vis 's/^  about: One line.*/&\n  guides:\n    up: none/'
    - "guides:" cannot be read in a template by this version. [line 5]
  exit 2
  $ try steps-to-strip.vis 's/^  about: Every.*/&\n  expect:\n    panels: 99/'
    - "expect:" cannot be read in a transformation by this version. [line 6]
  exit 2
  $ try steps-to-strip.vis 's/^  by: Steps to strip/&\n  a text at the top\n    says "Mine"/'
    - "a text at the top" cannot be read in a visualization made from another by this version. [line 29]
  exit 2
  $ try steps-to-strip.vis 's/^  by: Steps to strip/&\n  view state:\n    found: yes or no, at first no/'
    - "view state:" cannot be read in a visualization made from another by this version. [line 29]
  exit 2
  $ try shop-overview.vis 's/^  shared:/  emphasis:\n    the line of cargo, strong\n&/'
    - "emphasis:" cannot be read in a visualization of parts side by side by this version. [line 23]
  exit 2

A step that names no view state, a value of its own that nothing says, and one
given twice:

  $ try binary-search.vis 's/^      in play: 6 to 7/      in pley: 6 to 7/'
    - There is no view state "in pley", and a value of the step's own is in quotes. [line 43]
  exit 1
  $ try binary-search.vis 's/^      looked at: 5/&\n      hint: "Halfway."/'
    - Nothing says the step's hint.
  exit 0
  $ try binary-search.vis 's/^      looked at: 5/&\n      looked at: 8/'
    - The step "First look" gives "looked at" twice. [line 34]
  exit 1

Two things of one name:

  $ try repairs-by-quarter.vis 's/^    series: a field of the records/&\n&/'
    - Two parameters are called "series". [line 10]
  exit 1
  $ try binary-search.vis 's/^    found: yes or no, at first no/&\n    found: yes or no, at first yes/'
    - Two view states are called "found". [line 15]
  exit 1
  $ try shop-overview.vis 's/^    course: Repairs by quarter/&\n&/'
    - Two parts are called "course". [line 15]
  exit 1

A number not written as a person writes it, and a guide there would not be:

  $ try repairs-by-quarter.vis 's/| 62 |/| 0x3E |/'
    - "0x3E", for road and Q2, is not a number. [line 41]
  exit 1
  $ try repairs-by-quarter.vis 's/^    colour: none.*/&\n    length: none/'
    - Nothing here shows anything by length, so there is no guide to leave out.
  exit 0

What can be read and cannot be drawn:

  $ try repairs-by-quarter.vis 's/^  intent: see how.*/&\n  a text above the row\n    says "Lost"/'
    - This version cannot draw a text above the row in a chart. [line 31]
  exit 2
  $ try repairs-by-quarter.vis 's/^  intent: see how.*/&\n  an upright line/'
    - This version cannot draw an upright line when nothing says what its place across shows. [line 31]
  exit 2
  $ try repairs-by-quarter.vis '/^      across shows when/d'
    - This version cannot draw a point when nothing says what its place across shows. [line 16]
  exit 2
  $ try repairs-by-quarter.vis 's/^  intent: see how.*/&\n  a bar for each kind, top to bottom\n    length shows the sum of repairs/'
    - This version cannot draw bars and lines in one chart. [line 31]
  exit 2
  $ try repairs-by-quarter.vis 's/the line of cargo, strong/the point of cargo, strong/'
    - This version cannot draw emphasis on a point, only on a line, ticks or a note. [line 34]
  exit 2
  $ try shop-overview.vis 's/^    an upright line/    a text below the row\n      says "Lost"\n&/'
    - This version cannot draw a text below the row in a chart. [line 19]
  exit 2
  $ vis draw w/shop-overview.vis "Shop overview" > drawn.svg 2> /dev/null
  [2]

A chart beside a row of cells, which was once drawn as an empty box; the steps
of a part; and steps and panels of a chart:

  $ cat > mixed.vis <<'END'
  > visualization Cells
  >   subject:
  >     numbers: 2, 5
  >   a row of cells, one for each number, in order
  >     a text inside
  >       says the number
  > 
  > visualization Bars
  >   subject:
  >     counts: repairs for each kind and quarter
  >       | kind \ quarter | Q1 | Q2 |
  >       | road           | 40 | 62 |
  >   view state:
  >     now: a quarter, at first Q1
  >   a bar for each kind, top to bottom
  >     length shows repairs in the now
  >   steps:
  >     One
  >     Two
  >       now: Q2
  >   viewer can: go to the next step
  > 
  > visualization Still
  >   subject: that of Bars
  >   a bar for each kind, top to bottom
  >     length shows the sum of repairs
  >     a text beside it
  >       says kind
  > 
  > visualization Both
  >   subject: that of Cells
  >   side by side:
  >     one: Cells
  >     two: Still
  > 
  > visualization Stuck
  >   subject: that of Bars
  >   side by side:
  >     one: Bars
  >     two: Still
  > 
  > visualization Panels
  >   from: Bars
  >   by: Steps to strip
  > END
  $ cp ../examples/steps-to-strip.vis .
  $ vis check mixed.vis | grep '^[A-Z][a-z]* (\|cannot\|^Sound\|^Not '
  Cells (a visualization)
  Sound.
  Bars (a visualization in 2 steps, checked in 2 views)
  Problems (1)
    - This version cannot draw buttons, except beneath a row of cells. [line 21]
  Not drawn: some of it cannot be drawn by this version.
  Still (a visualization)
  Remarks (1)
  Sound.
  Both (a visualization of 2 parts)
  Problems (1)
    - This version cannot draw a bar in a drawing with a row of cells. [line 25]
  Not drawn: some of it cannot be drawn by this version.
  Stuck (a visualization of 2 parts)
  Problems (1)
    - "Bars" has steps. This version cannot draw the steps of a part, only its first. [line 39]
  Not drawn: some of it cannot be drawn by this version.
  Panels (a visualization in 2 panels)
  Problems (1)
    - This version cannot draw panels, except of a row of cells. [line 43]
  Not drawn: some of it cannot be drawn by this version.

Words given to a mark that says nothing itself:

  $ try repairs-by-quarter.vis 's/^    colour shows series/&\n    says "Lost"/'
  exit 1
  $ grep 'itself' out
    - A line says nothing itself. Its words go in a text beneath it. [line 20]
    - A line says nothing itself. Its words go in a text beneath it. [line 20]
