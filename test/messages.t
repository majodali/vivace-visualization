What a message claims. "claim" puts one in place of that of an example.

  $ said() { grep 'essage\|^Not\|^Sound' | sed 's/^ *- //' | sed 's/ This version checks.*//'; }
  $ claim() { sed "/^  refused:/,\$d; /the message holds/d; s/^  message: in Q3.*/  message: $1/" ../examples/repairs-by-quarter.vis > q.vis; vis check q.vis | said | tail -n +2; rm q.vis; }

Most and least. With several numbers for one thing, a time is needed:

  $ claim "in Q4, cargo has the most repairs"
  Sound. 2 expectations came out as written.
  $ claim "in Q3, cargo has the most repairs"
  The message does not hold: cargo has 36 in Q3 and road has 58. [line 31]
  Not sound.
  $ claim "cargo has the most repairs"
  The message does not hold: cargo has 4 values of repairs. Say which, as in "in Q1, ...". [line 31]
  Not sound.
  $ claim "in Q1, cargo has the fewest repairs"
  Sound. 2 expectations came out as written.

More and fewer:

  $ claim "in Q4, cargo has more repairs than road"
  Sound. 2 expectations came out as written.
  $ claim "in Q3, cargo has more repairs than road"
  The message does not hold: cargo has 36 in Q3 and road has 58. [line 31]
  Not sound.
  $ claim "in Q3, cargo has more repairs than Q4"
  The message does not hold: cargo is a kind, and Q4 a quarter. [line 31]
  Not sound.

Rise and fall: every time against the one before, or the first and the last.
Which of them "cargo rises" means is not said:

  $ claim "cargo rises in every quarter"
  Sound. 2 expectations came out as written.
  $ claim "road rises in every quarter"
  The message does not hold: road is 62 in Q2 and 58 in Q3. [line 31]
  Not sound.
  $ claim "cargo rises in every month"
  The message does not hold: "month" is nothing to rise or fall along. There is: quarter. [line 31]
  Not sound.
  $ claim "cargo rises from 12 to 41 repairs"
  Sound. 2 expectations came out as written.
  $ claim "cargo rises from 12 to 40 repairs"
  The message does not hold: cargo is 12 in Q1 and 41 in Q4. [line 31]
  Not sound.
  $ claim "road rises from 40 to 35 repairs"
  The message does not hold: from 40 to 35 is no rise. [line 31]
  Not sound.
  $ claim "cargo rises"
  The message "cargo rises" is not checked.
  Sound. 2 expectations came out as written.

Percentages, true to the digits written:

  $ claim "in Q4, cargo is 38% of the repairs"
  Sound. 2 expectations came out as written.
  $ claim "in Q4, cargo is 39% of the repairs"
  The message does not hold: cargo is 41 of 107 repairs in Q4, which is 38.3% and not 39%. [line 31]
  Not sound.
  $ claim "in Q4, cargo is 38.3% of the repairs"
  Sound. 2 expectations came out as written.
  $ claim "in Q4, cargo is 38.0% of the repairs"
  The message does not hold: cargo is 41 of 107 repairs in Q4, which is 38.32% and not 38.0%. [line 31]
  Not sound.
  $ claim "cargo rises from 15% to 38% of the repairs"
  Sound. 2 expectations came out as written.
  $ claim "cargo rises from 14% to 38% of the repairs"
  The message does not hold: cargo is 12 of 82 repairs in Q1, which is 14.6% and not 14%. [line 31]
  Not sound.

A name that is not there is a problem, and other words are not checked:

  $ claim "in Q3, carga passes city"
  The message does not hold: there is no "carga" in the subject. [line 31]
  Not sound.
  $ claim "in Q4, cargo has the most jobs"
  The message does not hold: the subject has no number "jobs". It has: repairs. [line 31]
  Not sound.
  $ claim "cargo is half of the battle"
  The message "cargo is half of the battle" is not checked.
  Sound. 2 expectations came out as written.

A tie is neither the most nor more, and a number not given is not guessed at:

  $ claim2() { sed "/^  refused:/,\$d; /the message holds/d; s/^  message: in Q3.*/  message: $1/; $2" ../examples/repairs-by-quarter.vis > q.vis; vis check q.vis | said | tail -n +2; rm q.vis; }
  $ claim2 "in Q4, cargo has the most repairs" 's/| 31 |/| 41 |/'
  The message does not hold: cargo and city both have 41 in Q4. [line 31]
  Not sound.
  $ claim2 "in Q4, cargo has the most repairs" 's/| 31 |/|    |/'
  The message does not hold: repairs is not given for city in Q4. [line 31]
  Not sound.

What the message is about should stand out, where that can be drawn:

  $ claim "in Q4, city has the fewest repairs"
  The message is about city, and cargo stands out more.
  Sound. 2 expectations came out as written.
  $ claim2 "in Q4, cargo has the most repairs" '/^  emphasis:/,/other lines/d'
  The message is about cargo, which stands out no more than the rest.
  Sound. 2 expectations came out as written.
  $ claim2 "in Q4, cargo has more repairs than road" 's/other lines, quiet/the line of road, strong/'
  Sound. 2 expectations came out as written.
  $ claim2 "in Q4, cargo has more repairs than city" 's/the line of cargo, strong/the line of city, strong/'
  The message is about cargo, and city stands out more.
  Sound. 2 expectations came out as written.
