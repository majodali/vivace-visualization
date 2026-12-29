// Goes through the comparison-1 study as reviewers would, in a real browser,
// with a stand-in for the shared store. Needs Playwright.
//   node review/test.js [FOLDER FOR SCREENSHOTS]
const assert = require("node:assert/strict");
const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const http = require("node:http");
const os = require("node:os");
const path = require("node:path");
const { chromium } = require("playwright");

const shots = process.argv[2];
const site = fs.mkdtempSync(path.join(os.tmpdir(), "review-"));
execFileSync("node", [path.join(__dirname, "build.js"), "comparison-1", site]);
const TYPES = { html: "text/html", js: "text/javascript", css: "text/css", json: "application/json", png: "image/png" };
const server = http
  .createServer((q, r) => {
    const f = path.join(site, q.url.split("?")[0].replace(/\/$/, "/index.html"));
    fs.readFile(f, (e, d) => {
      r.writeHead(e ? 404 : 200, { "content-type": TYPES[f.split(".").pop()] || "text/plain" });
      r.end(e ? "" : d);
    });
  })
  .listen(0);

// The shared store as its documentation says it behaves.
const stand = opts => {
  if (window.top !== window) return;
  const load = () => JSON.parse(localStorage.getItem("__db") || "{}");
  const keep = d => localStorage.setItem("__db", JSON.stringify(d));
  const plain = x => x && typeof x === "object" && !Array.isArray(x);
  const merge = (a, b) => {
    for (const k in b) plain(b[k]) && plain(a[k]) ? merge(a[k], b[k]) : (a[k] = b[k]);
  };
  const snap = (id, d) => ({ id, exists: !!d, data: () => d, metadata: { fromCache: false } });
  const refuse = () => Promise.reject({ code: "invalid_argument" });
  const db = {
    doc: p => ({
      get: () => new Promise(done => setTimeout(() => done(snap(p, load()[p])), opts.slow || 30)),
      update: async d => {
        const all = load();
        if (opts.readonly || !all[p]) return refuse();
        merge(all[p], d);
        keep(all);
      },
      set: async d => (opts.readonly ? refuse() : keep({ ...load(), [p]: d })),
    }),
    collection: c => ({
      limit: () => ({
        get: async () => ({ docs: Object.entries(load()).filter(([k]) => k.startsWith(`${c}/`)).map(([k, d]) => snap(k, d)) }),
      }),
    }),
  };
  const user = { id: async () => opts.id, canEdit: async () => opts.edit };
  window.claude = { use: async n => ({ db, user })[n] || null };
};

