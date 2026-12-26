# haematologist.gr refresh

Goals, approach options and constraints live in [PLAN.md](../PLAN.md). Every card must respect the constraints listed there.

## Backlog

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

## Ready [ready]

## In Progress [doing] (WIP 1)

## Review [review]

## Done [done] [width 3]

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

### T-013 Define the colour palette
Tags: #design #accessibility #phase-3

Clear red (`#b91c1c`, chosen on 2026-12-26) as the accent on a calm neutral palette. Depends on T-007 and T-010.

Acceptance criteria:
- [x] Palette applied across the stylesheet
- [x] Text and controls meet WCAG AA contrast

Notes:
All colours are named in `_sass/_colours.scss`. Adds the `.button` and `.meta` styles for later pages.

### T-005 Confirm the current job title
Tags: #decision #content

Is "Επιμελήτρια, Ωνάσειο Καρδιοχειρουργικό Κέντρο" still current?

Acceptance criteria:
- [x] Title confirmed, or the correct one supplied

Notes:
Confirmed on 2026-12-26: Επιμελήτρια Α', Ωνάσειο Νοσοκομείο (since 2023). T-036 applies it.

### T-017 Redesign the article page
Tags: #page #phase-3

One centred column, without the old sidebar (chosen on 2026-12-26). Depends on T-010 and T-012.

Acceptance criteria:
- [x] Clean reading layout with date, category and reading time
- [x] Up to three related articles from the same category, never a copy of the same article
- [x] Author box with the current job title

Notes:
All 120 articles moved; their text and markup match the previous build. `greek-date.html` can be reused in T-016. The job title comes from `author.job_title` in `_config.yml`. The author photo is still the old CV photo (see T-007).

### T-016 Redesign the articles index
Tags: #page #phase-3

Covers `/articles` and the seven category pages. `/articles` is a starting page (chosen on 2026-12-26): each category with its three newest articles and a link to the full list. Depends on T-010.

Acceptance criteria:
- [x] Starting page grouped by category, in menu order
- [x] Each category page lists all its articles, newest first
- [x] Each entry shows its date and an excerpt of the first 30 words, without stock photos

Notes:
`articles.markdown` became `articles.html` (same address); lists come from `_includes/article-list.html`. Also fixed: the menu (T-011) never marked category pages as current, because Jekyll encodes their addresses. Duplicate articles still appear twice until T-009.

### T-019 Restyle the CV and data listings
Tags: #page #phase-3

CV, publications, announcements and presentations, using the existing `_data/*.yml`. Depends on T-010.

Acceptance criteria:
- [x] All four pages use the new design
- [x] Lists are grouped by year, newest first, with undated entries last (chosen on 2026-12-26)
- [x] Every entry keeps its details and PDF; `_data/*.yml` is unchanged
- [x] CV gives the posts held since 2016, in wording approved by the owner (the CV part of T-036)

Notes:
The four pages became `.html` files (same addresses). Lists come from `_includes/reference-section.html`; the year is read from the year or issue field. Nine Greek announcements have no year and sit under "Χωρίς έτος" until the owner supplies them in `_data/greek_announcements.yml`.

### T-018 Convert the haematology FAQ to native disclosure
Tags: #page #phase-3

Depends on T-010.

Acceptance criteria:
- [x] Questions use `<details>`/`<summary>`
- [x] jQuery toggle plugin no longer used
- [x] Text unchanged, apart from six spelling corrections approved by the owner

Notes:
The page became `haematology.html` (same address), styled in `_sass/_topics.scss`. The tests compare it with `test/fixtures/haematology_topics.yml`, so update both when the text changes. The introduction still ends in "..." and could use a full sentence.

### T-020 Redesign the contact page
Tags: #page #phase-3

No forms, address or map (decided on 2026-12-26). Depends on T-010.

Acceptance criteria:
- [x] Email shown in the new design
- [x] Map or address included, or agreed to go without

Notes:
The page became `contact.html` (same address). The address comes from `email` in `_config.yml`. No note about emergencies, by the owner's decision.

### T-015 Redesign the homepage
Tags: #page #phase-3

