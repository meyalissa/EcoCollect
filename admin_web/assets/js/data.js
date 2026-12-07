/* EcoCollect Admin — Phase 1 mock data.
 * Mirrors lib/data/mock_data.dart in the Flutter app (same IDs, categories,
 * rewards). Phase 2 replaces this with calls to the Laravel REST API.
 */
(function () {
  const day = 864e5;
  const now = Date.now();
  const ago = (d, h = 10) => {
    const t = new Date(now - d * day);
    t.setHours(h, 0, 0, 0);
    return t.toISOString();
  };

  const categories = [
    { id: 'plastic', name: 'Plastic', points: 20, co2: 1.5, active: true, desc: 'Bottles, containers and packaging' },
    { id: 'paper', name: 'Paper', points: 15, co2: 0.9, active: true, desc: 'Newspapers, office paper, books' },
    { id: 'glass', name: 'Glass', points: 10, co2: 0.3, active: true, desc: 'Jars and bottles of any colour' },
    { id: 'metal', name: 'Metal', points: 30, co2: 4.0, active: true, desc: 'Aluminium and steel cans' },
    { id: 'electronics', name: 'Electronics', points: 50, co2: 2.5, active: true, desc: 'Phones, chargers, small devices' },
    { id: 'cardboard', name: 'Cardboard', points: 12, co2: 0.8, active: true, desc: 'Boxes and packaging board' },
  ];

  const members = [
    ['u1', 'Melissa Hana', 'member@ecocollect.my', '012-345 6789', 'Seksyen 3, Shah Alam', 210],
    ['u2', 'Nur Aisyah Kamal', 'aisyah.k@mail.my', '013-221 9087', 'Seksyen 9, Shah Alam', 180],
    ['u3', 'Daniel Lim', 'daniel.lim@mail.my', '016-554 0021', 'Seksyen 13, Shah Alam', 160],
    ['u4', 'Siti Rahmah Idris', 'siti.rahmah@mail.my', '019-330 7712', 'Glenmarie, Shah Alam', 150],
    ['u5', 'Arjun Kumar', 'arjun.k@mail.my', '012-908 3345', 'Bukit Jelutong, Shah Alam', 140],
    ['u6', 'Farah Nabila', 'farah.n@mail.my', '011-2234 5566', 'Setia Alam', 120],
    ['u7', 'Hafiz Rahman', 'hafiz.r@mail.my', '017-665 3321', 'Seksyen 7, Shah Alam', 95],
    ['u8', 'Chloe Tan', 'chloe.tan@mail.my', '012-776 1290', 'Kota Kemuning', 80],
    ['u9', 'Amirul Hakim', 'amirul.h@mail.my', '014-998 2210', 'Seksyen 24, Shah Alam', 60],
    ['u10', 'Priya Devi', 'priya.d@mail.my', '016-120 4478', 'Subang Bestari', 45],
    ['u11', 'Zulkifli Omar', 'zul.omar@mail.my', '019-887 3301', 'Seksyen 18, Shah Alam', 30],
    ['u12', 'Mei Ling Wong', 'meiling.w@mail.my', '012-443 9087', 'Setia Alam', 12],
  ].map(([id, name, email, phone, area, d], i) => ({
    id, name, email, phone, area, joined: ago(d), status: i === 10 ? 'suspended' : 'active',
  }));

  const operators = [
    { id: 'op1', name: 'Aiman Hakim', email: 'operator@ecocollect.my', phone: '017-882 4410', zone: 'Shah Alam Central', vehicle: 'Isuzu NLR · BMC 4410', status: 'active', joined: ago(400) },
    { id: 'op2', name: 'Kavitha Raj', email: 'kavitha@ecocollect.my', phone: '012-551 2290', zone: 'Setia Alam', vehicle: 'Hino 300 · WXK 2290', status: 'active', joined: ago(300) },
    { id: 'op3', name: 'Faizal Ismail', email: 'faizal@ecocollect.my', phone: '013-778 6612', zone: 'Glenmarie & Subang', vehicle: 'Isuzu NLR · BNA 6612', status: 'active', joined: ago(240) },
    { id: 'op4', name: 'Jason Ng', email: 'jason.ng@ecocollect.my', phone: '016-330 1188', zone: 'Kota Kemuning', vehicle: 'Mitsubishi Fuso · VBB 1188', status: 'off-duty', joined: ago(90) },
  ];

  const centres = [
    { id: 'c1', name: 'Shah Alam Community Recycling Hub', address: 'Jalan Plumbum 7/102, Seksyen 7, 40000 Shah Alam', lat: 3.0738, lng: 101.4990, hours: 'Mon–Sat, 8:00 AM – 6:00 PM', phone: '03-5510 2233', materials: ['plastic', 'paper', 'metal', 'cardboard'], status: 'open' },
    { id: 'c2', name: 'GreenCycle Buy-Back Centre', address: 'Lot 22, Jalan Utarid U5/12, Seksyen U5, Shah Alam', lat: 3.1013, lng: 101.5065, hours: 'Daily, 9:00 AM – 7:00 PM', phone: '03-7845 1190', materials: ['plastic', 'glass', 'metal', 'paper'], status: 'open' },
    { id: 'c3', name: 'E-Waste Collection Point i-City', address: 'Persiaran Multimedia, i-City, Seksyen 7, Shah Alam', lat: 3.0652, lng: 101.4848, hours: 'Mon–Fri, 10:00 AM – 8:00 PM', phone: '03-5521 8800', materials: ['electronics', 'metal'], status: 'closed' },
    { id: 'c4', name: 'Klang Valley Paper & Board Depot', address: 'Jalan Kebun Nenas, Seksyen 32, 40460 Shah Alam', lat: 3.0254, lng: 101.5163, hours: 'Mon–Sat, 8:30 AM – 5:30 PM', phone: '03-5121 4567', materials: ['paper', 'cardboard'], status: 'open' },
    { id: 'c5', name: 'Setia Alam Eco Drop-Off', address: 'Jalan Setia Prima, Setia Alam, 40170 Shah Alam', lat: 3.1095, lng: 101.4615, hours: 'Daily, 7:00 AM – 9:00 PM', phone: '03-3343 9001', materials: ['plastic', 'glass', 'paper', 'cardboard', 'metal'], status: 'open' },
  ];

  const rewards = [
    { id: 'r1', name: 'RM5 Recycling Voucher', type: 'Recycling Voucher', points: 500, stock: 120, partner: 'EcoCollect Partner Centres', active: true },
    { id: 'r2', name: 'Bamboo Cutlery Set', type: 'Eco Merchandise', points: 800, stock: 35, partner: 'Hijau Living Co.', active: true },
    { id: 'r3', name: 'RM10 Grocery Voucher', type: 'Shopping Voucher', points: 1000, stock: 80, partner: 'FreshMart', active: true },
    { id: 'r4', name: 'Insulated Steel Bottle', type: 'Eco Merchandise', points: 1200, stock: 20, partner: 'EcoCollect Store', active: true },
    { id: 'r5', name: 'Herb Garden Starter Kit', type: 'Sustainable Living', points: 900, stock: 40, partner: 'Taman Kita', active: true },
    { id: 'r6', name: 'Beeswax Food Wraps', type: 'Sustainable Living', points: 700, stock: 50, partner: 'Hijau Living Co.', active: true },
    { id: 'r7', name: 'RM20 Shopping Voucher', type: 'Shopping Voucher', points: 1800, stock: 30, partner: 'Kedai Lestari', active: true },
    { id: 'r8', name: 'Free Bulky Pickup Pass', type: 'Recycling Voucher', points: 600, stock: 60, partner: 'EcoCollect', active: true },
  ];

  const slots = ['8:00 AM – 10:00 AM', '10:00 AM – 12:00 PM', '2:00 PM – 4:00 PM', '4:00 PM – 6:00 PM'];
  const flow = ['pending', 'approved', 'assigned', 'collected', 'verified', 'completed'];

  // [id, member, items, status, createdDaysAgo, operator, actualKg]
  const raw = [
    ['EC-1024', 'u1', [['plastic', 3.5], ['cardboard', 4]], 'assigned', 2, 'op1'],
    ['EC-1023', 'u6', [['paper', 4], ['glass', 3]], 'approved', 1],
    ['EC-1022', 'u3', [['electronics', 3], ['metal', 2.5]], 'assigned', 2, 'op1'],
    ['EC-1021', 'u2', [['paper', 5], ['plastic', 2]], 'assigned', 3, 'op1'],
    ['EC-1020', 'u8', [['plastic', 6]], 'pending', 0],
    ['EC-1019', 'u1', [['electronics', 2]], 'pending', 0],
    ['EC-1018', 'u9', [['cardboard', 9], ['paper', 2]], 'pending', 1],
    ['EC-1017', 'u4', [['cardboard', 12]], 'collected', 4, 'op1', 11.6],
    ['EC-1016', 'u7', [['metal', 4], ['plastic', 3]], 'collected', 5, 'op2', 7.4],
    ['EC-1015', 'u10', [['glass', 8]], 'verified', 6, 'op3', 7.9],
    ['EC-1014', 'u5', [['plastic', 4], ['paper', 4]], 'completed', 7, 'op2', 8.3],
    ['EC-1012', 'u1', [['paper', 6], ['metal', 1.5]], 'completed', 9, 'op1', 7.8],
    ['EC-1011', 'u6', [['electronics', 4]], 'completed', 12, 'op3', 3.6],
    ['EC-1009', 'u5', [['glass', 6], ['plastic', 3]], 'completed', 10, 'op1', 9.4],
    ['EC-1008', 'u2', [['cardboard', 10]], 'completed', 15, 'op2', 10.2],
    ['EC-1006', 'u1', [['plastic', 5], ['glass', 4]], 'completed', 21, 'op1', 9.2],
    ['EC-1004', 'u3', [['metal', 6]], 'completed', 26, 'op3', 5.7],
    ['EC-1002', 'u12', [['paper', 3]], 'rejected', 28],
    ['EC-0998', 'u1', [['glass', 1]], 'rejected', 33],
    ['EC-0995', 'u8', [['plastic', 7], ['cardboard', 5]], 'completed', 38, 'op2', 12.4],
    ['EC-0991', 'u4', [['paper', 9]], 'completed', 45, 'op1', 9.6],
    ['EC-0987', 'u1', [['cardboard', 8], ['paper', 3]], 'completed', 47, 'op1', 11.4],
    ['EC-0980', 'u7', [['electronics', 5], ['metal', 3]], 'completed', 62, 'op3', 7.7],
    ['EC-0972', 'u9', [['plastic', 10]], 'completed', 75, 'op2', 9.8],
    ['EC-0961', 'u2', [['glass', 12], ['paper', 4]], 'completed', 90, 'op1', 15.3],
    ['EC-0950', 'u5', [['cardboard', 14]], 'completed', 105, 'op3', 13.1],
    ['EC-0941', 'u6', [['metal', 5], ['plastic', 5]], 'completed', 120, 'op2', 9.6],
    ['EC-0933', 'u3', [['paper', 11]], 'completed', 140, 'op1', 10.4],
    ['EC-0925', 'u10', [['electronics', 6]], 'completed', 160, 'op3', 5.9],
  ];

  const catPts = Object.fromEntries(categories.map(c => [c.id, c.points]));
  const requests = raw.map(([id, member, items, status, d, op, actualKg], i) => {
    const history = {};
    if (status === 'rejected') {
      history.pending = ago(d);
      history.rejected = ago(d - 1, 11);
    } else {
      flow.slice(0, flow.indexOf(status) + 1).forEach((s, k) => {
        history[s] = new Date(new Date(ago(d)).getTime() + k * 7 * 36e5).toISOString();
      });
    }
    const est = items.reduce((s, [, kg]) => s + kg, 0);
    const factor = (actualKg || est) / est;
    const points = status === 'completed'
      ? Math.round(items.reduce((s, [c, kg]) => s + kg * factor * catPts[c], 0)) : 0;
    return {
      id, memberId: member, items: items.map(([category, kg]) => ({ category, kg })),
      status, createdAt: ago(d), scheduled: ago(d - 2), slot: slots[i % 4],
      operatorId: op || null, actualKg: actualKg || null, points,
      rejectionReason: status === 'rejected' ? 'Below the 2 kg minimum collection weight.' : null,
      history,
    };
  });

  const transactions = [];
  let t = 1;
  requests.filter(r => r.status === 'completed').forEach(r => {
    transactions.push({ id: 'TX-' + String(t++).padStart(4, '0'), userId: r.memberId, type: 'earned', points: r.points, ref: r.id, desc: 'Collection ' + r.id + ' completed', date: r.history.completed });
  });
  [['u1', 'r8', 35, 'ECO-7Q2K'], ['u2', 'r1', 20, 'ECO-M4TX'], ['u5', 'r6', 14, 'ECO-9HBA'], ['u6', 'r3', 9, 'ECO-P2LD'], ['u8', 'r1', 5, 'ECO-ZK7R'], ['u3', 'r2', 3, 'ECO-W8EN']]
    .forEach(([u, r, d, code]) => {
      const rw = rewards.find(x => x.id === r);
      transactions.push({ id: 'TX-' + String(t++).padStart(4, '0'), userId: u, type: 'redeemed', points: rw.points, ref: code, desc: rw.name, date: ago(d, 15) });
    });

  window.ECO_SEED = {
    admin: { name: 'Nadia Azman', email: 'admin@ecocollect.my', phone: '03-5544 1000', role: 'System Administrator' },
    categories, members, operators, centres, rewards, requests, transactions, flow, slots,
    activity: [
      { text: 'Signed in to the dashboard', at: ago(0, 9) },
      { text: 'Assigned EC-1024 to Aiman Hakim', at: ago(1, 16) },
      { text: 'Approved EC-1023', at: ago(1, 11) },
      { text: 'Updated stock for Bamboo Cutlery Set', at: ago(3, 14) },
    ],
  };
})();
