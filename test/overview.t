The first example: a template, a chart made with it, and an overview that
combines the chart with a second one.

  $ vis check ../examples/repairs-by-quarter.vis
  Change over time (a template)
  
  Remarks (1)
    - Checked in full only where it is used.
  
  Sound.
  
  Repairs by quarter (a visualization)
  
  Chosen by the tool (4)
    - an axis along the bottom, for quarter
    - an axis up the side, for repairs, from 0 to 80
    - colours: road blue, city green, cargo orange
    - strong is a thicker line and a bold label, quiet a thinner line
  
  Sound. 5 expectations came out as written.
  $ vis check ../examples/shop-overview.vis
  Shop overview (a visualization of 2 parts, checked in 4 views)
  
  Chosen by the tool (5)
    - course: an axis along the bottom, for quarter
    - course: an axis up the side, for repairs, from 0 to 80
    - detail: no scale for length: the labels say repairs
    - detail: no key to the colours: the labels say kind
    - colours: road blue, city green, cargo orange
  
  Sound. 4 expectations came out as written.
  
  Counts in a quarter (a visualization, checked in 4 views)
  
  Chosen by the tool (3)
    - no scale for length: the labels say repairs
    - no key to the colours: the labels say kind
    - colours: road blue, city green, cargo orange
  
  Sound.

Drawn at first, and after a press. The words of each drawing:

  $ words() { grep -o '>[^<>]*</text>' | sed 's/^>//; s/<.*//' | tr '\n' '|'; echo; }
  $ vis draw ../examples/shop-overview.vis "Shop overview" -o first.svg
  $ words < first.svg
  0|20|40|60|80|repairs|Q1|Q2|Q3|Q4|cargo|road|city|Q4: 107 repairs|cargo 41|road 35|city 31|
  $ vis draw ../examples/shop-overview.vis "Shop overview" --after "a point in Q3 is pressed" -o q3.svg
  $ words < q3.svg
  0|20|40|60|80|repairs|Q1|Q2|Q3|Q4|cargo|road|city|Q3: 127 repairs|road 58|cargo 36|city 33|

The scales do not change with the view; only the upright line and the detail do.

  $ grep -c circle first.svg
  12
  $ course() { grep -E 'polyline|circle' $1; }
  $ course first.svg > a; course q3.svg > b; cmp a b && echo same course
  same course
  $ upright() { grep '<line' $1 | grep 'stroke-width="1.5"'; }
  $ upright first.svg; upright q3.svg
  <line x1="380.0" y1="70.0" x2="380.0" y2="340.0" stroke="#333" stroke-width="1.5"/>
  <line x1="273.3" y1="70.0" x2="273.3" y2="340.0" stroke="#333" stroke-width="1.5"/>

What cannot be drawn says why.

  $ vis draw ../examples/shop-overview.vis "Shop overview" --after "a point in Q9 is pressed"
  There is no point in Q9 to press.
  [1]
  $ vis draw ../examples/shop-overview.vis "Shop overview" --after "a bar in Q3 is pressed"
  There is no bar in Q3 to press.
  [1]
  $ vis draw ../examples/shop-overview.vis "Counts in a quarter"
  "Counts in a quarter" needs its parameters filled, so it is drawn only as part of another.
  [1]
  $ vis draw ../examples/shop-overview.vis "Nothing"
  There is no visualization "Nothing" in ../examples/shop-overview.vis or beside it.
  [2]

A line this version cannot read is not called unsound.

  $ sed 's/^  style:/  sound:/' ../examples/repair-hour.vis > unread.vis
  $ vis check unread.vis | tail -1
  Not checked in full: some of it cannot be read by this version.
