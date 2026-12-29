The second example: an explanation in steps, and a transformation that makes
it a strip for print.

  $ vis check ../examples/binary-search.vis
  How binary search works (a visualization in 6 steps, checked in 6 views)
  
  Remarks (1)
    - The message "23 is found in 3 looks among 10 numbers" is not checked. This version checks: "in WHEN, A passes B", "A is half of the F", "A is 38% of the F", "A has the most F", "A has more F than B", "A rises in every WHEN", "A rises from 12 to 41 F", "A rises from 15% to 38% of the F".
  
  Chosen by the tool (3)
    - a key beneath, for in play, looked at, found
    - faint is a paler cell, heavy is a thicker outline, filled is a coloured cell
    - a button beneath for each of: go to the next step, go back, play all
  
  Sound. 3 expectations came out as written.
  $ vis check ../examples/steps-to-strip.vis
  Steps to strip (a transformation)
  
  Remarks (1)
    - Checked in full only where it is used.
  
  Sound. 1 expectation came out as written.
  
  Binary search, printed (a visualization in 6 panels)
  
  Remarks (1)
    - The message "23 is found in 3 looks among 10 numbers" is not checked. This version checks: "in WHEN, A passes B", "A is half of the F", "A is 38% of the F", "A has the most F", "A has more F than B", "A rises in every WHEN", "A rises from 12 to 41 F", "A rises from 15% to 38% of the F".
  
  Chosen by the tool (3)
    - a key beneath, for in play, looked at, found
    - faint is a paler cell, heavy is a thicker outline, filled is a coloured cell
    - panels in rows of 3, each the same size
  
  Sound. 5 expectations came out as written.

Drawn at a step, and as a strip. The words of each drawing:

  $ words() { grep -o '>[^<>]*</text>' | sed 's/^>//; s/<.*//' | tr '\n' '|'; echo; }
  $ vis draw ../examples/binary-search.vis "How binary search works" -o start.svg
  $ words < start.svg
  Looking for 23|2|5|8|12|16|23|38|56|72|91|The numbers are in order. 23 could be anywhere.|faint: not in play|heavy: looked at|filled: looked at, when found is yes|Next ▶|◀ Back|▶ Play all|
  $ vis draw ../examples/binary-search.vis "How binary search works" --step "Drop the right" -o drop.svg
  $ words < drop.svg
  Looking for 23|2|5|8|12|16|23|38|56|72|91|So 23 is not here, nor anywhere to the right.|faint: not in play|heavy: looked at|filled: looked at, when found is yes|Next ▶|◀ Back|▶ Play all|
  $ grep -c 'opacity="0.3"' start.svg drop.svg
  start.svg:1
  drop.svg:17
  $ vis draw ../examples/steps-to-strip.vis "Binary search, printed" -o strip.svg
  $ words < strip.svg
  1 Start|Looking for 23|2|5|8|12|16|23|38|56|72|91|The numbers are in order. 23 could be anywhere.|2 First look|Looking for 23|2|5|8|12|16|23|38|56|72|91|Look near the middle: 16. Too small.|3 Drop the left|Looking for 23|2|5|8|12|16|23|38|56|72|91|So 23 is not here, nor anywhere to the left.|4 Second look|Looking for 23|2|5|8|12|16|23|38|56|72|91|The middle of what is left: 56. Too big.|5 Drop the right|Looking for 23|2|5|8|12|16|23|38|56|72|91|So 23 is not here, nor anywhere to the right.|6 Third look|Looking for 23|2|5|8|12|16|23|38|56|72|91|23. Found in three looks.|faint: not in play|heavy: looked at|filled: looked at, when found is yes|
  $ vis draw ../examples/binary-search.vis "How binary search works" --step "Last look"
  "How binary search works" has no step "Last look".
  [1]

