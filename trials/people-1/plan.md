# People trial 1: reading and writing

> Status: draft, 2026-12-28. Not run. §6 lists what the maintainer is to
> decide first.

**Asks:** is the language efficient for people to read and to write? The
earlier trials used agents, timed nobody, compared the notation with
nothing, and never had notation written.

| Question | Part |
|---|---|
| Can someone who has never seen it say what is described (R1)? Faster, slower, or more exactly than from plain English? | 1 |
| Can they see that a picture and its description disagree? | 2 |
| Can they change a description? | 3 |
| Can they write one, and do the tool's messages help? | 4 |
| Is a message the tool can check a fair trade for a livelier one (B15)? | 5 |

## 1. Who

Eight people, one at a time, about an hour each: four who write code and four
who do not, all of whom use charts in their work. None has seen Vivace or
this project. Two more, one of each sort, try the session first. Their
results are not counted, and what confuses them is put right.

Eight people show where most stumble. They cannot prove a small difference.

## 2. What each does

The sheets are in [sheets.pdf](sheets.pdf), and the facilitator's words in
[session.md](session.md).

| Part | Task | Minutes |
|---|---|---|
| 0 | Welcome and agreement | 5 |
| 1 | Read two descriptions cold, one in the notation and one in English. Sketch each, then answer five questions | 18 |
| | See both in the notation, with their pictures. This is all the teaching there is | 3 |
| 2 | Find where a picture differs from its description. There are three differences | 5 |
| 3 | Make four changes to that description, in a text editor | 8 |
| 4 | Write a description of a new picture. After the first try, the tool's report may be used | 15 |
| 5 | Two wordings of one message, and closing questions | 6 |

**The two descriptions in part 1** are of a line chart and of a ring with
notes. The same person never gets one of them in both forms, as the first
would teach the second. Form and order are turned about, twice over:

| Participant | First | Second |
|---|---|---|
| P1, P5 | Chart, notation (sheet 1) | Ring, English (sheet 4) |
| P2, P6 | Ring, English (sheet 4) | Chart, notation (sheet 1) |
| P3, P7 | Chart, English (sheet 2) | Ring, notation (sheet 3) |
| P4, P8 | Ring, notation (sheet 3) | Chart, English (sheet 2) |

In each pair, as P1 and P5, one writes code and one does not.

**Why English** (V11). It is what people use now, and it needs no learning. A
chart library's own format would be read only by those who know it, and has
no form for the ring.

## 3. What is recorded

- **Time:** to the end of each sketch, and of each set of questions, change
  and piece of writing.
- **Correctness**, by the lists in [answers.md](answers.md), written before
  anyone takes part.
- **How sure** they are of each sketch, from 1 to 5.
- **Part 4:** problems reported on the first try, tries and minutes until the
  tool says "Sound", and which messages did not help.
- **Words of their own** when something is misread or guessed.

## 4. What would change the language

Accepted by the maintainer before anyone took part (V12), so that results are
not fitted to hopes.

| Result | Then |
|---|---|
| From the notation, at least 6 of 8 sketches have 5 or more of their 6 points | R1 holds for these two |
| Notation, compared with English over all 16 readings, has a median time no longer and mean points no lower | It is efficient to read at first sight |
| It is slower, and not more exact | The form of the notation is in question ([model.md §5](../../docs/model.md#5-open-questions), 1), before anything more is built |
| It is slower and more exact | A second reading by the same people, to see if the time falls with use |
| At least 6 of 8 make three or more of the four changes without help | It can be changed from examples alone |
| At least 4 of 8 reach "Sound", with the right picture, in the 15 minutes | It can be written from examples alone |
| Three or more misread one line in the same way | That line is a fault of the notation |
| Three or more cannot act on one message | That message is rewritten |

Anything between these is reported as it is, and settles nothing.

## 5. What this will not show

- **English has a lifetime's start.** The notation is read cold. Doing as
  well at first sight would be a strong result, and doing worse a weak one.
- The project's author wrote both the English and the notation. The English
  has the same facts and is meant to be good, but it is one version.
- Two charts and a ring. Diagrams, forms, steps and transformations are not
  tried. Nor is long use.
- The facilitator knows the answers, and in the try-outs is the maintainer.
  The script says what may be said.
- Two kinds of picture differ in difficulty. Each is read in each form by
  four people, which evens this out only in part.

## 6. For the maintainer to decide

1. Who takes part, how many, and who runs the sessions that count.
   Recommended: 8, by someone who did not make the language.

Decided: the notation is compared with English (V11), and the limits in §4
stand (V12). The maintainer runs the two try-outs (V15).

## 7. Privacy

Participants are P1 to P8 everywhere in this repository. Names, contact
details and recordings are not kept here. Sketches are photographed without
names, and only with agreement. Anyone may stop at any time and have their
results taken out.

## 8. Making the sheets again

`node trials/people-1/sheets.js` checks the descriptions, draws the pictures
with the tool as it is, and writes `sheets.pdf`. It needs `dune build` first,
and Playwright. Run it after changing anything in `files/`.
