# haematologist.gr refresh

Goals, approach options and constraints live in [PLAN.md](../PLAN.md). Every card must respect the constraints listed there.

## Backlog [width 2]

### T-005 Confirm the current job title
Tags: #decision #content

Is "Επιμελήτρια, Ωνάσειο Καρδιοχειρουργικό Κέντρο" still current?

Acceptance criteria:
- [ ] Title confirmed, or the correct one supplied

### T-006 Confirm which social links are in use
Tags: #decision #content

Facebook, Twitter/X and LinkedIn are the candidates.

Acceptance criteria:
- [ ] Each link marked keep or remove

### T-007 Decide on branding, logo and photo
Tags: #decision #phase-3

Keep the red branding and current logo, or start afresh? Is there a recent professional photo to use?

Acceptance criteria:
- [x] Branding and logo direction chosen
- [ ] Photo supplied, or agreed to go without

Notes:
Decided on 2026-12-26: keep the red, slightly deeper, and the current logo for now (new logo: T-035). The photo is still open; only T-015 needs it.

### T-008 Decide on the homepage counters
Tags: #decision #content

Are 28 / 47 / 17 / 120 still accurate? They could be computed from the data files instead.

Acceptance criteria:
- [ ] Decision made: keep, correct, compute or remove

### T-009 Resolve duplicate articles
Tags: #content #seo #phase-2

14 titles are used twice in `_posts` (some identical, some a later rewrite). The owner decides which copy to keep.

Acceptance criteria:
- [ ] Copy to keep chosen for each of the 14 titles
- [ ] Other copies deleted, with `redirect_from` for their URLs
- [ ] No article title is used twice

### T-013 Define the colour palette
Tags: #design #accessibility #phase-3

Refined red accent on a calm neutral palette. Depends on T-007 and T-010.

Acceptance criteria:
- [ ] Palette applied across the stylesheet
- [ ] Text and controls meet WCAG AA contrast

### T-014 Add dark mode
Tags: #design #optional #phase-3

Depends on T-013.

Acceptance criteria:
- [ ] Dark palette follows `prefers-color-scheme`
- [ ] Dark palette meets WCAG AA contrast

### T-015 Redesign the homepage
Tags: #page #phase-3

Replace the Revolution Slider. Depends on T-005, T-007, T-008 and T-010.

Acceptance criteria:
- [ ] Static hero with photo, name, title and two calls to action (CV and articles)
- [ ] Short intro, latest articles and areas of expertise
- [ ] Revolution Slider no longer used
- [ ] Counters handled as decided in T-008

### T-016 Redesign the articles index
Tags: #page #phase-3

Excerpts are already split on `<!--break-->`. Depends on T-010.

Acceptance criteria:
- [ ] Cards or list grouped by category
- [ ] Each entry shows its date and excerpt

### T-017 Redesign the article page
Tags: #page #phase-3

Depends on T-010 and T-012.

Acceptance criteria:
- [ ] Clean reading layout with date, category and reading time
- [ ] Related articles from the same category
- [ ] Author box

### T-018 Convert the haematology FAQ to native disclosure
Tags: #page #phase-3

Depends on T-010.

Acceptance criteria:
- [ ] Questions use `<details>`/`<summary>`
- [ ] jQuery toggle plugin no longer used

### T-019 Restyle the CV and data listings
Tags: #page #phase-3

CV, publications, announcements and presentations, using the existing `_data/*.yml`. Depends on T-010.

Acceptance criteria:
- [ ] All four pages use the new design
- [ ] No content changes

### T-020 Redesign the contact page
Tags: #page #phase-3

No forms needed. Depends on T-010.

Acceptance criteria:
- [ ] Email shown in the new design
- [ ] Map or address included, or agreed to go without

### T-021 Replace Font Awesome with inline SVG icons
Tags: #assets #phase-3

Depends on T-006 and T-010.

Acceptance criteria:
- [ ] A handful of inline SVG icons cover every icon in use
- [ ] Font Awesome 4 no longer loaded

### T-022 Remove unused Porto assets
Tags: #cleanup #phase-4

`assets/css/skins` (4.7 MB), `theme-shop.css`, `assets/vendor/*` (9 MB) and the demo images (`porto-preview`, `mockup-porto`, `parallax-*`, `home-concept-*` and so on). Depends on the Phase 3 cards.

Acceptance criteria:
- [ ] Listed assets deleted
- [ ] Nothing on the site references them

### T-023 Drop jQuery
Tags: #cleanup #performance #phase-4

Depends on T-011, T-015 and T-018.

Acceptance criteria:
- [ ] No page loads jQuery or a jQuery plugin

