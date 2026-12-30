import { defineConfig } from 'vite';

export default defineConfig({
  base: './',
  build: {
    target: 'es2022',
    outDir: 'dist',
    assetsInlineLimit: 100000000,
    chunkSizeWarningLimit: 2500,
  },
  server: { host: '0.0.0.0', port: 3000, strictPort: false },
  test: { environment: 'node', include: ['src/tests/**/*.test.ts'] },
} as any);
