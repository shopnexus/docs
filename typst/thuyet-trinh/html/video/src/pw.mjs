import { createRequire } from 'node:module';
const require = createRequire('/home/beanbocchi/edgr/frontend/node_modules/');
export const { chromium, request } = require('playwright');
export const CHROME = '/home/beanbocchi/.cache/ms-playwright/chromium-1243/chrome-linux64/chrome';
