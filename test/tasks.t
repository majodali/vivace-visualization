What a reader can do. "task" puts one in place of those of an example, and shows
what is said of it.

  $ cp ../examples/* . ; chmod u+w *
  $ said() { grep 'reader\|^Not\|^Sound' | sed 's/^ *- //' | sed 's/ This version checks.*//'; }
  $ task() { rm -rf w; mkdir w; cp *.vis *.data w/; sed -i "/^    compare the measure between/d; s/^    follow the measure of one.*/    $1/" w/repairs-by-quarter.vis; vis check w/repairs-by-quarter.vis | said; }

Served by the lines, so that nothing is said but the verdicts, here of the
template and of its use:

  $ task "follow the measure of one series over time"
  Sound.
  Sound. 5 expectations came out as written.
  $ task "compare the measure between series"
  Sound.
  Sound. 5 expectations came out as written.
  $ task "compare the measure between times in one series"
  Sound.
  Sound. 5 expectations came out as written.

Served poorly:

  $ task "read the measure of each series at any time"
  Sound.
  A reader can read the measure of each series at any time, and not easily: repairs is only read off a scale. [line 12]
  Sound. 5 expectations came out as written.

Not served:

  $ task "compare the share of the measure between series"
  Sound.
  A reader cannot compare the share of the measure between series: nothing shows repairs as part of a whole, which this version finds only in a ring of ticks. [line 12]
  Not sound.
  $ task "follow the measure of one time over series"
  Sound.
  A reader cannot follow the measure of one time over series: no line for each quarter goes through points with kind across and repairs up. [line 12]
  Not sound.

Not to be had, and in other words:

  $ task "follow the series of one measure over time"
  Sound.
  A reader cannot follow the series of one measure over time: it takes a number, and kind is one of road, city, cargo. [line 12]
  Not sound.
  $ task "follow the measure of one series over year"
  Not sound.
  A reader cannot follow the measure of one series over year: there is no "year" here. There is: time, measure, series, kind, quarter, repairs. [line 12]
  Not sound.
  $ task "enjoy it"
  Sound.
  What a reader can do is not checked here: "enjoy it".
  Sound. 5 expectations came out as written.

In a view that can be reached, and with no way to reach it:

  $ vis check shop-overview.vis | said
  Sound. 4 expectations came out as written.
  Sound.
  $ sed '/when a point is pressed/d' shop-overview.vis > gone.vis; rm shop-overview.vis; vis check gone.vis | said
  A reader can read repairs of each kind in any quarter, and not easily: repairs is only read off a scale. [line 6]
  Not sound.
  Sound.
  $ rm gone.vis; cp ../examples/shop-overview.vis .; chmod u+w *

One quarter at a time:

  $ detail() { rm -rf w; mkdir w; cp *.vis w/; sed -i "s/reader can: compare repairs between kinds in the quarter/reader can: $1/" w/shop-overview.vis; vis check w/shop-overview.vis | said; }
  $ detail "follow repairs of one kind over quarter"
  Sound. 4 expectations came out as written.
  A reader can follow repairs of one kind over quarter, and not easily: no line goes through it, so one quarter is seen at a time. [line 40]
  Sound.
  $ detail "read repairs of each kind"
  Sound. 4 expectations came out as written.
  A reader can read repairs of each kind, and not easily: it is written for one quarter at a time. [line 40]
  Sound.
  $ detail "read repairs of each kind in the quarter"
  Sound. 4 expectations came out as written.
  Sound.

Shares, which a ring shows:

  $ ring() { rm -rf w; mkdir w; sed "s/^  message:/  reader can: $1\n  message:/" repair-hour.vis > w/r.vis; vis check w/r.vis | said; }
  $ ring "compare the share of minutes between activities"
  Sound. 3 expectations came out as written.
  $ ring "read minutes of each activity"
  Sound. 3 expectations came out as written.

Diagrams:

  $ arrows() { rm -rf w; mkdir w; cp *.data *.system w/; sed "s/^    tell who acts in each step/    $1/; s/^  reader can: tell which.*/  reader can: $1/" shop-activity.vis > w/a.vis; vis check w/a.vis | said; }
  $ arrows "tell who acts in each step"
  Sound. 3 expectations came out as written.
  A reader cannot tell who acts in each step: nothing shows it. [line 45]
  Not sound.
  $ arrows "follow the steps in order"
  Sound. 3 expectations came out as written.
  A reader cannot follow the steps in order: nothing shows the order of the steps. [line 45]
  Not sound.
  $ arrows "tell the answer in each step"
  A reader cannot tell the answer in each step: nothing shows it. [line 8]
  Not sound.
  A reader cannot tell the answer in each step: nothing shows it. [line 45]
  Not sound.
  $ arrows "tell the colour in each step"
  A reader cannot tell the colour in each step: a step has no "colour". It has: who acts, who is addressed, verb, words, order of the steps, answer. [line 8]
  Not sound.
  A reader cannot tell the colour in each step: a step has no "colour". It has: who acts, who is addressed, verb, words, order of the steps, answer. [line 45]
  Not sound.
  $ arrows "tell which participants have a step between them"
  A reader can tell which participants have a step between them, and not easily: it is to be gathered from the arrows, one by one. [line 8]
  Sound. 3 expectations came out as written.
  Sound. 2 expectations came out as written.

Forms:

  $ form() { rm -rf w; mkdir w; cp *.data w/; sed "$1" book-a-repair.vis > w/b.vis; vis check w/b.vis | said; }
  $ form 's/choose a bicycle of the customer/choose a job/'
  A reader cannot choose a job: no control offers it. [line 6]
  Not sound.
  $ form 's/tell how the booking ended/tell how the sale ended/'
  A reader cannot tell how the sale ended: no view state is "an ending of the sale". [line 8]
  Not sound.
  $ form 's/tell how the booking ended/feel at ease/'
  What a reader can do is not checked here: "feel at ease".
  Sound. 6 expectations came out as written.
  $ form 's/booked: "Booked.*/booked: "Done"/; s/workshop: "This.*/workshop: "Done"/; /says "Booked\|says "This/d'
  A reader cannot tell how the booking ended: the text says the same for "booked" and "already in the workshop". [line 8]
  Not sound.
