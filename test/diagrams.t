The third slice: two diagrams of one activity, which is taken from a system
written in another model.

  $ vis check ../examples/shop-activity.vis
  Who does what, in order (a visualization)
  
  Remarks (3)
    - Nothing shows the participant's description.
    - Nothing shows the step's verb.
    - Nothing shows the step's answer.
  
  Chosen by the tool (3)
    - a key to the shapes, for sort
    - a line beneath, saying that down is the order of the steps
    - the columns from the left: customer, counter staff, mechanic, job sheet, customer book; arrows pass over 7 columns
  
  Sound. 3 expectations came out as written.
  
  Who deals with whom (a visualization)
  
  Remarks (3)
    - Nothing shows the participant's description.
    - Of the steps, only how many are between two participants is shown.
    - Nothing shows the branches.
  
  Chosen by the tool (3)
    - a key to the shapes, for sort
    - a key to the thickness, for how many steps are between them
    - where each box goes
  
  Sound. 2 expectations came out as written.
  $ words() { grep -o '>[^<>]*</text>' | sed 's/^>//; s/<.*//' | tr '\n' '|'; echo; }
  $ vis draw ../examples/shop-activity.vis "Who does what, in order" | words
  my bicycle needs|repairing|is the phone known|known|welcome back|the activity stops|register the name with|the phone|enter the customer's|bicycle the frame|number, make the make,|kind the kind|book a job for the|bicycle|if already in the|workshop: the activity|stops|start the repair job|if already started:|the activity stops|log 30 minutes of the|work on the repair job|finish the repair job|if nothing done: the|activity stops|the job is finished|customer|mechanic|counter staff|customer book|job sheet|user|component|from the top down: order of the steps|
  $ vis draw ../examples/shop-activity.vis "Who deals with whom" | words
  customer|mechanic|counter staff|customer book|job sheet|user|component|1|2|3|how many steps are between them|

