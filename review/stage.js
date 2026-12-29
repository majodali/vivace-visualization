// A picture on the page, and pointing at parts of it.
//
// A still picture is an image; its parts are named boxes from the study file.
// A live one is a page of its own that loads live.js, and tells its parts as
// they are now. In both, what a reviewer points at is a part with a name, or a
// box they draw where nothing has one.

// Builds an element. Text is always text, never markup.
function h(tag, props, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(props || {})) {
    if (v === undefined || v === null || v === false) continue;
    if (k.startsWith("on")) e.addEventListener(k.slice(2), v);
    else if (k in e && typeof v !== "string") e[k] = v;
    else e.setAttribute(k, v === true ? "" : v);
  }
  e.append(...kids.flat(9).filter(x => x !== null && x !== undefined && x !== false));
  return e;
}

function svg(tag, props, ...kids) {
  const e = document.createElementNS("http://www.w3.org/2000/svg", tag);
  for (const [k, v] of Object.entries(props || {})) e.setAttribute(k, v);
  e.append(...kids);
  return e;
}

// opts: marks() -> the marks to show; add(place) when something is pointed at;
// did(what, state) when a live picture is worked; focus(mark) when a mark is
// pressed. Without add, the picture is only looked at.
function Stage(pic, opts) {
  const [W, H] = pic.size;
  const live = pic.kind === "live";
  let parts = pic.parts || [];
  let state = null;
  let mode = live ? "use" : "point"; // use, point, box
  let zoom = 1;
  let from = null;
  let lit = null;
  let unit = 1; // how much larger numbers are drawn where the picture is small

  const overlay = svg("svg", { viewBox: `0 0 ${W} ${H}`, "aria-hidden": "true" });
  const inner = live
    ? h("iframe", { src: pic.src, title: `Picture ${pic.id}`, width: W, height: H })
    : h("img", { src: pic.src, alt: `Picture ${pic.id}`, draggable: false });
  const box = h("div", {}, inner, overlay);
  box.style.aspectRatio = `${W} / ${H}`; // its shape from the first, so that nothing jumps
  const sheet = h("div", { class: "sheet" }, box);

  function size() {
    const fit = sheet.clientWidth;
    if (!fit) return;
    const w = Math.round(zoom === 1 ? fit : Math.max(fit * 1.5, 1100));
    box.style.width = `${w}px`;
    box.style.height = `${(w * H) / W}px`;
    if (live) inner.style.transform = `scale(${w / W})`;
    const was = unit;
    unit = Math.max(1, (W / w) * 0.85);
    if (unit !== was) draw();
  }
  const watch = new ResizeObserver(size);
  watch.observe(sheet);

  const at = e => {
    const r = overlay.getBoundingClientRect();
    const clamp = (v, max) => Math.min(max, Math.max(0, v));
    return [clamp(((e.clientX - r.left) / r.width) * W, W), clamp(((e.clientY - r.top) / r.height) * H, H)];
  };
  const area = p => p.box[2] * p.box[3];
  // How far a point is from a line that is drawn through points.
  const away = ([x, y], line) =>
    Math.min(
      ...line.slice(1).map(([bx, by], i) => {
        const [ax, ay] = line[i];
        const [dx, dy] = [bx - ax, by - ay];
        const t = Math.min(1, Math.max(0, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy || 1)));
        return Math.hypot(x - ax - t * dx, y - ay - t * dy);
      })
    );
  const onLine = p =>
    parts
      .filter(q => q.line)
      .map(q => [away(p, q.line), q])
      .filter(([d]) => d < 10)
      .sort((a, b) => a[0] - b[0])
      .map(([, q]) => q)[0];
  const hit = ([x, y]) =>
    onLine([x, y]) ||
    parts
      .filter(p => !p.line)
      .filter(p => p.box && x >= p.box[0] && y >= p.box[1] && x <= p.box[0] + p.box[2] && y <= p.box[1] + p.box[3])
      .sort((a, b) => area(a) - area(b))[0];
  const span = (a, b) =>
    [Math.min(a[0], b[0]), Math.min(a[1], b[1]), Math.abs(a[0] - b[0]), Math.abs(a[1] - b[1])].map(Math.round);
  const rect = ([x, y, width, height], cls) => svg("rect", { x, y, width, height, class: cls || "", rx: 3 });
  const shape = (m, cls) =>
    m.line ? svg("polyline", { points: m.line.map(p => p.join()).join(" "), class: cls || "" }) : rect(m.box, cls);

  const over = svg("g");
  const pins = svg("g");
  overlay.append(pins, over);

  function draw() {
    const pointing = opts.add && mode !== "use";
    overlay.setAttribute("class", [mode === "use" && "off", pointing && "pointing", mode === "box" && "box"].filter(Boolean).join(" "));
    pins.replaceChildren(
      ...opts
        .marks()
        .map((m, i) => [m, i])
        .filter(([m]) => m.box)
        .map(([m, i]) => {
          const [x, y] = m.line ? m.line[m.line.length >> 1] : m.box;
          const r = 13 * unit;
          const cx = Math.max(r, x);
          const cy = Math.max(r, y);
          const n = svg("text", { x: cx, y: cy + 5 * unit, "font-size": 15 * unit });
          n.textContent = m.n || i + 1;
          const g = svg("g", { class: m === lit ? "pin on" : "pin", "data-tag": m.tag || "" }, shape(m), svg("circle", { cx, cy, r }), n);
          return g;
        })
    );
    for (const b of bar.querySelectorAll("[data-mode]")) b.setAttribute("aria-pressed", String(b.dataset.mode === mode));
    for (const b of bar.querySelectorAll("[data-zoom]")) b.setAttribute("aria-pressed", String(+b.dataset.zoom === zoom));
    hint.textContent = !opts.add ? "" : mode === "use" ? "Work with the picture. To remark on a part, choose Point at a part." : mode === "box" ? "Drag a box around what you mean." : "Press a part to remark on it, or draw a box.";
  }

  if (opts.add) {
    const show = p => over.replaceChildren(...(p ? [shape(p, "over")] : []));
    overlay.addEventListener("pointermove", e => {
      if (from) {
        const b = span(from, at(e));
        show(b[2] + b[3] > 14 ? { box: b } : null);
      } else if (e.pointerType === "mouse" && mode === "point") {
        show(hit(at(e)));
      }
    });
    overlay.addEventListener("pointerleave", () => from || show(null));
    overlay.addEventListener("pointerdown", e => {
      if (e.button || (e.pointerType !== "mouse" && mode !== "box")) return;
      from = at(e);
      overlay.setPointerCapture(e.pointerId);
      e.preventDefault();
    });
    overlay.addEventListener("pointercancel", () => {
      from = null;
      show(null);
    });
    const done = e => {
      const to = at(e);
      const b = from && span(from, to);
      from = null;
      show(null);
      const saw = live ? { state } : {};
      if (b && b[2] > 9 && b[3] > 9) return opts.add({ part: null, box: b, ...saw });
      if (mode === "box") return;
      const p = hit(to);
      if (p) return opts.add(placeOf(p));
      const [x, y] = to;
      opts.add({ part: null, box: [Math.max(0, x - 24), Math.max(0, y - 24), 48, 48].map(Math.round), ...saw });
    };
    overlay.addEventListener("pointerup", e => (from ? done(e) : null));
    // A tap: touch scrolls the page as it should, and only a click marks.
    overlay.addEventListener("click", e => {
      if (e.pointerType && e.pointerType !== "mouse" && mode === "point") done(e);
    });
  }

  // Where a named part is now, to be kept with a remark.
  function placeOf(p) {
    const place = { part: p.name, box: p.box ? p.box.slice() : null };
    if (p.line) place.line = p.line;
    if (live) place.state = state;
    return place;
  }

  function heard(e) {
    if (!inner.isConnected) return removeEventListener("message", heard);
    if (e.source !== inner.contentWindow || !e.data || typeof e.data !== "object") return;
    const { review: kind, what, state: s } = e.data;
    if (kind !== "ready" && kind !== "did") return;
    const nums = (a, n) => Array.isArray(a) && a.length === n && a.every(Number.isFinite);
    const ok = p => p && typeof p.name === "string" && nums(p.box, 4) && (!p.line || (Array.isArray(p.line) && p.line.every(q => nums(q, 2))));
    parts = (Array.isArray(e.data.parts) ? e.data.parts : []).filter(ok);
    state = s === undefined ? null : JSON.parse(JSON.stringify(s));
    if (opts.parts) opts.parts(parts);
    if (kind === "did" && opts.did) opts.did(String(what).slice(0, 80), state);
  }
  const say = m => live && inner.contentWindow && inner.contentWindow.postMessage(m, "*");
  if (live) {
    addEventListener("message", heard);
    inner.addEventListener("load", () => say({ review: "hello" }));
  }

  const press = (label, attrs, onclick) => h("button", { type: "button", ...attrs, onclick }, label);
  const setMode = m => {
    mode = m;
    if (m !== "use") say({ review: "hello" });
    draw();
  };
  const hint = h("span");
  const bar = h(
    "div",
    { class: "tools" },
    hint,
    h(
      "span",
      { class: "row" },
      opts.add &&
        h(
          "span",
          { class: "seg", role: "group", "aria-label": "What clicking does" },
          live && press("Use it", { "data-mode": "use" }, () => setMode("use")),
          press("Point at a part", { "data-mode": "point" }, () => setMode("point")),
          press("Draw a box", { "data-mode": "box" }, () => setMode("box"))
        ),
      h(
        "span",
        { class: "seg", role: "group", "aria-label": "Size" },
        press("Fit", { "data-zoom": 1 + "" }, () => ((zoom = 1), size(), draw())),
        press("Larger", { "data-zoom": 2 + "" }, () => ((zoom = 2), size(), draw()))
      )
    )
  );

  draw();
  return {
    el: h("div", { class: "look" }, sheet, bar),
    draw,
    placeOf,
    get parts() {
      return parts;
    },
    get state() {
      return state;
    },
    // Show a mark: put a live picture back as it was, and light the box.
    light(m) {
      lit = m;
      if (live && m) {
        if (m.state) say({ review: "set", state: m.state });
        setMode("point");
      } else draw();
    },
  };
}
