const { spawnSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');

const serverDir = path.join(__dirname, '..', 'mock_server');
const endpoint = 'http://127.0.0.1:3000';

async function start() {
  console.log('Starting Eodi debug API');
  let response;
  try {
    response = await fetch(endpoint + '/__eodi_health', {
      signal: AbortSignal.timeout(2500),
    });
  } catch (error) {
    if (error.cause?.code !== 'ECONNREFUSED') throw error;
  }
  if (response) {
    if (!response.ok || await response.text() !== 'eodi-final-v2') {
      throw new Error('Port 3000 belongs to another server. Stop it before debugging.');
    }
    console.log('Eodi json-server: ' + endpoint + '/items');
    return;
  }

  if (!fs.existsSync(path.join(serverDir, 'node_modules', 'json-server', 'package.json'))) {
    const windows = process.platform === 'win32';
    const result = spawnSync(
      windows ? (process.env.ComSpec || 'cmd.exe') : 'npm',
      windows ? ['/d', '/c', 'npm ci'] : ['ci'],
      { cwd: serverDir, stdio: 'inherit' },
    );
    if (result.error) throw result.error;
    if (result.status !== 0) throw new Error('npm ci failed in mock_server.');
  }
  process.env.HOST = '127.0.0.1';
  process.env.PORT = '3000';
  require(path.join(serverDir, 'server.cjs'));
}

start().catch(error => {
  console.error(error.message);
  process.exitCode = 1;
});
