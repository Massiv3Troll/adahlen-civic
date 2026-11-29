# adahlen-civic

A responsive Hugo theme for municipalities and communities. Civic includes a configurable homepage, news and notice pages, a photo gallery, and system-aware light and dark modes. Navigation and content work without JavaScript; the optional appearance selector uses a small script and browser storage.

## Requirements

- Hugo 0.120 or later
- Git, when installing as a submodule

## Installation

In your Hugo site, add the theme as a submodule and set the theme in `hugo.toml`:

```sh
git submodule add https://github.com/Massiv3Troll/adahlen-civic.git themes/civic
```

```toml
theme = "civic"
```

When cloning a site that uses the submodule, run `git clone --recurse-submodules <site-repository>` or `git submodule update --init --recursive`. Run `hugo server --buildDrafts` to preview and `hugo` to build.

## Configuration

Replace the example values with verified local information; omit optional sections you don't use. The theme displays published content from `content/news/` on the homepage and at `/news/`.

```toml
baseURL = "https://example.org/"
languageCode = "en-us"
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

## News and PDFs

Create an update with `hugo new content/news/2026/example.md`, edit the draft, and preview with `hugo server --buildDrafts`. Set `draft = false` when ready to publish. Put PDFs in `static/pdf/` and use normal Markdown, for example `[Meeting notice (PDF)](/pdf/notice.pdf)`. Include important information in the page itself. For sites hosted under a subdirectory, use links that include that base path.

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

## Contributing

Issues and pull requests are welcome. Describe the problem or feature, make a focused change on a branch, and include screenshots for visual changes. Before submitting, build a site with `hugo`, check desktop and mobile layouts in light and dark modes, and verify keyboard navigation and readable contrast. Do not include private data, unlicensed images, or real payment links in examples.

## License

MIT. See [LICENSE](LICENSE). Company logos, site content, and photographs belong to their respective owners and are not included in this theme.