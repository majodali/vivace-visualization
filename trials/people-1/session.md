# The session, for the facilitator

Say what is in quotes, near enough. Everything else is for you.

**Before.** Print [sheets.pdf](sheets.pdf), one side only. Have plain paper,
pens and a timer. On a computer, run `dune build` in the repository, and give
each participant a folder of their own outside it, holding a copy of
`files/branches.vis`. The tool reads the files beside the one it is given, so
two people's files in one folder would clash. Keep `files/key/`,
[answers.md](answers.md) and this page out of sight.

**What you may say, whenever asked what something means:** "What would you
take it to mean? Go with that." Note the question. Never say whether an answer
is right until the end.

## 0. Welcome (5 min)

"Thank you for coming. We are trying out a way of describing charts and
pictures in words. We are testing the description, not you. If something is
unclear, that is what we want to find. You can stop whenever you like. I will
write down what you do and how long it takes, under a number and not your
name. May I also photograph your sketches?"

Note: writes code, yes or no. How often they make charts.

## 1. Reading (18 min)

Give the two sheets for this participant, one at a time, by the table in
[plan.md §2](plan.md#2-what-each-does).

"This describes a picture. Please sketch what a viewer would see. It need not
be neat, but it should say everything the picture says. Tell me when it is
done." **Time to here.** Stop at 6 minutes.

"How sure are you that it is what was meant, from 1 to 5?"

"Now these questions. You can look back." Give the questions on sheet 5 or 6.
**Time to here.** Stop at 3 minutes.

Then give sheets 7 and 8. "Here are both, as the notation has them, with the
pictures a program drew from them. Take three minutes to look. You can keep
these for the rest of the session."

## 2. Finding the differences (5 min)

Give sheet 9. "The picture should match the description and does not. Mark
every difference you find." Do not say how many there are. **Time to the
last one found**, and note any that are not real.

## 3. Changing (8 min)

Open their copy of `branches.vis`, and give sheet 10. "Make these four
changes. Guess where you need to, from what you have seen." **Time each.**
Do not run the tool. Keep a copy of the file.

## 4. Writing (15 min)

Give sheet 11 and an empty file, `visits.vis`, in a second folder. "Write a
description that would give this picture. Tell me when you want to try it."

At the first try, keep a copy and note the time. Then run it, with their own
path in place of `P1/visits`:

```bash
dune exec vis -- check P1/visits/visits.vis
```

"This is what the program says of it. Change what you like, and try again as
often as you want." Keep a copy at each try. When it says "Sound", draw it:

```bash
dune exec vis -- draw P1/visits/visits.vis "THE NAME THEY GAVE" -o P1/visits/visits.svg
```

"Is that the picture you meant?" Stop at 15 minutes, wherever they are. For
each message, note whether they knew what to do next.

## 5. Message and close (6 min)

Give sheet 12. Then ask:

1. "What was hardest?"
2. "Was there a line you read more than once?"
3. "If a colleague had to make a picture for you, would you send them something
   like this, or plain English? Why?"

Tell them the answers, if they would like them.

## Record sheet

| | |
|---|---|
| Participant, date | |
| Writes code / makes charts how often | |
| First: sheet, sketch time, sure, questions time | |
| Second: sheet, sketch time, sure, questions time | |
| Differences: found, not real, time | |
| Changes: time of 1, 2, 3, 4 | |
| Writing: time of first try, problems then, tries, time to "Sound", picture as meant | |
| Messages they could not act on | |
| Message chosen, and why | |
| Closing answers | |
| Misread or guessed, in their words | |
