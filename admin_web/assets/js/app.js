/* EcoCollect Admin — Phase 1 frontend prototype.
 * All data is local (seeded from data.js, saved to localStorage).
 * Phase 2: replace the functions in `api` with fetch() calls to the Laravel API.
 */
(function () {
  'use strict';

  // ------------------------------------------------------------------ state
  const STORE_KEY = 'eco-admin-state-v1';
  const AUTH_KEY = 'eco-admin-auth';
  const clone = o => JSON.parse(JSON.stringify(o));
  let S;
  try { S = JSON.parse(localStorage.getItem(STORE_KEY)) || clone(window.ECO_SEED); }
  catch (_) { S = clone(window.ECO_SEED); }
  const save = () => { try { localStorage.setItem(STORE_KEY, JSON.stringify(S)); } catch (_) {} };
  const authed = () => { try { return sessionStorage.getItem(AUTH_KEY) === '1'; } catch (_) { return false; } };
  const setAuthed = v => { try { v ? sessionStorage.setItem(AUTH_KEY, '1') : sessionStorage.removeItem(AUTH_KEY); } catch (_) {} };

  // ------------------------------------------------------------------ icons
  const P = {
    overview: '<rect x="3" y="3" width="7" height="9" rx="1.5"/><rect x="14" y="3" width="7" height="5" rx="1.5"/><rect x="14" y="12" width="7" height="9" rx="1.5"/><rect x="3" y="16" width="7" height="5" rx="1.5"/>',
    users: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>',
    truck: '<path d="M1 3h15v13H1zM16 8h4l3 3v5h-7z"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/>',
    pin: '<path d="M21 10c0 7-9 13-9 13S3 17 3 10a9 9 0 0 1 18 0z"/><circle cx="12" cy="10" r="3"/>',
    tag: '<path d="M20.59 13.41 13.42 20.6a2 2 0 0 1-2.83 0L2 12V2h10l8.59 8.59a2 2 0 0 1 0 2.82z"/><circle cx="7" cy="7" r="1.5"/>',
    inbox: '<path d="M22 12h-6l-2 3h-4l-2-3H2"/><path d="M5.45 5.11 2 12v6a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2v-6l-3.45-6.89A2 2 0 0 0 16.76 4H7.24a2 2 0 0 0-1.79 1.11z"/>',
    assign: '<path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><path d="m17 11 2 2 4-4"/>',
    check: '<path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><path d="M22 4 12 14.01l-3-3"/>',
    gift: '<path d="M20 12v10H4V12M2 7h20v5H2zM12 22V7M12 7H7.5a2.5 2.5 0 0 1 0-5C11 2 12 7 12 7zM12 7h4.5a2.5 2.5 0 0 0 0-5C13 2 12 7 12 7z"/>',
    receipt: '<path d="M4 2v20l3-2 3 2 3-2 3 2 3-2 1 .67V2l-1 .67L16 2l-3 2-3-2-3 2-3-2z"/><path d="M8 8h8M8 12h8M8 16h5"/>',
    chart: '<path d="M3 3v18h18"/><path d="m7 15 4-4 3 3 6-6"/>',
    user: '<circle cx="12" cy="8" r="4"/><path d="M4 21v-1a6 6 0 0 1 6-6h4a6 6 0 0 1 6 6v1"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>',
    bell: '<path d="M18 8a6 6 0 0 0-12 0c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 0 1-3.46 0"/>',
    menu: '<path d="M3 6h18M3 12h18M3 18h18"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    x: '<path d="M18 6 6 18M6 6l12 12"/>',
    eye: '<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/>',
    edit: '<path d="M12 20h9M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4z"/>',
    trash: '<path d="M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6"/>',
    logout: '<path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/>',
    recycle: '<path d="M7 19H4.8a1.8 1.8 0 0 1-1.6-2.7L7.1 9.5M11 19h8.2a1.8 1.8 0 0 0 1.6-2.7l-1.2-2.1M14 16l-3 3 3 3M8.3 13.6 7.2 9.5 3.1 10.6M9.3 5.9l1.1-1.9a1.8 1.8 0 0 1 3.1 0l4 6.9M13.4 9.6l4.1 1.1 1.1-4.1"/>',
    star: '<path d="m12 2 3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01z"/>',
    scale: '<path d="M12 3v18M5 7h14M5 7l-3 7a4 4 0 0 0 6 0zM19 7l-3 7a4 4 0 0 0 6 0z"/>',
    download: '<path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4M7 10l5 5 5-5M12 15V3"/>',
    leaf: '<path d="M11 20A7 7 0 0 1 9.8 6.1C15.5 5 17 4.48 19 2c1 2 2 4.18 2 8 0 5.5-4.78 10-10 10z"/><path d="M2 21c0-3 1.85-5.36 5.08-6"/>',
    clock: '<circle cx="12" cy="12" r="10"/><path d="M12 6v6l4 2"/>',
  };
  const icon = (name, attrs = '') =>
    `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" ${attrs}>${P[name] || ''}</svg>`;

  // ---------------------------------------------------------------- helpers
  const esc = v => String(v ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const num = n => Number(n || 0).toLocaleString('en-US');
  const kg = n => `${Number(n || 0).toFixed(Number(n) % 1 ? 1 : 0)} kg`;
  const date = iso => iso ? new Date(iso).toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric' }) : '—';
  const dateTime = iso => iso ? new Date(iso).toLocaleString('en-GB', { day: 'numeric', month: 'short', hour: 'numeric', minute: '2-digit' }) : '—';
  const label = s => s.charAt(0).toUpperCase() + s.slice(1).replace('-', ' ');
  const badge = (s, text) => `<span class="badge b-${esc(s)}">${esc(text || label(s))}</span>`;
  const initials = n => n.split(/\s+/).slice(0, 2).map(p => p[0]).join('').toUpperCase();
  const member = id => S.members.find(m => m.id === id) || { name: 'Unknown', email: '', phone: '' };
  const operator = id => S.operators.find(o => o.id === id);
  const cat = id => S.categories.find(c => c.id === id) || { name: id, points: 0, co2: 0 };
  const estKg = r => r.items.reduce((s, i) => s + i.kg, 0);
  const effKg = r => r.actualKg ?? estKg(r);
  const catNames = r => r.items.map(i => cat(i.category).name).join(', ');
  const ptsFor = (r, kgTotal) => {
    const f = kgTotal / estKg(r);
    return Math.round(r.items.reduce((s, i) => s + i.kg * f * cat(i.category).points, 0));
  };
  const balance = uid => S.transactions.filter(t => t.userId === uid)
    .reduce((s, t) => s + (t.type === 'earned' ? t.points : -t.points), 0);
  const nextId = (prefix, list) => {
    const max = list.reduce((m, x) => Math.max(m, parseInt(String(x.id).replace(/\D/g, ''), 10) || 0), 0);
    return prefix + (max + 1);
  };
  const log = text => { S.activity.unshift({ text, at: new Date().toISOString() }); S.activity = S.activity.slice(0, 30); };
  const CAT_COLORS = ['#245C3A', '#A8D99B', '#FFD95A', '#17251B', '#6FAF6A', '#E8C547'];

  // ------------------------------------------------------ toast / modal / drawer
  function toast(msg) {
    let box = document.querySelector('.toasts');
    if (!box) { box = document.createElement('div'); box.className = 'toasts'; document.body.appendChild(box); }
    const el = document.createElement('div');
    el.className = 'toast';
    el.setAttribute('role', 'status');
    el.innerHTML = icon('check') + `<span>${esc(msg)}</span>`;
    box.appendChild(el);
    setTimeout(() => el.remove(), 3200);
  }

  function openModal(html, { drawer = false, onMount } = {}) {
    closeModal();
    const ov = document.createElement('div');
    ov.className = 'overlay' + (drawer ? ' drawer-overlay' : '');
    ov.id = 'overlay';
    ov.innerHTML = `<div class="${drawer ? 'drawer' : 'modal'}" role="dialog" aria-modal="true">${html}</div>`;
    ov.addEventListener('click', e => {
      if (e.target === ov || e.target.closest('[data-close]')) closeModal();
    });
    document.body.appendChild(ov);
    const first = ov.querySelector('input, select, textarea, button:not([data-close])');
    if (first) first.focus();
    if (onMount) onMount(ov);
    return ov;
  }
  function closeModal() { document.getElementById('overlay')?.remove(); }
  document.addEventListener('keydown', e => { if (e.key === 'Escape') closeModal(); });

  function confirmBox(title, text, okLabel, onOk, danger = false) {
    openModal(`
      <div class="modal-head"><h2>${esc(title)}</h2><button class="icon-btn" data-close aria-label="Close">${icon('x', 'width="18"')}</button></div>
      <p class="muted" style="margin:0">${esc(text)}</p>
      <div class="modal-foot"><button class="btn secondary" data-close>Cancel</button>
      <button class="btn ${danger ? 'danger' : ''}" id="ok">${esc(okLabel)}</button></div>`,
      { onMount: ov => ov.querySelector('#ok').onclick = () => { closeModal(); onOk(); } });
  }

  /** Simple form modal. fields: [{name,label,type,value,options,required,full,min}] */
  function formModal(title, fields, submitLabel, onSubmit) {
    const input = f => {
      const v = esc(f.value ?? '');
      if (f.type === 'select') return `<select class="input" name="${f.name}">${f.options.map(o => `<option value="${esc(o.value ?? o)}" ${String(o.value ?? o) === String(f.value) ? 'selected' : ''}>${esc(o.label ?? o)}</option>`).join('')}</select>`;
      if (f.type === 'checks') return `<div class="chips">${f.options.map(o => `<label class="chip ${f.value.includes(o.value) ? 'active' : ''}" style="display:inline-flex;align-items:center;gap:6px"><input type="checkbox" name="${f.name}" value="${esc(o.value)}" ${f.value.includes(o.value) ? 'checked' : ''} style="accent-color:#245C3A">${esc(o.label)}</label>`).join('')}</div>`;
      if (f.type === 'textarea') return `<textarea class="input" name="${f.name}" rows="3">${v}</textarea>`;
      return `<input class="input" name="${f.name}" type="${f.type || 'text'}" value="${v}" ${f.min != null ? `min="${f.min}"` : ''} ${f.step ? `step="${f.step}"` : ''}>`;
    };
    openModal(`
      <div class="modal-head"><h2>${esc(title)}</h2><button class="icon-btn" data-close aria-label="Close">${icon('x', 'width="18"')}</button></div>
      <form novalidate><div class="form-grid">
        ${fields.map(f => `<div class="field ${f.full ? 'full' : ''}"><label>${esc(f.label)}</label>${input(f)}<div class="err" data-err="${f.name}"></div></div>`).join('')}
      </div>
      <div class="modal-foot"><button type="button" class="btn secondary" data-close>Cancel</button><button class="btn" type="submit">${esc(submitLabel)}</button></div></form>`,
      {
        onMount: ov => {
          ov.querySelectorAll('.chip input').forEach(cb => cb.onchange = () => cb.parentElement.classList.toggle('active', cb.checked));
          ov.querySelector('form').onsubmit = e => {
            e.preventDefault();
            const fd = new FormData(e.target);
            const data = {};
            fields.forEach(f => { data[f.name] = f.type === 'checks' ? fd.getAll(f.name) : String(fd.get(f.name) ?? '').trim(); });
            ov.querySelectorAll('[data-err]').forEach(el => el.textContent = '');
            let ok = true;
            fields.forEach(f => {
              const v = data[f.name];
              let err = '';
              if (f.required && (!v || (Array.isArray(v) && !v.length))) err = `${f.label} is required`;
              else if (f.type === 'email' && v && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v)) err = 'Enter a valid email';
              else if (f.type === 'number' && v !== '' && (isNaN(+v) || +v < (f.min ?? -Infinity))) err = `Must be ${f.min ?? ''} or more`;
              else if (f.validate) err = f.validate(v, data) || '';
              if (err) { ok = false; ov.querySelector(`[data-err="${f.name}"]`).textContent = err; }
            });
            if (ok && onSubmit(data) !== false) closeModal();
          };
        },
      });
  }

  // ------------------------------------------------------------------ charts
  function barChart(data, { color = '#245C3A', unit = '', height = 240 } = {}) {
    const W = 600, H = height, pad = { t: 24, r: 10, b: 30, l: 10 };
    const max = Math.max(1, ...data.map(d => d.value));
    const bw = (W - pad.l - pad.r) / data.length;
    const bars = data.map((d, i) => {
      const h = (d.value / max) * (H - pad.t - pad.b);
      const x = pad.l + i * bw + bw * 0.22, w = bw * 0.56, y = H - pad.b - h;
      return `<rect x="${x}" y="${y}" width="${w}" height="${Math.max(h, 2)}" rx="8" fill="${i === data.length - 1 ? '#FFD95A' : color}"><title>${esc(d.label)}: ${esc(d.value)}${unit}</title></rect>
        <text x="${x + w / 2}" y="${y - 7}" text-anchor="middle" style="fill:#17251B;font-weight:600">${esc(Math.round(d.value))}${unit}</text>
        <text x="${x + w / 2}" y="${H - 9}" text-anchor="middle">${esc(d.label)}</text>`;
    }).join('');
    const grid = [0.25, 0.5, 0.75, 1].map(f => `<line x1="${pad.l}" x2="${W - pad.r}" y1="${H - pad.b - f * (H - pad.t - pad.b)}" y2="${H - pad.b - f * (H - pad.t - pad.b)}" stroke="#E8ECE7" stroke-dasharray="4 4"/>`).join('');
    return `<svg class="chart" viewBox="0 0 ${W} ${H}" preserveAspectRatio="none" role="img" aria-label="Bar chart">${grid}${bars}</svg>`;
  }

  function donut(data, centerLabel) {
    const total = data.reduce((s, d) => s + d.value, 0) || 1;
    const r = 70, C = 2 * Math.PI * r;
    let off = 0;
    const arcs = data.map(d => {
      const len = (d.value / total) * C;
      const a = `<circle cx="90" cy="90" r="${r}" fill="none" stroke="${d.color}" stroke-width="24" stroke-dasharray="${len} ${C - len}" stroke-dashoffset="${-off}" transform="rotate(-90 90 90)"><title>${esc(d.label)}</title></circle>`;
      off += len;
      return a;
    }).join('');
    return `<div class="donut-wrap"><svg viewBox="0 0 180 180" width="180" height="180" role="img" aria-label="Donut chart">${arcs}
      <text x="90" y="86" text-anchor="middle" style="font-size:22px;font-weight:700;fill:#17251B">${esc(centerLabel[0])}</text>
      <text x="90" y="106" text-anchor="middle" style="font-size:11px;fill:#8B938C">${esc(centerLabel[1])}</text></svg>
      <div class="legend" style="flex:1;min-width:180px">${data.map(d => `<div class="legend-row"><span class="sw" style="background:${d.color}"></span>${esc(d.label)}<span class="v">${esc(d.display ?? d.value)}</span></div>`).join('')}</div></div>`;
  }

  function monthlyWeight(months = 6) {
    const out = [];
    const now = new Date();
    for (let i = months - 1; i >= 0; i--) {
      const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
      const v = S.requests.filter(r => r.status === 'completed' && r.history.completed)
        .filter(r => { const c = new Date(r.history.completed); return c.getFullYear() === d.getFullYear() && c.getMonth() === d.getMonth(); })
        .reduce((s, r) => s + effKg(r), 0);
      out.push({ label: d.toLocaleDateString('en-GB', { month: 'short' }), value: v });
    }
    return out;
  }

  function categoryWeights() {
    const map = {};
    S.requests.filter(r => r.status === 'completed').forEach(r => {
      const f = effKg(r) / estKg(r);
      r.items.forEach(i => { map[i.category] = (map[i.category] || 0) + i.kg * f; });
    });
    return S.categories.map((c, i) => ({ label: c.name, value: map[c.id] || 0, display: kg(map[c.id] || 0), color: CAT_COLORS[i % CAT_COLORS.length] }));
  }

  // ------------------------------------------------------- workflow actions
  // Phase 2: each becomes a PATCH /api/pickups/{id} call.
  const api = {
    approve(id) { const r = find(id); r.status = 'approved'; r.history.approved = new Date().toISOString(); log(`Approved ${id}`); },
    reject(id, reason) { const r = find(id); r.status = 'rejected'; r.rejectionReason = reason; r.history.rejected = new Date().toISOString(); log(`Rejected ${id}`); },
    assign(id, opId) {
      const r = find(id); r.operatorId = opId;
      if (r.status === 'approved') { r.status = 'assigned'; r.history.assigned = new Date().toISOString(); }
      log(`Assigned ${id} to ${operator(opId).name}`);
    },
    verify(id, kgVal) { const r = find(id); r.actualKg = kgVal; r.status = 'verified'; r.history.verified = new Date().toISOString(); log(`Verified ${id} at ${kg(kgVal)}`); },
    complete(id) {
      const r = find(id);
      r.points = ptsFor(r, effKg(r));
      r.status = 'completed'; r.history.completed = new Date().toISOString();
      S.transactions.push({ id: nextId('TX-', S.transactions).replace(/(\d+)$/, n => n.padStart(4, '0')), userId: r.memberId, type: 'earned', points: r.points, ref: r.id, desc: `Collection ${r.id} completed`, date: r.history.completed });
      log(`Completed ${id}, credited ${r.points} points`);
      return r.points;
    },
  };
  const find = id => S.requests.find(r => r.id === id);

  // ------------------------------------------------------------------ pages
  const NAV = [
    ['Main', [['overview', 'Overview', 'overview'], ['analytics', 'Recycling Analytics', 'chart']]],
    ['Collections', [['requests', 'Collection Requests', 'inbox'], ['assignments', 'Assignments', 'assign'], ['verification', 'Verification', 'check']]],
    ['People', [['users', 'Users', 'users'], ['operators', 'Collection Operators', 'truck']]],
    ['Catalogue', [['centres', 'Recycling Centres', 'pin'], ['categories', 'Recycling Categories', 'tag'], ['rewards', 'Rewards', 'gift'], ['transactions', 'Reward Transactions', 'receipt']]],
    ['Account', [['profile', 'Admin Profile', 'user']]],
  ];
  const counts = () => ({
    requests: S.requests.filter(r => r.status === 'pending').length,
    assignments: S.requests.filter(r => r.status === 'approved').length,
    verification: S.requests.filter(r => r.status === 'collected' || r.status === 'verified').length,
  });

  const ui = { reqFilter: 'all', reqQuery: '', userFilter: 'all', userQuery: '', txFilter: 'all', txQuery: '' };

  const pages = {
    // ===================================================== 1. overview
    overview() {
      const completed = S.requests.filter(r => r.status === 'completed');
      const totalKg = completed.reduce((s, r) => s + effKg(r), 0);
      const issued = S.transactions.filter(t => t.type === 'earned').reduce((s, t) => s + t.points, 0);
      const c = counts();
      const kpi = (ic, value, lbl, cls = '', y = false) => `<div class="card kpi ${cls}"><div class="icon ${y ? 'y' : ''}">${icon(ic, 'width="19"')}</div><div><div class="value">${value}</div><div class="label">${lbl}</div></div></div>`;
      const recent = [...S.requests].sort((a, b) => b.createdAt.localeCompare(a.createdAt)).slice(0, 6);
      const cw = categoryWeights();
      return `
        <div class="page-head"><div><h1>Overview</h1><p class="muted">Community recycling at a glance · ${date(new Date().toISOString())}</p></div>
          <a class="btn" href="#/requests">${icon('inbox')}Review requests</a></div>
        <div class="grid kpis">
          ${kpi('users', num(S.members.length), 'Total users')}
          ${kpi('truck', num(S.operators.length), 'Collection operators', '', true)}
          ${kpi('inbox', num(S.requests.length), 'Recycling requests')}
          ${kpi('clock', num(c.requests), 'Pending requests', '', true)}
          ${kpi('check', num(completed.length), 'Completed collections')}
          ${kpi('scale', kg(totalKg), 'Total recyclable weight', 'dark')}
          ${kpi('star', num(issued), 'Reward points issued', 'hero')}
        </div>
        <div class="grid two" style="margin-top:16px">
          <div class="card"><div class="card-head"><div><h2>Recycled weight</h2><div class="muted small">Verified kg per month</div></div><a class="btn ghost sm" href="#/analytics">Analytics</a></div>${barChart(monthlyWeight(), { unit: '' })}</div>
          <div class="card"><div class="card-head"><h2>Needs attention</h2></div>
            <div class="stack" style="gap:10px">
              ${[['requests', 'Pending approval', c.requests, 'inbox'], ['assignments', 'Awaiting operator', c.assignments, 'assign'], ['verification', 'Awaiting verification', c.verification, 'check']]
                .map(([href, t, n, ic]) => `<a href="#/${href}" class="card" style="padding:14px;display:flex;align-items:center;gap:12px;color:inherit"><div class="thumb ${n ? 'y' : ''}">${icon(ic, 'width="18"')}</div><div style="flex:1"><div style="font-weight:600">${t}</div><div class="small muted">${n ? 'Action required' : 'All clear'}</div></div><span class="badge ${n ? 'b-yellow' : 'b-neutral'}">${n}</span></a>`).join('')}
            </div></div>
        </div>
        <div class="grid two" style="margin-top:16px">
          <div class="card"><div class="card-head"><h2>Recent requests</h2><a class="btn ghost sm" href="#/requests">View all</a></div>
            <div class="table-wrap"><table><thead><tr><th>Request</th><th>Member</th><th>Materials</th><th>Weight</th><th>Status</th><th></th></tr></thead><tbody>
            ${recent.map(r => `<tr><td><strong>${r.id}</strong><div class="sub">${date(r.createdAt)}</div></td><td>${esc(member(r.memberId).name)}</td><td>${esc(catNames(r))}</td><td>${kg(effKg(r))}</td><td>${badge(r.status)}</td><td class="actions"><button class="btn secondary sm" data-action="viewRequest" data-id="${r.id}">View</button></td></tr>`).join('')}
            </tbody></table></div></div>
          <div class="card"><div class="card-head"><h2>By material</h2></div>${donut(cw, [kg(cw.reduce((s, d) => s + d.value, 0)), 'verified'])}</div>
        </div>`;
    },

    // ===================================================== 2. users
    users() {
      const q = ui.userQuery.toLowerCase();
      const list = S.members.filter(m => (ui.userFilter === 'all' || m.status === ui.userFilter) &&
        (!q || [m.name, m.email, m.phone, m.area].some(v => v.toLowerCase().includes(q))));
      return `
        <div class="page-head"><div><h1>User Management</h1><p class="muted">${S.members.length} community members</p></div>
          <button class="btn" data-action="addUser">${icon('plus')}Add user</button></div>
        <div class="card">
          <div class="row" style="margin-bottom:16px">
            <div class="input-icon" style="flex:1;min-width:220px">${icon('search')}<input class="input" data-model="userQuery" placeholder="Search name, email, phone or area" value="${esc(ui.userQuery)}"></div>
            <div class="chips">${['all', 'active', 'suspended'].map(f => `<button class="chip ${ui.userFilter === f ? 'active' : ''}" data-action="setFilter" data-key="userFilter" data-val="${f}">${label(f)}</button>`).join('')}</div>
          </div>
          <div class="table-wrap"><table><thead><tr><th>User</th><th>Contact</th><th>Area</th><th>Requests</th><th>Points</th><th>Joined</th><th>Status</th><th></th></tr></thead><tbody>
          ${list.map(m => `<tr>
            <td><div class="cell-user"><div class="avatar">${initials(m.name)}</div><div><strong>${esc(m.name)}</strong><div class="sub">${m.id}</div></div></div></td>
            <td>${esc(m.email)}<div class="sub">${esc(m.phone)}</div></td><td>${esc(m.area)}</td>
            <td>${S.requests.filter(r => r.memberId === m.id).length}</td><td><strong>${num(balance(m.id))}</strong></td>
            <td>${date(m.joined)}</td><td>${badge(m.status)}</td>
            <td class="actions"><button class="btn secondary sm" data-action="viewUser" data-id="${m.id}">View</button>
              <button class="btn ${m.status === 'active' ? 'danger' : ''} sm" data-action="toggleUser" data-id="${m.id}">${m.status === 'active' ? 'Suspend' : 'Activate'}</button></td></tr>`).join('') || `<tr><td colspan="8" class="empty">No users match your search.</td></tr>`}
          </tbody></table></div></div>`;
    },

    // ===================================================== 3. operators
    operators() {
      return `
        <div class="page-head"><div><h1>Collection Operators</h1><p class="muted">${S.operators.filter(o => o.status === 'active').length} on duty · ${S.operators.length} total</p></div>
          <button class="btn" data-action="addOperator">${icon('plus')}Add operator</button></div>
        <div class="card"><div class="table-wrap"><table><thead><tr><th>Operator</th><th>Zone</th><th>Vehicle</th><th>Active jobs</th><th>Collected</th><th>Status</th><th></th></tr></thead><tbody>
        ${S.operators.map(o => {
          const jobs = S.requests.filter(r => r.operatorId === o.id);
          const active = jobs.filter(r => r.status === 'assigned').length;
          const done = jobs.filter(r => ['collected', 'verified', 'completed'].includes(r.status));
          return `<tr><td><div class="cell-user"><div class="avatar">${initials(o.name)}</div><div><strong>${esc(o.name)}</strong><div class="sub">${esc(o.email)} · ${esc(o.phone)}</div></div></div></td>
            <td>${esc(o.zone)}</td><td>${esc(o.vehicle)}</td><td>${active}</td><td>${done.length} jobs<div class="sub">${kg(done.reduce((s, r) => s + effKg(r), 0))}</div></td>
            <td>${badge(o.status === 'active' ? 'active' : 'pending', o.status === 'active' ? 'On duty' : 'Off duty')}</td>
            <td class="actions"><button class="btn secondary sm" data-action="editOperator" data-id="${o.id}">Edit</button>
              <button class="btn secondary sm" data-action="toggleOperator" data-id="${o.id}">${o.status === 'active' ? 'Set off duty' : 'Set on duty'}</button></td></tr>`;
        }).join('')}
        </tbody></table></div></div>`;
    },

    // ===================================================== 4. centres
    centres() {
      return `
        <div class="page-head"><div><h1>Recycling Centres</h1><p class="muted">Drop-off points shown on the mobile map</p></div>
          <button class="btn" data-action="editCentre">${icon('plus')}Add centre</button></div>
        <div class="card"><div class="table-wrap"><table><thead><tr><th>Centre</th><th>Accepted materials</th><th>Opening hours</th><th>Coordinates</th><th>Status</th><th></th></tr></thead><tbody>
        ${S.centres.map(c => `<tr><td><div class="cell-user"><div class="thumb">${icon('pin', 'width="18"')}</div><div><strong>${esc(c.name)}</strong><div class="sub">${esc(c.address)}</div></div></div></td>
          <td><div class="chips">${c.materials.map(m => `<span class="badge b-neutral">${esc(cat(m).name)}</span>`).join('')}</div></td>
          <td>${esc(c.hours)}<div class="sub">${esc(c.phone)}</div></td><td class="small">${c.lat.toFixed(4)}, ${c.lng.toFixed(4)}</td>
          <td>${badge(c.status)}</td>
          <td class="actions"><button class="btn secondary sm" data-action="editCentre" data-id="${c.id}">Edit</button>
            <button class="btn secondary sm" data-action="toggleCentre" data-id="${c.id}">${c.status === 'open' ? 'Close' : 'Open'}</button>
            <button class="btn danger sm" data-action="deleteCentre" data-id="${c.id}" aria-label="Delete">${icon('trash')}</button></td></tr>`).join('') || `<tr><td colspan="6" class="empty">No centres yet.</td></tr>`}
        </tbody></table></div></div>`;
    },

    // ===================================================== 5. categories
    categories() {
      return `
        <div class="page-head"><div><h1>Recycling Categories</h1><p class="muted">Point rates apply to newly completed collections</p></div>
          <button class="btn" data-action="editCategory">${icon('plus')}Add category</button></div>
        <div class="card"><div class="table-wrap"><table><thead><tr><th>Category</th><th>Points / kg</th><th>CO₂ saved / kg</th><th>Requests</th><th>Status</th><th></th></tr></thead><tbody>
        ${S.categories.map((c, i) => `<tr><td><div class="cell-user"><div class="thumb ${i % 2 ? 'y' : ''}">${icon('recycle', 'width="18"')}</div><div><strong>${esc(c.name)}</strong><div class="sub">${esc(c.desc)}</div></div></div></td>
          <td><strong>${c.points}</strong> pts</td><td>${c.co2} kg</td><td>${S.requests.filter(r => r.items.some(x => x.category === c.id)).length}</td>
          <td>${badge(c.active ? 'active' : 'suspended', c.active ? 'Active' : 'Hidden')}</td>
          <td class="actions"><button class="btn secondary sm" data-action="editCategory" data-id="${c.id}">Edit</button>
            <button class="btn secondary sm" data-action="toggleCategory" data-id="${c.id}">${c.active ? 'Hide' : 'Show'}</button></td></tr>`).join('')}
        </tbody></table></div></div>`;
    },

    // ===================================================== 6. requests
    requests() {
      const q = ui.reqQuery.toLowerCase();
      const statuses = ['all', 'pending', 'approved', 'assigned', 'collected', 'verified', 'completed', 'rejected'];
      const list = [...S.requests].sort((a, b) => b.createdAt.localeCompare(a.createdAt))
        .filter(r => ui.reqFilter === 'all' || r.status === ui.reqFilter)
        .filter(r => !q || r.id.toLowerCase().includes(q) || member(r.memberId).name.toLowerCase().includes(q) || catNames(r).toLowerCase().includes(q));
      return `
        <div class="page-head"><div><h1>Collection Requests</h1><p class="muted">Review, approve and track every pickup</p></div></div>
        <div class="card">
          <div class="row" style="margin-bottom:12px"><div class="input-icon" style="flex:1;min-width:220px">${icon('search')}<input class="input" data-model="reqQuery" placeholder="Search ID, member or material" value="${esc(ui.reqQuery)}"></div></div>
          <div class="chips" style="margin-bottom:16px">${statuses.map(s => `<button class="chip ${ui.reqFilter === s ? 'active' : ''}" data-action="setFilter" data-key="reqFilter" data-val="${s}">${label(s)} (${s === 'all' ? S.requests.length : S.requests.filter(r => r.status === s).length})</button>`).join('')}</div>
          <div class="table-wrap"><table><thead><tr><th>Request</th><th>Member</th><th>Materials</th><th>Weight</th><th>Schedule</th><th>Operator</th><th>Status</th><th></th></tr></thead><tbody>
          ${list.map(r => `<tr><td><strong>${r.id}</strong><div class="sub">${date(r.createdAt)}</div></td>
            <td>${esc(member(r.memberId).name)}</td><td>${esc(catNames(r))}</td><td>${kg(effKg(r))}${r.actualKg ? '' : '<div class="sub">estimated</div>'}</td>
            <td>${date(r.scheduled)}<div class="sub">${esc(r.slot)}</div></td><td>${r.operatorId ? esc(operator(r.operatorId)?.name) : '<span class="muted">—</span>'}</td>
            <td>${badge(r.status)}</td>
            <td class="actions">${r.status === 'pending' ? `<button class="btn sm" data-action="approve" data-id="${r.id}">Approve</button><button class="btn danger sm" data-action="reject" data-id="${r.id}">Reject</button>` : ''}
              <button class="btn secondary sm" data-action="viewRequest" data-id="${r.id}" aria-label="View ${r.id}">${icon('eye')}</button></td></tr>`).join('') || `<tr><td colspan="8" class="empty">No requests match.</td></tr>`}
          </tbody></table></div></div>`;
    },

    // ===================================================== 7. assignments
    assignments() {
      const waiting = S.requests.filter(r => r.status === 'approved');
      const assigned = S.requests.filter(r => r.status === 'assigned');
      const onDuty = S.operators.filter(o => o.status === 'active');
      const opts = sel => onDuty.map(o => `<option value="${o.id}" ${o.id === sel ? 'selected' : ''}>${esc(o.name)} · ${esc(o.zone)}</option>`).join('');
      const load = S.operators.map(o => ({ o, n: S.requests.filter(r => r.operatorId === o.id && r.status === 'assigned').length }));
      const maxLoad = Math.max(1, ...load.map(l => l.n));
      return `
        <div class="page-head"><div><h1>Collection Assignment</h1><p class="muted">Match approved requests with on-duty operators</p></div></div>
        <div class="grid two">
          <div class="stack">
            <div class="card"><div class="card-head"><h2>Awaiting operator (${waiting.length})</h2></div>
              <div class="table-wrap"><table><thead><tr><th>Request</th><th>Member / area</th><th>Load</th><th>Operator</th><th></th></tr></thead><tbody>
              ${waiting.map(r => `<tr><td><strong>${r.id}</strong><div class="sub">${date(r.scheduled)} · ${esc(r.slot)}</div></td><td>${esc(member(r.memberId).name)}<div class="sub">${esc(member(r.memberId).area)}</div></td><td>${kg(estKg(r))}</td>
                <td><select class="input" style="height:36px;min-width:180px" id="op-${r.id}">${opts()}</select></td>
                <td class="actions"><button class="btn sm" data-action="assign" data-id="${r.id}">Assign</button></td></tr>`).join('') || `<tr><td colspan="5" class="empty">No approved requests waiting. Approve pending requests first.</td></tr>`}
              </tbody></table></div></div>
            <div class="card"><div class="card-head"><h2>Currently assigned (${assigned.length})</h2></div>
              <div class="table-wrap"><table><thead><tr><th>Request</th><th>Member</th><th>Schedule</th><th>Reassign to</th><th></th></tr></thead><tbody>
              ${assigned.map(r => `<tr><td><strong>${r.id}</strong></td><td>${esc(member(r.memberId).name)}</td><td>${date(r.scheduled)}<div class="sub">${esc(r.slot)}</div></td>
                <td><select class="input" style="height:36px;min-width:180px" id="op-${r.id}">${opts(r.operatorId)}</select></td>
                <td class="actions"><button class="btn secondary sm" data-action="assign" data-id="${r.id}">Update</button></td></tr>`).join('') || `<tr><td colspan="5" class="empty">Nothing assigned.</td></tr>`}
              </tbody></table></div></div>
          </div>
          <div class="card"><div class="card-head"><h2>Operator workload</h2></div>
            <div class="bar-list">${load.map(({ o, n }) => `<div class="bar-item"><div class="top"><span>${esc(o.name)} ${o.status !== 'active' ? '<span class="muted small">(off duty)</span>' : ''}</span><strong>${n} jobs</strong></div><div class="bar-track"><div class="bar-fill ${n >= 3 ? 'y' : ''}" style="width:${(n / maxLoad) * 100}%"></div></div></div>`).join('')}</div>
          </div>
        </div>`;
    },

    // ===================================================== 8. verification
    verification() {
      const list = S.requests.filter(r => r.status === 'collected' || r.status === 'verified');
      return `
        <div class="page-head"><div><h1>Collection Verification</h1><p class="muted">Confirm weighed materials, then credit reward points</p></div></div>
        <div class="card"><div class="table-wrap"><table><thead><tr><th>Request</th><th>Member</th><th>Operator</th><th>Estimated</th><th>Verified weight</th><th>Points</th><th>Status</th><th></th></tr></thead><tbody>
        ${list.map(r => `<tr><td><strong>${r.id}</strong><div class="sub">${esc(catNames(r))}</div></td><td>${esc(member(r.memberId).name)}</td><td>${esc(operator(r.operatorId)?.name || '—')}</td><td>${kg(estKg(r))}</td>
          <td>${r.status === 'collected' ? `<input class="input" type="number" min="0.1" step="0.1" id="kg-${r.id}" value="${effKg(r)}" style="height:36px;width:110px" aria-label="Verified kg for ${r.id}">` : `<strong>${kg(effKg(r))}</strong>`}</td>
          <td><span class="badge b-yellow">+${num(ptsFor(r, effKg(r)))}</span></td><td>${badge(r.status)}</td>
          <td class="actions">${r.status === 'collected' ? `<button class="btn sm" data-action="verify" data-id="${r.id}">Verify</button>` : `<button class="btn yellow sm" data-action="complete" data-id="${r.id}">Complete &amp; credit</button>`}
            <button class="btn secondary sm" data-action="viewRequest" data-id="${r.id}" aria-label="View">${icon('eye')}</button></td></tr>`).join('') || `<tr><td colspan="8" class="empty">No collections awaiting verification.</td></tr>`}
        </tbody></table></div></div>`;
    },

    // ===================================================== 9. rewards
    rewards() {
      return `
        <div class="page-head"><div><h1>Reward Management</h1><p class="muted">Catalogue shown in the mobile Rewards tab</p></div>
          <button class="btn" data-action="editReward">${icon('plus')}Add reward</button></div>
        <div class="card"><div class="table-wrap"><table><thead><tr><th>Reward</th><th>Type</th><th>Points</th><th>Stock</th><th>Redeemed</th><th>Status</th><th></th></tr></thead><tbody>
        ${S.rewards.map((w, i) => `<tr><td><div class="cell-user"><div class="thumb ${i % 2 ? '' : 'y'}">${icon('gift', 'width="18"')}</div><div><strong>${esc(w.name)}</strong><div class="sub">${esc(w.partner)}</div></div></div></td>
          <td>${esc(w.type)}</td><td><strong>${num(w.points)}</strong></td><td>${w.stock <= 20 ? `<span class="badge b-pending">${w.stock} low</span>` : w.stock}</td>
          <td>${S.transactions.filter(t => t.type === 'redeemed' && t.desc === w.name).length}</td><td>${badge(w.active ? 'active' : 'suspended', w.active ? 'Listed' : 'Unlisted')}</td>
          <td class="actions"><button class="btn secondary sm" data-action="editReward" data-id="${w.id}">Edit</button>
            <button class="btn secondary sm" data-action="toggleReward" data-id="${w.id}">${w.active ? 'Unlist' : 'List'}</button></td></tr>`).join('')}
        </tbody></table></div></div>`;
    },

    // ===================================================== 10. transactions
    transactions() {
      const q = ui.txQuery.toLowerCase();
      const list = [...S.transactions].sort((a, b) => b.date.localeCompare(a.date))
        .filter(t => ui.txFilter === 'all' || t.type === ui.txFilter)
        .filter(t => !q || [t.id, t.ref, t.desc, member(t.userId).name].some(v => v.toLowerCase().includes(q)));
      const sum = type => S.transactions.filter(t => t.type === type).reduce((s, t) => s + t.points, 0);
      return `
        <div class="page-head"><div><h1>Reward Transactions</h1><p class="muted">Points ledger across all members</p></div>
          <button class="btn secondary" data-action="exportTx">${icon('download')}Export CSV</button></div>
        <div class="grid kpis" style="margin-bottom:16px">
          <div class="card kpi"><div class="icon">${icon('star', 'width="19"')}</div><div><div class="value">${num(sum('earned'))}</div><div class="label">Points issued</div></div></div>
          <div class="card kpi"><div class="icon y">${icon('gift', 'width="19"')}</div><div><div class="value">${num(sum('redeemed'))}</div><div class="label">Points redeemed</div></div></div>
          <div class="card kpi hero"><div class="icon">${icon('receipt', 'width="19"')}</div><div><div class="value">${num(sum('earned') - sum('redeemed'))}</div><div class="label">Outstanding liability</div></div></div>
        </div>
        <div class="card">
          <div class="row" style="margin-bottom:16px"><div class="input-icon" style="flex:1;min-width:220px">${icon('search')}<input class="input" data-model="txQuery" placeholder="Search member, reference or reward" value="${esc(ui.txQuery)}"></div>
            <div class="chips">${['all', 'earned', 'redeemed'].map(f => `<button class="chip ${ui.txFilter === f ? 'active' : ''}" data-action="setFilter" data-key="txFilter" data-val="${f}">${label(f)}</button>`).join('')}</div></div>
          <div class="table-wrap"><table><thead><tr><th>Transaction</th><th>Member</th><th>Description</th><th>Reference</th><th>Date</th><th style="text-align:right">Points</th></tr></thead><tbody>
          ${list.map(t => `<tr><td><strong>${t.id}</strong></td><td>${esc(member(t.userId).name)}</td><td>${esc(t.desc)}</td><td><code>${esc(t.ref)}</code></td><td>${dateTime(t.date)}</td>
            <td style="text-align:right;font-weight:600;color:${t.type === 'earned' ? 'var(--dark-green)' : 'var(--danger)'}">${t.type === 'earned' ? '+' : '−'}${num(t.points)}</td></tr>`).join('') || `<tr><td colspan="6" class="empty">No transactions match.</td></tr>`}
          </tbody></table></div></div>`;
    },

    // ===================================================== 11. analytics
    analytics() {
      const completed = S.requests.filter(r => r.status === 'completed');
      const totalKg = completed.reduce((s, r) => s + effKg(r), 0);
      const closed = S.requests.filter(r => ['completed', 'rejected'].includes(r.status)).length;
      const co2 = categoryWeights().reduce((s, d, i) => s + d.value * S.categories[i].co2, 0);
      const activeMembers = new Set(S.requests.map(r => r.memberId)).size;
      const statuses = ['pending', 'approved', 'assigned', 'collected', 'verified', 'completed', 'rejected'];
      const maxS = Math.max(1, ...statuses.map(s => S.requests.filter(r => r.status === s).length));
      const top = S.members.map(m => ({ m, kg: completed.filter(r => r.memberId === m.id).reduce((s, r) => s + effKg(r), 0) }))
        .sort((a, b) => b.kg - a.kg).slice(0, 5);
      const cw = categoryWeights();
      return `
        <div class="page-head"><div><h1>Recycling Analytics</h1><p class="muted">Performance and environmental impact</p></div></div>
        <div class="grid kpis">
          <div class="card kpi"><div class="icon">${icon('scale', 'width="19"')}</div><div><div class="value">${kg(completed.length ? totalKg / completed.length : 0)}</div><div class="label">Avg. weight per collection</div></div></div>
          <div class="card kpi"><div class="icon y">${icon('check', 'width="19"')}</div><div><div class="value">${closed ? Math.round(completed.length / closed * 100) : 0}%</div><div class="label">Completion rate</div></div></div>
          <div class="card kpi dark"><div class="icon">${icon('leaf', 'width="19"')}</div><div><div class="value">${num(Math.round(co2))} kg</div><div class="label">CO₂ emissions avoided</div></div></div>
          <div class="card kpi"><div class="icon">${icon('users', 'width="19"')}</div><div><div class="value">${activeMembers}</div><div class="label">Active recyclers</div></div></div>
        </div>
        <div class="grid two" style="margin-top:16px">
          <div class="card"><div class="card-head"><div><h2>Monthly recycled weight</h2><div class="muted small">Last 6 months, kg</div></div></div>${barChart(monthlyWeight())}</div>
          <div class="card"><div class="card-head"><h2>Requests by status</h2></div>
            <div class="bar-list">${statuses.map(s => { const n = S.requests.filter(r => r.status === s).length; return `<div class="bar-item"><div class="top"><span>${label(s)}</span><strong>${n}</strong></div><div class="bar-track"><div class="bar-fill ${s === 'pending' ? 'y' : ''}" style="width:${n / maxS * 100}%;${s === 'rejected' ? 'background:var(--danger)' : ''}"></div></div></div>`; }).join('')}</div></div>
        </div>
        <div class="grid half" style="margin-top:16px">
          <div class="card"><div class="card-head"><h2>Material breakdown</h2></div>${donut(cw, [kg(totalKg), 'total'])}</div>
          <div class="card"><div class="card-head"><h2>Top recyclers</h2></div>
            <div class="table-wrap"><table style="min-width:0"><thead><tr><th>#</th><th>Member</th><th>Recycled</th><th>Points</th></tr></thead><tbody>
            ${top.map((t, i) => `<tr><td>${i + 1}</td><td><div class="cell-user"><div class="avatar">${initials(t.m.name)}</div>${esc(t.m.name)}</div></td><td><strong>${kg(t.kg)}</strong></td><td>${num(balance(t.m.id))}</td></tr>`).join('')}
            </tbody></table></div></div>
        </div>
        <div class="card" style="margin-top:16px"><div class="card-head"><h2>Operator performance</h2></div>
          <div class="table-wrap"><table><thead><tr><th>Operator</th><th>Zone</th><th>Jobs collected</th><th>Weight collected</th><th>Avg. per job</th></tr></thead><tbody>
          ${S.operators.map(o => { const d = S.requests.filter(r => r.operatorId === o.id && ['collected', 'verified', 'completed'].includes(r.status)); const w = d.reduce((s, r) => s + effKg(r), 0);
            return `<tr><td><strong>${esc(o.name)}</strong></td><td>${esc(o.zone)}</td><td>${d.length}</td><td>${kg(w)}</td><td>${kg(d.length ? w / d.length : 0)}</td></tr>`; }).join('')}
          </tbody></table></div></div>`;
    },

    // ===================================================== 12. profile
    profile() {
      const a = S.admin;
      return `
        <div class="page-head"><div><h1>Admin Profile</h1><p class="muted">Account details and recent activity</p></div></div>
        <div class="grid two">
          <div class="stack">
            <div class="card"><div class="row" style="gap:16px;margin-bottom:18px"><div class="avatar lg">${initials(a.name)}</div><div><h2>${esc(a.name)}</h2><div class="muted">${esc(a.role)}</div></div></div>
              <form id="profileForm" class="form-grid" novalidate>
                <div class="field"><label>Full name</label><input class="input" name="name" value="${esc(a.name)}"><div class="err" data-err="name"></div></div>
                <div class="field"><label>Phone</label><input class="input" name="phone" value="${esc(a.phone)}"></div>
                <div class="field full"><label>Email</label><input class="input" value="${esc(a.email)}" disabled></div>
                <div class="full"><button class="btn">Save profile</button></div>
              </form></div>
            <div class="card"><h2 style="margin-bottom:14px">Change password</h2>
              <form id="pwForm" class="form-grid" novalidate>
                <div class="field full"><label>Current password</label><input class="input" type="password" name="current"><div class="err" data-err="current"></div></div>
                <div class="field"><label>New password</label><input class="input" type="password" name="next"><div class="err" data-err="next"></div></div>
                <div class="field"><label>Confirm new password</label><input class="input" type="password" name="confirm"><div class="err" data-err="confirm"></div></div>
                <div class="full"><button class="btn">Update password</button></div>
              </form></div>
          </div>
          <div class="stack">
            <div class="card"><h2 style="margin-bottom:14px">Recent activity</h2>
              <ul class="timeline">${S.activity.slice(0, 8).map(x => `<li class="done"><span class="dot">✓</span><div><div>${esc(x.text)}</div><div class="small muted">${dateTime(x.at)}</div></div></li>`).join('')}</ul></div>
            <div class="card"><h2>Prototype data</h2><p class="muted small">Changes are saved in this browser only. Reset to restore the original demo data.</p>
              <button class="btn danger" data-action="resetData">Reset demo data</button></div>
          </div>
        </div>`;
    },
  };

  // -------------------------------------------------------- action handlers
  const actions = {
    setFilter: d => { ui[d.key] = d.val; render(); },
    viewRequest: d => {
      const r = find(d.id); const m = member(r.memberId);
      const steps = r.status === 'rejected' ? ['pending', 'rejected'] : S.flow;
      const cur = steps.indexOf(r.status);
      openModal(`
        <div class="modal-head"><div><div class="muted small">Collection request</div><h2>${r.id}</h2></div><button class="icon-btn" data-close aria-label="Close">${icon('x', 'width="18"')}</button></div>
        <div class="row" style="margin-bottom:18px">${badge(r.status)}${r.points ? `<span class="badge b-yellow">+${r.points} pts</span>` : ''}</div>
        <dl class="kv">
          <dt>Member</dt><dd>${esc(m.name)}<div class="small muted">${esc(m.email)} · ${esc(m.phone)}</div></dd>
          <dt>Area</dt><dd>${esc(m.area)}</dd>
          <dt>Schedule</dt><dd>${date(r.scheduled)}, ${esc(r.slot)}</dd>
          <dt>Operator</dt><dd>${r.operatorId ? esc(operator(r.operatorId).name) : '—'}</dd>
          <dt>Materials</dt><dd>${r.items.map(i => `${esc(cat(i.category).name)} · ${kg(i.kg)}`).join('<br>')}</dd>
          <dt>Weight</dt><dd>${kg(estKg(r))} estimated${r.actualKg ? ` · <strong>${kg(r.actualKg)} verified</strong>` : ''}</dd>
          ${r.rejectionReason ? `<dt>Rejection reason</dt><dd style="color:var(--danger)">${esc(r.rejectionReason)}</dd>` : ''}
        </dl>
        <h3 style="margin:22px 0 12px">Status timeline</h3>
        <ul class="timeline">${steps.map((s, i) => `<li class="${i < cur || r.status === 'completed' ? 'done' : i === cur ? 'current' : ''}"><span class="dot">${i < cur || r.status === 'completed' ? '✓' : ''}</span><div><div style="font-weight:600">${label(s)}</div><div class="small muted">${dateTime(r.history[s])}</div></div></li>`).join('')}</ul>
        <div class="modal-foot">
          ${r.status === 'pending' ? `<button class="btn danger" data-action="reject" data-id="${r.id}">Reject</button><button class="btn" data-action="approve" data-id="${r.id}">Approve</button>` : ''}
          ${r.status === 'approved' ? `<a class="btn" href="#/assignments" data-close>Assign operator</a>` : ''}
          ${['collected', 'verified'].includes(r.status) ? `<a class="btn" href="#/verification" data-close>Go to verification</a>` : ''}
        </div>`, { drawer: true });
    },
    approve: d => { api.approve(d.id); save(); closeModal(); render(); toast(`${d.id} approved. Assign an operator next.`); },
    reject: d => {
      formModal(`Reject ${d.id}`, [{ name: 'reason', label: 'Reason shown to the member', type: 'select', full: true, value: 'Below the 2 kg minimum collection weight.',
        options: ['Below the 2 kg minimum collection weight.', 'Materials not accepted for doorstep collection.', 'Address outside the service area.', 'Duplicate request.'] }],
      'Reject request', v => { api.reject(d.id, v.reason); save(); render(); toast(`${d.id} rejected`); });
    },
    assign: d => {
      const sel = document.getElementById('op-' + d.id);
      if (!sel || !sel.value) { toast('No operator on duty to assign.'); return; }
      api.assign(d.id, sel.value); save(); render(); toast(`${d.id} assigned to ${operator(sel.value).name}`);
    },
    verify: d => {
      const v = parseFloat(document.getElementById('kg-' + d.id).value);
      if (!(v > 0) || v > 500) { toast('Enter a verified weight between 0.1 and 500 kg.'); return; }
      api.verify(d.id, v); save(); render(); toast(`${d.id} verified at ${kg(v)}`);
    },
    complete: d => {
      const r = find(d.id);
      confirmBox(`Complete ${d.id}?`, `${ptsFor(r, effKg(r))} points will be credited to ${member(r.memberId).name}.`, 'Complete & credit', () => {
        const pts = api.complete(d.id); save(); render(); toast(`${d.id} completed · +${pts} points credited`);
      });
    },
    // users
    addUser: () => formModal('Add user', [
      { name: 'name', label: 'Full name', required: true, full: true },
      { name: 'email', label: 'Email', type: 'email', required: true, validate: v => S.members.some(m => m.email === v.toLowerCase()) ? 'Email already registered' : '' },
      { name: 'phone', label: 'Phone', required: true },
      { name: 'area', label: 'Area', required: true, full: true },
    ], 'Create user', v => {
      S.members.push({ id: nextId('u', S.members), name: v.name, email: v.email.toLowerCase(), phone: v.phone, area: v.area, joined: new Date().toISOString(), status: 'active' });
      log(`Created user ${v.name}`); save(); render(); toast(`${v.name} added`);
    }),
    viewUser: d => {
      const m = member(d.id); const reqs = S.requests.filter(r => r.memberId === m.id);
      openModal(`<div class="modal-head"><div class="cell-user"><div class="avatar lg">${initials(m.name)}</div><div><h2>${esc(m.name)}</h2><div class="muted">${esc(m.email)}</div></div></div><button class="icon-btn" data-close aria-label="Close">${icon('x', 'width="18"')}</button></div>
        <dl class="kv"><dt>Phone</dt><dd>${esc(m.phone)}</dd><dt>Area</dt><dd>${esc(m.area)}</dd><dt>Joined</dt><dd>${date(m.joined)}</dd><dt>Status</dt><dd>${badge(m.status)}</dd><dt>Points balance</dt><dd>${num(balance(m.id))}</dd></dl>
        <h3 style="margin:22px 0 10px">Requests (${reqs.length})</h3>
        ${reqs.map(r => `<div class="row" style="padding:10px 0;border-bottom:1px solid var(--border)"><strong>${r.id}</strong><span class="muted small">${esc(catNames(r))} · ${kg(effKg(r))}</span><span class="spacer"></span>${badge(r.status)}</div>`).join('') || '<p class="muted">No requests yet.</p>'}`, { drawer: true });
    },
    toggleUser: d => {
      const m = member(d.id);
      const go = () => { m.status = m.status === 'active' ? 'suspended' : 'active'; log(`${m.status === 'active' ? 'Activated' : 'Suspended'} ${m.name}`); save(); render(); toast(`${m.name} ${m.status}`); };
      m.status === 'active' ? confirmBox(`Suspend ${m.name}?`, 'They will not be able to book collections until reactivated.', 'Suspend', go, true) : go();
    },
    // operators
    addOperator: () => actions.editOperator({}),
    editOperator: d => {
      const o = operator(d.id) || {};
      formModal(o.id ? 'Edit operator' : 'Add operator', [
        { name: 'name', label: 'Full name', required: true, value: o.name, full: true },
        { name: 'email', label: 'Email', type: 'email', required: true, value: o.email },
        { name: 'phone', label: 'Phone', required: true, value: o.phone },
        { name: 'zone', label: 'Service zone', required: true, value: o.zone },
        { name: 'vehicle', label: 'Vehicle', required: true, value: o.vehicle },
      ], o.id ? 'Save changes' : 'Add operator', v => {
        if (o.id) Object.assign(o, v); else S.operators.push({ id: nextId('op', S.operators), ...v, status: 'active', joined: new Date().toISOString() });
        log(`${o.id ? 'Updated' : 'Added'} operator ${v.name}`); save(); render(); toast(`Operator ${v.name} saved`);
      });
    },
    toggleOperator: d => { const o = operator(d.id); o.status = o.status === 'active' ? 'off-duty' : 'active'; save(); render(); toast(`${o.name} is ${o.status === 'active' ? 'on duty' : 'off duty'}`); },
    // centres
    editCentre: d => {
      const c = S.centres.find(x => x.id === d.id) || { materials: [] };
      formModal(c.id ? 'Edit centre' : 'Add recycling centre', [
        { name: 'name', label: 'Centre name', required: true, value: c.name, full: true },
        { name: 'address', label: 'Address', required: true, value: c.address, full: true },
        { name: 'lat', label: 'Latitude', type: 'number', step: 'any', required: true, value: c.lat ?? 3.0733, validate: v => Math.abs(+v) > 90 ? 'Invalid latitude' : '' },
        { name: 'lng', label: 'Longitude', type: 'number', step: 'any', required: true, value: c.lng ?? 101.5185, validate: v => Math.abs(+v) > 180 ? 'Invalid longitude' : '' },
        { name: 'hours', label: 'Opening hours', required: true, value: c.hours },
        { name: 'phone', label: 'Phone', required: true, value: c.phone },
        { name: 'materials', label: 'Accepted materials', type: 'checks', required: true, full: true, value: c.materials, options: S.categories.map(x => ({ value: x.id, label: x.name })) },
      ], c.id ? 'Save changes' : 'Add centre', v => {
        const data = { ...v, lat: +v.lat, lng: +v.lng };
        if (c.id) Object.assign(c, data); else S.centres.push({ id: nextId('c', S.centres), ...data, status: 'open' });
        log(`${c.id ? 'Updated' : 'Added'} centre ${v.name}`); save(); render(); toast(`${v.name} saved`);
      });
    },
    toggleCentre: d => { const c = S.centres.find(x => x.id === d.id); c.status = c.status === 'open' ? 'closed' : 'open'; save(); render(); toast(`${c.name} marked ${c.status}`); },
    deleteCentre: d => {
      const c = S.centres.find(x => x.id === d.id);
      confirmBox('Delete centre?', `${c.name} will be removed from the mobile map.`, 'Delete', () => {
        S.centres = S.centres.filter(x => x.id !== d.id); log(`Deleted centre ${c.name}`); save(); render(); toast('Centre deleted');
      }, true);
    },
    // categories
    editCategory: d => {
      const c = S.categories.find(x => x.id === d.id) || {};
      formModal(c.id ? `Edit ${c.name}` : 'Add category', [
        { name: 'name', label: 'Name', required: true, value: c.name },
        { name: 'points', label: 'Points per kg', type: 'number', min: 1, required: true, value: c.points },
        { name: 'co2', label: 'CO₂ saved per kg', type: 'number', min: 0, step: '0.1', required: true, value: c.co2 },
        { name: 'desc', label: 'Short description', required: true, value: c.desc, full: true },
      ], c.id ? 'Save changes' : 'Add category', v => {
        const data = { name: v.name, desc: v.desc, points: Math.round(+v.points), co2: +v.co2 };
        if (c.id) Object.assign(c, data); else S.categories.push({ id: v.name.toLowerCase().replace(/\W+/g, '-'), ...data, active: true });
        log(`${c.id ? 'Updated' : 'Added'} category ${v.name}`); save(); render(); toast(`${v.name} saved`);
      });
    },
    toggleCategory: d => { const c = S.categories.find(x => x.id === d.id); c.active = !c.active; save(); render(); toast(`${c.name} ${c.active ? 'shown' : 'hidden'} in the app`); },
    // rewards
    editReward: d => {
      const w = S.rewards.find(x => x.id === d.id) || {};
      formModal(w.id ? 'Edit reward' : 'Add reward', [
        { name: 'name', label: 'Reward name', required: true, value: w.name, full: true },
        { name: 'type', label: 'Type', type: 'select', value: w.type || 'Recycling Voucher', options: ['Recycling Voucher', 'Eco Merchandise', 'Shopping Voucher', 'Sustainable Living'] },
        { name: 'partner', label: 'Partner', required: true, value: w.partner },
        { name: 'points', label: 'Points required', type: 'number', min: 1, required: true, value: w.points },
        { name: 'stock', label: 'Stock', type: 'number', min: 0, required: true, value: w.stock },
      ], w.id ? 'Save changes' : 'Add reward', v => {
        const data = { ...v, points: Math.round(+v.points), stock: Math.round(+v.stock) };
        if (w.id) Object.assign(w, data); else S.rewards.push({ id: nextId('r', S.rewards), ...data, active: true });
        log(`${w.id ? 'Updated' : 'Added'} reward ${v.name}`); save(); render(); toast(`${v.name} saved`);
      });
    },
    toggleReward: d => { const w = S.rewards.find(x => x.id === d.id); w.active = !w.active; save(); render(); toast(`${w.name} ${w.active ? 'listed' : 'unlisted'}`); },
    exportTx: () => {
      const rows = [['id', 'member', 'type', 'points', 'reference', 'description', 'date'],
        ...S.transactions.map(t => [t.id, member(t.userId).name, t.type, t.points, t.ref, t.desc, t.date])];
      const csv = rows.map(r => r.map(v => `"${String(v).replace(/"/g, '""')}"`).join(',')).join('\n');
      const a = document.createElement('a');
      a.href = URL.createObjectURL(new Blob([csv], { type: 'text/csv' }));
      a.download = 'ecocollect-transactions.csv'; a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 1000);
      toast('CSV exported');
    },
    resetData: () => confirmBox('Reset demo data?', 'All changes made in this browser will be lost.', 'Reset', () => {
      S = clone(window.ECO_SEED); save(); render(); toast('Demo data restored');
    }, true),
    logout: () => { setAuthed(false); location.hash = ''; boot(); },
  };

  // ------------------------------------------------------------------ shell
  function shell() {
    const c = counts();
    return `<div class="app">
      <aside class="sidebar" aria-label="Main navigation">
        <div class="brand"><div class="brand-mark">${icon('recycle', 'width="22" style="color:#A8D99B"')}</div><div><div class="brand-name">Eco<span>Collect</span></div><div class="brand-sub">Admin Dashboard</div></div></div>
        <nav class="nav">${NAV.map(([group, items]) => `<div class="nav-label">${group}</div>${items.map(([id, text, ic]) => `<a href="#/${id}" data-page="${id}">${icon(ic)}<span>${text}</span>${c[id] ? `<span class="badge b-yellow">${c[id]}</span>` : ''}</a>`).join('')}`).join('')}</nav>
        <div class="sidebar-foot"><div class="avatar">${initials(S.admin.name)}</div><div style="flex:1;min-width:0"><div style="font-weight:600;font-size:13px">${esc(S.admin.name)}</div><div class="small" style="color:var(--grey)">Administrator</div></div>
          <button class="icon-btn" style="background:transparent;border-color:rgba(255,255,255,.15);color:#fff" data-action="logout" aria-label="Log out">${icon('logout', 'width="17"')}</button></div>
      </aside>
      <div class="scrim" id="scrim"></div>
      <div class="main">
        <header class="topbar">
          <button class="icon-btn menu-btn" id="menuBtn" aria-label="Open menu">${icon('menu', 'width="19"')}</button>
          <form class="search input-icon" id="globalSearch">${icon('search')}<input class="input" name="q" placeholder="Search request ID or member…" aria-label="Search requests"></form>
          <span class="spacer"></span>
          <a class="icon-btn" href="#/requests" aria-label="Pending requests">${icon('bell', 'width="19"')}${c.requests ? '<span class="dot"></span>' : ''}</a>
          <a href="#/profile" class="avatar" aria-label="Profile">${initials(S.admin.name)}</a>
        </header>
        <main class="content" id="content"></main>
      </div></div>`;
  }

  function loginView() {
    return `<div class="login">
      <div class="login-art">
        <div class="blob" style="width:420px;height:420px;background:rgba(168,217,155,.12);right:-120px;top:-100px"></div>
        <div class="blob" style="width:160px;height:160px;background:#FFD95A;right:80px;bottom:120px"></div>
        <div class="brand"><div class="brand-mark" style="background:#17251B">${icon('recycle', 'width="22" style="color:#A8D99B"')}</div><div class="brand-name">Eco<span>Collect</span></div></div>
        <div style="position:relative;max-width:420px"><h1 style="font-size:38px;color:#fff">Recycle Today,<br>Sustain Tomorrow.</h1>
          <p style="color:#A8D99B">Manage community collections, operators and rewards from one place.</p></div>
        <div class="small" style="color:#A8D99B">Smart Community Recycling &amp; Collection Management System</div>
      </div>
      <div class="login-form"><form id="loginForm" novalidate>
        <div><h1>Admin sign in</h1><p class="muted" style="margin:4px 0 0">Use your administrator account.</p></div>
        <div class="field"><label for="le">Email</label><input class="input" id="le" name="email" type="email" autocomplete="username"></div>
        <div class="field"><label for="lp">Password</label><input class="input" id="lp" name="password" type="password" autocomplete="current-password"><div class="err" id="loginErr"></div></div>
        <button class="btn" style="height:48px">Sign in</button>
        <div class="demo-note"><strong>Demo account (Phase 1)</strong><br>admin@ecocollect.my · password123
          <button type="button" class="btn ghost sm" id="fillDemo" style="margin-top:4px">Fill in</button></div>
      </form></div></div>`;
  }

  // ----------------------------------------------------------------- render
  function render() {
    const content = document.getElementById('content');
    if (!content) return;
    const page = (location.hash.replace(/^#\/?/, '') || 'overview').split('?')[0];
    const fn = pages[page] || pages.overview;
    content.innerHTML = fn();
    document.querySelectorAll('.nav a').forEach(a => a.classList.toggle('active', a.dataset.page === (pages[page] ? page : 'overview')));
    // refresh nav counters
    const c = counts();
    document.querySelectorAll('.nav a').forEach(a => {
      const b = a.querySelector('.badge'); const n = c[a.dataset.page];
      if (b && !n) b.remove();
      else if (n) { if (b) b.textContent = n; else a.insertAdjacentHTML('beforeend', `<span class="badge b-yellow">${n}</span>`); }
    });
    const pf = document.getElementById('profileForm');
    if (pf) pf.onsubmit = e => {
      e.preventDefault();
      const name = pf.name.value.trim();
      pf.querySelector('[data-err="name"]').textContent = name ? '' : 'Name is required';
      if (!name) return;
      S.admin.name = name; S.admin.phone = pf.phone.value.trim(); log('Updated profile'); save(); boot(); toast('Profile saved');
    };
    const pw = document.getElementById('pwForm');
    if (pw) pw.onsubmit = e => {
      e.preventDefault();
      const err = (n, m) => pw.querySelector(`[data-err="${n}"]`).textContent = m;
      ['current', 'next', 'confirm'].forEach(n => err(n, ''));
      let ok = true;
      if (pw.current.value !== 'password123') { err('current', 'Current password is incorrect'); ok = false; }
      if (pw.next.value.length < 8 || !/\d/.test(pw.next.value)) { err('next', 'At least 8 characters incl. a number'); ok = false; }
      if (pw.confirm.value !== pw.next.value) { err('confirm', 'Passwords do not match'); ok = false; }
      if (ok) { pw.reset(); log('Changed password'); save(); toast('Password updated (simulated)'); }
    };
    document.body.classList.remove('nav-open');
  }

  function boot() {
    const root = document.getElementById('root');
    if (!authed()) {
      root.innerHTML = loginView();
      const f = document.getElementById('loginForm');
      document.getElementById('fillDemo').onclick = () => { f.email.value = 'admin@ecocollect.my'; f.password.value = 'password123'; };
      f.onsubmit = e => {
        e.preventDefault();
        if (f.email.value.trim().toLowerCase() === S.admin.email && f.password.value === 'password123') {
          setAuthed(true); log('Signed in to the dashboard'); save();
          if (!location.hash) location.hash = '#/overview';
          boot();
        } else document.getElementById('loginErr').textContent = 'Incorrect email or password.';
      };
      return;
    }
    root.innerHTML = shell();
    document.getElementById('menuBtn').onclick = () => document.body.classList.add('nav-open');
    document.getElementById('scrim').onclick = () => document.body.classList.remove('nav-open');
    document.getElementById('globalSearch').onsubmit = e => {
      e.preventDefault();
      ui.reqQuery = e.target.q.value.trim(); ui.reqFilter = 'all';
      location.hash === '#/requests' ? render() : (location.hash = '#/requests');
    };
    render();
  }

  // Delegated events for every page.
  document.addEventListener('click', e => {
    const el = e.target.closest('[data-action]');
    if (!el || !actions[el.dataset.action]) return;
    e.preventDefault();
    actions[el.dataset.action](el.dataset);
  });
  let typing;
  document.addEventListener('input', e => {
    const key = e.target.dataset?.model;
    if (!key) return;
    ui[key] = e.target.value;
    clearTimeout(typing);
    typing = setTimeout(() => {
      const pos = e.target.selectionStart;
      render();
      const again = document.querySelector(`[data-model="${key}"]`);
      if (again) { again.focus(); again.setSelectionRange(pos, pos); }
    }, 180);
  });
  window.addEventListener('hashchange', () => { closeModal(); authed() ? render() : boot(); });
  boot();
})();