Each change breaks one thing, in a copy of the examples.

  $ try() { rm -rf w; mkdir w; cp ../examples/binary-search.vis ../examples/steps-to-strip.vis ../examples/repairs-by-quarter.vis w/; chmod u+w w/*; sed -i "$2" w/$1; cmp -s w/$1 ../examples/$1 && echo "NOTHING CHANGED"; vis check w/$1 | sed -n '/^Problems/,/^$/p; /^Remarks/,/^$/p' | grep -v 'only where it is used' | grep -v 'is not checked. This version' | grep '  - ' | sort -u; }

A step that sets what cannot be, a range the wrong way round, a step without
its narration, and a level that is not one:

  $ try binary-search.vis 's/^      looked at: 5/      looked at: 11/'
    - What is expected and refused was not tried, as there are problems.
    - looked at cannot be 11: position is from 1 to 10. [line 33]
  $ try binary-search.vis 's/^      in play: 6 to 10/      in play: 10 to 6/'
    - What is expected and refused was not tried, as there are problems.
    - in play cannot be 10 to 6: position is from 1 to 10. [line 36]
  $ try binary-search.vis '/So 23 is not here, nor anywhere to the left/d'
    - The step "Drop the left" has no narration. [line 26]
    - What is expected and refused was not tried, as there are problems.
  $ try binary-search.vis 's/outside is faint/outside is pale/'
    - What is expected and refused was not tried, as there are problems.
    - strength is full or faint, and "pale" is none of these. [line 19]
  $ try binary-search.vis 's/"Looking for"/"Looking for "/'
    - "and" puts a space after "Looking for ", which ends in one already. [line 24]
    - What is expected and refused was not tried, as there are problems.

Nothing the viewer can do goes forward:

  $ try binary-search.vis 's/^  viewer can: .*/  viewer can: go back/'
    - Only the first step can be seen: nothing the viewer can do goes forward. [line 51]
    - What is expected and refused was not tried, as there are problems.
  $ try binary-search.vis '/^  viewer can: /d'
    - "How binary search works" has 6 steps, and nothing lets the viewer go from one to the next. Say what the viewer can do, as in "viewer can: go to the next step". [line 3]
    - What is expected and refused was not tried, as there are problems.

An expectation that does not come out:

  $ try binary-search.vis 's/cells in play say: 23, 38/cells in play say: 23, 56/'
    - cells in play: expected 23, 56, and there is 23, 38. [line 56]

The transformation must say what becomes of everything it takes:

  $ try steps-to-strip.vis 's/^  kept: subject, intent, message, /  kept: subject, intent, /'
    - Steps to strip does not say what becomes of this, in what it takes: message. [line 4]
  $ try steps-to-strip.vis '/^  left out:/,+2d'
    - Steps to strip does not say what becomes of this, in what it takes: what the viewer can do. [line 4]
  $ try steps-to-strip.vis 's/^  kept: subject, /  kept: subject, view state, /'
    - Steps to strip keeps view state, and is to give a visualization with no view state. [line 14]
    - view state is both kept and made into panels. [line 14]
  $ try steps-to-strip.vis 's/^  kept: subject, /  kept: subject, colour, /'
    - "colour" is nothing a visualization has. It has: subject, intent, message, what each property shows, view state, steps, what the viewer can do. [line 14]

What it cannot take, and a refusal for another reason than the one given:

  $ try steps-to-strip.vis 's/^  from: How binary search works/  from: Repairs by quarter/'
    - "Repairs by quarter" has no steps, and Steps to strip takes a visualization with steps. [line 27]
    - What is expected and refused was not tried, as there are problems.
  $ try steps-to-strip.vis 's/because: it has no steps/because: it is a line chart/'
    - "from: Repairs by quarter" is refused, and for another reason than the one given: it has no steps. [line 23]
  $ try steps-to-strip.vis 's/the filled cell says 23/the filled cell says 38/'
    - the filled cell says 38: expected 38, and it says 23. [line 35]
