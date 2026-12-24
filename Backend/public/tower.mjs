const status = document.querySelector('#status');
const message = document.querySelector('#message');
const results = document.querySelector('#results');
let connection;
let retry;
let pulse;
let attempts = 0;
let cached = [];

function element(tag, value) {
  const item = document.createElement(tag);
  item.textContent = value;
  return item;
}

function clock(milliseconds) {
  const seconds = Math.floor(milliseconds / 1000);
  return Math.floor(seconds / 60) + ':' + String(seconds % 60).padStart(2, '0') + '.' + String(milliseconds % 1000).padStart(3, '0');
}

function draw(entries) {
  cached = entries;
  const courses = Map.groupBy ? Map.groupBy(entries, entry => entry.circuitName) : entries.reduce((all, entry) => {
    const current = all.get(entry.circuitName) ?? [];
    current.push(entry);
    all.set(entry.circuitName, current);
    return all;
  }, new Map());
  results.replaceChildren();
  message.hidden = entries.length > 0;
  message.textContent = 'Finish a timed run in the Camberworks iPhone app to post a result.';
  for (const circuit of [...courses.keys()].sort()) {
    const section = document.createElement('section');
    section.append(element('h2', circuit));
    const table = document.createElement('table');
    const header = table.createTHead().insertRow();
    for (const label of ['Pos.', 'Vehicle', 'Lap']) header.append(element('th', label));
    const body = table.createTBody();
    for (const [index, run] of courses.get(circuit).sort((a, b) => a.lapMS - b.lapMS || a.id.localeCompare(b.id)).entries()) {
      const row = body.insertRow();
      const rank = row.insertCell();
      rank.className = 'position';
      rank.textContent = String(index + 1).padStart(2, '0');
      row.insertCell().textContent = run.carName;
      const lap = row.insertCell();
      lap.className = 'time';
      lap.textContent = clock(run.lapMS);
    }
    section.append(table);
    results.append(section);
  }
}

function connect() {
  if (document.hidden) return;
  clearTimeout(retry);
  status.textContent = 'Connecting';
  const scheme = location.protocol === 'https:' ? 'wss:' : 'ws:';
  const socket = new WebSocket(scheme + '//' + location.host + '/v1/timing');
  connection = socket;
  socket.onmessage = event => {
    if (socket !== connection) return;
    let frame;
    try { frame = JSON.parse(event.data); } catch { socket.close(); return; }
    if (frame.v !== 1 || frame.type !== 'snapshot' || !Array.isArray(frame.entries)) return;
    attempts = 0;
    status.textContent = 'Live';
    draw(frame.entries);
  };
  socket.onopen = () => {
    clearInterval(pulse);
    pulse = setInterval(() => {
      if (socket.readyState === WebSocket.OPEN) socket.send(JSON.stringify({ v: 1, type: 'refresh' }));
    }, 20000);
  };
  socket.onclose = () => {
    if (socket !== connection) return;
    clearInterval(pulse);
    connection = undefined;
    status.textContent = 'Offline';
    if (cached.length === 0) message.textContent = 'The timing tower is offline. Reconnecting automatically…';
    attempts = Math.min(6, attempts + 1);
    if (!document.hidden) retry = setTimeout(connect, Math.pow(2, attempts) * 1000);
  };
}

document.addEventListener('visibilitychange', () => {
  if (document.hidden) {
    clearTimeout(retry);
    connection?.close();
  } else if (!connection || connection.readyState >= WebSocket.CLOSING) {
    connect();
  }
});

connect();
