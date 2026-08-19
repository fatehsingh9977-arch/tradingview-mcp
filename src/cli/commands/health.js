import { register } from '../router.js';
import * as core from '../../core/health.js';

register('status', {
  description: 'Check CDP connection to TradingView',
  handler: () => core.healthCheck(),
});

register('launch', {
  description: 'Launch TradingView (or Chrome) with CDP enabled',
  options: {
    port: { type: 'string', short: 'p', description: 'CDP port (default 9222)' },
    'no-kill': { type: 'boolean', description: 'Do not kill existing instances' },
    browser: { type: 'string', short: 'b', description: 'Launch target: "desktop" (default) or "chrome"' },
  },
  handler: (opts) => core.launch({
    port: opts.port ? Number(opts.port) : undefined,
    kill_existing: !opts['no-kill'],
    browser: opts.browser,
  }),
});

register('launch-chrome', {
  description: 'Launch Chrome with CDP enabled and open tradingview.com/chart',
  options: {
    port: { type: 'string', short: 'p', description: 'CDP port (default 9222)' },
    kill: { type: 'boolean', description: 'Kill existing Chrome instances first' },
    url: { type: 'string', short: 'u', description: 'URL to open (default tradingview.com/chart)' },
    'profile-dir': { type: 'string', description: 'User data dir (default ~/.tradingview-mcp-chrome)' },
  },
  handler: (opts) => core.launchChrome({
    port: opts.port ? Number(opts.port) : undefined,
    kill_existing: opts.kill === true,
    url: opts.url,
    profile_dir: opts['profile-dir'],
  }),
});
