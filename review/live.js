// What a live picture loads so that the review tool can work with it.
//
// In the picture: give each thing a reviewer might point at a
// data-part="its name", and data-line as well when it is a drawn line, which
// is then pointed at along its length and not by its box; call review.did(what, state) when the viewer has done
// something; and set review.onset = state => ... so that a state can be shown
// again. The picture works by itself too: with no tool around it, nothing is
// sent.
(() => {
  const host = window.parent !== window ? window.parent : null;
  const send = m => host && host.postMessage(m, "*");
  const parts = () =>
    [...document.querySelectorAll("[data-part]")]
      .map(e => {
        const r = e.getBoundingClientRect();
        const part = { name: e.dataset.part, box: [r.left, r.top, r.width, r.height].map(Math.round) };
        if ("line" in e.dataset) {
          const long = e.getTotalLength();
          part.line = Array.from({ length: 33 }, (_, i) => {
            const p = e.getPointAtLength((long * i) / 32).matrixTransform(e.getScreenCTM());
            return [Math.round(p.x), Math.round(p.y)];
          });
        }
        return part;
      })
      .filter(p => p.box[2] > 0 && p.box[3] > 0);
  const review = {
    state: {},
    onset: null,
    did(what, state) {
      review.state = state;
      send({ review: "did", what, state, parts: parts() });
    },
  };
  window.review = review;
  addEventListener("message", e => {
    if (!host || e.source !== host || !e.data) return;
    if (e.data.review === "hello") send({ review: "ready", parts: parts(), state: review.state });
    if (e.data.review === "set" && review.onset) {
      review.onset(e.data.state);
      review.state = e.data.state;
      send({ review: "ready", parts: parts(), state: review.state });
    }
  });
})();