Replace the Revolution Slider. Depends on T-005, T-007, T-008 and T-010.

Acceptance criteria:
- [x] Static hero with photo, name, title and two calls to action (CV and articles)
- [x] Short intro, latest articles and areas of expertise
- [x] Revolution Slider no longer used
- [x] Counters handled as decided in T-008
- [x] The general text about haematology moves to `/haematology`
- [x] Current job title used (the rest of T-036)

Notes:
The page became `index.html` (same address), styled in `_sass/_home.scss`, with the numbers in `_includes/numbers.html`. No page loads Porto any more; its files are still in the repository. The new photo is also on the CV and in the author box: confirm the hospital's permission before release. The tests compare the texts with `test/fixtures/home_texts.yml`.

### T-007 Decide on branding, logo and photo
Tags: #decision #phase-3

Keep the red branding and current logo, or start afresh? Is there a recent professional photo to use?

Acceptance criteria:
- [x] Branding and logo direction chosen
- [x] Photo supplied, or agreed to go without

Notes:
Decided on 2026-12-26: keep the red, slightly deeper, and the current logo for now (new logo: T-035). Photo, decided the same day: the portrait on https://www.onasseio.gr/el/iatroi/theoni-kanellopoulou (364 × 400 px). The owner confirmed the hospital's permission on 2026-12-26; a larger original would be welcome.

### T-008 Decide on the homepage counters
Tags: #decision #content

Are 28 / 47 / 17 / 120 still accurate? They could be computed from the data files instead.

Acceptance criteria:
- [x] Decision made: keep, correct, compute or remove

Notes:
Decided on 2026-12-26: keep them as plain numbers linking to their pages. They were already computed from the data files.

### T-036 Update the job title across the site
Tags: #content

The site gives an old grade and hospital name. The current title is Επιμελήτρια Α', Ωνάσειο Νοσοκομείο, since 2023 (T-005). It goes live with the redesign, not before. Only `index.markdown` is left: the article author box (T-017) and CV (T-019) already have it, from `author.job_title` in `_config.yml`.