(async () => {
  const url = `http://localhost:${server.address().port}/`;
  const browser = await chromium.launch();
  const faults = [];
  const device = async (opts, view) => {
    const ctx = await browser.newContext(view);
    await ctx.addInitScript(stand, opts);
    const p = await ctx.newPage();
    p.on("pageerror", e => faults.push(String(e)));
    await p.goto(url);
    await p.waitForSelector(".sets");
    return p;
  };
  const shot = (p, n, fullPage) => shots && p.screenshot({ path: path.join(shots, `${n}.png`), fullPage: !!fullPage });
  const place = async (p, x, y) => {
    const b = await p.locator(".sheet svg").boundingBox();
    return [b.x + (x / 1000) * b.width, b.y + (y / 700) * b.height];
  };
  const click = async (p, x, y) => {
    await p.mouse.move(...(await place(p, x, y)));
    await p.mouse.down();
    await p.mouse.up();
  };
  const marked = p => p.locator(".mark header b").allTextContents();
  const stored = p => p.evaluate(() => JSON.parse(localStorage.__db)["reviews/u_1"].sittings);

  const p = await device({ id: "u_1", edit: true }, { viewport: { width: 1440, height: 900 } });
  await shot(p, "start");
  await p.fill("#who", "Tester");

  // A picture that can be worked: what is done is kept, and a mark on it keeps its state.
  await p.click("text=Heating the hall, a picture to work with");
  await p.check("#close-near");
  await p.click("text=Show the picture");
  const live = p.frameLocator("iframe");
  await live.locator("[name=grant][value=no]").check({ force: true });
  await p.click("button:has-text('Point at a part')");
  await p.waitForTimeout(150);
  await click(p, 430, 500 - (38 + 3 * 10) * 3.85); // the heat pump's line at year 10, with no grant
  await p.keyboard.type("This answers it");
  await p.click(".mark .tags button:has-text('Helped me')");
  await click(p, 800, 170);
  assert.deepEqual(await marked(p), ["The line for the heat pump", "The figures for the repair"]);
  await p.click("button:has-text('Use it')");
  await live.locator("[name=grant][value=yes]").check({ force: true });
  await p.locator(".mark textarea").first().focus();
  await p.waitForTimeout(150);
  assert.ok(await live.locator("[name=grant][value=no]").isChecked(), "going back to a mark puts the picture back as it was");
  await shot(p, "live");
  await p.click("button.go");
  await p.check("#best-yes");
  await p.fill("#ask-learnt", "Where they cross");
  await p.click("text=Done with this set");

  // Still pictures: a named part, a drawn box, and an idea that has no place.
  await p.click("text=The library's new building");
  await p.click("text=Show the first picture");
  for (let i = 0; i < 3; i++) {
    const id = (await p.locator("#scale [aria-current]").textContent()).slice(-1);
    if (id === "B") {
      await click(p, 600, 300);
      await p.mouse.move(...(await place(p, 100, 520)));
      await p.mouse.down();
      await p.mouse.move(...(await place(p, 300, 580)));
      await p.mouse.up();
      await p.selectOption("#byname", "Books standing for days");
      assert.deepEqual(await marked(p), ["The slanting bands from Monday to now", "A place you marked", "Books standing for days"]);
      await shot(p, "marks");
    }
    await p.fill("#main-point", `Main of ${id}`);
    await p.check(i ? "#left-most" : "#left-none");
    await p.click("button.go");
  }
  await p.check("#best-none");
  await p.fill("#why", "typed <b>markup</b>");
  await shot(p, "compare");
  await p.click("text=Done with this set");
  await p.waitForTimeout(1700);
  assert.equal(await p.textContent("#saved"), "Saved");
  let kept = Object.values(await stored(p));
  assert.equal(kept.length, 1);
  assert.equal(kept[0].sets.change.best, "none");
  assert.equal(kept[0].pictures.J.marks[0].state.grant, "no");
  assert.ok(kept[0].pictures.J.did.some(d => d.what === "changed the grant"));
  assert.deepEqual([...kept[0].order.change].sort(), ["A", "B", "C"]);

  // Another person at the same device, who does not replace the first.
  // They cannot come upon anyone's answers until it is given back.
  await p.click("text=Hand this to someone else");
  assert.equal(await p.inputValue("#who"), "");
  for (const t of ["See everyone's answers", "Go back to an earlier review"]) assert.equal(await p.locator(`text=${t}`).count(), 0, t);
  await p.reload();
  await p.waitForSelector(".sets");
  await p.waitForTimeout(300);
  assert.equal(await p.inputValue("#who"), "", "still handed over when the page is opened again");
  assert.equal(await p.locator("text=See everyone's answers").count(), 0);
  await p.fill("#who", "Second");
  await shot(p, "handed");
  await p.click("text=Visits to the pool");
  for (let i = 0; i < 4; i++) await p.click("button.go");
  await p.click("text=Done with this set");
  assert.ok((await p.textContent(".sets")).includes("Looked at. Nothing said yet"));
  await p.click("text=I am finished");
  await p.fill("#heard", "Laughed at the swimmer");
  await shot(p, "end");
  await p.click("text=Take it back");
  assert.equal(await p.inputValue("#who"), "Tester");
  assert.equal(await p.locator("text=See everyone's answers").count(), 1);
  await p.waitForTimeout(1700);
  kept = Object.values(await stored(p));
  assert.deepEqual(kept.map(s => s.who).sort(), ["Second", "Tester"]);
  assert.equal(kept.find(s => s.who === "Second").heard, "Laughed at the swimmer");

  // Everyone's answers, where text stays text.
  await p.goto(`${url}#results`);
  await p.reload();
  await p.waitForSelector(".answers section");
  await p.waitForTimeout(300);
  assert.equal(await p.locator("blockquote b").count(), 0);
  assert.ok((await p.textContent("main")).includes("typed <b>markup</b>"));
  assert.ok((await p.textContent("main")).includes("Written down by the person sitting with them"));
  await shot(p, "answers", true);

  // Another device of the same person goes on with their own last sitting.
  await p.evaluate(() => Object.keys(localStorage).forEach(k => k === "__db" || localStorage.removeItem(k)));
  await p.goto(url);
  await p.reload();
  await p.waitForTimeout(300);
  assert.equal(await p.inputValue("#who"), "Tester");

  // A phone, and someone who may not write: they are told so, and may not read the others.
  const m = await device({ id: "u_2", edit: false, readonly: true }, { viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true });
  await m.tap("text=The library's new building");
  await m.tap("text=Show the first picture");
  await m.waitForTimeout(200);
  await m.touchscreen.tap(...(await place(m, 300, 42)));
  assert.equal((await marked(m)).length, 1);
  await m.waitForTimeout(1500);
  assert.equal(await m.textContent("#saved"), "Kept in this browser only");
  assert.equal(await m.evaluate(() => document.documentElement.scrollWidth), 390);
  await shot(m, "phone", true);
  await m.goto(`${url}#results`);
  await m.reload();
  await m.waitForTimeout(300);
  assert.ok((await m.textContent("main")).startsWith("Only the owner"));

  // What is being typed stays when the store is slow to answer.
  const s = await device({ id: "u_3", edit: true, slow: 1200 }, { viewport: { width: 720, height: 900 }, colorScheme: "dark" });
  await s.click("#who");
  await s.keyboard.type("Slow", { delay: 400 });
  assert.equal(await s.inputValue("#who"), "Slow");
  await shot(s, "dark");

  assert.deepEqual(faults, []);
  await browser.close();
  server.close();
  console.log("The review tool does as it should.");
})().catch(e => {
  console.error(e);
  process.exit(1);
});
