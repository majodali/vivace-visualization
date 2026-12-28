The fourth example: a form, which asks for an operation it does not define.

  $ vis check ../examples/book-a-repair.vis
  Book a repair (a form)
  
  Remarks (4)
    - Nothing shows the customer's email.
    - Nothing shows the bicycle's kind.
    - Nothing shows the repair job's bicycle, booked in, finished, status, work done.
    - Nothing shows these records: parts, pieces of work.
  
  Chosen by the tool (4)
    - the choice of customer: a list, all of it in view, headed "customer"
    - the choice of bicycle: a list, all of it in view, headed "bicycle"
    - bicycles in the order the records have
    - a button that is not enabled is paler
  
  Sound. 6 expectations came out as written.
  $ words() { sed -n 's/.*<text[^>]*>\(.*\)<\/text>.*/\1/p' | tr '\n' '|'; echo; }
  $ d() { vis draw ../examples/book-a-repair.vis "Book a repair" "$@" | words; }
  $ d
  customer|Ana Lima 555 0101|Mei Chen 555 0103|Sam Reid 555 0104|Tom Okafor 555 0102|Book a repair|
  $ d --after "customer is Ana Lima"
  customer|Ana Lima 555 0101|Mei Chen 555 0103|Sam Reid 555 0104|Tom Okafor 555 0102|bicycle|Trek WTU123|Gazelle GX99817|Babboe BB70022|Book a repair|
  $ d --after "customer is Ana Lima" --after "bicycle is WTU123 and the button is pressed, ending booked, giving J-6"
  customer|Ana Lima 555 0101|Mei Chen 555 0103|Sam Reid 555 0104|Tom Okafor 555 0102|bicycle|Trek WTU123|Gazelle GX99817|Babboe BB70022|Book a repair|Booked. The job is J-6|

Without a number given, the form shows what stands there. Another customer
clears the bicycle and the result:

  $ d --after "customer is Ana Lima" --after "bicycle is WTU123 and the button is pressed, ending booked"
  customer|Ana Lima 555 0101|Mei Chen 555 0103|Sam Reid 555 0104|Tom Okafor 555 0102|bicycle|Trek WTU123|Gazelle GX99817|Babboe BB70022|Book a repair|Booked. The job is (job number)|
  $ d --after "customer is Ana Lima" --after "bicycle is WTU123 and the button is pressed, ending already in the workshop" --after "customer is Mei Chen"
  customer|Ana Lima 555 0101|Mei Chen 555 0103|Sam Reid 555 0104|Tom Okafor 555 0102|bicycle|Bakfiets BF31007|Trek TK44410|Book a repair|

What a viewer cannot do:

  $ d --after "the button is pressed, ending booked"
  The button is not enabled, so it cannot be pressed.
  
  $ d --after "bicycle is WTU123"
  The choice of bicycle is not present, so WTU123 cannot be chosen.
  
  $ d --after "customer is Ana Lima" --after "bicycle is RM55501"
  The choice of bicycle does not offer RM55501.
  
  $ d --after "customer is Ana Lima" --after "bicycle is WTU123 and the button is pressed"
  Say how it ends, as in "the button is pressed, ending booked". It can end: booked, already in the workshop.
  
  $ d --after "customer is Ana Lima" --after "bicycle is WTU123 and the button is pressed, ending lost"
  "book a job for {bicycle}" does not end "lost". It can end: booked, already in the workshop.
  
  $ d --after "customer is Ana Lima" --after "bicycle is WTU123 and the button is pressed, ending already in the workshop, giving J-6"
  Nothing is given when it ends "already in the workshop".
  

