const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawn } = require('node:child_process');

const chrome = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const output = path.resolve('artifacts/gift_hosting_9_8b');
const base = `http://${process.env.FIREBASE_HOSTING_EMULATOR_HOST || '127.0.0.1:5000'}`;
const url = `${base}/gift/claim/${'A'.repeat(32)}`;
const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'memory-drop-chrome-'));
fs.mkdirSync(output, { recursive: true });

const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function activePort() {
  const file = path.join(profile, 'DevToolsActivePort');
  for (let attempt = 0; attempt < 80; attempt++) {
    if (fs.existsSync(file)) return Number(fs.readFileSync(file, 'utf8').split('\n')[0]);
    await delay(100);
  }
  throw new Error('Chrome DevTools port did not open');
}

async function main() {
  const child = spawn(chrome, [
    '--headless=new', '--disable-gpu', '--no-first-run',
    '--remote-debugging-port=0', `--user-data-dir=${profile}`, 'about:blank',
  ], { stdio: 'ignore' });
  let socket;
  try {
    const port = await activePort();
    const pages = await (await fetch(`http://127.0.0.1:${port}/json`)).json();
    const page = pages.find((item) => item.type === 'page');
    if (!page) throw new Error('Chrome page unavailable');
    socket = new WebSocket(page.webSocketDebuggerUrl);
    await new Promise((resolve, reject) => {
      socket.addEventListener('open', resolve, { once: true });
      socket.addEventListener('error', reject, { once: true });
    });
    let serial = 0;
    const pending = new Map();
    socket.addEventListener('message', (event) => {
      const response = JSON.parse(event.data);
      if (!response.id) return;
      const request = pending.get(response.id);
      if (!request) return;
      pending.delete(response.id);
      if (response.error) request.reject(new Error(response.error.message));
      else request.resolve(response.result);
    });
    const send = (method, params = {}) => new Promise((resolve, reject) => {
      const id = ++serial;
      pending.set(id, { resolve, reject });
      socket.send(JSON.stringify({ id, method, params }));
    });

    await send('Page.enable');
    await send('Emulation.setDeviceMetricsOverride', {
      width: 390, height: 844, deviceScaleFactor: 1, mobile: true,
    });
    for (const theme of ['light', 'dark']) {
      await send('Emulation.setEmulatedMedia', {
        media: 'screen',
        features: [{ name: 'prefers-color-scheme', value: theme }],
      });
      for (const language of ['en', 'ru']) {
        await send('Emulation.setUserAgentOverride', {
          userAgent: 'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Mobile Safari/537.36',
          acceptLanguage: language,
        });
        await send('Page.navigate', { url: `${url}?visual=${theme}-${language}` });
        await delay(350);
        const layout = await send('Runtime.evaluate', {
          expression: '({width: document.documentElement.scrollWidth, viewport: innerWidth, language: navigator.language, scheme: matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light"})',
          returnByValue: true,
        });
        const metrics = layout.result.value;
        if (metrics.width > metrics.viewport || metrics.scheme !== theme ||
            !metrics.language.toLowerCase().startsWith(language)) {
          throw new Error(`Visual viewport mismatch: ${theme}/${language} ${JSON.stringify(metrics)}`);
        }
        const screenshot = await send('Page.captureScreenshot', {
          format: 'png', captureBeyondViewport: false,
        });
        fs.writeFileSync(
          path.join(output, `fallback_${theme}_${language}.png`),
          Buffer.from(screenshot.data, 'base64'),
        );
      }
    }
    process.stdout.write('Captured four 390px mobile Hosting fallback screenshots with verified themes and languages.\n');
  } finally {
    socket?.close();
    child.kill();
    try { fs.rmSync(profile, { recursive: true, force: true }); } catch (_) { }
  }
}

main().catch((error) => {
  process.stderr.write(`${error.stack || error}\n`);
  process.exitCode = 1;
});
