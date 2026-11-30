#!/bin/sh
set -eu

theme_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
theme_parent=$(dirname "$theme_dir")
theme_name=$(basename "$theme_dir")
hugo_bin=${HUGO_BIN:-hugo}
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT HUP INT TERM
fixture="$work_dir/site"
mkdir -p "$work_dir/content" "$fixture"
cp "$theme_dir/tests/fixture/hugo.toml" "$fixture/hugo.toml"

"$hugo_bin" new content news/2027/march-council-meeting/index.md --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content"
"$hugo_bin" new content news/2027/water-update.md --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content"
post="$work_dir/content/news/2027/march-council-meeting/index.md"
grep -q 'title = "March Council Meeting"' "$post"
grep -q 'draft = true' "$post"
if grep -q '^categories\|^tags' "$post"; then
	printf 'New news posts must not require categories or tags.\n' >&2
	exit 1
fi
printf '\n[Meeting notice (PDF)](notice.pdf)\n' >> "$post"
printf 'test attachment\n' > "$work_dir/content/news/2027/march-council-meeting/notice.pdf"

"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --buildDrafts --destination "$work_dir/preview"
grep -q 'href="/civic/news/2027/march-council-meeting/"' "$work_dir/preview/index.html"
grep -q 'href="notice.pdf"' "$work_dir/preview/news/2027/march-council-meeting/index.html"
test -f "$work_dir/preview/news/2027/march-council-meeting/notice.pdf"
grep -q 'href="/civic/css/civic.css?v=3"' "$work_dir/preview/index.html"
grep -q 'data-palette="classic"' "$work_dir/preview/index.html"
grep -q '<link rel="preload" as="image" fetchpriority="high" href="/civic/img/hero.webp">' "$work_dir/preview/index.html"
grep -q "url('/civic/img/hero.webp')" "$work_dir/preview/index.html"
if grep -q 'aria-label="Social media"' "$work_dir/preview/index.html"; then
	printf 'Social links must be hidden when none are configured.\n' >&2
	exit 1
fi
if grep -q 'rel="preload" as="image"' "$work_dir/preview/news/index.html"; then
	printf 'Hero image must not be preloaded on non-home pages.\n' >&2
	exit 1
fi
grep -q 'href="https://fonts.bunny.net/css?' "$work_dir/preview/index.html"
if grep -q 'fonts.googleapis.com' "$work_dir/preview/css/civic.css" "$work_dir/preview/index.html"; then
	printf 'Unexpected Google Fonts dependency.\n' >&2
	exit 1
fi
grep -q 'href="/civic/news/page/2/"' "$work_dir/preview/news/index.html"
test -f "$work_dir/preview/news/page/2/index.html"
if grep -q 'aria-label="Browse news topics"\|class="news-topics"\|taxonomy-browse-mobile' "$work_dir/preview/news/index.html" || grep -q 'aria-label="News topics"' "$work_dir/preview/news/2027/march-council-meeting/index.html"; then
	printf 'Taxonomy navigation must be hidden when no terms are used.\n' >&2
	exit 1
fi

"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/production"
test ! -e "$work_dir/production/news/2027/march-council-meeting/index.html"
test ! -e "$work_dir/production/meetings/index.html"