Broken in one way each:

  $ try() { rm -rf w; mkdir w; cp ../examples/book-a-repair.vis ../examples/repairs.data w/; chmod u+w w/*; sed -i "$2" w/$1; cmp -s w/$1 ../examples/$1 && echo "NOTHING CHANGED"; vis check w/book-a-repair.vis > out; code=$?; sed '/^Remarks/,/^$/d; /^Chosen/,/^$/d' out | grep '  - '; grep 'stays as\|not tried\|read the same' out; echo "exit $code"; }

An ending the form does not cover, one the operation gains, and one it lacks:

  $ try book-a-repair.vis '/^        already in the workshop: /d'
    - "book a job for {bicycle}" can end "already in the workshop", and nothing says what is seen then. [line 30]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try repairs.data 's/ends: booked, already in the workshop/&, no room/'
    - "book a job for {bicycle}" can end "no room", and nothing says what is seen then. [line 30]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/^        already in the workshop: /        lost: /'
    - "book a job for {bicycle}" can end "already in the workshop", and nothing says what is seen then. [line 30]
    - "book a job for {bicycle}" does not end "lost". It can end: booked, already in the workshop. [line 38]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis '/^        result becomes/d'
    - Nothing makes result how an operation ended. [line 13]
    - "book a job for {bicycle}" can end: booked, already in the workshop. Say what holds how it ended, as in "result becomes how it ended". [line 30]
    - What is expected was not tried, as there are problems.
  exit 1

What is said when it is not there:

  $ try book-a-repair.vis 's/"This bicycle is already in the workshop."/"See" and the job'"'"'s job number/'
    - The job is given only when it ends "booked". [line 38]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis '/present when there is a result/d'
    - This can be seen when there is no result, with nothing to say. Say "present when there is a result". [line 34]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis '/present when customer is chosen/d'
    - This can be seen when there is no customer to offer bicycles of. Say "present when customer is chosen". [line 21]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis '/enabled when/d'
    - The button can be pressed when there is no bicycle. Say "enabled when bicycle is chosen". [line 29]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/each says name and phone/each says name and email/'
    - A customer may have no email, and nothing says what is said then. That cannot be read by this version. [line 17]
    - What is expected was not tried, as there are problems.
  exit 2

What stays when it should not:

  $ try book-a-repair.vis '/when customer changes/d'
    - When customer changes, bicycle stays, and could be of another customer. Say "when customer changes: bicycle is cleared". [line 12]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis '/when bicycle changes/d'
    - present: expected choice of customer, choice of bicycle, button, and there is choice of customer, choice of bicycle, button, text. [line 51]
    - When bicycle changes, result stays as it was for the one before.
    - When bicycle changes, job stays as it was for the one before.
  exit 1

Names that are not there, or are of another type:

  $ try book-a-repair.vis 's/ask for: book a job/ask for: book a table/'
    - "book a table for the bicycle" is no operation of Shop records that this version can ask for. Its operations are: "is {phone: text} known", "register {name: text} with {phone: text} [and email {email: text}]", "enter {customer}'s bicycle {frame number: text}, make {make: text}, kind {kind: text}", "book a job for {bicycle}", "start {repair job}", "log {minutes: number} minutes of {work: text} on {repair job}", "finish {repair job}". [line 30]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/for the bicycle$/for the customer/'
    - The operation takes a bicycle, and customer is a customer. [line 30]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/offers customers/offers clients/'
    - Shop records has no "clients". It has: customers, bicycles, parts, pieces of work, repair jobs. [line 17]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/in order of name/in order of age/'
    - A customer has no "age". It has: name, phone, email. [line 17]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/offers bicycles of the customer/offers bicycles/'
    - bicycle is a bicycle of the customer, and this offers bicycles of any. [line 21]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/data Shop records/data Shop/'
    - No data model is called "Shop" in the files beside this one. [line 4]
  exit 1
  $ try book-a-repair.vis 's/with a week in March/with a week in May/'
    - Shop records has no examples called "a week in May". It has: a week in March, the week after, things a repository refuses. [line 43]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/with a week in March/with the week after/'
    - "the week after" cannot be read by this version: it changes another set of examples. [repairs.data, line 211]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis "s/the job's job number/the job's status/"
    - The job's status cannot be read by this version, which does not run the operation. It knows what identifies the job. [line 37]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis 's/the repair job booked/the repair job lost/'
    - "book a job for {bicycle}" gives a repair job when it ends "booked", and this says "the repair job lost". [line 14]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/ and frame number//'
    - Two bicycles could read the same: what tells them apart is frame number, which the choice does not say.
  exit 0

Lines that cannot be read, or stand twice:

  $ try book-a-repair.vis 's/^      enabled when.*/&\n&/'
    - "enabled when" is given twice. [line 29]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/^      enabled when.*/&\n        nonsense/'
    - "nonsense" cannot be read beneath "enabled when bicycle is chosen" by this version. [line 29]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis 's/^      enabled when.*/      enabled on Mondays/'
    - "enabled on Mondays" cannot be read here by this version. [line 28]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis 's/^        result becomes.*/&\n        ring a bell/'
    - "ring a bell" cannot be read as what a press does by this version. [line 33]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis 's/^    a text$/    a slider/'
    - "a slider" cannot be read as a control by this version. [line 34]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis 's/^    a text$/    a button\n      says "More"\n\n&/'
    - Pressing the button does nothing. [line 34]
    - Two controls are called "button". [line 34]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try book-a-repair.vis 's/^  view state:/  guides:\n    colour: none\n&/'
    - "guides:" cannot be read in a form by this version. [line 10]
    - What is expected was not tried, as there are problems.
  exit 2
  $ try book-a-repair.vis 's/job is" and/job is " and/'
    - "and" puts a space after "Booked. The job is ", which ends in one already. [line 37]
    - What is expected was not tried, as there are problems.
  exit 1
  $ try repairs.data 's/^    | Mei Chen .*/    | Mei Chen | 555 0103 |/'
    - This row has 2 values for 3 columns. [repairs.data, line 109]
    - What is expected was not tried, as there are problems.
  exit 1

Expectations that do not come out, each following from the one before (V9):

  $ try book-a-repair.vis 's/present: choice of customer, button/present: button/'
    - present: expected button, and there is choice of customer, button. [line 45]
  exit 1
  $ try book-a-repair.vis 's/button is not enabled/button is enabled/'
    - The button is not enabled. [line 46]
  exit 1
  $ try book-a-repair.vis 's/offers: WTU123, /offers: /'
    - choice of bicycle offers: expected GX99817, BB70022, and there is WTU123, GX99817, BB70022. [line 48]
  exit 1
  $ try book-a-repair.vis 's/giving J-6/giving J-7/'
    - the text: expected "Booked. The job is J-6", and there is "Booked. The job is J-7". [line 50]
  exit 1
  $ try book-a-repair.vis 's/when customer is Ana Lima/when customer is Sam Reid/'
    - choice of bicycle offers: expected WTU123, GX99817, BB70022, and there is nothing. [line 48]
    - The choice of bicycle does not offer WTU123. [line 49]
  exit 1
  $ try book-a-repair.vis 's/, ending already in the workshop//'
    - Say how it ends, as in "the button is pressed, ending booked". It can end: booked, already in the workshop. [line 53]
  exit 1
  $ try book-a-repair.vis 's/button is not enabled/bell rings/'
    - "bell rings" cannot be read as something to expect of a form by this version. [line 46]
  exit 2
