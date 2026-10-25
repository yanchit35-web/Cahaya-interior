// @ts-check
import { defineConfig } from 'astro/config';
import react from '@astrojs/react';

// https://astro.build/config
export default defineConfig({
  site: 'https://cahayainterior.id',
  output: 'static',
  integrations: [react()],
  redirects: {
    '/tentang.html': '/tentang',
    '/layanan.html': '/layanan',
    '/portofolio.html': '/portofolio',
    '/proses.html': '/proses',
    '/testimoni.html': '/testimoni',
    '/kontak.html': '/kontak'
  }
});
