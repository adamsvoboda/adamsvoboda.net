# Changelog

## feature/toc-and-comments — 2026-04-11

- Added sticky Table of Contents sidebar for long-form posts with headings
  - CSS Grid layout, `position: sticky`, hidden below 1100px viewport
  - Active link highlighting via IntersectionObserver
  - TOC aligns vertically with body text, not the title
  - "Comments" permalink in TOC links to Giscus section
- Added Giscus comments (GitHub Discussions-backed) on all non-draft posts
  - Theme syncs with site light/dark toggle via postMessage
  - Auto-creates discussions on first comment (Announcements category)
- Homepage redesigned: wide layout (1100px) with year/month sidebar nav + clean card feed
  - Removed redundant month/day headings from content area
  - Sidebar links to invisible month anchors for navigation
  - Header widens to match content on TOC and homepage pages
  - Responsive collapse to single column below 1100px
- Configured Hugo `[markup.tableOfContents]` (h1-h3)
- Updated `_default/single.html` to match `posts/single.html` (Hugo `type:` frontmatter layout lookup)
- Added CLAUDE.md and CHANGELOG.md
