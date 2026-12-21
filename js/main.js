// Warriors Dream Series — shared site behaviour

// Meta Pixel (ID 920190274160445). This file is loaded on every public page,
// so the pixel runs site-wide; it records a PageView on each page load.
(function () {
  if (window.fbq) return;
  !function (f, b, e, v, n, t, s) {
    if (f.fbq) return; n = f.fbq = function () { n.callMethod ? n.callMethod.apply(n, arguments) : n.queue.push(arguments); };
    if (!f._fbq) f._fbq = n; n.push = n; n.loaded = !0; n.version = '2.0'; n.queue = [];
    t = b.createElement(e); t.async = !0; t.src = v;
    s = b.getElementsByTagName(e)[0]; s.parentNode.insertBefore(t, s);
  }(window, document, 'script', 'https://connect.facebook.net/en_US/fbevents.js');
  fbq('init', '920190274160445');
  fbq('track', 'PageView');
})();

// Google Analytics 4 (Measurement ID G-ZWGZHLVZ7D). Also loaded from this file, so it
// runs on every public page and records page views, scrolls and outbound clicks.
(function () {
  if (window.gtag) return;
  var s = document.createElement('script');
  s.async = true;
  s.src = 'https://www.googletagmanager.com/gtag/js?id=G-ZWGZHLVZ7D';
  document.head.appendChild(s);
  window.dataLayer = window.dataLayer || [];
  window.gtag = function () { window.dataLayer.push(arguments); };
  gtag('js', new Date());
  gtag('config', 'G-ZWGZHLVZ7D');
  // Ticket buttons (when an event is on sale): counted as "begin_checkout".
  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('a[href*="rzp.io"], .wds-buy-tickets');
    if (a) gtag('event', 'begin_checkout', { item_name: a.getAttribute('data-event') || document.title });
  });
})();

document.addEventListener('DOMContentLoaded', () => {
  // Mobile nav toggle
  const toggle = document.querySelector('.nav-toggle');
  const nav = document.querySelector('.site-nav');
  if (toggle && nav) {
    toggle.addEventListener('click', () => {
      const isOpen = nav.classList.toggle('open');
      toggle.setAttribute('aria-expanded', String(isOpen));
      toggle.innerHTML = isOpen ? '&#10005;' : '&#9776;';
    });
    // close the phone menu after a link is tapped
    nav.querySelectorAll('a').forEach((a) => a.addEventListener('click', () => {
      nav.classList.remove('open');
      toggle.setAttribute('aria-expanded', 'false');
      toggle.innerHTML = '&#9776;';
    }));
  }

  // Mark active nav link
  const path = location.pathname.split('/').pop() || 'index.html';
  document.querySelectorAll('.site-nav a').forEach((a) => {
    const href = a.getAttribute('href').split('/').pop();
    if (href === path) a.classList.add('active');
  });

  // Event category filter (data-category on .event-card / .ev-card, data-filter on buttons)
  const filterButtons = document.querySelectorAll('.event-filters button');
  filterButtons.forEach((btn) => {
    btn.addEventListener('click', () => {
      filterButtons.forEach((b) => b.classList.remove('active'));
      btn.classList.add('active');
      const filter = btn.dataset.filter;
      // Looked up on each click: cards may be re-rendered from the database.
      document.querySelectorAll('.event-card[data-category], .ev-card[data-category]').forEach((card) => {
        card.style.display =
          filter === 'all' || card.dataset.category === filter ? '' : 'none';
      });
      // Events page: while a filter is on, show every matching card (no "Show More").
      document.querySelectorAll('.ev-grid').forEach((grid) => grid.classList.toggle('is-filtered', filter !== 'all'));
    });
  });

  // Countdown timer(s): <div class="countdown" data-target="2026-12-31T18:00:00">
  document.querySelectorAll('.countdown[data-target]').forEach((el) => {
    const target = new Date(el.dataset.target).getTime();
    const daysEl = el.querySelector('[data-days]');
    const hoursEl = el.querySelector('[data-hours]');
    const minsEl = el.querySelector('[data-mins]');
    function tick() {
      const diff = Math.max(0, target - Date.now());
      const days = Math.floor(diff / 86400000);
      const hours = Math.floor((diff % 86400000) / 3600000);
      const mins = Math.floor((diff % 3600000) / 60000);
      if (daysEl) daysEl.textContent = String(days).padStart(2, '0');
      if (hoursEl) hoursEl.textContent = String(hours).padStart(2, '0');
      if (minsEl) minsEl.textContent = String(mins).padStart(2, '0');
    }
    tick();
    setInterval(tick, 30000);
  });

  // Contact form: opens the visitor's email app with the message filled in,
  // addressed to media enquiries or fighter support depending on the topic.
  const form = document.querySelector('.contact-form');
  if (form) {
    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const v = (n) => ((form.elements[n] && form.elements[n].value) || '').trim();
      const topic = v('topic') || 'Other';
      const to = topic === 'Media' ? 'sushil@warriorsdreamseries.com' : 'support@warriorsdreamseries.com';
      const subject = 'WDS website: ' + topic + ' (' + v('name') + ')';
      const body = 'Name: ' + v('name') + '\nEmail: ' + v('email') + (v('phone') ? '\nPhone: ' + v('phone') : '') +
        '\nContacting about: ' + topic + '\n\n' + v('message');
      window.location.href = 'mailto:' + to + '?subject=' + encodeURIComponent(subject) + '&body=' + encodeURIComponent(body);
      const note = form.querySelector('.form-note');
      if (note) note.textContent = 'Your email app should open with your message ready to send. If it does not, write to ' + to + '.';
    });
  }
  // Warrior Community popup (header button on every page)
  const communityModal = document.getElementById('community-modal');
  if (communityModal) {
    let lastFocus = null;
    const openCommunity = () => {
      lastFocus = document.activeElement;
      communityModal.hidden = false;
      document.body.classList.add('community-open');
      const closeBtn = communityModal.querySelector('.community-close');
      if (closeBtn) closeBtn.focus();
    };
    const closeCommunity = () => {
      communityModal.hidden = true;
      document.body.classList.remove('community-open');
      if (lastFocus) lastFocus.focus();
    };
    document.querySelectorAll('.js-community-open').forEach((btn) =>
      btn.addEventListener('click', openCommunity)
    );
    communityModal.querySelectorAll('.js-community-close').forEach((el) =>
      el.addEventListener('click', closeCommunity)
    );
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && !communityModal.hidden) closeCommunity();
    });
  }
});

// Background videos (Home hero) start after the page itself has loaded,
// so the YouTube player does not slow down the first view.
window.addEventListener('load', function () {
  document.querySelectorAll('iframe[data-src]').forEach(function (f) { f.src = f.getAttribute('data-src'); });
});