### T-024 Replace low-resolution images
Tags: #assets #performance #phase-4

6–20 KB JPEGs are currently stretched to 1,140 px.

Acceptance criteria:
- [ ] Images properly sized, in WebP or AVIF
- [ ] Images use `loading="lazy"`

### T-025 Reach the Lighthouse target
Tags: #performance #accessibility #seo #phase-4

Depends on T-022, T-023 and T-024.

Acceptance criteria:
- [ ] Performance, accessibility and SEO each score at least 95 on mobile

### T-026 Review the publication PDFs
Tags: #assets #phase-4

50 MB of PDFs in `assets/publications`. Keep them, but check that all are linked.

Acceptance criteria:
- [ ] Every PDF is linked, or listed for a decision

### T-027 Add client-side article search
Tags: #feature #optional #phase-5

Acceptance criteria:
- [ ] Small JSON index generated by Jekyll
- [ ] Vanilla-JS filter finds articles from it

### T-028 Give the smoking-in-pregnancy post a proper URL
Tags: #seo #phase-5

Published as `…/νεογνό/html.html` because its filename ends in `..md`.

Acceptance criteria:
- [ ] Post has a proper URL
- [ ] Old URL redirects to it

### T-029 Introduce cleaner article URLs
Tags: #seo #optional #phase-5

`/arthra/:slug/`, without the category with spaces.

Acceptance criteria:
- [ ] Articles are published under the new pattern
- [ ] Every old URL redirects via `jekyll-redirect-from`

### T-030 Add privacy-friendly analytics
Tags: #feature #optional #phase-5

E.g. GoatCounter, if wanted.

Acceptance criteria:
- [ ] Owner confirms analytics are wanted and picks a service
- [ ] Chosen service records page views

### T-031 Add a medical disclaimer to the footer
Tags: #content #phase-5

"The articles are for information and do not replace a medical consultation", in Greek.

Acceptance criteria:
- [ ] Greek wording approved
- [ ] Disclaimer appears in the footer of every page

### T-032 Add structured data for local search
Tags: #seo #phase-5

Depends on T-005.

Acceptance criteria:
- [ ] Valid `Physician` schema published

### T-034 Let the tests run while the local server is up
Tags: #infrastructure #testing

`bin/test` and `bin/serve` both write to `_site`, so the test build fails if the server is running.

Acceptance criteria:
- [ ] `bin/test` builds into its own output folder
- [ ] `bin/test` passes while `bin/serve` is running
- [ ] The deploy workflow still publishes the exact build that was tested

### T-035 Design a new logo
Tags: #design #optional

The current logo is a small JPEG that looks soft on modern screens, and no larger original exists. It stays until this card is done. Depends on T-013.

Acceptance criteria:
- [ ] New logo approved by the owner
- [ ] Logo is an SVG, sharp at any size and legible on phones
- [ ] Favicon matches the new logo

## Ready [ready]

## In Progress [doing] (WIP 1)

## Review [review]

## Done [done]

### T-001 Build the safety net
Tags: #testing #phase-0

Acceptance criteria:
- [x] `bin/test`: clean `jekyll build`, then `test/site_test.rb` (Minitest and `html-proofer` on internal links and images)
- [x] Snapshot of every published path (`test/fixtures/baseline_paths.txt`, 192 entries) asserted to still exist
- [x] GitHub Action (`.github/workflows/test.yml`) runs `bin/test` on push and pull request

Notes:
Commit c0ac115. The snapshot never shrinks: a removed page gets a `redirect_from`.

### T-002 Fix what is broken
Tags: #bug #accessibility #phase-1

Acceptance criteria:
- [x] Contact email unified across footer and contact page
- [x] Header links and comments fixed; "Βιογραφικό" and "Επικοινωνία" point at `/cv` and `/contact`
- [x] Logo link works from sub-pages, in header and footer
- [x] AddThis removed; no share buttons
- [x] Stray `%}` removed from November and December dates
- [x] `<a/>` typos fixed in footer and sidebar
- [x] Second homepage slide's video reference removed
- [x] Demo `about.markdown` deleted and `/about/` redirected to `/cv`
- [x] Vendor README and licence files no longer published as pages
- [x] "σελία" typo fixed on the 404 page
- [x] `alt` text added to every image
- [x] Twitter link uses `https://`
- [x] Viewport no longer blocks zoom

Notes:
Commit f0a1026. Settles the open question on the contact email: `theokanel@gmail.com`.

### T-003 Add metadata and SEO
Tags: #seo #phase-2

