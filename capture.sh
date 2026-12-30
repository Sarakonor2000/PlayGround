#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAPTURE_URL="${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
CAPTURE_DIR="${CAPTURE_DIR:?Set CAPTURE_DIR for screenshot output}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
export CAPTURE_URL CAPTURE_DIR RUNTIME_DIR

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p node --input-type=module <<'NODE'
import { createRequire } from 'node:module';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const runtime = join(process.env.HOME, '.local/share/omgithub-playwright');
const require = createRequire(join(runtime, 'package.json'));
let browser;
let exitCode = 0;
const infrastructureFailure = error => Object.assign(error, { exitCode: 75 });

try {
  const { chromium } = require('playwright');
  const configPath = join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json');
  const config = JSON.parse(readFileSync(configPath, 'utf8'));
  if (process.platform === 'linux') {
    process.env.DISPLAY ||= ':' + readFileSync(join(runtime, 'display'), 'utf8').trim();
  }
  const target = new URL(process.env.CAPTURE_URL);
  if (!['http:', 'https:'].includes(target.protocol)) throw new Error('CAPTURE_URL must use HTTP or HTTPS.');
  const output = process.env.CAPTURE_DIR;
  browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 }).catch(infrastructureFailure);

  for (const [name, width, height] of [['desktop', 1440, 900], ['mobile', 390, 844]]) {
    const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 }).catch(infrastructureFailure);
    const defects = [];
    page.on('pageerror', error => defects.push(`Browser page error: ${error.message}`));
    page.on('response', response => {
      if (new URL(response.url()).origin !== target.origin || response.status() < 400) return;
      if ([408, 429, 500, 502, 503, 504].includes(response.status())) {
        defects.push(`TEMPORARY_HTTP_${response.status()}: ${response.url()}`);
      } else {
        defects.push(`HTTP_${response.status()}: ${response.url()}`);
      }
    });

    let response;
    try {
      response = await page.goto(target.href, { waitUntil: 'load', timeout: 45000 });
    } catch (error) {
      await page.close().catch(() => {});
      throw infrastructureFailure(error);
    }
    if (!response?.ok()) {
      await page.close().catch(() => {});
      const status = response?.status();
      throw Object.assign(new Error(`Preview navigation failed (${status ?? 'no response'}): ${target.href}`), {
        exitCode: !status || [408, 429, 500, 502, 503, 504].includes(status) ? 75 : 1
      });
    }

    try {
      await page.locator('#game').waitFor({ state: 'visible', timeout: 15000 });
      await page.waitForFunction(() => document.readyState === 'complete' && document.fonts.status === 'loaded', { timeout: 15000 });
      await page.waitForFunction(() => {
        const canvas = document.querySelector('#canvas');
        return canvas && canvas.width > 0 && canvas.height > 0 && document.querySelector('#missionTitle')?.textContent?.trim();
      }, { timeout: 15000 });
      await page.waitForTimeout(700);
      const result = await page.evaluate(() => {
        const canvas = document.querySelector('#canvas');
        const game = document.querySelector('#game');
        const rect = canvas?.getBoundingClientRect();
        return {
          hasScene: Boolean(canvas && rect?.width > 0 && rect?.height > 0),
          hasTitle: Boolean(document.querySelector('#missionTitle')?.textContent?.trim()),
          hasHud: Boolean(document.querySelector('#bottomHud')?.getBoundingClientRect().height)
        };
      });
      if (!result.hasScene || !result.hasTitle || !result.hasHud) throw new Error(`Rendered content checks failed: ${JSON.stringify(result)}`);
      const destination = join(output, `final-${name}.png`);
      await page.screenshot({ path: destination, timeout: 30000 }).catch(error => { throw infrastructureFailure(error); });
      const temporary = defects.find(message => message.startsWith('TEMPORARY_HTTP_'));
      if (temporary) throw infrastructureFailure(new Error(temporary));
      if (defects.length) throw new Error(defects.join('\n'));
      console.log(`Captured ${name} view at ${target.href} -> ${destination}`);
    } finally {
      await page.close().catch(() => {});
    }
  }
} catch (error) {
  console.error(error);
  exitCode = error.exitCode || 1;
} finally {
  try { await browser?.close(); }
  catch (error) { console.error(error); exitCode ||= 75; }
}
process.exitCode = exitCode;
NODE
