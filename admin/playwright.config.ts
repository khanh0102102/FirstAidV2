import { defineConfig, devices } from '@playwright/test';
export default defineConfig({
  testDir: './e2e', fullyParallel: false, workers: 1,
  use: { channel: process.env.PLAYWRIGHT_CHANNEL, baseURL: 'http://127.0.0.1:5283', ...devices['Desktop Chrome'], trace: 'retain-on-failure' },
  webServer: { command: 'node node_modules/vite/bin/vite.js --mode demo --host 127.0.0.1 --port 5283 --strictPort', url: 'http://127.0.0.1:5283', reuseExistingServer: !process.env.CI },
});
