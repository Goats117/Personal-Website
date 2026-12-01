(() => {
  const STORAGE_KEY = "nf-theme";
  const root = document.documentElement;

  function getPreferredTheme() {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved === "light" || saved === "dark") return saved;
    return window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark";
  }

  function applyTheme(theme) {
    root.setAttribute("data-theme", theme);
    const toggleBtn = document.getElementById("theme-toggle");
    if (toggleBtn) {
      const next = theme === "dark" ? "light" : "dark";
      toggleBtn.setAttribute("aria-label", `Switch to ${next} mode`);
      const icon = toggleBtn.querySelector("[data-theme-icon]");
      const label = toggleBtn.querySelector("[data-theme-label]");
      if (icon) icon.textContent = theme === "dark" ? "☀️" : "🌙";
      if (label) label.textContent = theme === "dark" ? "Light" : "Dark";
    }
  }

  applyTheme(getPreferredTheme());

  document.addEventListener("DOMContentLoaded", () => {
    applyTheme(getPreferredTheme());

    const toggleBtn = document.getElementById("theme-toggle");
    if (toggleBtn) {
      toggleBtn.addEventListener("click", () => {
        const current = root.getAttribute("data-theme") === "light" ? "light" : "dark";
        const next = current === "dark" ? "light" : "dark";
        localStorage.setItem(STORAGE_KEY, next);
        applyTheme(next);
      });
    }

    const menuBtn = document.getElementById("menu-toggle");
    const navLinks = document.getElementById("nav-links");
    if (menuBtn && navLinks) {
      menuBtn.addEventListener("click", () => {
        const isOpen = navLinks.classList.toggle("open");
        menuBtn.setAttribute("aria-expanded", String(isOpen));
      });

      navLinks.querySelectorAll("a").forEach((link) => {
        link.addEventListener("click", () => {
          navLinks.classList.remove("open");
          menuBtn.setAttribute("aria-expanded", "false");
        });
      });
    }

    const printBtn = document.getElementById("print-resume");
    if (printBtn) {
      printBtn.addEventListener("click", () => window.print());
    }

    const serviceSelect = document.getElementById("contact-service");
    const nameInput = document.getElementById("contact-name");
    document.querySelectorAll("[data-service]").forEach((trigger) => {
      trigger.addEventListener("click", () => {
        const chosen = trigger.getAttribute("data-service");
        if (serviceSelect && chosen) {
          serviceSelect.value = chosen;
        }
        if (nameInput) {
          setTimeout(() => nameInput.focus({ preventScroll: true }), 350);
        }
      });
    });

    const contactForm = document.getElementById("contact-form");
    const contactStatus = document.getElementById("contact-status");
    const submitBtn = document.getElementById("contact-submit");
    if (contactForm && contactStatus && submitBtn) {
      contactForm.addEventListener("submit", async (e) => {
        e.preventDefault();
        const originalText = submitBtn.textContent;
        submitBtn.disabled = true;
        submitBtn.textContent = "Sending...";
        contactStatus.hidden = true;
        contactStatus.className = "form-status";

        try {
          const formData = new FormData(contactForm);
          const payload = Object.fromEntries(formData.entries());
          const res = await fetch("https://api.web3forms.com/submit", {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
              Accept: "application/json",
            },
            body: JSON.stringify(payload),
          });
          const data = await res.json();

          if (!res.ok || !data.success) throw new Error(data.message || "Request failed");

          contactStatus.textContent = "Thanks! Your inquiry was sent—I'll reply within one business day.";
          contactStatus.classList.add("success");
          contactStatus.hidden = false;
          contactForm.reset();
        } catch {
          contactStatus.textContent =
            "Something went wrong sending the form. Please email nfaircloth99@gmail.com directly.";
          contactStatus.classList.add("error");
          contactStatus.hidden = false;
        } finally {
          submitBtn.disabled = false;
          submitBtn.textContent = originalText;
        }
      });
    }
  });
})();
