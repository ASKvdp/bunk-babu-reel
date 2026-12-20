// usage: node cdp.js "<js expression>"
const expr = process.argv[2];
(async () => {
  const tabs = await (await fetch('http://127.0.0.1:9333/json/list')).json();
  const t = tabs.find(x => x.type === 'page' && x.url.includes('flow.google'));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  ws.onopen = () => ws.send(JSON.stringify({ id: 1, method: 'Runtime.evaluate', params: { expression: expr, returnByValue: true, awaitPromise: true } }));
  ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id === 1) { console.log(JSON.stringify(d.result.result.value ?? d.result, null, 1)); ws.close(); } };
})();