mkdir -p "$work_dir/content/meetings"
printf '+++\ntitle = "Meetings"\n+++\n\n## Regular schedule\n\nSecond Tuesday.\n' > "$work_dir/content/meetings/_index.md"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/meetings-empty"
grep -q 'No meetings have been posted yet.' "$work_dir/meetings-empty/meetings/index.html"
"$hugo_bin" new content meetings/2035-01-09-council/index.md --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content"
meeting="$work_dir/content/meetings/2035-01-09-council/index.md"
grep -q 'draft = true' "$meeting"
sed -i 's/draft = true/draft = false/; s/meeting_start = ""/meeting_start = 2035-01-09T18:00:00-06:00/; s/location = ""/location = "City Hall"/' "$meeting"
"$hugo_bin" new content meetings/draft-meeting/index.md --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content"
add_meeting() {
	printf '+++\ntitle = "%s"\nmeeting_start = "%s"\n+++\n' "$2" "$3" > "$work_dir/content/meetings/$1.md"
}
add_meeting year-late "2036 December" "2036-12-01T10:00:00-06:00"
add_meeting year-early "2036 January" "2036-01-01T10:00:00-06:00"
add_meeting later-month "2035 February" "2035-02-01T10:00:00-06:00"
add_meeting local-summer "2035 July" "2035-07-10T18:00:00"
add_meeting later-day "2035 January 10" "2035-01-10T10:00:00-06:00"
add_meeting earlier-time "2035 January 9 morning" "2035-01-09T09:00:00-06:00"
add_meeting later-time "2035 January 9 later" "2035-01-09T15:30:00Z"
add_meeting older-year "2034 December" "2034-12-01T10:00:00-06:00"
add_meeting no-date "Undated meeting" ""
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/meetings-before"
meeting_html="$work_dir/meetings-before/meetings/2035-01-09-council/index.html"
grep -q 'Regular schedule' "$work_dir/meetings-before/meetings/index.html"
grep -q 'href="/civic/meetings/2035-01-09-council/"' "$work_dir/meetings-before/meetings/index.html"
grep -q '2035-01-09T18:00:00-06:00' "$meeting_html"
grep -q 'Agenda not yet posted.' "$meeting_html"
grep -q 'Minutes not yet posted.' "$meeting_html"
test ! -e "$work_dir/meetings-before/meetings/draft-meeting/index.html"
actual=$(sed -n 's/.*<section class="meeting-year" aria-label="[^"]*">/YEAR/p; s/.*<div><h4><a href="[^"]*">\([^<]*\)<\/a>.*/\1/p' "$work_dir/meetings-before/meetings/index.html")
expected=$(printf 'YEAR\n2036 January\n2036 December\nYEAR\n2035 January 9 morning\n2035 January 9 later\n2035 01 09 Council\n2035 January 10\n2035 February\n2035 July\nYEAR\n2034 December\nYEAR\nUndated meeting')
if [ "$actual" != "$expected" ]; then
	printf 'Unexpected meeting order:\n%s\n' "$actual" >&2
	exit 1
fi
grep -q '<h3>2036</h3>' "$work_dir/meetings-before/meetings/index.html"
grep -q '2035-07-10T18:00:00-05:00' "$work_dir/meetings-before/meetings/local-summer/index.html"
grep -q 'July 10, 2035 at 6:00 PM CDT' "$work_dir/meetings-before/meetings/local-summer/index.html"
grep -q '<h3>Date to be announced</h3>' "$work_dir/meetings-before/meetings/index.html"

meeting_dir=$(dirname "$meeting")
printf 'Agenda item.\n\n[Agenda packet (PDF)](packet.pdf)\n' > "$meeting_dir/agenda.md"
printf 'test attachment\n' > "$meeting_dir/packet.pdf"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/meetings-agenda"
grep -q 'Agenda item.' "$work_dir/meetings-agenda/meetings/2035-01-09-council/index.html"
grep -q 'href="packet.pdf"' "$work_dir/meetings-agenda/meetings/2035-01-09-council/index.html"
grep -q 'Minutes not yet posted.' "$work_dir/meetings-agenda/meetings/2035-01-09-council/index.html"
test -f "$work_dir/meetings-agenda/meetings/2035-01-09-council/packet.pdf"