Each change breaks one thing in the diagrams.

  $ report() { vis check $1 > out; code=$?; sed -n '/^Problems/,/^$/p; /^Remarks/,/^$/p' out | grep '  - ' | grep -v "Nothing shows\|Of the steps\|What is expected" | sort -u; echo "exit $code"; }
  $ try() { rm -rf w; mkdir w; cp ../examples/shop-activity.vis ../examples/repairs.system w/; chmod u+w w/*; sed -i "$2" w/$1; cmp -s w/$1 ../examples/$1 && echo "NOTHING CHANGED"; report w/shop-activity.vis; }

The subject:

  $ try shop-activity.vis 's/^subject: activity Bring a first/subject: activity Bring a second/'
    - The system "Repair shop" has no activity "Bring a second bicycle in". [line 3]
  exit 1
  $ try shop-activity.vis 's/of system Repair shop/of system Bakery/'
    - No system is called "Bakery" in the files beside this one. [line 3]
  exit 1
  $ try shop-activity.vis 's/^subject: .*/&\nsubject: that of Something else/'
    - "Who deals with whom" has no subject. [line 45]
    - "Who does what, in order" has no subject. [line 6]
  exit 2
  $ try repairs.system 's/^  mechanic tells counter staff: /  mechanic whistles to counter staff: /'
    - "mechanic whistles to counter staff: the job is finished" cannot be read as part of an activity by this version. [repairs.system, line 58]
  exit 2
  $ try repairs.system 's/^  mechanic tells counter staff: /  painter tells counter staff: /'
    - "painter tells counter staff: the job is finished" cannot be read as part of an activity by this version. [repairs.system, line 58]
  exit 2
  $ try repairs.system 's/^  mechanic tells counter staff: .*/  mechanic chooses:\n    pay now:\n      mechanic tells customer: pay/'
    - "mechanic chooses:" cannot be read as part of an activity by this version. [repairs.system, line 58]
  exit 2
  $ try repairs.system 's/^    gives: the bicycle/&\n      nonsense/'
    - "nonsense" cannot be read beneath "gives: the bicycle" by this version. [repairs.system, line 44]
  exit 2

What the marks are for and go by:

  $ try shop-activity.vis 's/^    from the column of who acts/    from the column of who sings/'
    - There is no "who sings" here. There is: who acts, who is addressed, verb, words, order of the steps, answer. [line 16]
  exit 1
  $ try shop-activity.vis '/^    from the column of who acts/d'
    - This version cannot draw an arrow when nothing says what it goes from and to. [line 15]
  exit 2
  $ try shop-activity.vis 's/^    from the column of who acts/&\n&/'
    - Where the arrow goes is given twice. [line 17]
  exit 1
  $ try shop-activity.vis '/^    down shows the order/d'
    - This version cannot draw an arrow when nothing says what its place down shows. [line 15]
  exit 2
  $ try shop-activity.vis 's/for each branch that has steps/for each branch/'
    - The branch "already in the workshop" has no steps to go around. Say "for each branch that has steps". [line 22]
    - The branch "already started" has no steps to go around. Say "for each branch that has steps". [line 22]
    - The branch "nothing done" has no steps to go around. Say "for each branch that has steps". [line 22]
  exit 1
  $ try shop-activity.vis "s/^      says the branch's condition/      says the step's words/"
    - There are no steps here, so there is no step's words. [line 24]
  exit 1
  $ try shop-activity.vis "s/says the step's words/says the step's mood/"
    - There is no "mood" here. There is: who acts, who is addressed, verb, words, order of the steps, answer. [line 19]
  exit 1
  $ try shop-activity.vis 's/user is rounded, component is square/user is rounded/'
    - Say what shape is for component. [line 13]
    - Say what shape is for component. [line 50]
  exit 1
  $ try shop-activity.vis 's/user is rounded, component is square/user is rounded, component is square, robot is square/'
    - sort is one of user, component, and "robot" is none of these. [line 13]
    - sort is one of user, component, and "robot" is none of these. [line 50]
  exit 1
  $ try shop-activity.vis 's/user is rounded, component is square/user is round, component is square/'
    - shape is rounded or square, and "round" is none of these. [line 50]
    - shape of the top is rounded or square, and "round" is none of these. [line 13]
  exit 1
  $ try shop-activity.vis '/^    joins their two boxes/d'
    - This version cannot draw a line in a diagram of boxes. [line 52]
  exit 2

A text for each branch that has no steps:

  $ try shop-activity.vis "/^    beneath the arrow of the branch's step/d"
    - This version cannot draw a text in a diagram of columns. [line 29]
  exit 2
  $ try shop-activity.vis "s/^    beneath the arrow of the branch's step/&\n&/"
    - Where the text goes is given twice. [line 31]
  exit 1
  $ try shop-activity.vis "s/^  a box for each participant/  a text for each branch that has no steps\n    beneath the arrow of the branch's step\n    says the branch's condition\n\n&/"
    - This version cannot draw a text in a diagram of boxes. [line 47]
  exit 2

Without it, what is lost is said:

  $ sed '/^  a text for each branch that has no steps/,+2d' ../examples/shop-activity.vis > w/shop-activity.vis
  $ vis check w/shop-activity.vis | grep 'these branches'
    - Nothing shows these branches: already in the workshop, already started, nothing done.

The rules. What is of more and less cannot be required; what the diagram does
not have cannot be ruled on; and what cannot be met is said:

  $ try shop-activity.vis 's/^    arrows are short/    lines do not cross/'
    - "lines do not cross" speaks of what this diagram does not have. [line 37]
  exit 1
  $ try shop-activity.vis 's/^    users are left of components/    arrows are short/'
    - "arrows are short" is a matter of more and less. It can be wanted, under "should:", and not required. [line 34]
  exit 1
  $ try shop-activity.vis 's/^    users are left of components/&\n    components are left of users/'
    - This version cannot draw it so that components are left of users: a user is left of a component. [line 35]
    - This version cannot draw it so that users are left of components: a component is left of a user. [line 34]
  exit 2
  $ try shop-activity.vis 's/^    users are left of components/    robots are left of users/'
    - "robots are left of users" speaks of what this diagram does not have. [line 34]
  exit 1
  $ try shop-activity.vis 's/^    arrows are short/    components are left of users/'
    - Wanted, and not met: components are left of users. For one, a user is left of a component. [line 37]
  exit 0
  $ try shop-activity.vis 's/^    no text overlaps another/    everything is pretty/'
    - "everything is pretty" cannot be read as a rule by this version. [line 35]
  exit 2

The expectations:

  $ try shop-activity.vis 's/frames: 1, around 1 arrow/frames: 1, around 2 arrows/; s/    lines: 5/    lines: 6/'
    - frames: expected 1, around 2 arrows, and there is 1, around 1 arrow. [line 42]
    - lines: expected 6, and there is 5. [line 65]
  exit 1

Five who all deal with each other: one crossing cannot be avoided.

  $ cat > all.system <<'END'
  > system All
  > users: a, b, c, d, e
  > activity Talk
  >   a tells b: 1
  >   a tells c: 2
  >   a tells d: 3
  >   a tells e: 4
  >   b tells c: 5
  >   b tells d: 6
  >   b tells e: 7
  >   c tells d: 8
  >   c tells e: 9
  >   d tells e: 10
  > END
  $ cat > all.vis <<'END'
  > subject: activity Talk, of system All
  > visualization Talk
  >   a box for each participant
  >     a text inside
  >       says the participant's name
  >   a line for each pair of participants with a step between them
  >     joins their two boxes
  >   must:
  >     no line passes through a box it does not join
  >   should:
  >     lines do not cross
  > END
  $ report all.vis
    - Wanted, and not met: lines do not cross. For one, the lines between a and c and between b and d cross. There are 2 more. [line 11]
  exit 0
  $ sed -i '/^  should:/d' all.vis   # now it stands under must:
  $ report all.vis
    - This version cannot draw it so that lines do not cross: the lines between a and b and between c and e cross. [line 10]
  exit 2

A branch within a branch, one that goes elsewhere, and an ending not given:

  $ cat > nested.system <<'END'
  > system Nested
  > users: a, b, c
  > activity Ask
  >   a asks b: may I
  >     when no:
  >       b asks c: may they
  >         when never:
  >           c tells b: never
  >           goes to: Give up
  >       b tells a: perhaps
  >   a tells b: thank you
  > END
  $ cat > nested.vis <<'END'
  > subject: activity Ask, of system Nested
  > visualization Ask
  >   a column for each participant
  >     a text at the top
  >       says the participant's name
  >   an arrow for each step
  >     from the column of who acts
  >     to the column of who is addressed
  >     down shows the order of the steps
  >     a text along it
  >       says the step's words
  >   a frame for each branch that has steps
  >     around the arrows of the branch's steps
  >     a text in its corner
  >       says the branch's condition
  >   must:
  >     no text overlaps another
  >   expect:
  >     arrows: 5
  >     frames: 2, around 4 arrows
  > END
  $ report nested.vis
  exit 0
  $ vis draw nested.vis Ask | words
  may I|no|may they|never|never|perhaps|thank you|a|b|c|from the top down: order of the steps|
  $ sed -i "s/^      says the branch's condition/&\n    a text at its foot\n      says the branch's ending/" nested.vis
  $ report nested.vis
    - There is no ending for no. [line 16]
  exit 1
