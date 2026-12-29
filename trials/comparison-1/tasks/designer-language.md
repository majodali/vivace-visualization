# Your task

Make one still picture that gets across what is in brief.md to the person it
names. They will see the picture alone, without the brief and without you. Make
it the picture that they would be glad to have been sent: one that they
understand quickly and rightly, and want to look at. You are free in its form. It
need not be a kind of picture that has a name.

## How to work

There is a language for describing visualizations. ../language-kit/ has its
model (model.md), what its tool can read (reference.md) and examples (.vis).

1. Before drawing, read those, and write picture.vis: a full description of the
   picture in that language: subject, message, what the reader can do, elements,
   what each property shows, arrangement, emphasis. Where the language cannot say
   what you want, do not give the idea up: stretch the language in its own manner,
   and mark each such line with `# stretched`.
2. You may run `../language-kit/vis check picture.vis`. It knows only a part of
   the language, so a complaint that it cannot read or draw something is no reason
   to change the picture. Use what it says of the rest.
3. Draw the picture from the description by hand.
4. Look at it, go through picture.vis line by line, and put right the picture, or
   the description, where they differ.

## Terms, the same for everyone given this task

- The picture is picture.svg in this folder, 1000 wide and 700 high: plain SVG,
  system fonts, no scripts, no links, readable at that size.
- `node render.js picture.svg picture.png`, run in this folder, draws it. Look at
  picture.png with the Read tool, and put right what is wrong. Look at most four
  times.
- Say only what the brief says or what follows from it.
- Do not write in the picture how it was made.
- Open and write only files in this folder and in ../language-kit/. Do not search elsewhere on this
  machine or the web, and do not start other agents.

Your final message, under 250 words: the form you chose and why; what you put
right after looking; what you would still change; and, as a list, what the language could not say.
