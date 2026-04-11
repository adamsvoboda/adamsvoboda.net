// Theme toggle + giscus sync
document.getElementById('theme-toggle').addEventListener('click', function() {
  var html = document.documentElement;
  var current = html.getAttribute('data-theme');
  var next = current === 'dark' ? 'light' : 'dark';
  html.setAttribute('data-theme', next);
  localStorage.setItem('theme', next);
  setGiscusTheme(next);
});

function setGiscusTheme(theme) {
  var iframe = document.querySelector('iframe.giscus-frame');
  if (iframe) {
    iframe.contentWindow.postMessage(
      { giscus: { setConfig: { theme: theme } } },
      'https://giscus.app'
    );
  }
}

// Set giscus theme after iframe loads
window.addEventListener('message', function(event) {
  if (event.origin !== 'https://giscus.app') return;
  if (!(typeof event.data === 'object' && event.data.giscus)) return;
  var theme = document.documentElement.getAttribute('data-theme') || 'light';
  setGiscusTheme(theme);
});

// Highlight today's date on homepage
(function() {
  var today = new Date().toISOString().slice(0, 10);
  document.querySelectorAll('.day-heading[data-date]').forEach(function(el) {
    if (el.getAttribute('data-date') === today) el.classList.add('today');
  });
})();

// TOC active-link highlighting
(function() {
  var toc = document.querySelector('.toc');
  if (!toc) return;

  var links = toc.querySelectorAll('a');
  if (!links.length) return;

  var headingIds = [];
  links.forEach(function(link) {
    var id = link.getAttribute('href');
    if (id && id.startsWith('#')) {
      headingIds.push(id.substring(1));
    }
  });

  var headings = headingIds.map(function(id) {
    return document.getElementById(id);
  }).filter(Boolean);

  if (!headings.length) return;

  var currentActive = null;

  var observer = new IntersectionObserver(function(entries) {
    entries.forEach(function(entry) {
      if (entry.isIntersecting) {
        if (currentActive) currentActive.classList.remove('active');
        var link = toc.querySelector('a[href="#' + CSS.escape(entry.target.id) + '"]');
        if (link) {
          link.classList.add('active');
          currentActive = link;
        }
      }
    });
  }, {
    rootMargin: '0px 0px -70% 0px',
    threshold: 0
  });

  headings.forEach(function(h) {
    observer.observe(h);
  });
})();
