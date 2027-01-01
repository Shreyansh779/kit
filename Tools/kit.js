// Draws any kit made with the rules, in Design B's frame. drawKit(svg, kit) returns show(partsPaid), 0 to 10.
const TONE = { white: '#FFFFFF', ink: '#221006', shade: '#FFD3B8' }, PLASTIC = '#C4480A', EDGE = '#FFB183';
const COUNT = { M: 2, L: 2, H: 1, V: 1, C: 6, Q: 4, A: 7, Z: 0 };
const okPath = (d) => typeof d === 'string' && /^\s*M[MLHVCQAZ0-9.,\s-]*$/.test(d) &&
  d.trim().match(/[A-Z][^A-Z]*/g).every((s) => { const n = (s.match(/-?\d*\.?\d+/g) || []).length, c = COUNT[s[0]]; return c ? n > 0 && n % c === 0 : n === 0; });
const svgEl = (name, attrs = {}, ...kids) => { const e = document.createElementNS('http://www.w3.org/2000/svg', name); for (const k in attrs) e.setAttribute(k, attrs[k]); e.append(...kids); return e; };
const paint = (s, color) => svgEl('path', s.line > 0 ? { d: s.d, fill: 'none', stroke: color, 'stroke-width': s.line, 'stroke-linecap': 'round', 'stroke-linejoin': 'round' } : { d: s.d, fill: color });

// What the app checks before it accepts a drawing. An empty list means it is fine.
function kitProblems(kit) {
  const parts = kit?.parts;
  if (!Array.isArray(parts) || parts.length !== 10) return ['needs exactly 10 parts, has ' + (parts?.length ?? 0)];
  const out = [], names = new Set();
  for (const p of parts) {
    const name = String(p.part || '').trim();
    if (!name || name.length > 24 || names.has(name)) out.push('bad or repeated name: ' + name);
    names.add(name);
    for (const s of [p, ...(p.details || [])]) if (!okPath(s.d) || !TONE[s.tone] || !(s.line >= 0 && s.line <= 60)) out.push('bad shape in ' + name);
  }
  return out;
}

