// /vite.config.ts

import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react-swc';
import path from 'path';

export default defineConfig({
  plugins: [react()],
  resolve: {
    extensions: ['.js', '.jsx', '.ts', '.tsx', '.json'],
    alias: {
      '@': path.resolve(__dirname, './src'),
    },
  },
  build: {
    target: 'esnext',
    outDir: 'build',
  },
  server: {
    port: 3001, // Você pode manter 3000 ou 3001
    open: true,
    // --- ADIÇÃO AQUI ---
    // Isso diz ao Vite: "Qualquer requisição /api, envie para o backend"
    proxy: {
      '/api': {
        target: 'http://localhost:5000',
        changeOrigin: true,
      }
    }
    // --- FIM DA ADIÇÃO ---
  },
});