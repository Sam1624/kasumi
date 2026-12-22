// kasumi website: language, tabs, palettes, lightbox. No dependencies.
(function () {
    "use strict";

    const root = document.documentElement;
    const $ = (sel, el = document) => el.querySelector(sel);
    const $$ = (sel, el = document) => Array.from(el.querySelectorAll(sel));

    // ── Language ──
    function setLang(lang) {
        root.dataset.lang = lang;
        root.lang = lang;
        try { localStorage.setItem("kasumi-lang", lang); } catch (e) { /* private mode */ }
        $$("[data-set-lang]").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.setLang === lang)));
    }
    $$("[data-set-lang]").forEach(b => b.addEventListener("click", () => setLang(b.dataset.setLang)));
    setLang(root.dataset.lang || "en");

    // ── Navigation ──
    const nav = $(".nav");
    const onScroll = () => nav.classList.toggle("scrolled", window.scrollY > 8);
    window.addEventListener("scroll", onScroll, { passive: true });
    onScroll();

    const links = $$(".nav-links a");
    const sections = links.map(a => $(a.getAttribute("href"))).filter(Boolean);
    if ("IntersectionObserver" in window) {
        const spy = new IntersectionObserver(entries => {
            entries.forEach(e => {
                if (!e.isIntersecting) return;
                links.forEach(a => a.classList.toggle("active", a.getAttribute("href") === "#" + e.target.id));
            });
        }, { rootMargin: "-45% 0px -50% 0px" });
        sections.forEach(s => spy.observe(s));
    }

    // ── Tabs: a [data-tabs] block holds buttons [data-tab] and panels [data-panel] ──
    function selectTab(block, key, focus) {
        $$("[data-tab]", block).forEach(b => {
            const on = b.dataset.tab === key;
            b.setAttribute("aria-selected", String(on));
            b.tabIndex = on ? 0 : -1;
            if (on && focus) b.focus();
        });
        $$("[data-panel]", block).forEach(p => p.classList.toggle("on", p.dataset.panel === key));
        block.dispatchEvent(new CustomEvent("tabchange", { detail: key }));
    }
    function wireTabs(block) {
        $$("[data-tab]", block).forEach(b => {
            b.addEventListener("click", () => selectTab(block, b.dataset.tab));
            b.addEventListener("keydown", e => {
                if (e.key !== "ArrowRight" && e.key !== "ArrowLeft") return;
                const all = $$("[data-tab]", block);
                const i = all.indexOf(b) + (e.key === "ArrowRight" ? 1 : -1);
                const next = all[(i + all.length) % all.length];
                selectTab(block, next.dataset.tab, true);
                e.preventDefault();
            });
        });
        const first = $("[data-tab][aria-selected='true']", block) || $("[data-tab]", block);
        if (first) selectTab(block, first.dataset.tab);
    }

    // ── Palettes: the wallpaper one from the screenshots and the login screen themes ──
    const palettes = [
        { id: "wallpaper", en: "From wallpaper", ru: "Из обоев", bg: "#111111", text: "#eef1ee", muted: "#8c918a", accent: "#c9ae24", accent2: "#ef6511", red: "#a88e94", green: "#a8f387", yellow: "#1fa6c9" },
        { id: "tokyo-night", name: "Tokyo Night", bg: "#1a1b26", text: "#c0caf5", muted: "#a9b1d6", accent: "#7aa2f7", accent2: "#bb9af7", red: "#f7768e", green: "#9ece6a", yellow: "#e0af68" },
        { id: "catppuccin-mocha", name: "Catppuccin Mocha", bg: "#1e1e2e", text: "#cdd6f4", muted: "#a6adc8", accent: "#cba6f7", accent2: "#89b4fa", red: "#f38ba8", green: "#a6e3a1", yellow: "#f9e2af" },
        { id: "sakura", name: "Sakura", bg: "#2a1a24", text: "#fdeef4", muted: "#cfa9ba", accent: "#ff9ec4", accent2: "#ffc9a3", red: "#ff5c7a", green: "#a8d8a0", yellow: "#ffd27f" },
        { id: "kanagawa", name: "Kanagawa", bg: "#1f1f28", text: "#dcd7ba", muted: "#c8c093", accent: "#7e9cd8", accent2: "#957fb8", red: "#e46876", green: "#98bb6c", yellow: "#e6c384" },
        { id: "gruvbox", name: "Gruvbox", bg: "#282828", text: "#ebdbb2", muted: "#a89984", accent: "#fabd2f", accent2: "#fe8019", red: "#fb4934", green: "#b8bb26", yellow: "#d79921" },
        { id: "dracula", name: "Dracula", bg: "#282a36", text: "#f8f8f2", muted: "#b4b9d6", accent: "#bd93f9", accent2: "#ff79c6", red: "#ff5555", green: "#50fa7b", yellow: "#f1fa8c" },
        { id: "nord", name: "Nord", bg: "#2e3440", text: "#eceff4", muted: "#d8dee9", accent: "#88c0d0", accent2: "#81a1c1", red: "#bf616a", green: "#a3be8c", yellow: "#ebcb8b" },
        { id: "rose-pine", name: "Rosé Pine", bg: "#191724", text: "#e0def4", muted: "#908caa", accent: "#c4a7e7", accent2: "#ebbcba", red: "#eb6f92", green: "#9ccfd8", yellow: "#f6c177" },
        { id: "everforest", name: "Everforest", bg: "#2d353b", text: "#d3c6aa", muted: "#9da9a0", accent: "#a7c080", accent2: "#83c092", red: "#e67e80", green: "#a7c080", yellow: "#dbbc7f" }
    ];
    const byId = Object.fromEntries(palettes.map(p => [p.id, p]));

    function label(p) {
        return p.name ? document.createTextNode(p.name) : (() => {
            const f = document.createDocumentFragment();
            for (const l of ["en", "ru"]) {
                const s = document.createElement("span");
                s.lang = l;
                s.textContent = p[l];
                f.append(s);
            }
            return f;
        })();
    }

    const swatches = $("[data-swatches]");
    const mock = $("[data-mock]");
    const chipBox = $("[data-palette-chips]");
    const loginBox = $("[data-login-chips]");
    const loginBlock = $("[data-tabs='login']");

    palettes.forEach(p => {
        const chip = document.createElement("button");
        chip.type = "button";
        chip.className = "chip";
        chip.dataset.palette = p.id;
        chip.setAttribute("aria-pressed", "false");
        const dots = document.createElement("i");
        dots.setAttribute("aria-hidden", "true");
        for (const c of [p.bg, p.accent, p.accent2]) {
            const b = document.createElement("b");
            b.style.background = c;
            dots.append(b);
        }
        chip.append(dots, label(p));
        chip.addEventListener("click", () => applyPalette(p.id, true));
        chipBox.append(chip);

        const tab = document.createElement("button");
        tab.setAttribute("role", "tab");
        tab.dataset.tab = p.id;
        tab.setAttribute("aria-selected", String(p.id === "wallpaper"));
        tab.append(label(p));
        loginBox.append(tab);
    });
    for (let i = 0; i < 8; i++) swatches.append(document.createElement("span"));

    let current = "";
    function applyPalette(id, fromChip) {
        const p = byId[id];
        if (!p || id === current) return;
        current = id;
        // The page keeps its own dark base and takes the accents and a tint
        root.style.setProperty("--accent", p.accent);
        root.style.setProperty("--accent2", p.accent2);
        root.style.setProperty("--tint", p.bg);
        const m = mock.style;
        m.setProperty("--mbg", p.bg);
        m.setProperty("--mtext", p.text);
        m.setProperty("--mmuted", p.muted);
        m.setProperty("--maccent", p.accent);
        m.setProperty("--maccent2", p.accent2);
        m.setProperty("--mred", p.red);
        const colours = [p.bg, p.muted, p.text, p.accent, p.accent2, p.red, p.green, p.yellow];
        $$("span", swatches).forEach((s, i) => { s.style.background = colours[i]; });
        $$(".chip", chipBox).forEach(c => c.setAttribute("aria-pressed", String(c.dataset.palette === id)));
        if (fromChip) selectTab(loginBlock, id);
    }

    $$("[data-tabs]").forEach(wireTabs);
    loginBlock.addEventListener("tabchange", e => applyPalette(e.detail, false));
    applyPalette("wallpaper", false);

    // ── Lightbox ──
    const box = $("dialog.lightbox");
    const boxImg = $(".lb-stage img", box);
    let group = [], index = 0;

    function caption(fig) {
        return fig.dataset["cap" + (root.dataset.lang === "ru" ? "Ru" : "En")] || $("img", fig).alt;
    }
    function show(i) {
        index = (i + group.length) % group.length;
        const fig = group[index];
        const img = $("img", fig);
        boxImg.src = img.currentSrc || img.src;
        boxImg.alt = img.alt;
        $(".lb-cap", box).textContent = caption(fig);
        $(".lb-count", box).textContent = group.length > 1 ? (index + 1) + " / " + group.length : "";
        $$(".lb-nav", box).forEach(b => { b.hidden = group.length < 2; });
    }
    $$(".zoomable").forEach(fig => {
        fig.tabIndex = 0;
        fig.setAttribute("role", "button");
        const open = () => {
            group = $$(".zoomable[data-group='" + fig.dataset.group + "']");
            show(group.indexOf(fig));
            box.showModal();
        };
        fig.addEventListener("click", open);
        fig.addEventListener("keydown", e => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); open(); } });
    });
    $(".lb-close", box).addEventListener("click", () => box.close());
    $(".lb-prev", box).addEventListener("click", () => show(index - 1));
    $(".lb-next", box).addEventListener("click", () => show(index + 1));
    box.addEventListener("click", e => { if (e.target === box || e.target.classList.contains("lb-stage")) box.close(); });
    box.addEventListener("keydown", e => {
        if (e.key === "ArrowRight") show(index + 1);
        if (e.key === "ArrowLeft") show(index - 1);
    });

    // ── Copy the install command ──
    $$("[data-copy]").forEach(btn => btn.addEventListener("click", async () => {
        try {
            await navigator.clipboard.writeText(btn.dataset.copy);
        } catch (e) {
            const t = document.createElement("textarea");
            t.value = btn.dataset.copy;
            document.body.append(t);
            t.select();
            document.execCommand("copy");
            t.remove();
        }
        const spans = $$("[data-idle]", btn);
        const old = spans.map(s => s.textContent);
        spans.forEach(s => { s.textContent = s.lang === "ru" ? "Скопировано" : "Copied"; });
        btn.classList.add("done");
        setTimeout(() => {
            spans.forEach((s, i) => { s.textContent = old[i]; });
            btn.classList.remove("done");
        }, 1600);
    }));

    // ── Reveal on scroll ──
    const reveals = $$(".reveal");
    if ("IntersectionObserver" in window) {
        const io = new IntersectionObserver(entries => {
            entries.forEach(e => {
                if (e.isIntersecting) {
                    e.target.classList.add("in");
                    io.unobserve(e.target);
                }
            });
        }, { rootMargin: "0px 0px -8% 0px" });
        reveals.forEach(el => io.observe(el));
    } else {
        reveals.forEach(el => el.classList.add("in"));
    }
})();
