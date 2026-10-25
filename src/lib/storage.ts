import { supabase } from './supabase';

export interface UploadResult {
  url?: string;
  error?: string;
}

/**
 * Mengunggah file atau blob gambar ke Supabase Storage (bucket 'media')
 * @param file File atau Blob objek gambar
 * @param folder Subfolder penyimpanan (default: 'uploads')
 * @returns Object berisi public URL atau pesan error
 */
export async function uploadImage(file: File | Blob, folder: string = 'uploads'): Promise<UploadResult> {
  try {
    const ext = file instanceof File && file.name.includes('.')
      ? file.name.split('.').pop()?.toLowerCase() || 'jpg'
      : 'jpg';
    
    // Validasi tipe file
    const validTypes = ['image/jpeg', 'image/png', 'image/webp', 'image/avif', 'image/gif'];
    if (file.type && !validTypes.includes(file.type)) {
      return { error: 'Format gambar harus JPG, PNG, WEBP, atau AVIF' };
    }

    // Validasi ukuran (maksimal 8 MB)
    if (file.size > 8 * 1024 * 1024) {
      return { error: 'Ukuran file gambar maksimal 8 MB' };
    }

    const timestamp = Date.now();
    const randomStr = Math.random().toString(36).substring(2, 8);
    const cleanFileName = `${folder}/${timestamp}_${randomStr}.${ext}`;
    const contentType = file.type || 'image/jpeg';

    const { data, error } = await supabase.storage
      .from('media')
      .upload(cleanFileName, file, {
        contentType,
        cacheControl: '3600',
        upsert: true
      });

    if (error) {
      console.error('Supabase storage upload error:', error);
      return { error: error.message };
    }

    const { data: publicData } = supabase.storage
      .from('media')
      .getPublicUrl(data.path);

    return { url: publicData.publicUrl };
  } catch (err: any) {
    console.error('Upload exception:', err);
    return { error: err?.message || 'Terjadi kesalahan saat mengunggah gambar' };
  }
}