Acceptance criteria:
- [x] Real `title`, `description`, `url`, `lang` and author in `_config.yml`; placeholders dropped
- [x] Hard-coded `<title>` and Porto meta tags replaced with `{% seo %}`
- [x] `<html lang="el">`
- [x] `{% feed_meta %}` makes the RSS feed discoverable
- [x] Google verification meta moved into config
- [x] Sitemap and Open Graph URLs are absolute; `bin/test` builds with `JEKYLL_ENV=production`

Notes:
Commit 6ed2f1e. The remaining Phase 2 item, duplicate articles, is T-009.

### T-033 Update Ruby and Jekyll, still deploying to GitHub Pages
Tags: #infrastructure #deployment

GitHub Pages' built-in build is fixed at Jekyll 3.10 and Ruby 3.3, and the `github-pages` gem pins Jekyll 3.10 even in its latest release (233). Moving to Jekyll 4 and a newer Ruby means building the site in GitHub Actions and publishing the result to Pages. This replaces the PLAN.md constraint on the `github-pages` gem. Best done before T-010, so the new Sass is written for the newer compiler.

Acceptance criteria:
- [x] PLAN.md constraint updated to allow a GitHub Actions build
- [x] `github-pages` gem replaced with current stable Jekyll 4, with every plugin and theme the site relies on declared explicitly
- [x] One supported Ruby version used by `bin/ruby-env.sh`, CI and the deploy workflow
- [x] `bin/ruby-env.sh` checks the actual Ruby version, not just that the Homebrew path exists
- [x] `bin/serve` works and `bin/test` passes, including the baseline of published paths
- [x] Workflow deploys to GitHub Pages from `gh-pages` (the production branch) only, after `bin/test` passes
- [x] Repository's Pages source switched to GitHub Actions (owner, in repository settings)
- [x] https://haematologist.gr serves the new build over HTTPS

Notes:
Jekyll 4.4.1 on Ruby 3.4, pinned in `.ruby-version`. `test.yml` became `pages.yml`: it tests every push and deploys the tested build from `gh-pages`. Jekyll 4 would have changed the URL of the smoking-in-pregnancy post, so its old URL is pinned with `permalink` until T-028. Minima 2 stays, with its Sass deprecation warnings silenced; T-010 should remove it. Live since 2026-12-26: all 192 baseline URLs return 200 over HTTPS.

### T-010 Create the default layout and stylesheet
Tags: #layout #phase-3

Foundation for the other Phase 3 cards. Added beside Porto: each page moves over in its own card (T-015 to T-020). Depends on T-004.

Acceptance criteria:
- [x] One `default` layout with semantic `header`, `nav`, `main` and `footer`
- [x] A single stylesheet built with Jekyll's Sass
- [x] Pages not yet moved to the new layout look and work as before
- [x] Minima theme and the silenced Sass warnings in `_config.yml` removed

Notes:
`_layouts/default.html` with `site-header.html`, `site-footer.html` and `assets/css/site.scss` (partials in `_sass/`). The 404 page moved first, as no other card covered it; every other page is byte-identical to the previous build. Porto's Sass sources are no longer published. Social links are left out of the new footer until T-006 and T-021.

### T-004 Decide the redesign approach
Tags: #decision #phase-3

Choose A (restyle Porto), B (rewrite layouts with lightweight CSS) or C (maintained theme). PLAN.md recommends B, and the Phase 3 and 4 cards assume it.

Acceptance criteria:
- [x] Approach chosen and recorded in PLAN.md
- [x] Phase 3 and 4 cards revised if the choice is not B

Notes:
B chosen on 2026-12-26 and recorded in PLAN.md. The Phase 3 and 4 cards already assume B, so none needed revising.

### T-011 Build the responsive navigation
Tags: #layout #mobile #phase-3

Mobile-first. Depends on T-010.

Acceptance criteria:
- [x] Menu toggle is tiny vanilla JS; without JavaScript the full menu stays visible
- [x] No horizontal overflow at 360 px
- [x] Submenus open on click or tap, and close with Escape or a click elsewhere
- [x] Current page is marked in the menu

Notes:
`assets/js/site.js` and `_sass/_navigation.scss`. Tests drive headless Chrome through the `ferrum` gem. `bin/test` and `bin/serve` cannot run at the same time, as both write to `_site`.

### T-012 Set up typography
Tags: #design #phase-3

Noto Sans, chosen over Inter on 2026-12-26: its ν is easy to tell from a Latin v, and it is the smaller download. Depends on T-010.

Acceptance criteria:
- [x] Font is self-hosted and covers Greek fully
- [x] Article text is about 70 characters wide

Notes:
`_sass/_typography.scss` and `assets/fonts/` (56 KB, regular to bold, with licence). Running text uses the `.prose` class, about 67 characters per line; the article page picks it up in T-017.
