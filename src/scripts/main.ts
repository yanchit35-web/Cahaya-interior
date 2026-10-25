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
  if (localStorage.theme === "dark") {
    document.body.classList.add("dark");
    document.documentElement.classList.add("dark");
    theme?.querySelector("i")?.classList.replace("ri-moon-line", "ri-sun-line");
  }
  theme?.addEventListener("click", () => {
    document.body.classList.toggle("dark");
    document.documentElement.classList.toggle("dark");
    const dark = document.body.classList.contains("dark");
    localStorage.theme = dark ? "dark" : "light";
    const icon = theme.querySelector("i");
    if (icon) {
      icon.className = dark ? "ri-sun-line" : "ri-moon-line";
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
    const name = (document.getElementById("name") as HTMLInputElement)?.value || "";
    const phone = (document.getElementById("phone") as HTMLInputElement)?.value || "";
    const email = (document.getElementById("email") as HTMLInputElement)?.value || "";
    const service = (document.getElementById("service") as HTMLSelectElement)?.value || "";
    const location = (document.getElementById("location") as HTMLInputElement)?.value || "";
    const message = (document.getElementById("message") as HTMLTextAreaElement)?.value || "";

    // Save lead to Supabase database
    try {
      const { error } = await supabase.from('leads').insert([{
        name,
        phone,
        email,
        service_interest: service,
        city: location,
        message,
        status: 'new'
      }]);
      if (error) console.warn("Supabase lead insert warning:", error);
    } catch (err) {
      console.warn("Could not save lead to database, proceeding to WhatsApp:", err);
    }

    const text = `Halo Cahaya Interior,%0A%0ANama: ${encodeURIComponent(name)}%0AWhatsApp: ${encodeURIComponent(phone)}%0AEmail: ${encodeURIComponent(email)}%0ALayanan: ${encodeURIComponent(service)}%0ALokasi: ${encodeURIComponent(location)}%0A%0AKebutuhan:%0A${encodeURIComponent(message)}`;
    window.open(`https://wa.me/6281234567890?text=${text}`, "_blank");
  });
}

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", initApp);
} else {
  initApp();
}
