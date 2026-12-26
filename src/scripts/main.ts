// Cahaya Interior - Client Script
import { supabase } from '../lib/supabase';

function initApp() {
  // Preloader
  const preloader = document.querySelector(".preloader");
  const hidePreloader = () => setTimeout(() => preloader?.classList.add("hide"), 300);
  if (document.readyState === "complete") {
    hidePreloader();
  } else {
    window.addEventListener("load", hidePreloader);
  }

  // Header scroll & Back to top
  const header = document.getElementById("header");
  const alwaysScrolled = header?.getAttribute("data-always-scrolled") === "true";
  const backTop = document.getElementById("backTop");
  const onScroll = () => {
    header?.classList.toggle("scrolled", alwaysScrolled || window.scrollY > 40);
    backTop?.classList.toggle("show", window.scrollY > 700);
  };
  window.addEventListener("scroll", onScroll);
  onScroll();

  // Mobile menu
  const menu = document.getElementById("mobileMenu");
  const menuBtn = document.getElementById("menuToggle");
  menuBtn?.addEventListener("click", () => menu?.classList.toggle("open"));
  menu?.querySelectorAll("a").forEach(a => a.addEventListener("click", () => menu?.classList.remove("open")));

  // Theme Toggle
  const theme = document.getElementById("themeToggle");
  const isInitialDark = localStorage.theme === "dark" || (!("theme" in localStorage) && window.matchMedia("(prefers-color-scheme: dark)").matches);
  if (isInitialDark) {
    document.body.classList.add("dark");
    document.documentElement.classList.add("dark");
    theme?.querySelector("i")?.classList.replace("ri-moon-line", "ri-sun-line");
  } else {
    document.body.classList.remove("dark");
    document.documentElement.classList.remove("dark");
    theme?.querySelector("i")?.classList.replace("ri-sun-line", "ri-moon-line");
  }

  theme?.addEventListener("click", () => {
    const isDark = document.documentElement.classList.toggle("dark");
    document.body.classList.toggle("dark", isDark);
    localStorage.theme = isDark ? "dark" : "light";
    const icon = theme.querySelector("i");
    if (icon) {
      icon.className = isDark ? "ri-sun-line" : "ri-moon-line";
    }
  });

  // Reveal Animations
  const io = new IntersectionObserver(
    entries => entries.forEach(entry => {
      if (entry.isIntersecting) {
        entry.target.classList.add("visible");
        io.unobserve(entry.target);
      }
    }),
    { threshold: 0.1 }
  );
  document.querySelectorAll(".reveal").forEach(el => io.observe(el));

  // Stats Counters
  document.querySelectorAll("[data-counter]").forEach(el => {
    const ob = new IntersectionObserver(
      entries => entries.forEach(entry => {
        if (!entry.isIntersecting) return;
        const target = +(el.getAttribute("data-counter") || 0);
        let n = 0;
        const step = Math.max(1, Math.ceil(target / 50));
        const timer = setInterval(() => {
          n += step;
          if (n >= target) {
            n = target;
            clearInterval(timer);
          }
          el.textContent = n + "+";
        }, 25);
        ob.unobserve(el);
      }),
      { threshold: 0.7 }
    );
    ob.observe(el);
  });

  // Back to top click
  backTop?.addEventListener("click", () => window.scrollTo({ top: 0, behavior: "smooth" }));

  // Portfolio Filter (Kategori + Gaya Desain sesuai Skripsi)
  let activeCategory = "all";
  let activeStyle = "all";

  const applyPortfolioFilter = () => {
    document.querySelectorAll(".portfolio-item").forEach(card => {
      const item = card as HTMLElement;
      const matchCat = activeCategory === "all" || item.dataset.cat === activeCategory;
      const matchStyle = activeStyle === "all" || item.dataset.style === activeStyle;
      item.style.display = matchCat && matchStyle ? "block" : "none";
    });
  };

  const filterBtns = document.querySelectorAll(".filter");
  filterBtns.forEach(btn => btn.addEventListener("click", () => {
    filterBtns.forEach(x => x.classList.remove("active"));
    btn.classList.add("active");
    activeCategory = btn.getAttribute("data-filter") || "all";
    applyPortfolioFilter();
  }));

  const styleFilterBtns = document.querySelectorAll(".style-filter");
  styleFilterBtns.forEach(btn => btn.addEventListener("click", () => {
    styleFilterBtns.forEach(x => x.classList.remove("active"));
    btn.classList.add("active");
    activeStyle = btn.getAttribute("data-style") || "all";
    applyPortfolioFilter();
  }));

  // Lightbox
  const lightbox = document.getElementById("lightbox");
  const lightboxImg = document.getElementById("lightboxImg") as HTMLImageElement | null;
  document.querySelectorAll(".open-lightbox").forEach(btn => btn.addEventListener("click", () => {
    const src = btn.getAttribute("data-src");
    if (lightboxImg && src) {
      lightboxImg.src = src;
    }
    lightbox?.classList.add("show");
    document.body.style.overflow = "hidden";
  }));
  document.getElementById("closeLightbox")?.addEventListener("click", () => {
    lightbox?.classList.remove("show");
    document.body.style.overflow = "";
  });
  lightbox?.addEventListener("click", e => {
    if (e.target === lightbox) {
      lightbox.classList.remove("show");
      document.body.style.overflow = "";
    }
  });

  // Contact Form
  const form = document.getElementById("contactForm");
  if (form) {
    const params = new URLSearchParams(window.location.search);
    const paramService = params.get("service");
    const paramMin = params.get("min");
    const paramMax = params.get("max");
    const paramMaterial = params.get("material");
    const paramQty = params.get("qty");

    if (paramService) {
      const serviceSelect = document.getElementById("service") as HTMLSelectElement | null;
      if (serviceSelect) {
        const matched = Array.from(serviceSelect.options).find(
          o => o.value.toLowerCase() === paramService.toLowerCase()
        );
        if (matched) serviceSelect.value = matched.value;
      }
    }

    if (paramMin && paramMax) {
      const minEl = document.getElementById("estimasiMin") as HTMLInputElement | null;
      const maxEl = document.getElementById("estimasiMax") as HTMLInputElement | null;
      const banner = document.getElementById("estimatorSummaryBanner");
      if (minEl) minEl.value = paramMin;
      if (maxEl) maxEl.value = paramMax;
      if (banner) {
        const fmt = (v: string) =>
          new Intl.NumberFormat("id-ID", { style: "currency", currency: "IDR", maximumFractionDigits: 0 }).format(Number(v));
        banner.style.display = "block";
        banner.innerHTML = `<strong>Hasil Interactive Estimator terlampir:</strong> ${paramService || "Proyek"} (${paramMaterial || "-"}, ${paramQty || "-"}) · Perkiraan <strong>${fmt(paramMin)} – ${fmt(paramMax)}</strong>`;
      }
    }
  }

  const shareLocBtn = document.getElementById("shareLocBtn") as HTMLButtonElement | null;
  const locFieldInput = document.getElementById("location") as HTMLTextAreaElement | null;
  const shareLocStatus = document.getElementById("shareLocStatus");
  shareLocBtn?.addEventListener("click", () => {
    if (!navigator.geolocation) {
      if (shareLocStatus) {
        shareLocStatus.style.display = "block";
        shareLocStatus.style.color = "#ef4444";
        shareLocStatus.textContent = "Browser tidak mendukung GPS. Silakan ketik alamat atau tempel link Google Maps secara manual.";
      }
      return;
    }
    shareLocBtn.disabled = true;
    const origText = shareLocBtn.innerHTML;
    shareLocBtn.innerHTML = '<i class="ri-loader-4-line ri-spin"></i> Mengambil lokasi...';
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        const url = `https://www.google.com/maps?q=${pos.coords.latitude.toFixed(6)},${pos.coords.longitude.toFixed(6)}`;
        const acc = Math.round(pos.coords.accuracy || 0);
        if (locFieldInput) locFieldInput.value = url;
        if (shareLocStatus) {
          shareLocStatus.style.display = "block";
          if (acc > 150) {
            shareLocStatus.style.color = "#d97706";
            shareLocStatus.textContent = `Lokasi terambil (akurasi ±${acc}m — kurang presisi di laptop/Wi-Fi). Klik "Pilih Pin di Google Maps" lalu salin-tempel link agar 100% akurat.`;
          } else {
            shareLocStatus.style.color = "#16a34a";
            shareLocStatus.textContent = `Lokasi GPS presisi (±${acc}m) berhasil diambil dan siap dikirim!`;
          }
        }
        shareLocBtn.disabled = false;
        shareLocBtn.innerHTML = origText;
      },
      () => {
        if (shareLocStatus) {
          shareLocStatus.style.display = "block";
          shareLocStatus.style.color = "#ef4444";
          shareLocStatus.textContent = "Izin lokasi ditolak. Silakan ketik alamat manual atau tempel link Google Maps.";
        }
        shareLocBtn.disabled = false;
        shareLocBtn.innerHTML = origText;
      },
      { enableHighAccuracy: true, maximumAge: 0, timeout: 15000 }
    );
  });

  form?.addEventListener("submit", async e => {
    e.preventDefault();
    const errorBox = document.getElementById("formError");
    const successBox = document.getElementById("formSuccess");
    const waDirectLink = document.getElementById("waDirectLink") as HTMLAnchorElement | null;
    if (errorBox) errorBox.style.display = "none";
    if (successBox) successBox.style.display = "none";

    const name = (document.getElementById("name") as HTMLInputElement)?.value.trim() || "";
    const phone = (document.getElementById("phone") as HTMLInputElement)?.value.trim() || "";
    const email = (document.getElementById("email") as HTMLInputElement)?.value.trim() || "";
    const service = (document.getElementById("service") as HTMLSelectElement)?.value || "";
    const budgetRaw = (document.getElementById("budget") as HTMLInputElement)?.value.trim() || "";
    const budgetNum = budgetRaw ? Number(budgetRaw) : null;
    const location = (document.getElementById("location") as HTMLTextAreaElement)?.value.trim() || "";
    const mapsUrl = location.match(/https?:\/\/\S+/i)?.[0] || "";
    const message = (document.getElementById("message") as HTMLTextAreaElement)?.value.trim() || "";
    const consentEl = document.getElementById("consent") as HTMLInputElement | null;
    const estimasiMinVal = (document.getElementById("estimasiMin") as HTMLInputElement)?.value;
    const estimasiMaxVal = (document.getElementById("estimasiMax") as HTMLInputElement)?.value;

    const cleanPhoneDigits = phone.replace(/[^0-9]/g, "");
    if (!name || name.length < 2) {
      if (errorBox) {
        errorBox.textContent = "Nama lengkap wajib diisi (minimal 2 karakter).";
        errorBox.style.display = "block";
      }
      return;
    }
    if (cleanPhoneDigits.length < 9 || cleanPhoneDigits.length > 15) {
      if (errorBox) {
        errorBox.textContent = "Nomor WhatsApp tidak valid (masukkan 9–15 digit angka).";
        errorBox.style.display = "block";
      }
      return;
    }
    if (!location || location.length < 5) {
      if (errorBox) {
        errorBox.textContent = "Mohon isi alamat lengkap atau gunakan tombol Sharlok GPS terlebih dahulu.";
        errorBox.style.display = "block";
      }
      return;
    }
    if (!message || message.length < 5) {
      if (errorBox) {
        errorBox.textContent = "Mohon jelaskan kebutuhan proyek Anda (minimal 5 karakter).";
        errorBox.style.display = "block";
      }
      return;
    }
    if (consentEl && !consentEl.checked) {
      if (errorBox) {
        errorBox.textContent = "Silakan centang persetujuan kontak terlebih dahulu.";
        errorBox.style.display = "block";
      }
      return;
    }

    const submitBtn = form.querySelector('button[type="submit"]') as HTMLButtonElement | null;
    const originalBtnHtml = submitBtn ? submitBtn.innerHTML : '';
    if (submitBtn) {
      submitBtn.disabled = true;
      submitBtn.innerHTML = '<i class="ri-loader-4-line ri-spin"></i> Menyimpan & menyiapkan WhatsApp...';
    }

    // Dynamic destination WhatsApp number from data attribute or fallback
    let targetWa = form.getAttribute("data-whatsapp") || "6283895811375";
    targetWa = targetWa.replace(/[^0-9]/g, '');
    if (targetWa.startsWith('0')) targetWa = '62' + targetWa.slice(1);

    // Extract UTM parameters from current URL for digital marketing attribution
    const searchParams = new URLSearchParams(window.location.search);
    const utmData = {
      utm_source: searchParams.get('utm_source') || 'direct',
      utm_medium: searchParams.get('utm_medium') || 'organic',
      utm_campaign: searchParams.get('utm_campaign') || 'none',
      utm_content: searchParams.get('utm_content') || '',
      referrer: document.referrer || 'direct'
    };

    const fmtRp = (v: string) =>
      new Intl.NumberFormat("id-ID", { style: "currency", currency: "IDR", maximumFractionDigits: 0 }).format(Number(v));
    const budgetLabel = budgetNum && budgetNum > 0 ? fmtRp(String(budgetNum)) : null;

    // Save lead to Supabase database (matching PostgreSQL schema & Skripsi)
    try {
      const { data: { session } } = await supabase.auth.getSession();
      const { error } = await (supabase as any).from('leads').insert([{
        user_id: session?.user?.id || null,
        name,
        phone,
        email: email || null,
        service_raw: service,
        budget_range: budgetLabel,
        budget_manual: budgetNum && budgetNum > 0 ? budgetNum : null,
        location: location || null,
        maps_url: mapsUrl || null,
        message,
        estimasi_min: estimasiMinVal ? Number(estimasiMinVal) : null,
        estimasi_max: estimasiMaxVal ? Number(estimasiMaxVal) : null,
        consent_at: new Date().toISOString(),
        status: 'new',
        source: utmData.utm_source !== 'direct' ? `campaign_${utmData.utm_source}` : 'website_form',
        utm: utmData
      }]);
      if (error) {
        console.warn("Supabase lead insert warning:", error);
      }
    } catch (err) {
      console.warn("Could not save lead to database, proceeding to WhatsApp:", err);
    }

    // Build professional pre-filled WhatsApp message
    const lines = [
      `Halo Cahaya Interior, saya ingin konsultasi proyek interior:`,
      ``,
      `• *Nama:* ${name}`,
      `• *WhatsApp:* ${phone}`,
      email ? `• *Email:* ${email}` : null,
      `• *Layanan:* ${service}`,
      estimasiMinVal && estimasiMaxVal ? `• *Simulasi Estimator:* ${fmtRp(estimasiMinVal)} – ${fmtRp(estimasiMaxVal)}` : null,
      budgetLabel ? `• *Budget Pembayaran:* ${budgetLabel}` : null,
      location ? `• *Alamat Proyek:* ${location}` : null,
      mapsUrl ? `• *Sharlok Maps:* ${mapsUrl}` : null,
      ``,
      `*Kebutuhan & Detail Ruangan:*`,
      message
    ].filter(Boolean);

    const text = encodeURIComponent(lines.join('\n'));
    const waUrl = `https://wa.me/${targetWa}?text=${text}`;

    if (waDirectLink) waDirectLink.href = waUrl;
    if (successBox) successBox.style.display = "block";
    window.open(waUrl, "_blank");

    const nameEl = document.getElementById("name") as HTMLInputElement | null;
    const phoneEl = document.getElementById("phone") as HTMLInputElement | null;
    const emailEl = document.getElementById("email") as HTMLInputElement | null;
    const budgetEl = document.getElementById("budget") as HTMLInputElement | null;
    const locEl = document.getElementById("location") as HTMLTextAreaElement | null;
    const msgEl = document.getElementById("message") as HTMLTextAreaElement | null;
    const estMinEl = document.getElementById("estimasiMin") as HTMLInputElement | null;
    const estMaxEl = document.getElementById("estimasiMax") as HTMLInputElement | null;
    const estBannerEl = document.getElementById("estimatorSummaryBanner");
    if (nameEl) nameEl.value = "";
    if (phoneEl) phoneEl.value = "";
    if (emailEl) emailEl.value = "";
    if (budgetEl) budgetEl.value = "";
    if (locEl) locEl.value = "";
    if (shareLocStatus) shareLocStatus.style.display = "none";
    if (msgEl) msgEl.value = "";
    if (estMinEl) estMinEl.value = "";
    if (estMaxEl) estMaxEl.value = "";
    if (consentEl) consentEl.checked = false;
    if (estBannerEl) estBannerEl.style.display = "none";

    if (submitBtn) {
      submitBtn.disabled = false;
      submitBtn.innerHTML = originalBtnHtml;
    }
  });
  // Sync Header/Mobile Auth Link & Prefill Kontak Form if logged in
  (async () => {
    try {
      const { data: { session } } = await supabase.auth.getSession();
      if (!session) return;

      const { data: { user }, error: userErr } = await supabase.auth.getUser();
      if (userErr || !user) {
        try { await supabase.auth.signOut({ scope: 'local' }); } catch {}
        Object.keys(localStorage).forEach((k) => { if (k.startsWith('sb-')) localStorage.removeItem(k); });
        return;
      }

      const { data: profile } = await (supabase as any)
        .from('profiles')
        .select('role, full_name, phone, session_revoked_at')
        .eq('id', user.id)
        .single();

      if (!profile) {
        try { await supabase.auth.signOut({ scope: 'local' }); } catch {}
        Object.keys(localStorage).forEach((k) => { if (k.startsWith('sb-')) localStorage.removeItem(k); });
        return;
      }
      if (profile.session_revoked_at) {
        try {
          const payload = JSON.parse(atob(session.access_token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')));
          const iatMs = Number(payload.iat || 0) * 1000;
          if (new Date(profile.session_revoked_at).getTime() - 1000 > iatMs) {
            try { await supabase.auth.signOut({ scope: 'local' }); } catch {}
            Object.keys(localStorage).forEach((k) => { if (k.startsWith('sb-')) localStorage.removeItem(k); });
            return;
          }
        } catch {}
      }

      const role = String(profile?.role || 'user');
      const isAdmin = ['super_admin', 'admin', 'editor'].includes(role);
      const targetHref = isAdmin ? '/admin' : '/akun';
      const targetLabel = isAdmin ? 'Dashboard Admin' : 'Akun Saya';
      const targetIcon = isAdmin ? 'ri-dashboard-3-line' : 'ri-user-smile-line';

      const headerLink = document.getElementById('headerAuthLink') as HTMLAnchorElement | null;
      if (headerLink) {
        headerLink.href = targetHref;
        headerLink.title = targetLabel;
        headerLink.setAttribute('aria-label', targetLabel);
        headerLink.textContent = targetLabel;
      }

      const mobileLink = document.getElementById('mobileAuthLink') as HTMLAnchorElement | null;
      if (mobileLink) {
        mobileLink.href = targetHref;
        mobileLink.textContent = targetLabel;
      }

      // Prefill consultation form if empty
      const nameInput = document.getElementById('name') as HTMLInputElement | null;
      const phoneInput = document.getElementById('phone') as HTMLInputElement | null;
      const emailInput = document.getElementById('email') as HTMLInputElement | null;
      if (nameInput && !nameInput.value && profile?.full_name) {
        nameInput.value = profile.full_name;
      }
      if (phoneInput && !phoneInput.value && profile?.phone) {
        phoneInput.value = profile.phone;
      }
      if (emailInput && !emailInput.value && session.user.email) {
        emailInput.value = session.user.email;
      }
    } catch {
      // safe no-op if unauthenticated or offline
    }
  })();
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", initApp);
} else {
  initApp();
}
