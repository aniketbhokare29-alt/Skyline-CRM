import { defineConfig } from 'vite';
import { readFileSync, readdirSync } from 'node:fs';
import { resolve } from 'node:path';

const pages = Object.fromEntries(
  readdirSync(__dirname)
    .filter((file) => file.endsWith('.html'))
    .map((file) => [file.replace(/\.html$/, ''), resolve(__dirname, file)])
);

export default defineConfig({
  plugins: [
    {
      name: 'copy-existing-frontend-scripts',
      generateBundle() {
        for (const file of readdirSync(resolve(__dirname, 'js'))) {
          if (file.endsWith('.js')) {
            this.emitFile({
              type: 'asset',
              fileName: `js/${file}`,
              source: readFileSync(resolve(__dirname, 'js', file))
            });
          }
        }
      }
    }
  ],
  build: {
    outDir: 'dist',
    emptyOutDir: true,
    rollupOptions: {
      input: pages
    }
  }
});