printf '**Approved.** Meeting minutes.\n' > "$meeting_dir/minutes.md"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/meetings-minutes"
grep -q 'Meeting minutes.' "$work_dir/meetings-minutes/meetings/2035-01-09-council/index.html"
mkdir -p "$work_dir/content/meetings/cancelled-record"
printf '+++\ntitle = "Cancelled record"\nmeeting_start = "2035-03-01T10:00:00"\nmeeting_status = "Canceled"\n+++\n' > "$work_dir/content/meetings/cancelled-record/index.md"
printf 'Previously published agenda.\n' > "$work_dir/content/meetings/cancelled-record/agenda.md"
printf 'Previously published minutes.\n' > "$work_dir/content/meetings/cancelled-record/minutes.md"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/meetings-cancelled"
grep -q 'Previously published agenda.' "$work_dir/meetings-cancelled/meetings/cancelled-record/index.html"
grep -q 'Previously published minutes.' "$work_dir/meetings-cancelled/meetings/cancelled-record/index.html"

time_content="$work_dir/time-content"
mkdir -p "$time_content/meetings" "$time_content/news"
printf '+++\ntitle = "Meetings"\n+++\n' > "$time_content/meetings/_index.md"
printf '+++\ntitle = "Before spring"\nmeeting_start = "2027-03-14T01:59:00"\n+++\n' > "$time_content/meetings/before-spring.md"
printf '+++\ntitle = "After spring"\nmeeting_start = "2027-03-14T03:00:00"\n+++\n' > "$time_content/meetings/after-spring.md"
printf '+++\ntitle = "Before fall"\nmeeting_start = "2027-11-07T01:30:00-05:00"\n+++\n' > "$time_content/meetings/before-fall.md"
printf '+++\ntitle = "After fall"\nmeeting_start = "2027-11-07T01:30:00-06:00"\n+++\n' > "$time_content/meetings/after-fall.md"
printf '+++\ntitle = "New year"\nmeeting_start = "2028-01-01T04:30:00Z"\n+++\n' > "$time_content/meetings/new-year.md"
printf '+++\ntitle = "New year news"\ndate = 2025-01-01T05:30:00Z\n+++\n' > "$time_content/news/new-year.md"
for host_zone in UTC America/Los_Angeles; do
	output="$work_dir/time-$host_zone"
	TZ="$host_zone" "$hugo_bin" --panicOnWarning --noBuildLock --clock 2025-01-01T05:30:00Z --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$time_content" --destination "$output"
	grep -q '2027-03-14T01:59:00-06:00.*1:59 AM CST' "$output/meetings/before-spring/index.html"
	grep -q '2027-03-14T03:00:00-05:00.*3:00 AM CDT' "$output/meetings/after-spring/index.html"
	grep -q '2027-11-07T01:30:00-05:00.*1:30 AM CDT' "$output/meetings/before-fall/index.html"
	grep -q '2027-11-07T01:30:00-06:00.*1:30 AM CST' "$output/meetings/after-fall/index.html"
	grep -q '2027-12-31T22:30:00-06:00.*December 31, 2027 at 10:30 PM CST' "$output/meetings/new-year/index.html"
	grep -q '<h3>2027</h3>' "$output/meetings/index.html"
	grep -q '<time datetime="2024-12-31">December 31, 2024</time>' "$output/news/new-year/index.html"
	grep -q '<time datetime="2024-12-31">December 31, 2024</time>' "$output/index.html"
	grep -q '&copy; 2024 Example City' "$output/index.html"
done
TZ=UTC HUGO_TIMEZONE=America/Denver "$hugo_bin" --panicOnWarning --noBuildLock --clock 2025-01-01T05:30:00Z --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$time_content" --destination "$work_dir/time-denver"
grep -q '2027-03-14T01:59:00-07:00.*1:59 AM MST' "$work_dir/time-denver/meetings/before-spring/index.html"
grep -q '2027-03-14T03:00:00-06:00.*3:00 AM MDT' "$work_dir/time-denver/meetings/after-spring/index.html"
grep -q '2027-11-07T00:30:00-06:00.*12:30 AM MDT' "$work_dir/time-denver/meetings/before-fall/index.html"
TZ=America/Los_Angeles HUGO_TIMEZONE=UTC "$hugo_bin" --panicOnWarning --noBuildLock --clock 2025-01-01T05:30:00Z --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$time_content" --destination "$work_dir/time-utc"
grep -q '2027-03-14T01:59:00Z.*1:59 AM UTC' "$work_dir/time-utc/meetings/before-spring/index.html"
grep -q '<time datetime="2025-01-01">January 1, 2025</time>' "$work_dir/time-utc/news/new-year/index.html"
grep -q '&copy; 2025 Example City' "$work_dir/time-utc/index.html"

