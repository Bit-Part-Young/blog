/**
 * UI language toggle for Chirpy: English <-> 中文.
 *
 * The site is built in English (`lang: en`). This script swaps the theme's
 * interface text (sidebar, top bar, panels, post meta, footer, dates, counts)
 * using the theme's own locale files exposed as `window.UI_LOCALES`.
 * Post content (`article[data-toc] .content`), post titles and code are never modified.
 *
 * Choice is kept in localStorage; first visit follows the browser language.
 */
(function () {
  'use strict';

  const KEY = 'ui-lang';
  const L = window.UI_LOCALES;
  if (!L || !L.en || !L.zh) return;

  const SKIP = 'article[data-toc] .content, .card-text, .card-title, .post-title, header > h1[data-toc-skip], #toc, #toc-popup-content, pre, code, script, style, #ui-lang-toggle';

  // ---- dictionary: every English leaf string -> its Chinese counterpart ----
  const pairs = new Map(); // lower-cased English -> { en, zh }
  const walk = (en, zh) => {
    if (typeof en === 'string') {
      if (typeof zh === 'string' && !en.includes(':')) pairs.set(en.trim().toLowerCase(), { en: en.trim(), zh: zh.trim() });
      return;
    }
    if (en && typeof en === 'object' && zh && typeof zh === 'object') {
      for (const k of Object.keys(en)) walk(en[k], zh[k]);
    }
  };
  walk(L.en, L.zh);
  const searchHint = (s) => s.charAt(0).toUpperCase() + s.slice(1) + '...';
  pairs.set(searchHint(L.en.search.hint).toLowerCase(), { en: searchHint(L.en.search.hint), zh: L.zh.search.hint + '...' });

  const zhMeasure = (m) => (typeof m === 'string' ? m : m && m.plural) || '';
  const countRules = [
    [/(\d+)\s+categor(?:y|ies)\b/gi, '$1 ' + zhMeasure(L.zh.categories.category_measure)],
    [/(\d+)\s+posts?\b/gi, '$1 ' + zhMeasure(L.zh.categories.post_measure)],
    [/(\d+)\s+words\b/gi, '$1 ' + L.zh.post.words],
    [new RegExp('(\\d+)\\s+' + L.en.post.read_time.unit + '\\b', 'g'), '$1 ' + L.zh.post.read_time.unit]
  ];

  // ---- originals, so switching back to English is exact ----
  const origText = new WeakMap();
  const origAttr = new WeakMap();
  const origNodes = new WeakMap();
  const ATTRS = ['placeholder', 'title', 'aria-label', 'data-bs-original-title', 'data-title-succeed', 'data-bs-title'];

  const translate = (s) => {
    const t = s.trim();
    if (!t) return null;
    const hit = pairs.get(t.toLowerCase());
    if (hit) return s.replace(t, hit.zh);
    let out = s;
    for (const [re, rep] of countRules) out = out.replace(re, rep);
    return out !== s ? out : null;
  };

  // ---- dates ----
  const fmtDate = (ts, df, lang) => {
    const d = new Date(ts * 1000);
    if (lang === 'zh') {
      // archives show "<day> <month>"; in Chinese the day column holds "7月22日"
      if (df === 'DD') return d.getMonth() + 1 + '月' + d.getDate() + '日';
      if (df === 'MMM') return '';
      return d.toLocaleDateString('zh-CN', { year: 'numeric', month: '2-digit', day: '2-digit' });
    }
    if (df === 'MMM') return d.toLocaleDateString('en-US', { month: 'short' });
    if (df === 'DD') return String(d.getDate()).padStart(2, '0');
    return d.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' });
  };
  const fmtFull = (ts, lang) =>
    new Date(ts * 1000).toLocaleString(lang === 'zh' ? 'zh-CN' : 'en-US', {
      weekday: 'short', year: 'numeric', month: 'short', day: 'numeric', hour: 'numeric', minute: '2-digit'
    });

  // ---- templates with embedded links (license line, footer "Using the ... theme for ...") ----
  const templates = [
    { sel: '.license-wrapper', en: L.en.copyright.license.template, zh: L.zh.copyright.license.template, vars: [':LICENSE_NAME'] },
    { sel: 'footer p:last-child', en: L.en.meta, zh: L.zh.meta, vars: [':THEME', ':PLATFORM'] }
  ];
  const fillTemplate = (el, t, lang) => {
    if (!origNodes.has(el)) {
      const links = Array.from(el.querySelectorAll('a'));
      if (!links.length) return;
      // map each placeholder to its link by the order it appears in the English template
      const order = t.vars.slice().sort((a, b) => t.en.indexOf(a) - t.en.indexOf(b));
      const byVar = {};
      order.forEach((v, i) => (byVar[v] = links[i]));
      origNodes.set(el, { nodes: Array.from(el.childNodes), byVar });
    }
    const { nodes, byVar } = origNodes.get(el);
    if (lang === 'en') {
      el.replaceChildren(...nodes);
      return;
    }
    const parts = t.zh.split(new RegExp('(' + t.vars.join('|') + ')'));
    el.replaceChildren(
      ...parts.map((p) => (byVar[p] ? byVar[p] : document.createTextNode(p ? ' ' + p.trim() + ' ' : '')))
    );
  };

  function apply(lang, root) {
    root = root || document.body;

    // text nodes
    const tw = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
      acceptNode: (n) =>
        !n.nodeValue.trim() || (n.parentElement && n.parentElement.closest(SKIP))
          ? NodeFilter.FILTER_REJECT
          : NodeFilter.FILTER_ACCEPT
    });
    const texts = [];
    while (tw.nextNode()) texts.push(tw.currentNode);
    for (const n of texts) {
      if (n.parentElement.closest('[data-ui-ts]')) continue;
      if (!origText.has(n)) origText.set(n, n.nodeValue);
      const en = origText.get(n);
      n.nodeValue = lang === 'zh' ? translate(en) || en : en;
    }

    // attributes
    root.querySelectorAll('[' + ATTRS.join('],[') + ']').forEach((el) => {
      if (el.closest(SKIP) || el.matches('[data-ui-ts]')) return;
      let saved = origAttr.get(el);
      if (!saved) origAttr.set(el, (saved = {}));
      for (const a of ATTRS) {
        if (!el.hasAttribute(a)) continue;
        if (!(a in saved)) saved[a] = el.getAttribute(a);
        const v = lang === 'zh' ? translate(saved[a]) || saved[a] : saved[a];
        el.setAttribute(a, v);
      }
    });

    // dates
    root.querySelectorAll('[data-ui-ts]').forEach((el) => {
      const ts = Number(el.getAttribute('data-ui-ts'));
      el.textContent = fmtDate(ts, el.getAttribute('data-ui-df'), lang);
      if (el.getAttribute('data-bs-toggle') === 'tooltip') {
        const full = fmtFull(ts, lang);
        for (const a of ['data-bs-original-title', 'data-bs-title', 'title']) if (el.hasAttribute(a)) el.setAttribute(a, full);
      }
    });

    templates.forEach((t) => root.querySelectorAll(t.sel).forEach((el) => fillTemplate(el, t, lang)));
  }

  function setLang(lang, save) {
    if (save) localStorage.setItem(KEY, lang);
    document.documentElement.setAttribute('lang', lang === 'zh' ? 'zh-CN' : 'en');
    apply(lang);

    // page title: "<Tab> | <Site>"
    const parts = document.title.split(' | ');
    if (!setLang.title) setLang.title = parts[0];
    parts[0] = lang === 'zh' ? translate(setLang.title) || setLang.title : setLang.title;
    document.title = parts.join(' | ');

    const btn = document.getElementById('ui-lang-toggle');
    if (btn) {
      btn.textContent = lang === 'zh' ? 'EN' : '中';
      btn.setAttribute('aria-label', lang === 'zh' ? 'Switch to English' : '切换到中文');
    }
    current = lang;
  }

  let current = 'en';
  const initial = localStorage.getItem(KEY) || (/^zh\b/i.test(navigator.language || '') ? 'zh' : 'en');

  function addButton() {
    const bottom = document.querySelector('#sidebar .sidebar-bottom');
    if (!bottom || document.getElementById('ui-lang-toggle')) return;
    const btn = document.createElement('button');
    btn.id = 'ui-lang-toggle';
    btn.type = 'button';
    btn.className = 'btn btn-link nav-link';
    btn.addEventListener('click', () => setLang(current === 'zh' ? 'en' : 'zh', true));
    const modeGroup = bottom.querySelector('.btn-group');
    if (modeGroup) modeGroup.after(btn);
    else bottom.prepend(btn);
  }

  function init() {
    addButton();
    setLang(initial, false);

    // dynamic UI: search results, tooltips created later, theme's own date formatting
    const results = document.getElementById('search-results');
    if (results) {
      new MutationObserver(() => current === 'zh' && apply('zh', results)).observe(results, { childList: true });
    }
    // late theme scripts (tooltips etc.) may run after us; apply once more after load
    window.addEventListener('load', () => setTimeout(() => setLang(current, false), 0));
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
