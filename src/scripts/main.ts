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
  const backTop = document.getElementById("backTop");
  const onScroll = () => {
    header?.classList.toggle("scrolled", window.scrollY > 40);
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

  // Portfolio Filter
  const filterBtns = document.querySelectorAll(".filter");
  filterBtns.forEach(btn => btn.addEventListener("click", () => {
    filterBtns.forEach(x => x.classList.remove("active"));
    btn.classList.add("active");
    const f = btn.getAttribute("data-filter");
    document.querySelectorAll(".portfolio-item").forEach(card => {
      const item = card as HTMLElement;
      item.style.display = (f === "all" || item.dataset.cat === f) ? "block" : "none";
    });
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
  form?.addEventListener("submit", async e => {
    e.preventDefault();
    const submitBtn = form.querySelector('button[type="submit"]') as HTMLButtonElement | null;
    const originalBtnHtml = submitBtn ? submitBtn.innerHTML : '';
    if (submitBtn) {
      submitBtn.disabled = true;
      submitBtn.innerHTML = '<i class="ri-loader-4-line ri-spin"></i> Menghubungkan ke WhatsApp...';
    }

    const name = (document.getElementById("name") as HTMLInputElement)?.value.trim() || "";
    const phone = (document.getElementById("phone") as HTMLInputElement)?.value.trim() || "";
    const email = (document.getElementById("email") as HTMLInputElement)?.value.trim() || "";
    const service = (document.getElementById("service") as HTMLSelectElement)?.value || "";
    const budget = (document.getElementById("budget") as HTMLSelectElement)?.value || "";
    const location = (document.getElementById("location") as HTMLInputElement)?.value.trim() || "";
    const message = (document.getElementById("message") as HTMLTextAreaElement)?.value.trim() || "";

    // Dynamic destination WhatsApp number from data attribute or fallback
    let targetWa = form.getAttribute("data-whatsapp") || "6281234567890";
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

    // Save lead to Supabase database (matching PostgreSQL schema)
    try {
      const { error } = await supabase.from('leads').insert([{
        name,
        phone,
        email: email || null,
        service_raw: service,
        budget_range: budget || null,
        location: location || null,
        message,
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
      budget ? `• *Estimasi Budget:* ${budget}` : null,
      location ? `• *Lokasi Proyek:* ${location}` : null,
      ``,
      `*Kebutuhan & Detail Ruangan:*`,
      message
    ].filter(Boolean);

    const text = encodeURIComponent(lines.join('\n'));
    window.open(`https://wa.me/${targetWa}?text=${text}`, "_blank");

    if (submitBtn) {
      submitBtn.disabled = false;
      submitBtn.innerHTML = originalBtnHtml;
    }
  });
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", initApp);
} else {
  initApp();
}
