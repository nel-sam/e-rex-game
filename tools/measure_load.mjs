// Measure a first visit in Chrome with a slowed-down network and processor.
//   node tools/serve_web.mjs &  node tools/measure_load.mjs [url] [screenshot.png]
// "Playable" is Flutter's first frame, when the game accepts the first tap.
import { spawn } from 'node:child_process';
import { mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const url = process.argv[2] ?? 'http://localhost:8080/';
const screenshot = process.argv[3];
const chrome =
  process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const profiles = [
  { name: 'No limits', cpu: 1 },
  { name: '4G: 9 Mbps, 85 ms, 4x slower CPU', mbps: 9, latency: 85, cpu: 4 },
  { name: 'Slow 4G: 1.6 Mbps, 150 ms, 4x slower CPU', mbps: 1.6, latency: 150, cpu: 4 },
];

for (const profile of profiles) {
  const folder = await mkdtemp(join(tmpdir(), 'buibui-'));
  const browser = spawn(chrome, [
    '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${folder}`,
    '--no-first-run', '--disable-extensions', 'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] });
  try {
    const endpoint = await new Promise((resolve, reject) => {
      let text = '';
      browser.stderr.on('data', (data) => {
        text += data;
        const match = text.match(/ws:\/\/127\.0\.0\.1:(\d+)/);
        if (match) resolve(`http://127.0.0.1:${match[1]}`);
      });
      browser.on('exit', () => reject(new Error(`Chrome stopped: ${text}`)));
    });
    const page = (await (await fetch(`${endpoint}/json`)).json()).find((t) => t.type === 'page');
    const socket = new WebSocket(page.webSocketDebuggerUrl);
    await new Promise((resolve) => (socket.onopen = resolve));

    let id = 0;
    const waiting = new Map();
    const requests = new Map();
    const errors = [];
    socket.onmessage = ({ data }) => {
      const message = JSON.parse(data);
      if (message.id) waiting.get(message.id)(message);
      const { method, params } = message;
      if (method === 'Network.requestWillBeSent') requests.set(params.requestId, { url: params.request.url, bytes: 0 });
      if (method === 'Network.loadingFinished') requests.get(params.requestId).bytes = params.encodedDataLength;
      if (method === 'Runtime.exceptionThrown') errors.push(params.exceptionDetails.exception?.description);
      if (method === 'Runtime.consoleAPICalled' && params.type === 'error') errors.push(params.args[0]?.value);
    };
    const send = (method, params = {}) => new Promise((resolve) => {
      waiting.set(++id, (message) => resolve(message.result));
      socket.send(JSON.stringify({ id, method, params }));
    });
    const evaluate = async (expression) =>
      (await send('Runtime.evaluate', { expression, awaitPromise: true })).result.value;

    await send('Network.enable');
    await send('Runtime.enable');
    await send('Page.enable');
    await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 3, mobile: true });
    await send('Emulation.setCPUThrottlingRate', { rate: profile.cpu });
    if (profile.mbps) {
      await send('Network.emulateNetworkConditions', {
        offline: false, latency: profile.latency,
        downloadThroughput: (profile.mbps * 1e6) / 8, uploadThroughput: 1e6 / 8,
      });
    }
    await send('Page.navigate', { url });
    let ready = null;
    for (let i = 0; i < 300 && ready == null; i++) {
      await new Promise((resolve) => setTimeout(resolve, 200));
      ready = await evaluate(`performance.getEntriesByName('game-ready')[0]?.startTime ?? null`);
    }
    const atReady = [...requests.values()];
    const logo = await evaluate(`performance.getEntriesByName('first-contentful-paint')[0]?.startTime`);
    const kb = (list) => Math.round(list.reduce((sum, r) => sum + r.bytes, 0) / 1024);
    console.log(`\n${profile.name}`);
    console.log(`  loading screen ${Math.round(logo)} ms, playable ${ready == null ? 'NEVER' : Math.round(ready)} ms`);
    console.log(`  downloaded ${kb(atReady)} KB in ${atReady.length} requests`);
    if (errors.length) console.log('  errors:', errors);
    if (profile === profiles[0]) {
      for (const r of atReady.sort((a, b) => b.bytes - a.bytes)) console.log(`  ${String(kb([r])).padStart(6)} KB  ${r.url}`);
      if (screenshot) {
        await new Promise((resolve) => setTimeout(resolve, 500));
        await writeFile(screenshot, Buffer.from((await send('Page.captureScreenshot')).data, 'base64'));
      }
    }
    socket.close();
  } finally {
    browser.removeAllListeners('exit');
    const closed = new Promise((resolve) => browser.on('exit', resolve));
    browser.kill();
    await closed;
    await rm(folder, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  }
}
