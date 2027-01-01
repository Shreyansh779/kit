// Runs in the browser, which can measure paths. Works out where a kit and its loose parts sit in a 342 by 292 frame.
function layout(svg, parts) {
  const W = 342, H = 292, EDGE = 13.5, GAP = 10;
  svg.replaceChildren();
  const ps = parts.map((p) => {
    const hit = document.createElementNS('http://www.w3.org/2000/svg', 'path');
    hit.setAttribute('d', p.d); if (p.line) for (const [k, v] of Object.entries({ 'stroke-width': p.line, 'stroke-linecap': 'round', 'stroke-linejoin': 'round' })) hit.setAttribute(k, v);
    svg.append(hit);
    const b = hit.getBBox(), m = p.line / 2;
    return { hit, line: p.line, x: b.x - m, y: b.y - m, w: b.width + p.line, h: b.height + p.line };
  });
  const x0 = Math.min(...ps.map((p) => p.x)), y0 = Math.min(...ps.map((p) => p.y));
  const w = Math.max(...ps.map((p) => p.x + p.w)) - x0, h = Math.max(...ps.map((p) => p.y + p.h)) - y0;
  const wide = w / h >= 1.2, s = wide ? Math.min(262 / w, 150 / h) : Math.min(200 / w, 244 / h);
  const centred = (k) => ({ at: [W / 2 - (x0 + w / 2) * k, H / 2 - (y0 + h / 2) * k], scale: k });

  // Loose parts hang next to where they belong: above and below a wide thing, left and right of a tall one.
  const [along, across, aw, cw] = wide ? ['x', 'y', 'w', 'h'] : ['y', 'x', 'h', 'w'];
  const full = wide ? W : H, other = wide ? H : W, depth = (other - (wide ? h : w) * s) / 2 - EDGE - GAP - 7;
  const mid = (p, k, size) => p[k] + p[size] / 2, sorted = [...ps].sort((a, b) => mid(a, across, cw) - mid(b, across, cw));
  [sorted.slice(0, 5), sorted.slice(5)].forEach((side, far) => {
    side.sort((a, b) => mid(a, along, aw) - mid(b, along, aw));
    let sizes = side.map((p) => Math.min(s, depth / p[cw], 92 / p[aw]));
    const room = full - 2 * (EDGE + 8) - 4 * 8, sum = side.reduce((t, p, i) => t + p[aw] * sizes[i], 0);
    if (sum > room) sizes = sizes.map((k) => k * room / sum);
    const gap = (full - 2 * EDGE - side.reduce((t, p, i) => t + p[aw] * sizes[i], 0)) / 6;
    let start = EDGE + gap;
    side.forEach((p, i) => {
      const k = sizes[i], lo = far ? other - EDGE - GAP - p[cw] * k : EDGE + GAP;
      const pos = { [along]: start - p[along] * k, [across]: lo - p[across] * k };
      p.slot = { at: [pos.x, pos.y], scale: k };
      // The runner goes from the frame to the first bit of plastic it meets.
      const pt = svg.createSVGPoint(); let best = { cost: 9, t: 0.5, d: 0.5 };
      for (const t of [0.5, 0.35, 0.65, 0.2, 0.8]) for (let d = 0; d <= 1; d += 0.04) {
        pt[along] = p[along] + t * p[aw]; pt[across] = p[across] + (far ? 1 - d : d) * p[cw];
        if (!(p.line ? p.hit.isPointInStroke(pt) : p.hit.isPointInFill(pt))) continue;
        const cost = d + Math.abs(t - 0.5) * 0.4; if (cost < best.cost) best = { cost, t, d }; break;
      }
      const c = start + p[aw] * k * best.t, edge = far ? other - 8 : 8, tip = far ? -1 : 1;
      const run = (to) => wide ? [[c, edge], [c, to]] : [[edge, c], [to, c]];
      p.stub = run(edge + tip * 13); p.runner = run(edge + tip * (EDGE - 8 + GAP + best.d * p[cw] * k + 2));
      start += p[aw] * k + gap;
    });
  });
  const box = (p) => [[p.x, p.y], [p.w, p.h]];
  return { box: box({ x: x0, y: y0, w, h }), home: centred(s), done: centred(Math.min(286 / w, 240 / h)), parts: ps.map((p) => ({ box: box(p), slot: p.slot, stub: p.stub, runner: p.runner })) };
}