printf '+++\ntitle = "Nonexistent"\nmeeting_start = "2027-03-14T02:30:00"\n+++\n' > "$time_content/meetings/invalid.md"
if TZ=UTC "$hugo_bin" --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$time_content" --destination "$work_dir/time-invalid" > "$work_dir/time-error" 2>&1; then
	printf 'Nonexistent local meeting time unexpectedly built.\n' >&2
	exit 1
fi
grep -q 'does not exist in the configured timeZone' "$work_dir/time-error"
printf '+++\ntitle = "Ambiguous"\nmeeting_start = "2027-11-07T01:30:00"\n+++\n' > "$time_content/meetings/invalid.md"
if TZ=UTC "$hugo_bin" --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$time_content" --destination "$work_dir/time-ambiguous" > "$work_dir/time-error" 2>&1; then
	printf 'Ambiguous local meeting time unexpectedly built.\n' >&2
	exit 1
fi
grep -q 'specify an explicit UTC offset' "$work_dir/time-error"
printf '+++\ntitle = "Unsupported local format"\nmeeting_start = "2027-11-07T01:30:00.000"\n+++\n' > "$time_content/meetings/invalid.md"
if TZ=UTC "$hugo_bin" --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$time_content" --destination "$work_dir/time-format" > "$work_dir/time-error" 2>&1; then
	printf 'Unsupported local meeting time unexpectedly built.\n' >&2
	exit 1
fi
grep -q 'must use YYYY-MM-DDTHH:MM:SS' "$work_dir/time-error"

taxonomy_content="$work_dir/taxonomy-content"
mkdir -p "$taxonomy_content/news"
printf '+++\ntitle = "First post"\ndate = 2024-01-03T09:00:00-06:00\ndescription = "An update about water service."\ncategories = ["Public Works"]\ntags = ["Water", "Town Hall"]\n+++\n\nFull article details.\n' > "$taxonomy_content/news/first.md"
printf '+++\ntitle = "Second post"\ndate = 2024-01-02T09:00:00-06:00\ntags = ["Water"]\n+++\n\nRock &amp; Roll and the city\047s budget. &lt;img src=x onerror=alert(1)&gt;\n' > "$taxonomy_content/news/second.md"
printf '+++\ntitle = "Untagged post"\ndate = 2024-01-01T09:00:00-06:00\ncategories = []\ntags = []\n+++\n' > "$taxonomy_content/news/untagged.md"
printf '+++\ntitle = "Other page"\ncategories = ["Other"]\ntags = ["Outside"]\n+++\n' > "$taxonomy_content/other.md"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$taxonomy_content" --destination "$work_dir/taxonomy"
grep -q 'href="/civic/categories/public-works/"' "$work_dir/taxonomy/news/first/index.html"
grep -q 'href="/civic/tags/town-hall/"' "$work_dir/taxonomy/news/first/index.html"
grep -q 'href="/civic/categories/"' "$work_dir/taxonomy/news/index.html"
grep -q 'href="/civic/tags/"' "$work_dir/taxonomy/news/index.html"
grep -q 'href="/civic/tags/water/"' "$work_dir/taxonomy/news/index.html"
grep -q '<details class="taxonomy-browse-mobile"><summary>Browse news by topic</summary>' "$work_dir/taxonomy/news/index.html"
grep -q '<p class="news-summary">An update about water service.</p>' "$work_dir/taxonomy/news/index.html"
grep -q '<div class="news-topics">' "$work_dir/taxonomy/news/index.html"
if grep -q 'href="/civic/categories/other/"\|href="/civic/tags/outside/"' "$work_dir/taxonomy/news/index.html"; then
	printf 'Non-news terms must not appear in news navigation.\n' >&2
	exit 1
