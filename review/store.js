// Where a reviewer's answers are kept.
//
// A sitting is one person going through a study once. Several people may sit
// at one device, so an account can have several. Every change is kept in this
// browser at once, and sent to the page's shared store when there is one and
// this viewer may write to it:
//
//   reviews/<account id> = { study, sittings: { <sitting id>: sitting } }
//
// The rules the page declares let each account write its own document, and the
// owner and editors read them all.
const Store = (() => {
  const KEY = "vivace-review";
  let mine = {}; // sitting id -> sitting
  let current = null;
  let study = null;
  let ref = null; // this account's document, once it is known
  let db = null;
  let editor = false;
  let waiting = new Set();
  let sending = false;
  let timer = 0;
  let tell = () => {};

  const local = {
    read() {
      try {
        return JSON.parse(localStorage.getItem(`${KEY}:${study.id}`)) || {};
      } catch {
        return {};
      }
    },
    write() {
      try {
        localStorage.setItem(`${KEY}:${study.id}`, JSON.stringify({ mine, current }));
        return true;
      } catch {
        return false;
      }
    },
  };

  const newer = (a, b) => (!a ? b : !b ? a : (b.changed || "") > (a.changed || "") ? b : a);

  async function send() {
    if (sending || !ref || !waiting.size) return;
    sending = true;
    const ids = [...waiting];
    waiting = new Set();
    const body = which => ({
      study: study.id,
      sittings: Object.fromEntries(which.map(id => [id, JSON.parse(JSON.stringify(mine[id]))])),
    });
    try {
      // update keeps the other sittings of this account; it needs the document
      // to exist. When it does not, all that this browser has goes into a new one.
      await ref.update(body(ids)).catch(e => {
        const missing = e && (e.code === "invalid_argument" || e.code === "not_found");
        if (missing) return ref.set(body(Object.keys(mine).filter(id => mine[id].changed)));
        throw e;
      });
      tell("Saved");
    } catch (e) {
      const code = e && e.code;
      if (code === "unavailable" || code === "resource_exhausted") {
        for (const id of ids) waiting.add(id);
        tell("Not sent yet. Trying again");
        clearTimeout(timer);
        timer = setTimeout(send, 5000 + Math.random() * 4000);
      } else {
        ref = null;
        tell("Kept in this browser only");
      }
    } finally {
      sending = false;
      if (waiting.size && ref) {
        clearTimeout(timer);
        timer = setTimeout(send, 1500);
      }
    }
  }

  const within = (ms, p) => Promise.race([p, new Promise(done => setTimeout(done, ms, null))]);

  return {
    // Opens what this browser has at once. What the shared store has comes
    // later, through `more`.
    open(s, onstatus, more) {
      study = s;
      tell = onstatus;
      const l = local.read();
      mine = l.mine || {};
      current = mine[l.current] ? l.current : null;
      if (!window.claude || !window.claude.use) {
        editor = true; // opened as files, on the machine of whoever runs the study
        return;
      }
      (async () => {
        const [d, user] = await Promise.all([window.claude.use("db"), window.claude.use("user")]);
        db = d;
        editor = user ? await user.canEdit() : false;
        const id = user && (await user.id());
        if (!db || !id) return more();
        const doc = db.doc(`reviews/${id}`);
        const snap = await within(10000, doc.get()).catch(() => null);
        const theirs = (snap && snap.exists && snap.data().sittings) || {};
        for (const [k, v] of Object.entries(theirs)) {
          mine[k] = newer(mine[k], JSON.parse(JSON.stringify(v)));
        }
        ref = doc;
        // A sitting nobody has touched is nothing yet: go on with this person's
        // own last one, and never with one they handed to somebody else.
        const fresh = mine[current];
        const last = this.own;
        if (fresh && !fresh.changed && !fresh.handed && last && last !== fresh) {
          delete mine[current];
          current = last.id;
        }
        for (const k of Object.keys(mine)) {
          if (!mine[k].changed) continue;
          if (!theirs[k] || (mine[k].changed || "") > (theirs[k].changed || "")) waiting.add(k);
        }
        local.write();
        send();
        more();
      })().catch(more);
    },
    get editor() {
      return editor;
    },
    get sitting() {
      return mine[current] || null;
    },
    // The last sitting that was not handed to somebody else.
    get own() {
      const list = Object.values(mine).filter(s => !s.handed);
      return list.sort((a, b) => ((a.changed || "") < (b.changed || "") ? 1 : -1))[0] || null;
    },
    get all() {
      return Object.values(mine);
    },
    begin(sitting) {
      mine[sitting.id] = sitting;
      current = sitting.id;
      local.write();
    },
    choose(id) {
      if (mine[id]) current = id;
      local.write();
    },
    restore(sitting) {
      if (!sitting || !sitting.id) return;
      mine[sitting.id] = newer(mine[sitting.id], sitting);
      current = sitting.id;
    },
    touch() {
      const s = mine[current];
      s.changed = new Date().toISOString();
      const kept = local.write();
      waiting.add(s.id);
      if (ref) {
        tell("Saving…");
        clearTimeout(timer);
        timer = setTimeout(send, 1200);
      } else tell(kept ? "Kept in this browser only" : "Not kept: copy your answers before you leave");
    },
    // Every sitting this viewer may read, with this browser's own on top.
    async everyone() {
      const out = {};
      if (db) {
        const snap = await db.collection("reviews").limit(1000).get();
        for (const d of snap.docs) {
          const data = d.data();
          if (data.study !== study.id) continue;
          for (const [k, v] of Object.entries(data.sittings || {})) out[k] = v;
        }
      }
      for (const [k, v] of Object.entries(mine)) out[k] = newer(out[k], v);
      return Object.values(out);
    },
  };
})();
