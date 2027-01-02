// kasumi site: language, menu, palettes, tabs, clips, the tour, copy and the lightbox.
(function () {
    "use strict";
    var root = document.documentElement;
    var reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    var $ = function (s, el) { return (el || document).querySelector(s); };
    var $$ = function (s, el) { return Array.prototype.slice.call((el || document).querySelectorAll(s)); };

    // Language
    function setLang(lang) {
        root.dataset.lang = lang;
        root.lang = lang;
        try { localStorage.setItem("kasumi-lang", lang); } catch (e) {}
        $$("[data-set-lang]").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.setLang === lang)); });
    }
    $$("[data-set-lang]").forEach(function (b) { b.addEventListener("click", function () { setLang(b.dataset.setLang); }); });
    setLang(root.dataset.lang || "en");

    // Nav: border when scrolled, the menu on phones, the current section
    var nav = $(".nav");
    var menuBtn = $(".menu-btn");
    function onScroll() { nav.classList.toggle("scrolled", window.scrollY > 8); }
    window.addEventListener("scroll", onScroll, { passive: true });
    onScroll();
    function closeMenu() { nav.classList.remove("open"); menuBtn.setAttribute("aria-expanded", "false"); }
    menuBtn.addEventListener("click", function () {
        var open = !nav.classList.contains("open");
        nav.classList.toggle("open", open);
        menuBtn.setAttribute("aria-expanded", String(open));
    });
    $$(".nav-links a").forEach(function (a) { a.addEventListener("click", closeMenu); });
    document.addEventListener("keydown", function (e) { if (e.key === "Escape") closeMenu(); });

    if ("IntersectionObserver" in window) {
        var links = {};
        $$(".nav-links a[href^='#']").forEach(function (a) { links[a.getAttribute("href").slice(1)] = a; });
        var spy = new IntersectionObserver(function (entries) {
            entries.forEach(function (en) {
                var a = links[en.target.id];
                if (a && en.isIntersecting) {
                    $$(".nav-links a.on").forEach(function (x) { x.classList.remove("on"); });
                    a.classList.add("on");
                }
            });
        }, { rootMargin: "-45% 0px -50% 0px" });
        Object.keys(links).forEach(function (id) { var s = document.getElementById(id); if (s) spy.observe(s); });
    }

    // Hero palettes: the screenshot and the page's accents change together
    var themes = ["teal", "violet", "magenta"];
    var themeTimer = null;
    var ti = 0;
    function setTheme(name) {
        ti = themes.indexOf(name);
        if (name === "teal") delete root.dataset.theme; else root.dataset.theme = name;
        $$("[data-theme-img]").forEach(function (img) { img.classList.toggle("on", img.dataset.themeImg === name); });
        $$("[data-theme]").forEach(function (b) { b.setAttribute("aria-pressed", String(b.dataset.theme === name)); });
    }
    $$("[data-theme]").forEach(function (b) {
        b.addEventListener("click", function () {
            clearInterval(themeTimer);
            themeTimer = null;
            setTheme(b.dataset.theme);
        });
    });
    if (!reduced) {
        // Cycle once the other two pictures are loaded, so the fade never shows a blank
        window.addEventListener("load", function () {
            $$("[data-theme-img][loading='lazy']").forEach(function (img) { img.loading = "eager"; });
            themeTimer = setInterval(function () {
                if (document.hidden || window.scrollY > window.innerHeight) return;
                setTheme(themes[(ti + 1) % themes.length]);
            }, 5200);
        });
    }

    // Clips play only while visible and on their tab; reduced motion leaves them to a click
    var seen = new WeakMap();
    function syncClip(v) {
        if (reduced) return;
        var pane = v.closest(".pane");
        if (seen.get(v) && (!pane || pane.classList.contains("on"))) {
            if (v.preload === "none") v.preload = "auto";
            var p = v.play();
            if (p && p.catch) p.catch(function () {});
        } else {
            v.pause();
        }
    }
    var clips = $$("video[data-auto]");
    if (reduced) clips.forEach(function (v) { v.controls = true; });
    if ("IntersectionObserver" in window) {
        // A clip on a hidden tab has no box of its own, so watch the stage or screen around it
        var boxes = new Map();
        clips.forEach(function (v) {
            var box = v.closest(".stage") || v.closest(".screen") || v;
            if (!boxes.has(box)) boxes.set(box, []);
            boxes.get(box).push(v);
        });
        var clipIo = new IntersectionObserver(function (entries) {
            entries.forEach(function (en) {
                boxes.get(en.target).forEach(function (v) {
                    seen.set(v, en.isIntersecting);
                    syncClip(v);
                });
            });
        }, { threshold: 0.3 });
        boxes.forEach(function (_, box) { clipIo.observe(box); });
    }

    // Tabs: [data-tabs] holds buttons [data-tab] and panes [data-pane]
    $$("[data-tabs]").forEach(function (box) {
        var tabs = $$("[data-tab]", box);
        function select(id) {
            tabs.forEach(function (t) { t.setAttribute("aria-selected", String(t.dataset.tab === id)); });
            $$("[data-pane]", box).forEach(function (p) {
                p.classList.toggle("on", p.dataset.pane === id);
                var v = $("video", p);
                if (v) syncClip(v);
            });
        }
        tabs.forEach(function (t, i) {
            t.addEventListener("click", function () {
                select(t.dataset.tab);
                var row = t.parentElement;
                row.scrollTo({ left: t.offsetLeft - row.clientWidth / 2 + t.clientWidth / 2, behavior: reduced ? "auto" : "smooth" });
            });
            t.addEventListener("keydown", function (e) {
                var d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0;
                if (!d) return;
                e.preventDefault();
                var n = tabs[(i + d + tabs.length) % tabs.length];
                n.focus();
                n.click();
            });
        });
    });

    // The tour: controls appear after the first click; chapters seek
    var tour = $("[data-tour]");
    var tourBox = $(".tour");
    var chapters = $$(".chapters button");
    function playTour(at) {
        tourBox.classList.add("playing");
        tour.controls = true;
        tour.preload = "auto";
        if (typeof at === "number") {
            if (tour.readyState >= 1) tour.currentTime = at;
            else tour.addEventListener("loadedmetadata", function () { tour.currentTime = at; }, { once: true });
        }
        var p = tour.play();
        if (p && p.catch) p.catch(function () {});
    }
    $("[data-tour-play]").addEventListener("click", function () { playTour(); });
    chapters.forEach(function (b) { b.addEventListener("click", function () { playTour(parseFloat(b.dataset.at)); }); });
    tour.addEventListener("timeupdate", function () {
        var t = tour.currentTime, cur = null;
        chapters.forEach(function (b) { if (t >= parseFloat(b.dataset.at) - 0.2) cur = b; });
        chapters.forEach(function (b) { b.classList.toggle("on", b === cur); });
    });
    $$("[data-play-tour]").forEach(function (a) {
        a.addEventListener("click", function () { setTimeout(function () { playTour(); }, reduced ? 0 : 600); });
    });

    // Copy
    $$("[data-copy]").forEach(function (b) {
        b.addEventListener("click", function () {
            var text = b.dataset.copy;
            var done = function () {
                b.classList.add("done");
                setTimeout(function () { b.classList.remove("done"); }, 1800);
            };
            if (navigator.clipboard && window.isSecureContext) {
                navigator.clipboard.writeText(text).then(done, function () {});
                return;
            }
            var ta = document.createElement("textarea");
            ta.value = text;
            ta.style.position = "fixed";
            ta.style.opacity = "0";
            document.body.appendChild(ta);
            ta.select();
            try { document.execCommand("copy"); done(); } catch (e) {}
            ta.remove();
        });
    });

    // Lightbox: every [data-zoom] image; arrows and swipes go through its group
    var lb = $(".lightbox");
    var lbImg = $(".lb-stage img", lb);
    var group = [], idx = 0;
    function show(i) {
        idx = (i + group.length) % group.length;
        var img = group[idx];
        lbImg.src = img.currentSrc || img.src;
        lbImg.alt = img.alt;
        $(".lb-cap", lb).textContent = img.alt;
        $(".lb-count", lb).textContent = group.length > 1 ? (idx + 1) + " / " + group.length : "";
        $$(".lb-nav", lb).forEach(function (n) { n.hidden = group.length < 2; });
    }
    $$("img[data-zoom]").forEach(function (img) {
        img.addEventListener("click", function () {
            group = $$("img[data-zoom='" + img.dataset.zoom + "']");
            show(group.indexOf(img));
            if (lb.showModal) lb.showModal(); else lb.setAttribute("open", "");
        });
    });
    function closeLb() { if (lb.close) lb.close(); else lb.removeAttribute("open"); }
    $(".lb-close", lb).addEventListener("click", closeLb);
    $(".lb-prev", lb).addEventListener("click", function () { show(idx - 1); });
    $(".lb-next", lb).addEventListener("click", function () { show(idx + 1); });
    lb.addEventListener("click", function (e) { if (e.target === lb || e.target.classList.contains("lb-stage")) closeLb(); });
    lb.addEventListener("keydown", function (e) {
        if (e.key === "ArrowRight") show(idx + 1);
        if (e.key === "ArrowLeft") show(idx - 1);
    });
    var sx = null;
    lb.addEventListener("touchstart", function (e) { if (e.touches.length === 1) sx = e.touches[0].clientX; }, { passive: true });
    lb.addEventListener("touchend", function (e) {
        if (sx === null) return;
        var dx = e.changedTouches[0].clientX - sx;
        if (Math.abs(dx) > 50 && group.length > 1) show(idx + (dx < 0 ? 1 : -1));
        sx = null;
    });

    // Reveal on scroll
    var rev = $$(".reveal");
    if ("IntersectionObserver" in window && !reduced) {
        var revIo = new IntersectionObserver(function (entries) {
            entries.forEach(function (en) {
                if (en.isIntersecting) { en.target.classList.add("in"); revIo.unobserve(en.target); }
            });
        }, { rootMargin: "0px 0px -8% 0px" });
        rev.forEach(function (el) { revIo.observe(el); });
    } else {
        rev.forEach(function (el) { el.classList.add("in"); });
    }
})();