fi
if grep -q 'aria-label="News topics"' "$work_dir/taxonomy/news/untagged/index.html"; then
	printf 'Empty taxonomy metadata must not render.\n' >&2
	exit 1
fi
grep -q 'href="/civic/tags/water/">Water</a><span>2 items</span>' "$work_dir/taxonomy/tags/index.html"
if grep -q '<time ' "$work_dir/taxonomy/tags/index.html"; then
	printf 'Taxonomy indexes must not show news dates for terms.\n' >&2
	exit 1
fi
grep -q 'href="/civic/tags/">&larr; All Tags' "$work_dir/taxonomy/tags/water/index.html"
grep -q 'First post' "$work_dir/taxonomy/tags/water/index.html"
grep -q 'Second post' "$work_dir/taxonomy/tags/water/page/2/index.html"
grep -q 'Rock &amp; Roll and the city.s budget' "$work_dir/taxonomy/tags/water/page/2/index.html"
grep -q '&lt;img src=x onerror=alert(1)&gt;' "$work_dir/taxonomy/tags/water/page/2/index.html"
if grep -q '&amp;amp;\|<img src=x onerror=alert(1)>' "$work_dir/taxonomy/tags/water/page/2/index.html"; then
	printf 'Summary content must be escaped exactly once.\n' >&2
	exit 1
fi
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$taxonomy_content" --baseURL https://example.org/ --destination "$work_dir/taxonomy-root"
grep -q 'href="/tags/town-hall/"' "$work_dir/taxonomy-root/news/first/index.html"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$taxonomy_content" --disableKinds taxonomy,term --destination "$work_dir/taxonomy-disabled"
if grep -q 'aria-label="Browse news topics"' "$work_dir/taxonomy-disabled/news/index.html" || grep -q 'aria-label="News topics"' "$work_dir/taxonomy-disabled/news/first/index.html"; then
	printf 'Disabled taxonomies must not render topic navigation.\n' >&2
	exit 1
fi

"$hugo_bin" --panicOnWarning --noBuildLock --source "$theme_dir/exampleSite" --themesDir "$theme_parent" --theme "$theme_name" --destination "$work_dir/example"
grep -q 'data-palette="federal"' "$work_dir/example/index.html"
grep -q '<div class="service-grid"><a href="/adahlen-civic/meetings/"' "$work_dir/example/index.html"
grep -q '<a href="/adahlen-civic/news/"><span class="service-number">02</span>' "$work_dir/example/index.html"
grep -q 'href="/adahlen-civic/legislation/"' "$work_dir/example/index.html"
grep -q 'href="/adahlen-civic/contact/"' "$work_dir/example/index.html"
grep -q '/adahlen-civic/img/wabasha-main-street.jpg' "$work_dir/example/index.html"
grep -q '<a href="https://facebook.example/example-city">Facebook (example)</a>' "$work_dir/example/index.html"
grep -q '<a href="https://instagram.example/example-city">Instagram (example)</a>' "$work_dir/example/index.html"
grep -q 'clerk@example.org' "$work_dir/example/contact/index.html"
grep -q 'not adopted ordinances' "$work_dir/example/legislation/index.html"
grep -q 'alt="Aerial view of a small downtown surrounded by greenery in Lanesboro, Minnesota"' "$work_dir/example/community/index.html"
test -f "$work_dir/example/img/wabasha-main-street.jpg"
test -f "$work_dir/example/img/lanesboro-aerial.jpg"
test -f "$work_dir/example/img/wabasha-benches.jpg"
grep -q 'href="/adahlen-civic/meetings/2027-01-12-council/"' "$work_dir/example/meetings/index.html"
grep -q 'Call to order' "$work_dir/example/meetings/2027-01-12-council/index.html"
grep -q 'July 13, 2027 at 6:00 PM CDT' "$work_dir/example/meetings/2027-07-13-council/index.html"
grep -q 'Approved December 8, 2026' "$work_dir/example/meetings/2026-11-10-council/index.html"
example_order=$(sed -n 's/.*<section class="meeting-year" aria-label="[^"]*">/YEAR/p; s/.*<div><h4><a href="[^"]*">\([^<]*\)<\/a>.*/\1/p' "$work_dir/example/meetings/index.html")
example_expected=$(printf 'YEAR\nJanuary special council meeting\nJanuary council meeting\nJuly council meeting\nYEAR\nNovember council meeting\nDecember council meeting\nDecember special council meeting')
if [ "$example_order" != "$example_expected" ]; then
	printf 'Unexpected example meeting order:\n%s\n' "$example_order" >&2
	exit 1
