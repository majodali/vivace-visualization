# The core model

> Status: proposed. Nothing here is ruled. The notation in
> [examples/](../examples/) is a sketch made to test these ideas.

## 1. The idea

A visualization is made of **elements**. Properties of the elements
**show** things about a subject, and the elements are **arranged**.
Some of this may **respond** to a viewer.

## 2. Elements of the model

| Concept | What it says | Example |
|---|---|---|
| **Subject** | What the visualization is about: a model, data, or content written in place | the repairs done in each quarter |
| **Intent** | What a reader should be able to see or do, and any message | compare kinds over the year |
| **Element** | Something visible: a mark, a text, a picture, a control, or a group of elements | a line, a box, a button |
| **For each** | One element for each thing in the subject | a box for each participant |
| **Showing** | A visual property carries a value of the subject | `height shows repairs` |
| **Arrangement** | A relation between elements, required (`must:`) or preferred (`should:`) | users left of components |
| **Combination** | Visualizations placed together, added to, or sharing state | a chart beside its detail |
| **Transformation** | How one visualization is made from another, with what is kept and left out | steps become a printed strip |
| **Parameter** | Something left open, filled when the visualization is used | which measure to plot |
| **View state** | Something that can change while viewing and is not part of the subject | the chosen customer, the current step |
| **Response** | What a viewer's action does: change view state, or ask for an operation | `when pressed: next step` |
| **Style** | Appearance that carries no information | typeface, spacing |

## 3. Consequences worth testing

- **Axes and legends follow from showings.** Each is a guide for
  reading one showing backwards, from mark to value. An author says
  how a guide looks or that it is left out, and does not build it.
- **A diagram and a chart differ mainly in arrangement.** In a chart,
  position shows a value. In a diagram, position is mostly free and
  relations constrain it.
- **An explanation is a sequence of view states.** Each step says what
  differs from the one before.
- **A control is an element that shows view state and can change it.**
- **Decoration is visible in the description.** A varying property
  that shows nothing is either style or a mistake.

## 3.1 Rules (V4)

- View state carries over from step to step until something changes it.
- A message is not shown unless an element says it.
- An addition to an included visualization belongs to the combination.
- Every ending of an operation asked for must be covered.

After the second trials (V5):

- A visualization's name is not shown unless a text says it.
- Every showing gets a guide, an axis or a key, unless the description
  leaves it out or a label says the same. The tool reports its choices.
- Emphasis does not change a property that shows something.
- What a subject has and nothing shows is remarked on.

Before the third slice (V7):

- A transformation accounts for each aspect of what it takes.

## 4. Intent: three forms to compare

| Form | Example | Could support |
|---|---|---|
| Words | `intent: see how the mix of work is changing` | Reading only |
| Reader tasks, naming parts of the subject | `reader can: compare repairs between kinds` | Checking that the representation suits the task (built, V13); suggesting one |
| A message that is a claim about the subject | `message: in Q3, cargo passes city` | Checking that the claim is true; deciding emphasis |

The examples use all three between them. In
[intent trial 1](../trials/intent-1/results.md), stating intent in any
form changed the design proposed and exposed an unsuited one; only a
message also steered emphasis. Proposed: keep all three, words to say
why, reader tasks for a tool to match and check, messages as claims that
are checked and that emphasis serves.

## 5. Open questions

1. **Notation.** The examples use headed lines and near-sentences, as
   Vivace does. Is that right for visual structure, or is something
   terser easier to read once nesting is deep?
2. **Vocabularies.** Should `line chart` be a word an author can use,
   defined in terms of the core, or should the core stay visible? The
   examples keep it visible so that the core is tested.
3. **Inference.** When something is left out, such as a scale or a
   colour set, is it chosen silently, chosen and reported, or an open
   item? Proposed: chosen and reported.
4. **Media.** How are size, print, sound and accessibility alternatives
   described? No example covers them yet.
5. **Reaching into a part.** `shop-overview.vis` adds to a
   visualization it includes, by naming that one's points. Ruled (V3):
   any element may be reached. Open: what rules or guidance trials show
   to be needed so that a change to the included one breaks nothing.

## 6. Tracked: patterns and standards

Not for early work (V2). Noted so that early choices leave room.

- **A pattern** would join a kind of subject and an intent to a
  template, with when it suits and when it does not. The template,
  `reader can:` and `refused:` are beginnings of its parts.
- **A standard** would be rules over descriptions, required or
  preferred: "a bar's length starts from 0".
- **Generation** would match a subject and an intent to patterns, fill
  one, and check the result against the standards.

What this asks of the core: a template's parameters say what kind of
subject they accept; intent has a form that can be matched, which bears
on the comparison in §4; and rules can speak of a description's parts.

## 7. Proposed: layers

Raised by the maintainer (V6): explicit layout and representation at
one level, inferred relationships at the next, and perhaps other
separations. A first cut, from what the model and the prototype already
keep apart:

| Layer | Says | In a description |
|---|---|---|
| Subject | What is shown | `subject:` |
| Representation | Which property shows what | `shows`, `says`, levels |
| Arrangement | Where marks go, relative to each other | `top to bottom`, `in order`, `must:` |
| Time and response | What changes, and on what | view state, steps, `when ... is pressed`, `viewer can:` |
| Inferred relations | What a reader is to see between marks | `message:`, `expect:`, `reader can:` |
| Intent | Why | `intent:` |

**The lower layers are stated and can be computed; inferred relations
are claims about what results.** The tool keeps them apart already. The
scene holds the representation without positions. The renderer does the
arrangement. Inferred relations are checked against both.

What it suggests for composing and decomposing:

- **A transformation can say, layer by layer, what it keeps and what it
  turns into what.** Steps to strip keeps the subject and the
  representation, and turns time into arrangement: steps become panels.
  The account the tool now asks of a transformation is close to this list.
- **A combination can share a layer:** a colour (representation), a view
  state (time), an order (arrangement). `shared:` does this for colour.
- **Inferred relations are what composing can break without any error
  in the layers below.** B2 is an example: a changed number broke two
  claims in the overview, and nothing else. `expect:` and `message:`
  are how a description states them, so that they can be checked
  after a change.

Open: whether inferred relations are one layer or several (order,
comparison, part and whole, sequence, cause); whether interaction is a
layer or a dimension across the others; and whether each check, choice
and rule can be tagged with the layer it belongs to.
