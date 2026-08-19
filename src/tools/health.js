import { z } from 'zod';
import { jsonResult } from './_format.js';
import * as core from '../core/health.js';

export function registerHealthTools(server) {
  server.tool('tv_health_check', 'Check CDP connection to TradingView and return current chart state', {}, async () => {
    try { return jsonResult(await core.healthCheck()); }
    catch (err) { return jsonResult({ success: false, error: err.message, hint: 'TradingView is not running with CDP enabled. Use the tv_launch tool to start it automatically.' }, true); }
  });

  server.tool('tv_discover', 'Report which known TradingView API paths are available and their methods', {}, async () => {
    try { return jsonResult(await core.discover()); }
    catch (err) { return jsonResult({ success: false, error: err.message }, true); }
  });

  server.tool('tv_ui_state', 'Get current UI state: which panels are open, what buttons are visible/enabled/disabled', {}, async () => {
    try { return jsonResult(await core.uiState()); }
    catch (err) { return jsonResult({ success: false, error: err.message }, true); }
  });

  server.tool('tv_launch', 'Launch TradingView Desktop with Chrome DevTools Protocol (remote debugging) enabled. Auto-detects install location on Mac, Windows, and Linux. Pass browser: "chrome" to launch a Chrome/Chromium browser opened to tradingview.com/chart instead.', {
    port: z.coerce.number().optional().describe('CDP port (default 9222)'),
    kill_existing: z.coerce.boolean().optional().describe('Kill existing TradingView (or Chrome) instances first. Defaults: true for desktop, false for chrome.'),
    browser: z.enum(['desktop', 'chrome']).optional().describe('Which target to launch. "desktop" (default) = TradingView Desktop Electron app. "chrome" = Google Chrome / Chromium browser opened to tradingview.com/chart.'),
  }, async ({ port, kill_existing, browser }) => {
    try { return jsonResult(await core.launch({ port, kill_existing, browser })); }
    catch (err) { return jsonResult({ success: false, error: err.message }, true); }
  });

  server.tool('tv_launch_chrome', 'Launch Google Chrome / Chromium with Chrome DevTools Protocol (remote debugging) enabled and open tradingview.com/chart. Uses an isolated user-data-dir (~/.tradingview-mcp-chrome) so it does not interfere with your normal Chrome profile.', {
    port: z.coerce.number().optional().describe('CDP port (default 9222)'),
    kill_existing: z.coerce.boolean().optional().describe('Kill existing Chrome instances first (default false)'),
    url: z.string().optional().describe('URL to open (default https://www.tradingview.com/chart/)'),
    profile_dir: z.string().optional().describe('User data dir for the CDP-enabled Chrome (default ~/.tradingview-mcp-chrome)'),
  }, async ({ port, kill_existing, url, profile_dir }) => {
    try { return jsonResult(await core.launchChrome({ port, kill_existing, url, profile_dir })); }
    catch (err) { return jsonResult({ success: false, error: err.message }, true); }
  });
}
