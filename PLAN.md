# haematologist.gr — refresh plan

The site is built from the 2014-era "Porto" HTML template (Bootstrap 3, jQuery, Revolution Slider) bolted onto Jekyll. It works, but it is heavy, broken on phones and full of template leftovers. This plan freshens the UI without losing any content, data files or existing URLs.

Run locally with `bin/serve` → http://127.0.0.1:4000

## Open questions

- [x] Which approach (see [Approach](#approach))? Decided: **B** (T-004).
- [x] Correct contact email: `kanellopoulou@haematologist.gr` (footer) or `theokanel@gmail.com` (contact page)? Settled in Phase 1: `theokanel@gmail.com`.
- [x] Is "Επιμελήτρια, Ωνάσειο Καρδιοχειρουργικό Κέντρο" still current? No: it is now "Επιμελήτρια Α', Ωνάσειο Νοσοκομείο" (T-005, T-036).
- [x] Which social links are still in use (Facebook, Twitter/X, LinkedIn)? None: they were removed (T-006).
- [x] Keep the red branding and current logo, or start afresh? Decided: keep the red, slightly deeper, and the current logo until a new one is designed (T-007, T-035).
- [x] Is there a recent professional photo to use? Yes: the portrait on the hospital's site (T-007).
- [x] Are the homepage counters (28 / 47 / 17 / 120) still accurate? Yes: they are computed from the data files, and stay as plain numbers (T-008).

## Approach

| | Option | Trade-off |
|---|---|---|
| A | Restyle on top of Porto with a new stylesheet | Quickest; keeps the jQuery and Bootstrap 3 baggage and the mobile bugs underneath |
| **B** | Rewrite layouts and includes with lightweight modern CSS; drop Porto | More work up front; same content and URLs, works well on phones, a fraction of the size |
| C | Switch to a maintained theme (e.g. Minimal Mistakes) | Fast polish; looks generic and page markup still needs rewriting |

**Decision (2026-12-26, T-004):** B. The phases below follow it. Pages move to the new layout one at a time, beside Porto, and nothing is released to `gh-pages` until the last page has moved.

## Phase 0 — Safety net

Before changing any markup, add checks that define "nothing broke":

- [x] `bin/test`: clean `jekyll build`, then `test/site_test.rb` (Minitest + `html-proofer` on internal links and images)
- [x] Snapshot of every published path (`test/fixtures/baseline_paths.txt`, 192 entries) asserted to still exist. **The snapshot never shrinks:** a page that is removed gets a `redirect_from` (`jekyll-redirect-from`) so its old URL keeps working
- [x] GitHub Action (`.github/workflows/test.yml`) runs `bin/test` on push and pull request

Status: see `bin/test`. Tests are grouped by phase: `site_test.rb` (Phase 0), `fixes_test.rb` (Phase 1), `metadata_test.rb` (Phase 2).

## Phase 1 — Fix what is broken (do now, independent of the redesign)

- [x] Unify the contact email across footer and contact page (`theokanel@gmail.com`)
- [x] Header: fix malformed `href=""?` links and invalid `<!- … !>` comments; point "Βιογραφικό" and "Επικοινωνία" at `/cv` and `/contact`
- [x] Logo link: `index.html` → `{{ "/" | relative_url }}` (currently breaks from sub-pages); same in the footer
- [x] Remove AddThis (service shut down in 2023); no share buttons
- [x] `post.html`: remove the stray `%}` on November and December dates
- [x] Footer and sidebar: fix `<a/>` typos; browsers read them as empty links (the bulk of ~7,200 "`a` tag is missing a reference" failures)
- [x] Remove the second homepage slide's video reference (`assets/video/` is empty)
- [x] Delete the leftover Minima demo `about.markdown` and redirect `/about/` to `/cv` (enable `jekyll-redirect-from` in `_config.yml`)
- [x] Stop publishing the vendor README and licence files as pages (excluded `assets/vendor/**/*.md`); they held the remaining `http://` and `CONTRIBUTING.md` link failures
- [x] 404 page: fix the "σελία" typo
- [x] Add `alt` text to every image (8 images, ~500 occurrences)
- [x] Twitter link: `http://` → `https://` (or remove if unused)
- [x] Viewport: remove `maximum-scale=1.0, user-scalable=no` (blocks zoom, an accessibility failure)

## Phase 2 — Metadata and SEO

- [x] `_config.yml`: real `title`, `description`, `url: https://haematologist.gr`, `lang: el`, author; drop the Jekyll placeholder comments and `twitter_username: jekyllrb` and the like
- [x] Replace the hard-coded `<title>` and Porto meta tags with `{% seo %}` (`jekyll-seo-tag`, already available on GitHub Pages) for per-page titles, descriptions and Open Graph
- [x] `<html lang="el">`
- [x] Add `{% feed_meta %}` so the RSS feed is discoverable
- [x] Move the Google verification meta into config
- [x] Sitemap and Open Graph URLs are absolute (the live sitemap had relative URLs, which search engines may ignore); `bin/test` builds with `JEKYLL_ENV=production` like GitHub Pages
- [ ] Duplicate articles: nine articles were published twice, once per category. Keep the first, list it in both categories and add `redirect_from` for its URL

## Phase 3 — New design (option B)

- [ ] One `default` layout with semantic HTML (`header`, `nav`, `main`, `footer`) and a single stylesheet built with Jekyll's Sass
- [ ] Mobile-first: responsive nav with a CSS-only or tiny vanilla-JS menu toggle; no horizontal overflow at 360 px
- [ ] Typography: a webfont with full Greek support (e.g. Noto Sans or Inter, self-hosted), comfortable reading width (~70 characters) for articles
- [ ] Colour: keep a refined red as the accent colour on a calm neutral palette; check WCAG AA contrast
- [ ] Optional dark mode via `prefers-color-scheme`
- [ ] Homepage: replace the Revolution Slider with a static hero (photo, name, title, two calls to action: CV and articles); short intro; latest articles; areas of expertise
- [ ] Articles index: card or list grouped by category, with dates and excerpts (already split on `<!--break-->`)
- [ ] Article page: clean reading layout, date and category, reading time, "related articles" from the same category, author box
- [ ] Haematology FAQ: native `<details>`/`<summary>` instead of the jQuery toggle plugin
- [ ] CV, publications, announcements, presentations: restyle the existing `_data/*.yml` listings; no content changes
- [ ] Contact: email, optional map or address, no forms needed
- [ ] Replace Font Awesome 4 with a handful of inline SVG icons

## Phase 4 — Clean-up and performance

- [ ] Remove unused Porto assets: `assets/css/skins` (4.7 MB), `theme-shop.css`, `assets/vendor/*` (9 MB incl. 4.5 MB Revolution Slider), demo images (`porto-preview`, `mockup-porto`, `parallax-*`, `home-concept-*` and so on)
- [ ] Drop jQuery entirely
- [ ] Replace low-resolution images (6–20 KB JPEGs stretched to 1,140 px) with properly sized images in WebP or AVIF, plus `loading="lazy"`
- [ ] Target: Lighthouse ≥ 95 for performance, accessibility and SEO on mobile
- [ ] Review the 50 MB of PDFs in `assets/publications` (keep, but check that all are linked)

## Phase 5 — Nice to have

- [ ] Client-side article search (a small JSON index generated by Jekyll + a vanilla-JS filter)
- [ ] The smoking-in-pregnancy post is published as `…/νεογνό/html.html` because its filename ends in `..md`; give it a proper URL and redirect the old one
- [ ] Cleaner article URLs (`/arthra/:slug/` without the category with spaces), with `jekyll-redirect-from` so old links and search rankings survive
- [ ] Privacy-friendly analytics (e.g. GoatCounter) if wanted
- [ ] Medical disclaimer in the footer ("the articles are for information and do not replace a medical consultation")
- [ ] Structured data (`Physician` schema) for local search

## Constraints

- Must deploy to GitHub Pages. GitHub Actions builds the site with Jekyll 4 on the Ruby pinned in `.ruby-version`, tests it and deploys pushes to `gh-pages`, the production branch (T-033)
- All existing URLs must keep working, or redirect
- Content (posts, `_data/*.yml`) is not rewritten, only presented differently
