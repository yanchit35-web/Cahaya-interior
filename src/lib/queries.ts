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
