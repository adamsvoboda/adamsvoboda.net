# adamsvoboda.net

Personal blog built with Hugo, deployed to GitHub Pages via GitHub Actions.

## Architecture

- **Hugo** static site generator (v0.145.0 in CI, check `.github/workflows/deploy.yml`)
- **Custom theme** — no third-party theme dependency, all layouts/CSS/JS are in this repo
- **GitHub Pages** deployment, custom domain via `static/CNAME`
- **Cloudflare DNS** (proxy off/gray cloud), credentials at `~/sysadmin/cloudflare/`
- **Giscus** comments — backed by GitHub Discussions on this repo (Announcements category)

## Key Files

| Path | Purpose |
|------|---------|
| `hugo.toml` | Site config, permalinks, TOC settings, taxonomy |
| `layouts/_default/baseof.html` | Base HTML shell (head, header, main, footer) |
| `layouts/_default/single.html` | Post page — TOC sidebar + Giscus (used by `type: long` posts) |
| `layouts/posts/single.html` | Same as above (keep in sync — Hugo picks template based on `type` frontmatter) |
| `layouts/index.html` | Homepage — nested month/week/day grouping with `$.Scratch` for week tracking |
| `layouts/partials/head.html` | Anti-flash dark mode script, Google Fonts, CSS loading |
| `layouts/partials/footer.html` | Footer, theme-toggle.js, Cloudflare Web Analytics beacon |
| `assets/css/style.css` | All styles — CSS custom properties for light/dark theming |
| `assets/js/theme-toggle.js` | Theme toggle, Giscus theme sync, TOC active-link highlighting, today-date highlight |
| `post.sh` | CLI helper: `./post.sh [new\|publish\|discard\|stop]` |
| `.github/workflows/deploy.yml` | CI — builds with Hugo, deploys to GitHub Pages |

## Post Types

Two content types, set via `type:` in frontmatter:

- **`long`** — Long-form articles. Get sticky TOC sidebar (if post has headings), shown in archive page.
- **`daily`** — Short link posts. Full content rendered inline on homepage, no TOC.

## Gotchas

- **`type:` in frontmatter overrides Hugo's layout lookup.** Posts with `type: long` skip `layouts/posts/single.html` and use `layouts/_default/single.html`. Both files must stay in sync.
- **Old posts have explicit `url:` frontmatter** for SEO-preserved root-level slugs (e.g., `/sleeping-with-a-mask-on-cobalt-strike/`). New posts use date-based permalinks (`/:year/:month/:slug/`).
- **Hugo caches aggressively.** After deleting posts or changing templates, restart Hugo with `--disableFastRender` or kill and restart the server. `post.sh discard` handles this automatically.
- **Anti-flash dark mode:** Inline script in `head.html` sets `data-theme` on `<html>` before CSS loads. Do not defer or move this script.
- **Giscus theme sync:** When toggling themes, JS sends `postMessage` to the Giscus iframe. Initial theme is set via a `message` event listener that fires when the iframe loads.
- **`.TableOfContents` returns empty string** when a post has no markdown headings — the template conditional handles this to skip the TOC grid layout.
- **CSS `:has(.content-with-toc)`** widens the container to 1100px only on TOC pages. Falls back to 700px on screens <1100px.

## Fonts

- **Playfair Display** (700, 900) — headings
- **Lora** (400-600, variable) — body text

## Workflow

```bash
./post.sh              # create new draft, starts Hugo, opens editor + browser
./post.sh publish      # remove draft flag, commit, push (auto-deploys via GitHub Actions)
./post.sh discard      # delete drafts, restart Hugo
./post.sh stop         # kill Hugo server
```

## Conventions

- After merging a feature branch to main, update `CHANGELOG.md` with a concise list of changes.
- All posts live in `content/posts/`. Images in `static/assets/images/`.
- Tags are the only taxonomy. Currently just `cyber`.
