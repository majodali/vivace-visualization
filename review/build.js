// Checks a study, and puts it together with the tool in a folder to be opened
// or published:   node review/build.js comparison-1 OUT
const fs = require("fs");
const path = require("path");
const [, , name, out] = process.argv;
if (!name) {
  console.error("Say which study: node review/build.js NAME [FOLDER]");
  process.exit(2);
}
const from = path.join(__dirname, "studies", name);
const study = JSON.parse(fs.readFileSync(path.join(from, "study.json"), "utf8"));
const wrong = [];
const say = t => wrong.push(t);
const twice = (what, list) => list.filter((x, i) => list.indexOf(x) !== i).forEach(x => say(`${what} "${x}" is there twice.`));

for (const k of ["id", "version", "title", "about"]) if (!study[k]) say(`The study has no ${k}.`);
if (study.id !== name) say(`The study calls itself "${study.id}", and its folder is "${name}".`);
twice("The set", study.sets.map(s => s.id));
twice("The picture", study.sets.flatMap(s => s.pictures.map(p => p.id)));
const files = ["study.json"];
for (const s of study.sets) {
  if (!/^[A-Za-z0-9_-]+$/.test(s.id)) say(`The set "${s.id}" needs an id of letters, digits and hyphens.`);
  for (const k of ["name", "scene"]) if (!s[k]) say(`The set "${s.id}" has no ${k}.`);
  for (const p of s.pictures) {
    const at = `Picture ${p.id}`;
    if (!["still", "live"].includes(p.kind)) say(`${at} is of kind "${p.kind}". It can be still or live.`);
    if (!fs.existsSync(path.join(from, p.src))) say(`${at} is not at ${p.src}.`);
    files.push(p.src);
    const [w, h] = p.size;
    twice(`${at}: the part`, (p.parts || []).map(x => x.name));
    for (const x of p.parts || []) {
      if (!x.box) continue;
      const [l, t, bw, bh] = x.box;
      if (l < 0 || t < 0 || l + bw > w || t + bh > h) say(`${at}: "${x.name}" lies partly outside the picture.`);
    }
    // What a reviewer must not be told: how a picture was made.
    for (const k of Object.keys(p)) if (!["id", "kind", "src", "size", "parts"].includes(k)) say(`${at} has "${k}". Every reviewer can read this file, so it holds only what the tool needs.`);
  }
}
if (wrong.length) {
  console.error(wrong.map(w => `- ${w}`).join("\n"));
  process.exit(1);
}
const tool = ["index.html", "style.css", "store.js", "stage.js", "app.js", "live.js"];
if (out) {
  for (const [dir, list] of [[__dirname, tool], [from, files]])
    for (const f of list) {
      const to = path.join(out, f);
      fs.mkdirSync(path.dirname(to), { recursive: true });
      fs.copyFileSync(path.join(dir, f), to);
    }
}
const n = study.sets.reduce((t, s) => t + s.pictures.length, 0);
console.log(`${study.title}: ${study.sets.length} sets, ${n} pictures. Sound.${out ? ` Put in ${out}.` : ""}`);