let kitCount = 0;
function drawKit(svg, kit) {
  const id = 'k' + ++kitCount, W = 342, H = 292, EDGE_IN = 13.5, GAP = 10;
  svg.setAttribute('viewBox', `0 0 ${W} ${H}`);
  svg.replaceChildren();
  const parts = kit.parts.map((p) => ({ ...p, line: +p.line || 0, details: p.details || [] }));
  const probe = svgEl('g'); svg.append(probe);
  for (const p of parts) {
    const e = paint(p, '#000'); probe.append(e);
    p.hit = e; const b = e.getBBox(), m = p.line / 2;
    Object.assign(p, { x: b.x - m, y: b.y - m, w: b.width + p.line, h: b.height + p.line });
  }
  const x0 = Math.min(...parts.map((p) => p.x)), y0 = Math.min(...parts.map((p) => p.y));
  const w = Math.max(...parts.map((p) => p.x + p.w)) - x0, h = Math.max(...parts.map((p) => p.y + p.h)) - y0;
  const wide = w / h >= 1.2, s = wide ? Math.min(262 / w, 150 / h) : Math.min(200 / w, 244 / h);
  const centred = (k) => ({ x: W / 2 - (x0 + w / 2) * k, y: H / 2 - (y0 + h / 2) * k, s: k });
  const home = centred(s), finished = centred(Math.min(286 / w, 240 / h)); // with no loose parts left it grows into the frame

  // Loose parts hang on the frame next to where they belong: above and below a wide thing, left and right of a tall one.
  const [along, across, aw, cw] = wide ? ['x', 'y', 'w', 'h'] : ['y', 'x', 'h', 'w'];
  const mid = (p, k, size) => p[k] + p[size] / 2;
  const sorted = [...parts].sort((a, b) => mid(a, across, cw) - mid(b, across, cw));
  const full = wide ? W : H, depth = ((wide ? H : W) - (wide ? h : w) * s) / 2 - EDGE_IN - GAP - 7;
  [sorted.slice(0, 5), sorted.slice(5)].forEach((side, far) => {
    side.sort((a, b) => mid(a, along, aw) - mid(b, along, aw));
    let sizes = side.map((p) => Math.min(s, depth / p[cw], 92 / p[aw]));
    const room = full - 2 * (EDGE_IN + 8) - 4 * 8, sum = side.reduce((t, p, i) => t + p[aw] * sizes[i], 0);
    if (sum > room) sizes = sizes.map((k) => k * room / sum);
    const used = side.reduce((t, p, i) => t + p[aw] * sizes[i], 0), gap = (full - 2 * EDGE_IN - used) / 6;
    let at = EDGE_IN + gap;
    side.forEach((p, i) => {
      const k = sizes[i], lo = far ? (wide ? H : W) - EDGE_IN - GAP - p[cw] * k : EDGE_IN + GAP;
      const pos = { [along]: at - p[along] * k, [across]: lo - p[across] * k };
      p.slot = { x: pos.x, y: pos.y, s: k };
      // The runner goes from the frame to the first bit of plastic it meets.
      const pt = svg.createSVGPoint(); let best = { cost: 9, t: 0.5, d: 0.5 };
      for (const t of [0.5, 0.35, 0.65, 0.2, 0.8]) for (let d = 0; d <= 1; d += 0.04) {
        pt[along] = p[along] + t * p[aw]; pt[across] = p[across] + (far ? 1 - d : d) * p[cw];
        if (!(p.line ? p.hit.isPointInStroke(pt) : p.hit.isPointInFill(pt))) continue;
        const cost = d + Math.abs(t - 0.5) * 0.4; if (cost < best.cost) best = { cost, t, d }; break;
      }
      const c = at + p[aw] * k * best.t, edge = far ? (wide ? H : W) - 8 : 8, tip = far ? -1 : 1;
      const run = (to) => wide ? `M ${c} ${edge} V ${to}` : `M ${edge} ${c} H ${to}`;
      p.stub = run(edge + tip * 13); p.runner = run(edge + tip * (EDGE_IN - 8 + GAP + best.d * p[cw] * k + 2));
      at += p[aw] * k + gap;
    });
  });

  probe.remove();
  const defs = svgEl('defs'), g = (o) => svgEl('g', o);
  const runners = g({ stroke: PLASTIC, 'stroke-width': 6 }), ghosts = g({ fill: 'none', 'stroke-linecap': 'round', 'stroke-dasharray': '5 5' }), movers = g();
  const put = (t) => `translate(${t.x}px,${t.y}px) scale(${t.s})`;
  for (const p of parts) {
    runners.append(svgEl('path', { d: p.stub }));
    p.runnerEl = svgEl('path', { d: p.runner, style: 'transition:opacity .2s' }); runners.append(p.runnerEl);
    p.ghostEl = svgEl('path', { d: p.d, 'vector-effect': 'non-scaling-stroke', style: 'transition:opacity .2s .3s' });
    ghosts.append(p.ghostEl);
  }
  ghosts.setAttribute('transform', `translate(${home.x} ${home.y}) scale(${s})`);
  for (const p of [...parts].sort((a, b) => a.z - b.z)) {
    const i = parts.indexOf(p);
    p.clip = svgEl('rect', { x: p.x - 2, width: p.w + 4 });
    defs.append(svgEl('clipPath', { id: id + i }, p.clip));
    p.loose = svgEl('g', { style: 'transition:opacity .2s' }, ...(p.line ? [paint({ d: p.d, line: p.line }, EDGE), paint({ d: p.d, line: Math.max(p.line * 0.66, p.line - 2.6 / p.slot.s) }, PLASTIC)]
      : [svgEl('path', { d: p.d, fill: PLASTIC, stroke: EDGE, 'stroke-width': 1.5, 'stroke-linejoin': 'round', 'vector-effect': 'non-scaling-stroke' })]));
    const real = svgEl('g', { 'clip-path': `url(#${id + i})` }, ...[p, ...p.details].map((q) => paint(q, TONE[q.tone])));
    p.mover = svgEl('g', { class: 'mover' }, p.loose, real);
    movers.append(p.mover);
  }
  svg.append(defs, runners,
    svgEl('rect', { x: 8, y: 8, width: 326, height: 276, rx: 22, fill: 'none', stroke: PLASTIC, 'stroke-width': 11 }),
    svgEl('rect', { x: 6, y: 6, width: 330, height: 280, rx: 24, fill: 'none', stroke: EDGE, 'stroke-width': 2 }), ghosts, movers);

  return (paid) => parts.forEach((p, i) => {
    const f = Math.max(0, Math.min(1, paid - i + 1e-6)), on = f >= 1, next = !on && paid >= i - 1e-6;
    p.clip.setAttribute('y', p.y - 2 + (1 - f) * (p.h + 4)); p.clip.setAttribute('height', f * (p.h + 4));
    p.mover.style.transform = put(paid > 9.999 ? finished : on ? home : p.slot);
    p.loose.style.opacity = on ? 0 : 1; p.runnerEl.style.opacity = on ? 0 : 1; p.ghostEl.style.opacity = on ? 0 : 1;
    p.ghostEl.setAttribute('stroke', next ? TONE.ink : PLASTIC); p.ghostEl.setAttribute('stroke-width', next ? 2 : 1.5);
  });
}

// The finished thing on its own, for a small picture.
function drawPicture(svg, kit) {
  const g = svgEl('g'); svg.replaceChildren(g);
  for (const p of [...kit.parts].sort((a, b) => a.z - b.z)) for (const q of [p, ...(p.details || [])]) g.append(paint(q, TONE[q.tone]));
  const b = g.getBBox(), m = 8;
  svg.setAttribute('viewBox', `${b.x - m} ${b.y - m} ${b.width + 2 * m} ${b.height + 2 * m}`);
}
