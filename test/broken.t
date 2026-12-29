Each change breaks one thing. "try" makes it in a copy of the two examples.

  $ try() { rm -rf w; mkdir w; cp ../examples/repairs-by-quarter.vis ../examples/shop-overview.vis w/; chmod u+w w/*; sed -i "$2" w/$1; cmp -s w/$1 ../examples/$1 && echo "NOTHING CHANGED"; vis check w/$1 | sed -n '/^Problems/,/^$/p; /^Remarks/,/^$/p' | grep -v 'only where it is used' | grep '  - ' | sort -u; }

A message that is not true, one already true before, and one of another form:

  $ try repairs-by-quarter.vis 's/^  message: in Q3, cargo/  message: in Q2, cargo/'
    - The message does not hold: in Q2 cargo is 25 and city is 34. [line 31]
    - What is expected and refused was not tried, as there are problems.
  $ try repairs-by-quarter.vis 's/^  message: in Q3, cargo/  message: in Q4, cargo/'
    - The message does not hold: cargo was above city already in Q3. [line 31]
    - What is expected and refused was not tried, as there are problems.
  $ try repairs-by-quarter.vis 's/^  message: .*/  message: cargo is doing well/'
    - The message "cargo is doing well" is not checked. This version checks: "in WHEN, A passes B", "A is half of the F", "A is 38% of the F", "A has the most F", "A has more F than B", "A rises in every WHEN", "A rises from 12 to 41 F", "A rises from 15% to 38% of the F".
    - The message is not of a form this version can check. [line 50]

A property given what it cannot show:

  $ try repairs-by-quarter.vis 's/^    measure: repairs/    measure: kind/'
    - What is expected and refused was not tried, as there are problems.
    - measure is a number, and kind is one of road, city, cargo. [line 27]
    - up shows a number, and kind is one of road, city, cargo. [line 18]
  $ try repairs-by-quarter.vis 's/^    time: quarter/    time: kind/'
    - "in order of" needs something in order, and kind is one of road, city, cargo. [line 16]
    - What is expected and refused was not tried, as there are problems.
    - across shows words that have an order, and kind is one of road, city, cargo. [line 17]
    - time is a field with an order, and kind is one of road, city, cargo. [line 26]
  $ try repairs-by-quarter.vis 's/^    series: kind/    series: color/'
    - What is expected and refused was not tried, as there are problems.
    - series is a field, and the subject has no field "color". [line 28]
  $ try repairs-by-quarter.vis '/^    series: kind/d'
    - "Change over time" needs "series". [line 24]
    - What is expected and refused was not tried, as there are problems.

Something to be refused that is not wrong, and a refusal for another reason:

  $ try repairs-by-quarter.vis 's/^    message: in Q2, cargo/    message: in Q3, cargo/'
    - "message: in Q3, cargo passes city" was to be refused, and nothing is wrong with it. [line 55]
  $ try repairs-by-quarter.vis 's/because: in Q2 cargo is 25.*/because: cargo is falling/'
    - "message: in Q2, cargo passes city" is refused, and for another reason than the one given: in Q2 cargo is 25 and city is 34. [line 55]

Emphasis on what is not there:

  $ try repairs-by-quarter.vis 's/the line of cargo/the line of tandem/'
    - There is no line of tandem to emphasise. [line 34]
    - What is expected and refused was not tried, as there are problems.

The table:

  $ try repairs-by-quarter.vis 's/| 12 | 25 |/| 12 | many |/'
    - "many", for cargo and Q2, is not a number. [line 41]
    - The message does not hold: repairs is not given for both in Q2. [line 31]
    - What is expected and refused was not tried, as there are problems.
  $ try repairs-by-quarter.vis 's/ | 41 |/ |/'
    - The message does not hold: repairs is not given for both in Q3. [line 31]
    - The row cargo has 3 values for 4 columns. [line 41]
    - There is no line of cargo to emphasise. [line 34]
    - What is expected and refused was not tried, as there are problems.

What is left unsaid: no label, so what the template says a reader can do is
not so. Without that said, a remark; and then no colour either.

  $ try repairs-by-quarter.vis '/a text at the last point/,/says series/d'
    - A reader cannot compare the measure between series at one time: nothing says which kind a line is for. [line 13]
    - A reader cannot follow the measure of one series over time: nothing says which kind a line is for. [line 12]
    - What is expected and refused was not tried, as there are problems.
  $ try repairs-by-quarter.vis '/^  reader can:/,/at one time/d; /a text at the last point/,/says series/d'
    - Colour shows kind, and nothing says which colour is which.
  $ try repairs-by-quarter.vis '/^  reader can:/,/at one time/d; /a text at the last point/,/says series/d; /colour shows series/d'
    - Nothing here shows anything by colour, so there is no guide to leave out.
    - Nothing says which kind a line is for.

A value that is not one value:

  $ try shop-overview.vis 's/says kind and repairs in the quarter/says kind and repairs/'
    - What is expected and refused was not tried, as there are problems.
    - cargo has 4 values of repairs. Say which, as in "repairs in the ...". [line 48]
    - city has 4 values of repairs. Say which, as in "repairs in the ...". [line 48]
    - road has 4 values of repairs. Say which, as in "repairs in the ...". [line 48]

The parts of a combination:

  $ try shop-overview.vis 's/^    course: Repairs by quarter/    course: Repairs by month/'
    - No visualization is called "Repairs by month" here or in the files beside this one. [line 14]
    - What is expected and refused was not tried, as there are problems.
  $ try shop-overview.vis 's/^  added to course:/  added to curse:/'
    - There is no part "curse" to add to. [line 18]
    - What is expected and refused was not tried, as there are problems.
  $ try shop-overview.vis 's/^      quarter: chosen quarter/      quarter: Q7/'
    - What is expected and refused was not tried, as there are problems.
    - quarter is a quarter, and "Q7" is not one. [line 16]
  $ try shop-overview.vis '/^      quarter: chosen quarter/d'
    - "Counts in a quarter" needs "quarter". [line 15]
    - What is expected and refused was not tried, as there are problems.
  $ try shop-overview.vis "s/becomes the point's quarter/becomes the point's kind/"
    - What is expected and refused was not tried, as there are problems.
    - across shows words that have an order, and kind is one of road, city, cargo. [line 20]
    - chosen quarter is a quarter, and this would make it a kind. [line 21]
    - quarter is a quarter, and "chosen quarter" is not one. [line 16]
  $ try shop-overview.vis 's/at first Q4/at first Q5/'
    - There is no "chosen quarter" here. There is: kind, quarter, repairs. [line 20]
    - There is no view state "chosen quarter". [line 21]
    - What is expected and refused was not tried, as there are problems.
    - chosen quarter cannot be Q5 at first: quarter is one of Q1, Q2, Q3, Q4. [line 11]
    - quarter is a quarter, and "chosen quarter" is not one. [line 16]
  $ try shop-overview.vis 's/^    detail: Counts in a quarter/    detail: Shop overview/'
    - "Shop overview" would contain itself. [line 15]
    - What is expected and refused was not tried, as there are problems.

An expectation that does not come out:

  $ try shop-overview.vis 's/road 58, cargo 36, city 33/cargo 36, road 58, city 33/'
    - detail's bars: expected cargo 36, road 58, city 33, and there is road 58, cargo 36, city 33. [line 31]
  $ try shop-overview.vis 's/Q4: 107 repairs/Q4: 100 repairs/'
    - detail's title: expected "Q4: 100 repairs", and there is "Q4: 107 repairs". [line 28]

When an included description changes, the one that includes it says what broke:

  $ rm -rf w; mkdir w; cp ../examples/repairs-by-quarter.vis ../examples/shop-overview.vis w/; chmod u+w w/*
  $ sed -i 's/| 36 |/| 60 |/' w/repairs-by-quarter.vis
  $ vis check w/shop-overview.vis | sed -n '/^Problems/,/^$/p'
  Problems (2)
    - detail's title: expected "Q3: 127 repairs", and there is "Q3: 151 repairs". [line 30]
    - detail's bars: expected road 58, cargo 36, city 33, and there is cargo 60, road 58, city 33. [line 31]
  