Acceptance criteria:
- [x] Current title used on the homepage
- [x] Current title used on the CV
- [x] CV keeps the earlier post (Επιμελήτρια Β', 2016 to 2022) as history

Notes:
The homepage was the last place, done with T-015.

### T-038 Show the recent articles once on the homepage
Tags: #layout #phase-3

The homepage lists the latest articles, and the footer repeats them just below. Depends on T-015.

Acceptance criteria:
- [x] The homepage footer has no list of recent articles
- [x] Every other page keeps the four newest articles in its footer

Notes:
One condition in `_includes/site-footer.html`, on the homepage address.

### T-022 Remove unused Porto assets
Tags: #cleanup #phase-4

`assets/css/skins` (4.7 MB), `theme-shop.css`, `assets/vendor/*` (9 MB) and the demo images (`porto-preview`, `mockup-porto`, `parallax-*`, `home-concept-*` and so on). Depends on the Phase 3 cards.

Acceptance criteria:
- [x] Listed assets deleted
- [x] Nothing on the site references them

Notes:
Deleted 377 unused files (16.7 MB), including the old CV photo and five stock pictures; all remain in Git history. `test/cleanup_test.rb` now fails if an unused design file, layout or include is left behind. Two duplicate PDFs with "(1)" in their names are kept for T-026.

### T-023 Drop jQuery
Tags: #cleanup #performance #phase-4

Depends on T-011, T-015 and T-018.

Acceptance criteria:
- [x] No page loads jQuery or a jQuery plugin

Notes:
Done by T-015 (last page using it) and T-022 (files deleted).

### T-006 Confirm which social links are in use
Tags: #decision #content

Facebook, Twitter/X and LinkedIn are the candidates. The addresses from the old header:

- https://www.facebook.com/thrombophilia.pregnancy/
- https://twitter.com/drkanellopoulou
- https://gr.linkedin.com/in/theoni-kanellopoulou-09695875

Acceptance criteria:
- [x] Each link marked keep or remove

Notes:
Decided on 2026-12-26: remove all three. The new design already shows none.

### T-021 Replace Font Awesome with inline SVG icons
Tags: #assets #phase-3

Depends on T-006 and T-010.

Acceptance criteria:
- [x] A handful of inline SVG icons cover every icon in use
- [x] Font Awesome 4 no longer loaded

Notes:
Nothing to build: the new design uses no icon font, and T-006 leaves no social icons. Font Awesome was deleted in T-022.

### T-009 Resolve duplicate articles
Tags: #content #seo #phase-2

Nine articles were published twice so that they appear in two categories. Decided on 2026-12-26: keep the first publication, with its date and address, and list it in both categories.

Acceptance criteria:
- [x] Copy to keep chosen for each of the nine titles
- [x] Other copies deleted, with `redirect_from` for their URLs
- [x] No article title is used twice
- [x] Merged articles listed in both categories

Notes:
There were nine pairs, not 14; none was a rewrite. 111 articles remain. A `permalink` pins each kept address, because a second category would otherwise change it. The related articles no longer need to filter repeated titles.

### T-037 Correct missing spaces after punctuation in articles
Tags: #content

About 70 places in 35 articles have no space after a full stop, comma or bracket, such as "τροφές.Φυσιολογικές". This is a deliberate exception to the PLAN.md rule that posts are not rewritten: only spaces are added. "ό,τι" is correct and must stay as it is. Best done after T-009, so copies due for deletion are not corrected too.

Acceptance criteria:
- [x] Every article has a space after sentence punctuation and commas
- [x] "ό,τι", abbreviations, numbers and links are unchanged
- [x] No other text changes, apart from the small corrections in the notes, approved on 2026-12-26

Notes:
74 spaces added in 33 articles, five of them in titles (addresses unchanged). Also corrected: "0.2.-0.4 IU/ml" to "0.2-0.4 IU/ml" and "ό.τι" to "ό,τι", twice each, and 32 words with letters from the wrong alphabet. `test/spacing_test.rb` checks new articles for the same mistakes.

### T-034 Let the tests run while the local server is up
Tags: #infrastructure #testing

`bin/test` and `bin/serve` both write to `_site`, so the test build fails if the server is running.

Acceptance criteria:
- [x] `bin/test` builds into its own output folder
- [x] `bin/test` passes while `bin/serve` is running
- [x] The deploy workflow still publishes the exact build that was tested

Notes:
`bin/test` builds into `_test_site`; `bin/serve` keeps `_site`. The second criterion was checked by hand, with a preview running during the tests. `bin/serve` creates `_test_site` first, because Jekyll only ignores folders that exist when it starts. The deploy workflow now uploads `_test_site`: check the first deployment after this change.

### T-025 Reach the Lighthouse target
Tags: #performance #accessibility #seo #phase-4

Depends on T-022, T-023 and T-024.

Acceptance criteria:
- [x] Performance, accessibility and SEO each score at least 95 on mobile

Notes:
Measured on 2026-12-26 with Lighthouse 13.9.1 (mobile) on a local build served with gzip, as on GitHub Pages: 100 for performance, accessibility, best practices and SEO on the homepage, an article, a category page and the publications page. Nothing had to change, T-024 included.

### T-024 Replace low-resolution images
Tags: #assets #performance #phase-4

6–20 KB JPEGs are currently stretched to 1,140 px.

Acceptance criteria:
- [ ] Images properly sized, in WebP or AVIF
- [ ] Images use `loading="lazy"`

Notes:
Closed on 2026-12-26 without work, by the owner's decision: the stretched images went with the old template, and T-025 scored 100 as it is. The criteria stay unticked because the two remaining images were not converted.

### T-031 Add a medical disclaimer to the footer
Tags: #content #phase-5

Wording approved on 2026-12-26: "Τα άρθρα έχουν ενημερωτικό χαρακτήρα και δεν υποκαθιστούν την ιατρική συμβουλή."

Acceptance criteria:
- [x] Greek wording approved
- [x] Disclaimer appears in the footer of every page

Notes:
One line in `_includes/site-footer.html`, above the copyright. The wording is also in `test/disclaimer_test.rb`, so change both together.

### T-027 Add client-side article search
Tags: #feature #optional #phase-5

A search box on `/articles`, over titles, categories and the full text. Plan agreed on 2026-12-26.

Acceptance criteria:
- [x] Small JSON index generated by Jekyll
- [x] Vanilla-JS filter finds articles from it
- [x] Accents and capitals make no difference
- [x] The page works as before without JavaScript

Notes:
`search.json` holds the text of every article (85 KB compressed) and is downloaded only when someone types. `assets/js/search.js` filters it; titles with all the words come first. Full text was chosen over opening words because it finds far more (11 articles instead of 1 for "κύηση ηπαρίνη"). The download grows with each article: a test fails above 120 KB.

### T-026 Review the publication PDFs
Tags: #assets #phase-4

50 MB of PDFs in `assets/publications`. Keep them, but check that all are linked.

Acceptance criteria:
- [x] Every PDF is linked, or listed for a decision

Notes:
Checked on 2026-12-26: 48 of the 50 PDFs are linked and no link is broken. Kept, by the owner's decision: `Curr_Opin_Rheumatol (1).pdf` and `announcements/eposter_-_ID72 (1).pdf` are exact, unlinked copies. Each linked PDF was compared with its entry: one is wrong. "Presence of spur cells..." opens `Curr_Opin_Rheumatol.pdf`, which belongs to "Myelodysplasia and autoimmunity" (T-039).

### T-039 Correct three entries in the publications list
Tags: #content

Found while reviewing the PDFs (T-026).

Acceptance criteria:
- [x] "Presence of spur cells..." no longer opens another paper's PDF
- [x] "Bevacizumab..." gives pages 1315-23
- [x] "Myelodysplasia and autoimmunity" is dated 2012

Notes:
Three values in `_data/international_publications.yml`. The right PDF for "Presence of spur cells..." can be added if the owner finds it.

### T-028 Give the smoking-in-pregnancy post a proper URL
Tags: #seo #phase-5

Published as `…/νεογνό/html.html` because its filename ends in `..md`.

Acceptance criteria:
- [x] Post has a proper URL
- [x] Old URL redirects to it
- [x] Five spelling mistakes in the article corrected

Notes:
The file name ended in `..md`; it now ends in `.md`, and `redirect_from` covers the old address. The new address is in `test/fixtures/baseline_paths.txt`, so it has to keep working too.

### T-032 Add structured data for local search
Tags: #seo #phase-5

Depends on T-005. `Person` rather than `Physician`, decided on 2026-12-26: `Physician` describes a practice with an address, and the site gives none.

Acceptance criteria:
- [x] Valid `Person` schema published on the homepage
- [x] It says only what the site already shows

Notes:
`_includes/person.html`, on the homepage only. The post and hospital come from `author.job_title` in `_config.yml`, split at the comma, so keep the form "post, hospital". After the release, check the page with https://validator.schema.org.

### T-035 Design a new logo
Tags: #design #optional

The current logo is a small JPEG that looks soft on modern screens, and no larger original exists. It stays until this card is done. Chosen on 2026-12-26: a single red blood cell, without the name beside it. Depends on T-013.

Acceptance criteria:
- [x] New logo approved by the owner
- [x] Logo is an SVG, sharp at any size and legible on phones
- [x] Favicon matches the new logo

Notes:
`assets/img/logo.svg` is the logo and the browser-tab icon; `favicon.ico` (16, 32 and 48 px) is made from it for older browsers, so remake it if the drawing changes. The reds repeat `--accent` and `--accent-strong`, and a test keeps them in step.

### T-014 Add dark mode
Tags: #design #optional #phase-3

Depends on T-013. Chosen on 2026-12-26: a warm dark palette that follows the device, without a switch on the page.

Acceptance criteria:
- [x] Dark palette follows `prefers-color-scheme`
- [x] Dark palette meets WCAG AA contrast

Notes:
Only `_sass/_colours.scss` changed. The accent becomes a lighter coral in the dark, because the red is too dark to read there. The contrast code of `colour_test.rb` moved to `test/contrast_helper.rb`, shared by both tests.
