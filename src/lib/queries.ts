import { supabase } from './supabase';

// ─────────────────────────────────────────
// SITE SETTINGS
// ─────────────────────────────────────────
export async function getSiteSettings() {
  const { data, error } = await supabase
    .from('public_settings')
    .select('key, value');
  if (error) throw error;
  // Return as flat object: { brand_name: "Cahaya Interior", ... }
  return Object.fromEntries((data ?? []).map(({ key, value }) => [key, value]));
}

// ─────────────────────────────────────────
// PAGES (SEO per halaman)
// ─────────────────────────────────────────
export async function getPage(key: string) {
  const { data, error } = await supabase
    .from('pages')
    .select('*')
    .eq('key', key)
    .single();
  if (error) return null;
  return data;
}

// ─────────────────────────────────────────
// PAGE SECTIONS
// ─────────────────────────────────────────
export async function getPageSections(pageKey: string) {
  const { data, error } = await supabase
    .from('page_sections')
    .select('key, content')
    .eq('page_key', pageKey)
    .eq('is_active', true)
    .order('sort');
  if (error) throw error;
  // Return as object: { hero: {...}, stats: {...} }
  return Object.fromEntries((data ?? []).map(({ key, content }) => [key, content]));
}

// ─────────────────────────────────────────
// SERVICES
// ─────────────────────────────────────────
export async function getServices() {
  const { data, error } = await supabase
    .from('services')
    .select('*')
    .eq('is_active', true)
    .order('sort');
  if (error) throw error;
  return data ?? [];
}

// ─────────────────────────────────────────
// PROJECTS
// ─────────────────────────────────────────
export async function getProjects(options?: { featured?: boolean; categorySlug?: string }) {
  let query = supabase
    .from('projects')
    .select('*, category:project_categories(id,slug,name), service:services(id,slug,title)')
    .eq('status', 'published')
    .order('sort');

  if (options?.featured) {
    query = query.eq('is_featured', true);
  }
  if (options?.categorySlug) {
    query = query.eq('category.slug', options.categorySlug);
  }

  const { data, error } = await query;
  if (error) throw error;
  return data ?? [];
}

export async function getProjectBySlug(slug: string) {
  const { data, error } = await supabase
    .from('projects')
    .select('*, category:project_categories(id,slug,name), images:project_images(path,alt,sort)')
    .eq('slug', slug)
    .eq('status', 'published')
    .single();
  if (error) return null;
  return data;
}

// ─────────────────────────────────────────
// PROJECT CATEGORIES
// ─────────────────────────────────────────
export async function getProjectCategories() {
  const { data, error } = await supabase
    .from('project_categories')
    .select('*')
    .order('sort');
  if (error) throw error;
  return data ?? [];
}

