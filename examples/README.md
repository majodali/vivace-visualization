# Examples

Seven descriptions in a sketched notation, chosen to pull the core
model ([docs/model.md](../docs/model.md)) in different directions.
The prototype reads all but Repair hour
([docs/reference.md](../docs/reference.md)), which is still a sketch.
All data is invented.

| Example | Kind | Tests |
|---|---|---|
| [repairs-by-quarter.vis](repairs-by-quarter.vis) | Chart, as a template | Showings, guides, parameters, a checkable message |
| [shop-activity.vis](shop-activity.vis) | Two diagrams of one subject | A subject defined elsewhere, arrangement by relations |
| [book-a-repair.vis](book-a-repair.vis) | User interface | Controls, view state, asking for an operation |
| [binary-search.vis](binary-search.vis) | Instructional | Steps, change between steps, narration |
| [repair-hour.vis](repair-hour.vis) | Infographic | Authored content, one mark per unit, emphasis |
| [shop-overview.vis](shop-overview.vis) | Two visualizations combined | Placing one inside another, adding to it, shared state and colour |
| [steps-to-strip.vis](steps-to-strip.vis) | One visualization transformed into another | A transformation as a description: what is kept, what is left out |

The shop's system and records are Vivace's `repairs.system` and
`repairs.data`, in `examples/systems/` of `majodali/vivace`. [repairs.system](repairs.system)
and [repairs.data](repairs.data) are copies, taken unchanged at commit
`2bd2a46`, for Shop activity and Book a repair to read.
