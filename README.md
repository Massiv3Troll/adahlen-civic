# adahlen-civic

A responsive Hugo theme for municipalities and communities. Civic includes a configurable homepage, news and notice pages, a photo gallery, and system-aware light and dark modes. Navigation and content work without JavaScript; the optional appearance selector uses a small script and browser storage.

## Requirements

- Hugo 0.170.1 or later
- Git, when installing as a submodule

## Installation

In your Hugo site, add the theme as a submodule and set the theme in `hugo.toml`:

```sh
git submodule add https://github.com/Massiv3Troll/adahlen-civic.git themes/civic
git -C themes/civic checkout v2.0.0
git add .gitmodules themes/civic
```

```toml
theme = "civic"
```

Commit the site's submodule pointer to pin the release. Releases published before v2.0.0 may have different Hugo requirements. When cloning a site that uses the submodule, run `git clone --recurse-submodules <site-repository>` or `git submodule update --init --recursive`. Run `hugo server --buildDrafts` to preview and `hugo` to build. To upgrade later, fetch the theme tags, check out the desired tag inside `themes/civic`, test the site, and commit the updated submodule pointer in the site repository.

## Configuration

Replace the example values with verified local information; omit optional sections you don't use. The theme displays published content from `content/news/` on the homepage and at `/news/`.

```toml
baseURL = "https://example.org/"
locale = "en-us"
title = "Example City"
theme = "civic"

[params]
  description = "The official website of Example City."
  hero_eyebrow = "Example County, Minnesota"
  hero_title = "Example City"
  hero_description = "Welcome to Example City."
  hero_image = "img/community.jpg"
  address_lines = ["123 Main Street", "Example, MN 56000"]
  email = "city@example.org"
  favicon = "img/favicon.ico"
  news_eyebrow = "Community updates"

[params.colors]
  accent_light = "#963c46"
  accent_dark = "#f3b1b5"

[params.hero_link]
  label = "Contact the city"
  url = "/contact/"

[params.bill_pay]
  label = "Pay your bill"
  url = "https://payments.example.org/"

[[params.social]]
  name = "Facebook"
  url = "https://www.facebook.com/example"

[[params.social]]
  name = "Instagram"
  url = "https://www.instagram.com/example"

[[params.services]]
  title = "News & notices"
  description = "City updates and meeting notices"
  url = "/news/"

[[menu.main]]
  name = "News"
  url = "/news/"
  weight = 1
```

Add more `[[params.services]]`, `[[params.social]]`, and `[[menu.main]]` entries as needed. Social links are labeled using `name`, so any platform can be added. Check payment and social URLs with the municipality before publishing. The location is set with `hero_eyebrow` and `address_lines`; `title` sets the site name, and `hero_title` optionally overrides the homepage heading. Other optional settings include `services_eyebrow`, `services_title`, `news_title`, and `footer_label`.

Place the hero image and favicon under the site's `static/` directory. Omit `hero_image` for a solid background. Use six-digit hex colors for `accent_light` and `accent_dark`; invalid values are ignored. Check contrast against both light and dark backgrounds before publishing, especially for links and small text. Visitors can choose light, dark, or their system setting; without JavaScript, the system preference is used automatically.

The homepage preloads its configured hero image with high priority; other pages do not preload it. Use a properly compressed image with a file extension matching its format. The theme loads DM Sans and Libre Baskerville from Bunny Fonts; browsers contact Bunny's servers for the font stylesheet and font files. Fallback fonts are used when the service is unavailable.

## News and PDFs

From the Hugo site's root directory, create a draft page bundle using a unique, lowercase, hyphenated folder name:

```sh
hugo new content news/2027/march-council-meeting/index.md
```

The theme's `archetypes/news.md` derives the title from the bundle folder and sets `draft = true`. It also supports standalone files such as `news/2027/water-update.md`. A site's own `archetypes/news.md` takes precedence over the theme's archetype.

Edit `content/news/2027/march-council-meeting/index.md`. Change the title and publication date as needed, and write the update below the front matter. The date is displayed and used for sorting; put any event date, time, and location in the body. For notices, change `categories = ["news"]` to `categories = ["notice"]` if appropriate. With Hugo's default date configuration, future-dated posts are omitted from normal builds.

Keep a post-specific PDF in the same folder as `index.md` and link to it in Markdown:

```markdown
[Meeting notice (PDF)](notice.pdf)
```

Hugo publishes the bundled PDF alongside the page. Put shared documents in `static/pdf/` instead; links to those documents must account for the site's base path. Include important information in accessible HTML and review PDFs for accessibility.

Preview drafts and scheduled posts locally:

```sh
hugo server --buildDrafts --buildFuture
```

Check the post, its links, the News page, and the homepage. Stop the server with `Ctrl+C`, set `draft = false` when ready, and run `hugo` to build the production site. The homepage shows the four newest published updates; `/news/` lists all published updates. The build must be deployed to the site's hosting provider. Scheduled posts need a rebuild and deployment after their publication time; Hugo does not publish them automatically.

Use `hugo list drafts` to find drafts and `hugo list all` to inspect publication dates. Edit published posts in place and preserve their URLs; if removing a post, account for existing links, recordkeeping, and obsolete generated files on the host. For a clean release, build into a new empty destination because Hugo does not remove obsolete files from an existing output directory.

## Photo galleries

Add images to `static/img/` and add a `gallery` array to any page's TOML front matter. Each image needs a meaningful `alt`; captions are optional. Add more entries as images become available.

```toml
[[gallery]]
image = "img/city-hall.jpg"
alt = "Example City Hall viewed from Main Street"
caption = "City Hall"
```

## Accessibility

Use semantic headings, descriptive links and meaningful image alternatives in content. The theme includes landmarks, a skip link, responsive layouts, and system-aware colors. Browser reader views can offer simplified reading on supported pages, but browser availability and content extraction vary; there is no portable website API to activate them. Reader views and screen readers serve different needs, and neither replaces accessible primary pages, PDFs, or third-party services. No theme alone guarantees compliance; test with keyboard, zoom, screen readers and automated tools, including both color modes and custom colors.

For U.S. state and local governments, review the [DOJ's Title II web rule](https://www.ada.gov/resources/2024-03-08-web-rule/) and [first steps guidance](https://www.ada.gov/resources/web-rule-first-steps/), including its specific deadlines and limited exceptions. Content authors should publish accessible HTML and assess PDFs and vendor-provided services as well.

See the [Accessibility statement](ACCESSIBILITY.md) for supported environments, known limitations, and how to report a barrier.

## Contributing

Issues and pull requests are welcome. Describe the problem or feature, make a focused change on a branch, and include screenshots for visual changes. Before submitting, build a site with `hugo`, check desktop and mobile layouts in light and dark modes, and verify keyboard navigation and readable contrast. Do not include private data, unlicensed images, or real payment links in examples.

Run the smoke test from the theme repository with `sh tests/smoke.sh`. It checks draft generation, bundled attachments, production draft exclusion, pagination, and subdirectory URLs, and fails on Hugo build warnings. Set `HUGO_BIN` to a Hugo executable to test another version. Automated checks do not replace manual accessibility testing.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the complete workflow, the [Code of Conduct](CODE_OF_CONDUCT.md) for community expectations, and the [Security Policy](SECURITY.md) for reporting vulnerabilities.

## License

MIT. See [LICENSE](LICENSE). Company logos, site content, and photographs belong to their respective owners and are not included in this theme.