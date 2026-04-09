document.getElementById('theme-toggle').addEventListener('click', function() {
  var html = document.documentElement;
  var current = html.getAttribute('data-theme');
  var next = current === 'dark' ? 'light' : 'dark';
  html.setAttribute('data-theme', next);
  localStorage.setItem('theme', next);
});

(function() {
  var today = new Date().toISOString().slice(0, 10);
  document.querySelectorAll('.day-heading[data-date]').forEach(function(el) {
    if (el.getAttribute('data-date') === today) el.classList.add('today');
  });
})();
