# adahlen-civic

A responsive Hugo theme for municipalities and communities. Civic includes a configurable homepage, news and notice pages, optional meeting schedules and records, a photo gallery, and system-aware light and dark modes. Navigation and content work without JavaScript; the optional appearance selector uses a small script and browser storage.

## Requirements

- Hugo 0.170.1 or later
- Git, when installing as a submodule

## Installation

In your Hugo site, add the theme as a submodule and set the theme in `hugo.toml`:

```sh
git submodule add https://github.com/Massiv3Troll/adahlen-civic.git themes/civic
git -C themes/civic checkout v3.2.0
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
timeZone = "America/Chicago"

[params]
  palette = "federal"
  description = "The official website of Example City."
  hero_eyebrow = "Example County, Minnesota"
  hero_title = "Example City"
  hero_description = "Welcome to Example City."
  hero_image = "img/community.jpg"
  address_lines = ["123 Main Street", "Example, MN 56000"]
  email = "city@example.org"
  favicon = "img/favicon.ico"
  news_eyebrow = "Community updates"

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

Set Hugo's site-wide `timeZone` to an [IANA time zone](https://en.wikipedia.org/wiki/List_of_tz_database_time_zones), such as `America/Chicago` for Minnesota. Hugo uses it to interpret offset-free dates, including publication dates, and the theme uses it to display news and meeting dates and the footer year. Without this setting Hugo defaults to UTC. The build host must have time zone data installed. Check the effect on existing dates when changing the time zone, especially around midnight; the theme does not convert arbitrary dates written in page text or change times to a visitor's time zone.

Place the hero image and favicon under the site's `static/` directory. Omit `hero_image` for a solid background.

## Color palettes

Choose a site-wide palette with `[params] palette` in `hugo.toml`:

- `classic` is the original Civic palette and remains the default when the setting is omitted or unrecognized.
- `federal` uses a blue and neutral palette inspired by the [U.S. Web Design System](https://designsystem.digital.gov/design-tokens/color/overview/). The example site uses this option.
- `minimal` uses charcoal, blue links, green buttons, and yellow focus inspired by GOV.UK's high-contrast approach.
- `teal` uses deep teal, cyan-inspired links, and orange accents.
- `forest` pairs pine green with leaf green and terracotta accents.
- `transit` pairs transit blue with steel teal and signal orange.
- `heritage` uses burgundy, slate blue, and antique gold.
- `nord` pairs polar slate with Nordic blue and frost cyan.
- `coastal` uses deep ocean, harbor blue, and coral.
- `desert` pairs indigo with canyon rust and ochre.
- `health` uses plum, medical teal, and warm amber.
- `tangerine` uses bright orange on warm cream with deep brown links.
- `ember` uses burnt orange on warm cream with dark brown links.

Each palette supports light, dark, and system appearance. Visitors can choose an appearance with the existing selector; without JavaScript, the system preference is used automatically. Some link shades are darker or lighter than the source palette to maintain contrast. Accent rules are decorative, not status indicators; colors must not be used alone to communicate status. These are Civic palettes inspired by public design guidance, not the complete USWDS or GOV.UK design systems, and selecting one does not by itself establish accessibility or legal compliance.

Existing custom accent settings still override the selected palette. They are optional:

```toml
[params.colors]
  accent_light = "#963c46"
  accent_dark = "#f3b1b5"
