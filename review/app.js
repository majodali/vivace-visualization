// The review itself: what is asked, and in what order.
//
// A set is one need, one person it is for, and one or more pictures made for it.
// Each picture is looked at by itself first. Only then are they weighed against
// each other, and "none of them did the job" can be said.
{
  const TAGS = [
    ["helped", "Helped me"],
    ["way", "Got in the way"],
    ["unclear", "Unclear"],
    ["mislead", "Could mislead"],
    ["unneeded", "Not needed"],
  ];
  const CLOSE = [
    ["in", "I work in it"],
    ["near", "I know something of it"],
    ["out", "It is new to me"],
  ];
  const LEFT = [
    ["none", "Nothing: I could see it"],
    ["some", "A little"],
    ["most", "Most of it"],
    ["all", "All of it, or I could not tell"],
  ];
  const LEFT_YOU = {
    none: "It left you nothing to work out",
    some: "It left you a little to work out",
    most: "It left you most of it to work out",
    all: "It left you all of it, or you could not tell",
  };
  const WORDS = [
    ["yes", "Yes"],
    ["no", "No"],
    ["unsure", "Not sure"],
  ];
  const WHOLE = "The picture as a whole";

  const $ = id => document.getElementById(id);
  const main = $("main");
  let study = null;
  // i: 0 the setting, then a picture each, then the weighing. end: a sitting that
  // was handed over is finished.
  const START = { set: null, i: 0, end: false };
  let at = START;
  let stage = null;
  let clock = 0;

  const label = (list, v) => (list.find(x => x[0] === v) || [, ""])[1];
  const setOf = id => study.sets.find(s => s.id === id);
  const picOf = (set, id) => set.pictures.find(p => p.id === id);
  const blank = p => ({ main: "", left: null, wants: "", marks: [], did: [], open: 0, first: null, id: p });

  // A sitting that is handed over is somebody else's, at this person's device:
  // earlier sittings and everyone's answers are out of its sight.
  function begin(handed = false) {
    const id = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 7)}`;
    Store.begin({ id, v: 1, study: study.id, studyVersion: study.version, who: "", began: new Date().toISOString(), changed: "", order: {}, sets: {}, pictures: {}, rest: "", handed, heard: "" });
  }
  function handOver() {
    begin(true);
    at = START;
    draw();
    scrollTo(0, 0);
  }
  function takeBack() {
    if (Store.own) Store.choose(Store.own.id);
    else begin();
    at = START;
    draw();
    scrollTo(0, 0);
  }
  function answers(setId) {
    const s = Store.sitting;
    return (s.sets[setId] = s.sets[setId] || { close: null, best: null, why: "", words: null, ask: {}, done: false });
  }
  const seen = id => (Store.sitting.pictures[id] = Store.sitting.pictures[id] || blank(id));
  function order(set) {
    const s = Store.sitting;
    if (!s.order[set.id]) {
      const ids = set.pictures.map(p => p.id);
      if (set.shuffle) for (let i = ids.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [ids[i], ids[j]] = [ids[j], ids[i]];
      }
      s.order[set.id] = ids;
    }
    return s.order[set.id];
  }

  // ---- Pieces of a form

  let mic = null; // { d, field, button }
  function write(id, value, oninput, rows = 3, hint) {
    const t = h("textarea", { id, rows, placeholder: hint });
    t.value = value || "";
    t.style.minHeight = `calc(${rows * 1.5}em + 24px)`;
    t.addEventListener("input", () => oninput(t.value));
    const b = h("button", { type: "button", class: "mic", "aria-pressed": "false" }, "Speak");
    b.addEventListener("click", () => {
      if (!mic) return;
      if (mic.d.active()) {
        const same = mic.field === t;
        mic.d.stop();
        if (same) return;
      }
      mic.field = t;
      mic.button = b;
      mic.d.start().catch(e => {
        if (e && (e.code === "not_granted" || e.code === "unavailable")) document.body.classList.remove("can-dictate");
      });
    });
    return h("span", { class: "write" }, t, b);
  }
  const ask = (id, text, value, oninput, opts = {}) =>
    h("div", { class: "q" }, h("label", { for: id }, text), opts.note && h("small", {}, opts.note), write(id, value, oninput, opts.rows, opts.hint));
  function pick(name, text, list, value, onpick) {
    return h(
      "fieldset",
      { class: "q" },
      h("legend", {}, text),
      h("div", { class: "pick" }, list.map(([v, t]) => h("label", {}, h("input", { type: "radio", name, id: `${name}-${v}`, value: v, checked: v === value, onchange: () => onpick(v) }), h("span", {}, t))))
    );
  }

  // ---- Going from one place to the next

  function go(set, i) {
    leave();
    at = { set, i, end: false };
    try {
      if (location.hash) history.replaceState(null, "", location.pathname + location.search);
    } catch {
      /* the page may not change its address here */
    }
    draw();
    scrollTo(0, 0);
  }
  function leave() {
    clearInterval(clock);
    stage = null;
    if (mic && mic.d.active()) mic.d.stop();
  }

  function scale() {
    const nav = $("scale");
    if (!at.set || location.hash === "#results") return nav.replaceChildren();
    const set = setOf(at.set);
    const n = set.pictures.length;
    const names = ["The setting", ...order(set).map(id => `Picture ${id}`), n > 1 ? "Compare" : "Sum up"];
    nav.replaceChildren(...names.map((t, i) => h("button", { type: "button", "aria-current": i === at.i ? "step" : null, onclick: () => go(at.set, i) }, t)));
  }

  function draw() {
    scale();
    $("study").textContent = at.set && location.hash !== "#results" ? setOf(at.set).name : "Picture review";
    if (location.hash === "#results") return results();
    if (at.end) return end();
    if (!at.set) return start();
    const set = setOf(at.set);
    if (at.i === 0) return setting(set);
    if (at.i > set.pictures.length) return weigh(set);
    look(set, picOf(set, order(set)[at.i - 1]));
  }

  // Whether nothing at all has been said about a set.
  function silent(s, set) {
    const a = s.sets[set.id];
    const pics = set.pictures.map(p => s.pictures[p.id]).filter(Boolean);
    return !(a.close || a.best || a.why || a.words || Object.values(a.ask).some(Boolean) || pics.some(p => p.main || p.left || p.wants || p.marks.length));
  }

  function end() {
    const s = Store.sitting;
    main.replaceChildren(
      h(
        "div",
        { class: "start" },
        h("header", {}, h("h1", {}, "Thank you"), h("p", {}, "That is everything. Please give this back to the person who handed it to you.")),
        h("div", { class: "row" }, h("button", { type: "button", class: "quiet", onclick: () => go(null, 0) }, "I want to change something")),
        h(
          "div",
          { class: "choose panel" },
          ask("heard", "For the person who handed it over: what did they say or do that is not in their answers?", s.heard, v => ((s.heard = v), Store.touch()), { rows: 7, note: "This is kept apart from their own words, as yours." }),
          h("div", { class: "row" }, h("button", { type: "button", class: "go", onclick: handOver }, "Hand it to the next person"), h("button", { type: "button", class: "quiet", onclick: takeBack }, "Take it back"), copier("Copy these answers", () => plain([s])))
        )
      )
    );
  }

  function start() {
    const s = Store.sitting;
    const how = set => {
      const a = s.sets[set.id];
      if (a && silent(s, set)) return "Looked at. Nothing said yet";
      if (a && a.done) return "Done. Open to change it";
      if (a) return "Begun";
      return set.pictures.length === 1 ? "1 picture" : `${set.pictures.length} pictures`;
    };
    const begun = Object.keys(s.sets).length > 0;
    const others = s.handed ? [] : Store.all.filter(x => x.id !== s.id && Object.keys(x.sets).length);
    main.replaceChildren(
      h(
        "div",
        { class: "start" },
        h("header", {}, h("h1", {}, study.title), h("p", {}, study.about)),
        h(
          "div",
          { class: "q who" },
          h("label", { for: "who" }, "Who is reviewing?"),
          h("small", {}, "A name or a code, shown beside your answers. It can stay empty."),
          (() => {
            const i = h("input", { type: "text", id: "who", autocomplete: "off", maxlength: "60" });
            i.value = s.who;
            i.addEventListener("input", () => ((s.who = i.value), Store.touch()));
            return i;
          })()
        ),
        h(
          "div",
          { class: "choose" },
          h("h2", { class: "small" }, "Take the sets in any order, and as many as you like. Leave out any question."),
          h("div", { class: "sets" }, study.sets.map(set => h("button", { type: "button", onclick: () => go(set.id, 0) }, h("b", {}, set.name), h("small", {}, how(set)))))
        ),
        begun && ask("rest", "Anything else, about the pictures or about this way of asking?", s.rest, v => ((s.rest = v), Store.touch())),
        s.handed
          ? h("div", { class: "row" }, h("button", { type: "button", class: begun ? "go" : "quiet", onclick: () => ((s.ended = new Date().toISOString()), Store.touch(), (at = { ...START, end: true }), draw(), scrollTo(0, 0)) }, "I am finished"))
          : h("div", { class: "row" }, begun && copier("Copy my answers", () => plain([s])), begun && saver(() => [s]), h("button", { type: "button", class: "quiet", onclick: handOver }, "Hand this to someone else")),
        others.length > 0 &&
          h(
            "div",
            { class: "q" },
            h("label", { for: "whose" }, "Go back to an earlier review"),
            (() => {
              const sel = h("select", { id: "whose" }, h("option", { value: "" }, "Choose one"), others.map(o => h("option", { value: o.id }, `${o.who || "No name"}, ${day(o.began)}`)));
              sel.addEventListener("change", () => sel.value && (Store.choose(sel.value), draw()));
              return sel;
            })()
          ),
        h("p", { class: "small" }, "What is kept: your answers, what you mark, how long each picture was open, and what you did with a picture that can be worked. The owner of this page and its editors can read it. " + (s.handed ? "The person with you may also write down what you say or do. Give a code in place of your name if you like." : "If the line at the top says that your answers are kept in this browser only, copy them at the end and send them to whoever asked you.")),
        Store.editor && !s.handed && h("div", { class: "row" }, h("button", { type: "button", class: "quiet", onclick: () => (location.hash = "results") }, "See everyone's answers"))
      )
    );
  }
  const day = iso => new Date(iso).toLocaleString([], { dateStyle: "medium", timeStyle: "short" });

  function setting(set) {
    const a = answers(set.id);
    main.replaceChildren(
      h(
        "div",
        { class: "about" },
        h("h1", {}, set.scene),
        h(
          "div",
          { class: "panel" },
          pick("close", "How close are you to this subject, in your own life?", CLOSE, a.close, v => ((a.close = v), Store.touch())),
          h("p", { class: "small" }, set.pictures.length > 1 ? "You will see the pictures one at a time, and then together. Read each as that person would." : "Read the picture as that person would."),
          h("div", { class: "row" }, h("button", { type: "button", class: "go", onclick: () => go(set.id, 1) }, set.pictures.length > 1 ? "Show the first picture" : "Show the picture"))
        )
      )
    );
  }

  function look(set, pic) {
    const a = seen(pic.id);
    answers(set.id);
    const entered = performance.now();
    const change = () => {
      if (a.first === null) a.first = Math.round((performance.now() - entered) / 1000);
      Store.touch();
    };
    clock = setInterval(() => document.hidden || (a.open += 1), 1000);

    const list = h("div", { class: "marks" });
    let lit = null;
    const light = m => {
      lit = m;
      stage.light(m);
      for (const c of list.children) c.classList.toggle("on", c.mark === m);
    };
    function card(m) {
      const num = h("span", { class: "num" });
      const c = h(
        "div",
        { class: "mark", "data-tag": m.tag || "" },
        h("header", {}, num, h("b", {}, m.part || "A place you marked"), h("button", { type: "button", onclick: () => ((a.marks = a.marks.filter(x => x !== m)), c.remove(), number(), light(null), change()) }, "Remove")),
        h(
          "div",
          { class: "tags", role: "group", "aria-label": "What it did" },
          TAGS.map(([v, t]) =>
            h("button", { type: "button", "data-tag": v, "aria-pressed": String(m.tag === v), onclick: e => {
              m.tag = m.tag === v ? null : v;
              c.dataset.tag = m.tag || "";
              for (const b of c.querySelectorAll(".tags button")) b.setAttribute("aria-pressed", String(b.dataset.tag === m.tag));
              light(m);
              change();
            } }, t)
          )
        ),
        write(`note-${m.id}`, m.note, v => ((m.note = v), change()), 2, "Say more, if you like")
      );
      c.mark = m;
      c.addEventListener("focusin", () => lit === m || light(m));
      return c;
    }
    const number = () => [...list.children].forEach((c, i) => (c.querySelector(".num").textContent = i + 1));
    function add(place) {
      const same = place.part && a.marks.find(m => m.part === place.part && JSON.stringify(m.state) === JSON.stringify(place.state));
      const m = same || { id: Math.random().toString(36).slice(2, 8), tag: null, note: "", ...place };
      if (!same) {
        a.marks.push(m);
        list.append(card(m));
        number();
        change();
      }
      light(m);
      const c = [...list.children].find(x => x.mark === m);
      c.querySelector("textarea").focus({ preventScroll: true });
      c.scrollIntoView({ block: "nearest" });
    }

    const byName = h("select", { id: "byname", "aria-label": "Or choose a part by its name" });
    const names = parts =>
      byName.replaceChildren(h("option", { value: "" }, "Or choose a part by its name"), h("option", {}, WHOLE), ...parts.map(p => h("option", {}, p.name)));
    byName.addEventListener("change", () => {
      const p = stage.parts.find(x => x.name === byName.value);
      if (byName.value) add(p ? stage.placeOf(p) : { part: byName.value, box: null });
      byName.value = "";
    });

    stage = Stage(pic, {
      marks: () => a.marks,
      add,
      parts: names,
      did(what, state) {
        a.did.push({ at: Math.round((performance.now() - entered) / 1000), what, state });
        if (a.did.length > 80) a.did.splice(40, 1);
        change();
      },
    });
    names(stage.parts);
    list.replaceChildren(...a.marks.map(card));
    number();
    stage.draw();

    const last = at.i === set.pictures.length;
    main.replaceChildren(
      h(
        "div",
        { class: "work" },
        stage.el,
        h(
          "div",
          { class: "panel" },
          ask("main-point", "What is the main thing it tells you?", a.main, v => ((a.main = v), change()), { rows: 2 }),
          pick("left", "How much did it leave you to work out for yourself?", LEFT, a.left, v => ((a.left = v), change())),
          h("div", { class: "q" }, h("h2", {}, "What helped, and what did not?"), h("small", {}, "Point at parts of the picture."), list, byName),
          ask("wants", "What did you need that is not there?", a.wants, v => ((a.wants = v), change()), { rows: 2 }),
          h("div", { class: "row" }, h("button", { type: "button", class: "go", onclick: () => go(set.id, at.i + 1) }, !last ? "Next picture" : set.pictures.length > 1 ? "Compare them" : "Sum up"))
        )
      )
    );
  }

  function enlarge(pic, marks) {
    const s = Stage(pic, { marks: () => marks });
    $("bigstage").replaceChildren(s.el);
    $("big").showModal();
  }

  function weigh(set) {
    const a = answers(set.id);
    const many = set.pictures.length > 1;
    const ids = order(set);
    const best = many
      ? [...ids.map(id => [id, `Picture ${id}`]), ["any", "Any of them would do"], ["none", "None of them did the job"]]
      : [["yes", "Yes"], ["changed", "Yes, if it were changed"], ["no", "No"]];
    main.replaceChildren(
      h(
        "div",
        { class: many ? "answers" : "about" },
        many
          ? h("div", { class: "trio" }, ids.map(id => {
              const p = picOf(set, id), s = seen(id);
              return h("button", { type: "button", onclick: () => enlarge(p, s.marks) },
                p.kind === "live" ? h("span", { class: "blank" }, "Open it to work with it") : h("img", { src: p.src, alt: `Picture ${id}` }),
                h("b", {}, `Picture ${id}`),
                h("span", { class: "small" }, LEFT_YOU[s.left] || "You have not said how much it left you to work out"));
            }))
          : h("h1", {}, set.scene),
        h(
          "div",
          { class: many ? "about" : "panel" },
          h("div", { class: "panel" }, pick("best", many ? "Which would you most want to be sent?" : "Would you want to be sent this?", best, a.best, v => ((a.best = v), Store.touch())), pick("words", "Would a few sentences or a table have served you better?", WORDS, a.words, v => ((a.words = v), Store.touch()))),
          h(
            "div",
            { class: "panel" },
            ask("why", many ? "Why? What made the difference, or what was missing from them all?" : "Why?", a.why, v => ((a.why = v), Store.touch()), { rows: 5 }),
            (set.ask || []).map(q => ask(`ask-${q.id}`, q.text, a.ask[q.id], v => ((a.ask[q.id] = v), Store.touch()))),
            h("div", { class: "row" }, h("button", { type: "button", class: "go", onclick: () => ((a.done = true), Store.touch(), go(null, 0)) }, "Done with this set"))
          )
        )
      )
    );
  }

  // ---- Taking answers away

  const tidy = s => {
    const out = JSON.parse(JSON.stringify(s));
    for (const p of Object.values(out.pictures)) for (const m of p.marks) delete m.line;
    return out;
  };
  const plain = list => JSON.stringify({ study: study.id, version: study.version, sittings: list.map(tidy) }, null, 1);
  function copier(text, make) {
    const b = h("button", { type: "button", class: "quiet" }, text);
    b.addEventListener("click", async () => {
      const t = make();
      try {
        await navigator.clipboard.writeText(t);
        b.textContent = "Copied";
      } catch {
        const box = h("textarea", { rows: 8, "aria-label": "Your answers, to copy", readOnly: true });
        box.value = t;
        b.after(box);
        box.select();
        b.textContent = "Copy it from the box";
      }
      setTimeout(() => (b.textContent = text), 4000);
    });
    return b;
  }
  let files = null;
  const saver = make =>
    files && h("button", { type: "button", class: "quiet", onclick: () => files.save({ filename: `${study.id}-answers.json`, data: plain(make()) }).catch(() => {}) }, "Save as a file");

  // ---- Reading everyone's answers

  async function results() {
    if (!Store.editor) {
      main.replaceChildren(h("p", {}, "Only the owner of this page and its editors can read everyone's answers."), h("p", {}, h("button", { type: "button", class: "quiet", onclick: () => go(null, 0) }, "Back to reviewing")));
      return;
    }
    main.replaceChildren(h("p", { class: "wait" }, "Reading the answers…"));
    let all;
    try {
      all = await Store.everyone();
    } catch {
      main.replaceChildren(h("p", {}, "The answers cannot be read just now. Close this page and open it again in a minute."), h("p", {}, h("button", { type: "button", class: "quiet", onclick: () => go(null, 0) }, "Back to reviewing")));
      return;
    }
    if (location.hash !== "#results") return;
    all = all.filter(s => Object.keys(s.sets).length).sort((x, y) => (x.began < y.began ? -1 : 1));
    all.forEach((s, i) => (s.name = s.who || `Reviewer ${i + 1}`));
    let only = "";
    const body = h("div", { class: "answers" });
    const sel = h("select", { id: "only", "aria-label": "Whose answers" }, h("option", { value: "" }, `Everyone (${all.length})`), all.map(s => h("option", { value: s.id }, s.name)));
    sel.style.width = "auto";
    sel.addEventListener("change", () => ((only = sel.value), fill()));
    main.replaceChildren(
      h("div", { class: "answers" },
        h("div", { class: "row" }, h("h1", {}, "What reviewers said"), sel, copier("Copy these answers", () => plain(chosen())), saver(() => chosen()), h("button", { type: "button", class: "quiet", onclick: () => go(null, 0) }, "Back to reviewing")),
        body)
    );
    const chosen = () => all.filter(s => !only || s.id === only);
    const quote = (text, by) => h("div", {}, h("blockquote", {}, text), h("cite", {}, by));
    const said = (title, list) => list.length > 0 && h("div", {}, h("h3", {}, title), h("div", { class: "said" }, list.map(([t, by]) => quote(t, by))));
    const bars = (title, list, values) => {
      const n = values.length;
      return n > 0 && h("div", {}, h("h3", {}, title), h("div", { class: "bars" }, list.flatMap(([v, t]) => {
        const k = values.filter(x => x === v).length;
        const i = h("i");
        i.style.setProperty("--w", `${(k / n) * 100}%`);
        return [h("span", {}, t), i, h("span", {}, String(k))];
      })));
    };
    function fill() {
      const list = chosen();
      const text = (get, extra) => list.map(s => [get(s), extra && extra(s) ? `${s.name} (${extra(s)})` : s.name]).filter(([t]) => t && t.trim());
      if (!list.length) return body.replaceChildren(h("p", {}, "Nobody has answered yet."));
      const rest = said("Said about it all", text(s => s.rest));
      const heard = said("Written down by the person sitting with them", text(s => s.heard));
      body.replaceChildren(
        ...[rest, heard].filter(Boolean),
        ...study.sets.map(set => {
          const here = list.filter(s => s.sets[set.id]);
          if (!here.length) return h("section", {}, h("h2", {}, set.name), h("p", { class: "small" }, "Nobody has answered this set yet."));
          const many = set.pictures.length > 1;
          const best = many ? [...set.pictures.map(p => [p.id, `Picture ${p.id}`]), ["any", "Any would do"], ["none", "None did the job"]] : [["yes", "Yes"], ["changed", "Yes, if changed"], ["no", "No"]];
          const got = k => here.map(s => s.sets[set.id][k]).filter(Boolean);
          const closeness = s => label(CLOSE, (s.sets[set.id] || {}).close);
          return h("section", {}, h("h2", {}, set.name),
            h("div", { class: "trio" },
              bars(many ? "Most want to be sent" : "Want to be sent this", best, got("best")),
              bars("Words or a table instead", WORDS, got("words")),
              said("Why", text(s => (s.sets[set.id] || {}).why, closeness)),
              (set.ask || []).map(q => said(q.text, text(s => ((s.sets[set.id] || {}).ask || {})[q.id])))),
            set.pictures.map(p => picture(p, here)));
        })
      );
    }
    function picture(p, here) {
      const got = here.map(s => [s, s.pictures[p.id]]).filter(([, a]) => a);
      if (!got.length) return h("p", { class: "small" }, `Picture ${p.id}: no answers.`);
      const marks = got.flatMap(([s, a]) => (a.marks || []).map(m => ({ ...m, by: s.name }))).map((m, i) => ({ ...m, n: i + 1 }));
      const st = Stage(p, { marks: () => marks });
      const texts = k => got.map(([s, a]) => [a[k], s.name]).filter(([t]) => t && t.trim());
      const worked = got.filter(([, a]) => (a.did || []).length);
      return h("div", { class: "work" }, st.el,
        h("div", { class: "panel" },
          h("h2", {}, `Picture ${p.id}`),
          said("The main thing it told them", texts("main")),
          bars("Left them to work out", LEFT, got.map(([, a]) => a.left).filter(Boolean)),
          marks.length > 0 && h("div", {}, h("h3", {}, "What they marked"), h("div", { class: "said" }, marks.map(m =>
            h("button", { type: "button", "data-tag": m.tag || "", onclick: () => st.light(m) },
              h("b", {}, `${m.n}. ${m.part || "A place they marked"} `), m.tag && h("span", { class: "tag" }, label(TAGS, m.tag)),
              m.note && h("blockquote", {}, m.note), h("cite", {}, m.by))))),
          said("Needed, and not there", texts("wants")),
          worked.length > 0 && said("What they did with it", worked.map(([s, a]) => [
            Object.entries(a.did.reduce((t, d) => ((t[d.what] = (t[d.what] || 0) + 1), t), {})).map(([w, n]) => `${w}, ${n} time${n === 1 ? "" : "s"}`).join("; "), s.name]))));
    }
    fill();
  }

  // ---- Opening

  addEventListener("hashchange", () => {
    if (!study) return;
    leave();
    if (location.hash !== "#results") at = START;
    draw();
  });

  async function open(kept) {
    try {
      const r = await fetch("study.json");
      if (!r.ok) throw new Error(r.status);
      study = await r.json();
    } catch {
      main.replaceChildren(h("p", {}, "The pictures could not be loaded. Close this page and open it again."));
      return;
    }
    let shown = null;
    Store.open(study, t => ($("saved").textContent = t), () => {
      // The shared store has answered. What is on the page stays, and what is
      // being typed in it, unless the sitting is now another.
      if (!Store.sitting) begin();
      const typing = document.activeElement && document.activeElement.matches("input, textarea");
      if (Store.sitting !== shown || (!at.set && !typing)) draw();
    });
    if (kept && kept.sitting && kept.sitting.study === study.id) {
      Store.restore(kept.sitting);
      if (kept.at && (!kept.at.set || setOf(kept.at.set))) at = kept.at;
    }
    if (!Store.sitting) begin();
    shown = Store.sitting;
    draw();
    if (!window.claude || !window.claude.use) return;
    window.claude.use("dictation").then(d => {
      if (!d) return;
      mic = { d, field: null, button: null };
      document.body.classList.add("can-dictate");
      d.onFinal(({ text }) => {
        const f = mic.field;
        if (!f || !f.isConnected) return;
        f.value = f.value ? f.value + text : text.trimStart();
        f.dispatchEvent(new Event("input"));
      });
      d.onState(({ state }) => {
        if (!mic.button) return;
        mic.button.setAttribute("aria-pressed", String(state !== "idle"));
        mic.button.textContent = state === "idle" ? "Speak" : state === "listening" ? "Listening. Stop" : "Wait…";
      });
    }, () => {});
    window.claude.use("downloads").then(d => ((files = d), at.set || draw()), () => {});
  }

  const hot = window.claude && window.claude.hot;
  if (hot && hot.snapshot) hot.snapshot(() => ({ sitting: Store.sitting, at }));
  if (hot && hot.ready) hot.ready(open);
  else open(hot && hot.data);
}