// ─────────────────────────────────────────
// PROCESS STEPS
// ─────────────────────────────────────────
export async function getProcessSteps() {
  const { data, error } = await supabase
    .from('process_steps')
    .select('*')
    .eq('is_active', true)
    .order('sort');
  if (error) throw error;

  // Deduplicate by title to ensure clean steps
  const seen = new Set<string>();
  return (data ?? []).filter((item) => {
    const key = (item.title || '').trim().toLowerCase();
    if (!key || seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

// ─────────────────────────────────────────
// TESTIMONIALS
// ─────────────────────────────────────────
export async function getTestimonials() {
  const { data, error } = await supabase
    .from('testimonials')
    .select('*')
    .eq('is_active', true)
    .order('sort');
  if (error) throw error;

  // Deduplicate by client name
  const seen = new Set<string>();
  return (data ?? []).filter((item) => {
    const key = (item.name || '').trim().toLowerCase();
    if (!key || seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

export async function getTestimonialRatingAvg() {
  const { data, error } = await supabase
    .from('testimonials')
    .select('rating')
    .eq('is_active', true);
  if (error || !data?.length) return 5.0;
  const avg = data.reduce((sum, t) => sum + t.rating, 0) / data.length;
  return Math.round(avg * 10) / 10;
}

// ─────────────────────────────────────────
// TEAM MEMBERS
// ─────────────────────────────────────────
export async function getTeamMembers() {
  const { data, error } = await supabase
    .from('team_members')
    .select('*')
    .eq('is_active', true)
    .order('sort');
  if (error) throw error;
  return data ?? [];
}

// ─────────────────────────────────────────
// ESTIMATOR RATES
// ─────────────────────────────────────────
export interface EstimatorRateItem {
  id: string;
  jenis_pekerjaan: string;
  material_label: string;
  satuan: 'm2' | 'unit' | 'paket';
  tarif_dasar: number;
  faktor_material: number;
  is_active: boolean;
  berlaku_mulai?: string;
}

export const FALLBACK_ESTIMATOR_RATES: EstimatorRateItem[] = [
  { id: 'est-1', jenis_pekerjaan: 'Kitchen Set', material_label: 'Multipleks + HPL', satuan: 'm2', tarif_dasar: 2400000, faktor_material: 1.0, is_active: true },
  { id: 'est-2', jenis_pekerjaan: 'Kitchen Set', material_label: 'PVC Board Anti Air + HPL', satuan: 'm2', tarif_dasar: 2400000, faktor_material: 1.25, is_active: true },
  { id: 'est-3', jenis_pekerjaan: 'Kitchen Set', material_label: 'Multipleks + Duco', satuan: 'm2', tarif_dasar: 2400000, faktor_material: 1.35, is_active: true },
  { id: 'est-4', jenis_pekerjaan: 'Bedroom Set / Wardrobe', material_label: 'Multipleks + HPL', satuan: 'm2', tarif_dasar: 2200000, faktor_material: 1.0, is_active: true },
  { id: 'est-5', jenis_pekerjaan: 'Bedroom Set / Wardrobe', material_label: 'Blockboard + HPL', satuan: 'm2', tarif_dasar: 2200000, faktor_material: 0.9, is_active: true },
  { id: 'est-6', jenis_pekerjaan: 'TV Backdrop & Living Room', material_label: 'Multipleks + HPL + LED', satuan: 'm2', tarif_dasar: 1950000, faktor_material: 1.0, is_active: true },
  { id: 'est-7', jenis_pekerjaan: 'TV Backdrop & Living Room', material_label: 'WPC Fluted Panel + HPL', satuan: 'm2', tarif_dasar: 1950000, faktor_material: 1.15, is_active: true },
  { id: 'est-8', jenis_pekerjaan: 'Partisi & Penyekat Ruang', material_label: 'Multipleks + HPL', satuan: 'm2', tarif_dasar: 1650000, faktor_material: 1.0, is_active: true },
  { id: 'est-9', jenis_pekerjaan: 'Partisi & Penyekat Ruang', material_label: 'Rangka Besi Hollow + Kaca/Kayu', satuan: 'm2', tarif_dasar: 1650000, faktor_material: 1.2, is_active: true },
  { id: 'est-10', jenis_pekerjaan: 'Kanopi & Eksterior', material_label: 'Besi Hollow + Atap Alderon', satuan: 'm2', tarif_dasar: 850000, faktor_material: 1.0, is_active: true },
  { id: 'est-11', jenis_pekerjaan: 'Custom Furniture Full Interior', material_label: 'Paket Ruang Standar', satuan: 'paket', tarif_dasar: 18000000, faktor_material: 1.0, is_active: true },
];

export async function getEstimatorRates(): Promise<EstimatorRateItem[]> {
  try {
    const { data, error } = await (supabase as any)
      .from('estimator_rates')
      .select('id, jenis_pekerjaan, material_label, satuan, tarif_dasar, faktor_material, is_active, berlaku_mulai')
      .eq('is_active', true)
      .order('sort', { ascending: true });
    if (error || !data?.length) return FALLBACK_ESTIMATOR_RATES;
    return data as EstimatorRateItem[];
  } catch {
    return FALLBACK_ESTIMATOR_RATES;
  }
}

export function resolveProjectImage(p: any): string {
  const rawImg = p?.cover_path || p?.cover_image_url;
  if (rawImg && !rawImg.includes('unsplash.com')) {
    return rawImg;
  }

  const slug = String(p?.slug || '').toLowerCase();
  const title = String(p?.title || '').toLowerCase();
  const catSlug = String(p?.category?.slug || '').toLowerCase();

  if (slug === 'natural-kitchen' || title.includes('natural kitchen')) {
    return 'https://images.unsplash.com/photo-1556912173-46c336c7fd55?auto=format&fit=crop&w=800&q=75&fm=webp';
  }
  if (slug === 'soft-contemporary' || title.includes('soft contemporary')) {
    return 'https://images.unsplash.com/photo-1600566753190-17f0baa2a6c3?auto=format&fit=crop&w=800&q=75&fm=webp';
  }
  if (catSlug === 'bedroom' || slug.includes('bedroom') || title.includes('bedroom')) {
    return '/images/services/bedroom-set.jpg';
  }
  if (catSlug === 'living' || slug.includes('living') || title.includes('living') || title.includes('tv')) {
    return '/images/services/tv-backdrop.jpg';
  }
  if (catSlug === 'furniture' || slug.includes('wood') || slug.includes('furniture') || title.includes('wood') || title.includes('furniture')) {
    return '/images/services/custom-furniture.jpg';
  }
  if (catSlug === 'komersial' || slug.includes('kanopi') || title.includes('kanopi')) {
    return '/images/services/kanopi.jpg';
  }
  if (slug.includes('partisi') || title.includes('partisi')) {
    return '/images/services/partisi.jpg';
  }
  return '/images/services/kitchen-set.jpg';
}