fi
grep -q '<strong>Meeting type:</strong> Special' "$work_dir/example/meetings/2026-12-15-special/index.html"
grep -q '<strong>Purpose:</strong> Consider the community garden site plan.' "$work_dir/example/meetings/2026-12-15-special/index.html"
grep -q 'Consider the community garden site plan' "$work_dir/example/meetings/2026-12-15-special/index.html"
grep -q '<strong>Status:</strong> Cancelled' "$work_dir/example/meetings/2027-01-05-special/index.html"
grep -q 'No agenda is available.' "$work_dir/example/meetings/2027-01-05-special/index.html"
grep -q 'No minutes are available.' "$work_dir/example/meetings/2027-01-05-special/index.html"
grep -q 'January special council meeting</a></h4><span>Cancelled</span>' "$work_dir/example/meetings/index.html"
grep -q 'href="/adahlen-civic/categories/notice/"' "$work_dir/example/news/index.html"
grep -q 'href="/adahlen-civic/tags/water/"' "$work_dir/example/news/index.html"
grep -q 'Winter street parking reminder' "$work_dir/example/categories/notice/index.html"
grep -q 'Hydrant flushing notice' "$work_dir/example/tags/water/index.html"
grep -q 'Welcome to Example City' "$work_dir/example/news/page/2/index.html"
grep -q 'The upcoming council schedule is available on the meetings page' "$work_dir/example/news/index.html"
if grep -q 'city&amp;rsquo;s' "$work_dir/example/news/index.html"; then
	printf 'News summary must not display escaped HTML entities.\n' >&2
	exit 1
fi
grep -q 'city.s budget process' "$work_dir/example/news/index.html"
if grep -q 'class="news-summary"\|class="news-topics"' "$work_dir/example/index.html"; then
	printf 'Homepage updates must remain compact.\n' >&2
	exit 1
fi
printf '\n[params.colors]\naccent_light = "#234567"\naccent_dark = "#fff; color:red"\n' >> "$fixture/hugo.toml"
HUGO_PARAMS_PALETTE=minimal "$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/palette-minimal"
grep -q 'data-palette="minimal"' "$work_dir/palette-minimal/index.html"
grep -q 'accent-light: #234567;' "$work_dir/palette-minimal/index.html"
if grep -q 'color:red\|accent-dark:' "$work_dir/palette-minimal/index.html"; then
	printf 'Invalid custom accent must be ignored.\n' >&2
	exit 1
fi
HUGO_PARAMS_PALETTE=unknown "$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/palette-fallback"
grep -q 'data-palette="classic"' "$work_dir/palette-fallback/index.html"
for palette in federal minimal teal forest transit heritage nord coastal desert health ember tangerine; do
	HUGO_PARAMS_PALETTE="$palette" "$hugo_bin" --quiet --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/palette-$palette"
	grep -q "data-palette=\"$palette\"" "$work_dir/palette-$palette/index.html"
done
printf 'Civic smoke test passed.\n'