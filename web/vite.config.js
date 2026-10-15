import { resolve } from 'node:path'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

const page = (path) => resolve(import.meta.dirname, path)

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), tailwindcss()],
  build: {
    rollupOptions: {
      // Policy pages are separate HTML entries so /terms/, /privacy/, /refund/ work as static URLs
      // (Paddle domain review requires them to be publicly reachable).
      input: {
        main: page('index.html'),
        terms: page('terms/index.html'),
        privacy: page('privacy/index.html'),
        refund: page('refund/index.html'),
      },
    },
  },
  server: {
    port: 3000,
    open: true
  }
})
