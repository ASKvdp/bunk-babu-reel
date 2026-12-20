(async () => {
  const tabs = await (await fetch('http://127.0.0.1:9333/json/list')).json();
  const t = tabs.find(x => x.type === 'page' && x.url.includes('flow.google'));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  ws.onopen = () => ws.send(JSON.stringify({ id: 1, method: 'Page.captureScreenshot', params: { format: 'png' } }));
  ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id === 1) { require('fs').writeFileSync(process.argv[2], Buffer.from(d.result.data, 'base64')); ws.close(); } };
})();