```

Use six-digit hex colors; invalid values are ignored. Test custom colors and content against all adjacent backgrounds in both modes. Normal text needs at least 4.5:1 contrast, while large text and relevant UI boundaries need at least 3:1. The built-in palette checks do not cover custom overrides, photographs, PDFs, or third-party content. Use text or icons as well as color for statuses and alerts, and test keyboard focus, zoom, and screen readers.

The homepage preloads its configured hero image with high priority; other pages do not preload it. Use a properly compressed image with a file extension matching its format. The theme loads DM Sans and Libre Baskerville from Bunny Fonts; browsers contact Bunny's servers for the font stylesheet and font files. Fallback fonts are used when the service is unavailable.

## News and PDFs

From the Hugo site's root directory, create a draft page bundle using a unique, lowercase, hyphenated folder name:

```sh
hugo new content news/2027/march-council-meeting/index.md
```

The theme's `archetypes/news.md` derives the title from the bundle folder and sets `draft = true`. It also supports standalone files such as `news/2027/water-update.md`. A site's own `archetypes/news.md` takes precedence over the theme's archetype.

Edit `content/news/2027/march-council-meeting/index.md`. Change the title and publication date as needed, and write the update below the front matter. The date is displayed and used for sorting; put any event date, time, and location in the body. With Hugo's default date configuration, future-dated posts are omitted from normal builds.

Categories and tags are optional. To organize posts, add arrays to the front matter, for example `categories = ["notice"]` and `tags = ["meeting", "council"]`. News pages and list entries link to their assigned terms; the news index offers topic browsing beside the posts on desktop and in a collapsed control on smaller screens. List entries show a short summary, using the optional front matter `description` when provided or Hugo's generated summary otherwise. Hugo provides the corresponding `/categories/` and `/tags/` indexes and term archives, including under a subdirectory base URL. Leave the arrays out or empty when they are not needed; no topic navigation is shown when a site has none. Use consistent terms and preserve existing names to avoid changing archive URLs.

Civic does not automatically display the legacy `banner` front matter used by some themes. Existing fields can remain in place. To include a relevant image in a post, put it in the page bundle and use Markdown such as `![City staff working on a water main](water-main.jpg)`. Provide accurate alternative text for informative images, use an empty alternative for decorative images, and keep essential notice information in the text. Check image usage rights before publishing.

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

## Meetings (optional)

Sites without meeting content are unchanged. To enable meetings, create `content/meetings/_index.md` with a title and the regular meeting schedule in its Markdown body. Include the governing body, normal dates and times, location, and how to obtain notices or accommodations. Add a `[[menu.main]]` entry with `name = "Meetings"` and `url = "/meetings/"` to make the section discoverable. Update the schedule as it changes; list exceptions on the affected meeting page and provide required notices separately.

Create a separate page bundle for each meeting, using a stable, unique folder name:

```sh
hugo new content meetings/2027-01-12-council/index.md
```

Edit the generated file, for example:

```toml
+++
title = "January council meeting"
date = 2026-12-01T09:00:00-06:00
draft = false
meeting_start = "2027-01-12T18:00:00"
location = "City Hall, 123 Main Street"
meeting_type = "Regular"
purpose = ""
+++
```

Set `meeting_start` to the actual local date and time as a **quoted** string in the format `YYYY-MM-DDTHH:MM:SS`. Hugo uses the site's `timeZone` to determine the correct offset and daylight-saving abbreviation for that date. For example, with `America/Chicago`, `"2027-01-12T18:00:00"` is CST and `"2027-07-13T18:00:00"` is CDT. Keep the quotes: an unquoted TOML datetime without an offset is not a portable way to specify local time.

Times that do not exist during the spring transition fail the build. During a repeated hour in `America/Chicago`, the build requires an explicit offset to distinguish the two instants, for example `"2027-11-07T01:30:00-05:00"` or `"2027-11-07T01:30:00-06:00"`. The check also detects repeated times caused by 30-minute and two-hour transitions; other historical or regional transition lengths require manual review and an explicit offset. Verify transition times and offsets with the clerk. Existing timestamps with an explicit offset remain supported: they identify a fixed instant and are displayed in the configured site time zone, which may change the shown clock time if the original offset was incorrect. Review existing meeting times when enabling or changing `timeZone`.

`meeting_start` controls the displayed meeting time and list order, independently of the publication `date`. Meetings are grouped by year, newest year first, and ordered by local month, day, and time within each year. Meetings without a start time appear last under "Date to be announced". Do not put the meeting date in `date`: future publication dates are excluded from normal Hugo builds. The archetype leaves the meeting time and location blank so you must supply verified values. Use the body for participation information, accessibility, and other details. For a special meeting, set `meeting_type = "Special"` and provide its specific `purpose`; use `meeting_status = "Cancelled"` or another clear status when appropriate. Keep the original URL and explain changes in the body.

Create `agenda.md` in the same meeting bundle when the agenda is ready to publish, then add `minutes.md` after the meeting. Their Markdown contents appear under Agenda and Minutes on the meeting page; until each file exists, the page says it is not yet posted. For a meeting marked `Cancelled` or `Canceled`, unavailable documents are labeled accordingly, and any published documents remain visible. Label minutes as draft or approved and give the approval date in the text, as appropriate. These files are published as soon as the meeting is published and the site is rebuilt: do not put unpublished or confidential material in a published bundle. Include the text in accessible HTML and, if needed, put PDFs in the bundle and link to them from the Markdown, for example `[Agenda packet (PDF)](packet.pdf)`. Use a trailing slash in meeting URLs so relative attachment links resolve correctly.

Preview with `hugo server --buildDrafts`, review the schedule, time zone, meeting details, documents, and links, then build and deploy. Hugo does not automatically publish a future meeting, agenda, or minutes at a specified time: each change needs a build and deployment. Keep published records and prior versions in accordance with the municipality's records policy; a static website or Git history alone is not a records-management system.

### Minnesota notice and records

This feature helps make records available online; it does **not** ensure legal compliance or replace required notices and public access. Consult the municipality's attorney or clerk about current law and local rules, including special cases, additional notice requirements, data privacy, retention, and accessibility.

- [Minn. Stat. 13D.04](https://www.revisor.mn.gov/statutes/cite/13D.04): keep the regular meeting schedule on file at the primary office. A regular meeting held at a different time or place requires special-meeting notice. Special meetings generally require written notice of date, time, place, and purpose posted at the specified physical location and delivered to requesters at least three days before the meeting, subject to statutory alternatives and exceptions. Emergency and continued meetings have different rules.
- [Minn. Stat. 13D.01](https://www.revisor.mn.gov/statutes/cite/13D.01): record votes in a journal or minutes, including individual votes on appropriations as specified, provide public access during normal business hours, and make applicable members' materials available for inspection at the meeting. Review the statute's exceptions and requirements.
- [Minn. Stat. 412.191](https://www.revisor.mn.gov/statutes/cite/412.191): statutory cities should review council meeting and proceedings publication requirements, alternatives, deadlines, and population exception. [Minn. Stat. 15.17](https://www.revisor.mn.gov/statutes/cite/15.17) addresses official records and preservation.

The theme does not validate notice deadlines, deliver notices, track approvals, schedule deployments, or determine what must be published. Posting an agenda online is not a substitute for the applicable statutory notice.

## Example site

The [example site](https://massiv3troll.github.io/adahlen-civic/) uses fictional content and demonstrates meetings, contact and legislation pages, and a photo gallery. Its stock photographs and reuse terms are listed in [IMAGE-CREDITS.md](exampleSite/IMAGE-CREDITS.md). From the theme repository's parent directory, preview it with:

```sh
hugo server --source adahlen-civic/exampleSite --themesDir . --theme adahlen-civic
```

The repository's Pages workflow builds `exampleSite` on pushes to `main`. In GitHub repository settings, set Pages deployment source to **GitHub Actions**. The first deployment requires the workflow changes to be pushed to `main` and Pages to be enabled; forks need to update `baseURL` in `exampleSite/hugo.toml` to their own Pages URL.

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

Run the smoke test from the theme repository with `sh tests/smoke.sh`. It checks draft generation, bundled attachments, production draft exclusion, meetings and documents, pagination, the example site, and subdirectory URLs, and fails on Hugo build warnings. Set `HUGO_BIN` to a Hugo executable to test another version. Automated checks do not replace manual accessibility testing.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the complete workflow, the [Code of Conduct](CODE_OF_CONDUCT.md) for community expectations, and the [Security Policy](SECURITY.md) for reporting vulnerabilities.

## License

MIT. See [LICENSE](LICENSE). Company logos and site content belong to their respective owners. The example site's photographs are subject to their own terms; see [IMAGE-CREDITS.md](exampleSite/IMAGE-CREDITS.md).