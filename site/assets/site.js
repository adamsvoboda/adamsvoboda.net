// Theme toggle + giscus sync
document.getElementById("theme-toggle").addEventListener("click", function () {
  var html = document.documentElement;
  var current = html.getAttribute("data-theme");
  var next = current === "dark" ? "light" : "dark";
  html.setAttribute("data-theme", next);
  localStorage.setItem("theme", next);
  setGiscusTheme(next);
});

function setGiscusTheme(theme) {
  var iframe = document.querySelector("iframe.giscus-frame");
  if (iframe) {
    iframe.contentWindow.postMessage({ giscus: { setConfig: { theme: theme } } }, "https://giscus.app");
  }
}

// Set giscus theme after iframe loads
window.addEventListener("message", function (event) {
  if (event.origin !== "https://giscus.app") return;
  if (!(typeof event.data === "object" && event.data.giscus)) return;
  var theme = document.documentElement.getAttribute("data-theme") || "light";
  setGiscusTheme(theme);
});

// Use the same section links in the sidebar and the mobile disclosure.
const contents = document.querySelector("details.toc");
if (contents) {
  const narrow = matchMedia("(max-width: 1100px)");
  const syncContents = () => {
    contents.open = !narrow.matches;
  };
  syncContents();
  narrow.addEventListener("change", syncContents);
  contents.querySelector("nav").addEventListener("click", (event) => {
    if (narrow.matches && event.target.closest("a")) contents.open = false;
  });
}

const sections = Array.from(document.querySelectorAll('.toc a[href^="#"]'), (link) => ({
  link,
  target: document.getElementById(decodeURIComponent(link.hash.slice(1))),
})).filter((section) => section.target);

if (sections.length) {
  let active;
  function updateLocation() {
    // Near the end, a selected heading may not be able to scroll to the top.
    const selected = sections.find(({ link }) => link.hash === location.hash);
    const atEnd = scrollY + innerHeight >= document.documentElement.scrollHeight - 2;
    let current = sections[0];
    for (const section of sections) {
      if (section.target.getBoundingClientRect().top > 100) break;
      current = section;
    }
    if (atEnd && scrollY > 0) current = sections[sections.length - 1];
    if (selected) {
      const top = selected.target.getBoundingClientRect().top;
      if (top >= -1 && (top <= 30 || atEnd)) current = selected;
    }
    if (active === current) return;
    if (active) active.link.removeAttribute("aria-current");
    current.link.setAttribute("aria-current", "location");
    active = current;
  }
  for (const type of ["scroll", "hashchange", "resize", "pageshow", "load"]) {
    window.addEventListener(type, updateLocation);
  }
  updateLocation();
}
