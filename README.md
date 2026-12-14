# adamsvoboda.net

Edit the HTML in `site/` directly. Run `python3 -m http.server 8000 --bind 127.0.0.1 --directory site` and open http://127.0.0.1:8000/ to preview it.

The shared stylesheet and browser script live in `site/assets/`. Each article has its own directory with an `index.html`. Keep existing URLs and redirects intact.

When adding a post, update the homepage, month links, archive, adjacent posts, sitemap and relevant listings under `posts/` and `tags/`. Match section links to heading IDs.

GitHub Actions publishes only `site/` to GitHub Pages on pushes to `main`. No build or package installation is required.
