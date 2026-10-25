// @ts-check
import { defineConfig } from 'astro/config';
import react from '@astrojs/react';
import vercel from '@astrojs/vercel';

// https://astro.build/config
export default defineConfig({
  site: 'https://cahayainterior.id',
  output: 'static',
  adapter: vercel(),
  integrations: [react()],
  vite: {
    optimizeDeps: {
      include: ['@supabase/supabase-js', 'sonner', 'react', 'react-dom']
    }
  },
  redirects: {
    '/tentang.html': '/tentang',
    '/layanan.html': '/layanan',
    '/portofolio.html': '/portofolio',
    '/proses.html': '/proses',
    '/testimoni.html': '/testimoni',
    '/kontak.html': '/kontak'
  }
});
