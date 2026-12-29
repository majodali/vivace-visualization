# The review tool

For showing pictures to people and keeping what they say in one form (V17). It
is a page: pictures on the left, questions on the right, and parts of a picture
that can be pointed at. The files are in [`review/`](../review/). Everything here
was chosen in building, and is open to correction.

The page for [comparison 1](../trials/comparison-1/results.md) is at
<https://claude.ai/artifact/7TUpDEUemVPSQWWxz1K2xs>. It is private to the
maintainer until they share it.

## 1. What is asked

A **study** is one or more **sets**. A set is one need, the person who has it, and
the pictures made to meet it. A **sitting** is one reviewer going through a study.
Any question can be left out.

| When | Asked | Why it is asked |
|---|---|---|
| Before a set | How close are you to this subject? In it, know something of it, new to it | A likeness that helps an outsider can be in the way of someone in the field |
| At each picture, by itself | What is the main thing it tells you? | Whether it landed, in the reviewer's words and before any choice is offered |
| | How much did it leave you to work out for yourself? Nothing, a little, most of it, all of it | A picture can be right in every part and still leave all the reasoning to its reader |
| | What helped, and what did not? Point at a part, say what it did, say more | Free text that is tied to what it is about |
| | What did you need that is not there? | What is missing cannot be pointed at |
| With the set side by side | Which would you most want to be sent? A picture, any of them, or **none of them did the job** | "No real difference" could mean equally good or equally poor, and in comparison 1 it was misread |
| | Why? What made the difference, or what was missing from them all? | |
| | Would a few sentences or a table have served you better? | R14: a picture has to earn its place |
| At the end | Anything else, about the pictures or about this way of asking? | |

A set can add questions of its own. A set of one picture asks "Would you want to be
sent this?" in place of the choice. Pictures come in a new order for each sitting
where the set says `shuffle`, and nothing on the page says how a picture was made.

**Pointing.** Press a part that has a name, drag a box where nothing has one, or
choose a name from a list, which also holds ideas that have no one place ("Books
standing for days") and the picture as a whole. Each mark takes one of: helped me,
got in the way, unclear, could mislead, not needed. It can take a note, typed, or
spoken where that is offered.

## 2. Pictures that can be worked

A picture can be a page of its own (`live`), which the reviewer uses before
marking it. The tool keeps what they did, in order, and a mark keeps the picture's
state when it was made. Going back to the mark puts the picture back in that state,
for the reviewer and for whoever reads the answers.

[Heating the hall](../review/studies/comparison-1/live/heating.html) is the first.
It takes up the maintainer's remark on the three still pictures: it gives one
comparable outcome, the total paid by the end of a year that the viewer chooses,
for all three choices, on one scale. **It was not made from a description in the
language**, and it was made after the remark, so it is not a fair fourth picture in
comparison 1. It is there to try the remark, and to try reviewing a picture that
can be worked.

A live picture loads `live.js`, gives each part a name (`data-part="…"`, and
`data-line` for a drawn line, pointed at along its length), calls
`review.did(what, state)` when it is worked, and sets `review.onset` to be put back
in a state.

## 3. What is kept, and who can read it

One document for each account, holding its sittings: who (a name or a code, or
nothing), the order the pictures came in, every answer and mark, how long each
picture was open, the seconds before the first answer, and what was done with a
live picture. The first page says so to the reviewer.

- **The owner of the page and its editors read everything**, under "See everyone's
  answers": tallies, words, and every mark on the picture it was made on.
- Other reviewers cannot read each other's answers. The store refuses it, not only the page.
- Someone who is handed the device sees neither earlier sittings nor anyone's answers
  until it is given back (§4). Their sitting is kept under the account that is signed in.
- **Someone outside the owner's organization can open a shared page but probably
  cannot save to it**, unless they are made an editor. The page tells them that
  their answers are kept in that browser only, and "Copy my answers" gives them as
  text to send.

## 4. Sitting with someone

Reviewers will mostly sit with the maintainer (2026-12-29), at the maintainer's device.

1. **"Hand this to someone else"** begins a sitting of theirs. Earlier reviews and
   everyone's answers are out of sight, so that nobody reads what others said before
   answering. It is out of sight and not locked: someone who knows the address of the answers can open it.
2. They go through it, and press **"I am finished"**.
3. The person who handed it over writes down what was said or done and is not in the
   answers. This is kept as theirs, apart from the reviewer's own words, and the
   reviewer is told at the start that it may be done.
4. Then "Hand it to the next person", or "Take it back".

What sitting together changes:

- Talking takes time, so the seconds kept say little.
- People are kinder to a picture when someone who had a hand in it is beside them. "How much did it leave you to
  work out?" and the marks are asked before any choice for this reason too, but it
  does not go away.
- Say what they will do and not what a picture is meant to show. Anything explained
  aloud is worth writing down, as the picture did not manage it by itself.

## 5. Taking the answers in

Proposed, and done so far only with the maintainer's remarks in the session.

1. The answers are copied to `trials/STUDY/answers/` as they are, with codes in
   place of names.
2. Each remark in free words stays word for word, with the picture, part and state it is about.
   Beside it goes its kind: *an outcome is missing, reasoning is left to the
   viewer, only decoration, hard to compare, wrong emphasis, misleading, what
   working it showed*, or a new kind when none fits. The person who said it can correct the kind.
3. A table says what each could change, in the model, a check, a task or a
   brief, as in [feedback.md §3](../trials/comparison-1/feedback.md#3-what-each-remark-could-change).
4. The maintainer rules on the changes.

A tally of a few people is a count and not a finding. The words and the marks are
what a small review is good for.

## 6. Making a study

A folder in `review/studies/` with `study.json` and the pictures:

```json
{"id": "NAME OF THE FOLDER", "version": 1, "title": "…", "about": "…",
 "sets": [{"id": "change", "name": "…", "scene": "Who you are and what you need",
   "shuffle": true,
   "pictures": [{"id": "A", "kind": "still", "src": "pictures/A.png", "size": [1000, 700],
     "parts": [{"name": "The title", "box": [40, 20, 700, 60]},
               {"name": "Books standing for days"}]}],
   "ask": [{"id": "learnt", "text": "A question for this set alone"}]}]}
```

```bash
node review/build.js comparison-1 OUT
```

This checks the study and puts it together with the tool in the folder `OUT`, to be
published, or served on one machine. Every reviewer can read `study.json`, so it
must not say which way made which picture; the check refuses any key that the tool
does not need. If a picture changes once answers have come in, give it a new letter.

```bash
node review/test.js
```

This goes through comparison 1 as several reviewers would, in a browser, with a stand-in for
the shared store. It needs Playwright, and is not part of `dune test`.

## 7. What it cannot do yet

- **Parts of a still picture are boxes written by hand.** The prototype knows every
  mark it draws, and could give the parts of its own drawings. This is the step
  that would tie a remark to the model.
- A reviewer cannot answer another's remark, change a picture, or offer one of their
  own. Those belong to the workspace ([facets.md §6](facets.md#6-the-workspace)).
- Seconds and what was done are kept, but nothing says yet what they mean.
- The maintainer has looked through all of it once and entered no answers. No one
  else has used it. The rest of the trying has been by a program.
