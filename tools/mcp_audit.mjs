// Cycle 3 — the automatic browser loop, driven through @playwright/mcp.
//
//   node tools/mcp_audit.mjs [url]
//
// This is a small MCP client: it starts the Playwright MCP server in headless
// mode over stdio, asks it what tools it has, then lets it open the page, read
// the console, and take a screenshot.  No human, no window.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const URL_TO_AUDIT = process.argv[2] || 'https://blue-vase.pages.dev/';
const OUT = path.resolve('docs', 'audit');
fs.mkdirSync(OUT, { recursive: true });

const server = spawn('npx', ['-y', '@playwright/mcp@latest', '--headless', '--isolated', '--browser', 'chromium'], {
  stdio: ['pipe', 'pipe', 'pipe'],
  env: { ...process.env },
});

let buffer = '';
const pending = new Map();
let nextId = 1;

server.stdout.on('data', (chunk) => {
  buffer += chunk.toString('utf8');
  let index;
  while ((index = buffer.indexOf('\n')) >= 0) {
    const line = buffer.slice(0, index).trim();
    buffer = buffer.slice(index + 1);
    if (!line) continue;
    let message;
    try {
      message = JSON.parse(line);
    } catch {
      continue;
    }
    if (message.id !== undefined && pending.has(message.id)) {
      const { resolve } = pending.get(message.id);
      pending.delete(message.id);
      resolve(message);
    }
  }
});

const stderr = [];
server.stderr.on('data', (chunk) => stderr.push(chunk.toString('utf8')));

function send(method, params = {}) {
  const id = nextId++;
  const payload = JSON.stringify({ jsonrpc: '2.0', id, method, params });
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      pending.delete(id);
      reject(new Error(`timeout waiting for ${method}`));
    }, 120_000);
    pending.set(id, {
      resolve: (message) => {
        clearTimeout(timer);
        if (message.error) reject(new Error(`${method}: ${JSON.stringify(message.error)}`));
        else resolve(message.result);
      },
    });
    server.stdin.write(payload + '\n');
  });
}

function notify(method, params = {}) {
  server.stdin.write(JSON.stringify({ jsonrpc: '2.0', method, params }) + '\n');
}

async function callTool(name, args) {
  return send('tools/call', { name, arguments: args });
}

function textOf(result) {
  const parts = (result?.content || []).filter((c) => c.type === 'text').map((c) => c.text);
  return parts.join('\n');
}

function imageOf(result) {
  const img = (result?.content || []).find((c) => c.type === 'image');
  return img ? Buffer.from(img.data, 'base64') : null;
}

const report = { url: URL_TO_AUDIT, tools: [], console: '', screenshot: '', errors: [] };

try {
  const init = await send('initialize', {
    protocolVersion: '2024-11-05',
    capabilities: {},
    clientInfo: { name: 'bluevase-audit', version: '1.0.0' },
  });
  notify('notifications/initialized');
  console.log('MCP server:', init.serverInfo?.name, init.serverInfo?.version);

  const tools = await send('tools/list');
  report.tools = (tools.tools || []).map((t) => t.name);
  console.log('tools offered:', report.tools.length);
  console.log('  ' + report.tools.filter((n) => /navigate|console|screenshot|evaluate|network/.test(n)).join(', '));

  console.log('\n→ browser_navigate', URL_TO_AUDIT);
  const nav = await callTool('browser_navigate', { url: URL_TO_AUDIT });
  console.log(textOf(nav).split('\n').slice(0, 6).join('\n'));

  // let the engine boot and the first scene settle
  await callTool('browser_wait_for', { time: 12 });

  console.log('\n→ browser_console_messages');
  const consoleResult = await callTool('browser_console_messages', { onlyErrors: false });
  report.console = textOf(consoleResult);
  console.log(report.console.split('\n').slice(0, 12).join('\n'));

  console.log('\n→ browser_take_screenshot');
  const shotPath = path.join(OUT, 'mcp-boot.png');
  const shot = await callTool('browser_take_screenshot', {
    filename: shotPath,
    type: 'png',
    fullPage: false,
  });
  report.screenshot = shotPath;
  console.log(textOf(shot).split('\n').slice(0, 2).join(' '));
  if (fs.existsSync(shotPath)) console.log('saved', shotPath, fs.statSync(shotPath).size, 'bytes');

  console.log('\n→ browser_evaluate (what the stage is showing)');
  const state = await callTool('browser_evaluate', {
    function: '() => ({ scene: window.__bluevase && window.__bluevase.scene, title: document.title })',
  });
  console.log(textOf(state));

  const errorLines = report.console
    .split('\n')
    .map((line) => line.trim())
    .filter((line) => /^\[(ERROR|WARN)\]/.test(line) || /^Error:/.test(line));
  report.errors = errorLines;
  console.log('\nconsole errors:', errorLines.length);
} catch (error) {
  console.error('MCP audit failed:', error.message);
  if (stderr.length) console.error(stderr.join('').split('\n').slice(-6).join('\n'));
  report.errors.push(String(error));
} finally {
  fs.writeFileSync(path.join(OUT, 'mcp-audit.json'), JSON.stringify(report, null, 2));
  try {
    server.stdin.end();
    server.kill();
  } catch {
    /* ignore */
  }
  process.exit(report.errors.length ? 1 : 0);
}
