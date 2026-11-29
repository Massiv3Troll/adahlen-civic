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
printf '\n[Meeting notice (PDF)](notice.pdf)\n' >> "$post"
printf 'test attachment\n' > "$work_dir/content/news/2027/march-council-meeting/notice.pdf"

"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --buildDrafts --destination "$work_dir/preview"
grep -q 'href="/civic/news/2027/march-council-meeting/"' "$work_dir/preview/index.html"
grep -q 'href="notice.pdf"' "$work_dir/preview/news/2027/march-council-meeting/index.html"
test -f "$work_dir/preview/news/2027/march-council-meeting/notice.pdf"
grep -q 'href="/civic/css/civic.css"' "$work_dir/preview/index.html"
grep -q '<link rel="preload" as="image" fetchpriority="high" href="/civic/img/hero.webp">' "$work_dir/preview/index.html"
grep -q "url('/civic/img/hero.webp')" "$work_dir/preview/index.html"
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

"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/production"
test ! -e "$work_dir/production/news/2027/march-council-meeting/index.html"
test ! -e "$work_dir/production/meetings/index.html"

mkdir -p "$work_dir/content/meetings"
printf '+++\ntitle = "Meetings"\n+++\n\n## Regular schedule\n\nSecond Tuesday.\n' > "$work_dir/content/meetings/_index.md"
"$hugo_bin" new content meetings/2035-01-09-council/index.md --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content"
meeting="$work_dir/content/meetings/2035-01-09-council/index.md"
grep -q 'draft = true' "$meeting"
sed -i 's/draft = true/draft = false/; s/meeting_start = ""/meeting_start = 2035-01-09T18:00:00-06:00/; s/location = ""/location = "City Hall"/' "$meeting"
"$hugo_bin" new content meetings/draft-meeting/index.md --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content"
"$hugo_bin" --panicOnWarning --noBuildLock --source "$fixture" --themesDir "$theme_parent" --theme "$theme_name" --contentDir "$work_dir/content" --destination "$work_dir/meetings-before"
meeting_html="$work_dir/meetings-before/meetings/2035-01-09-council/index.html"
grep -q 'Regular schedule' "$work_dir/meetings-before/meetings/index.html"
grep -q 'href="/civic/meetings/2035-01-09-council/"' "$work_dir/meetings-before/meetings/index.html"
grep -q '2035-01-09T18:00:00-06:00' "$meeting_html"
grep -q 'Agenda not yet posted.' "$meeting_html"
grep -q 'Minutes not yet posted.' "$meeting_html"
test ! -e "$work_dir/meetings-before/meetings/draft-meeting/index.html"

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

"$hugo_bin" --panicOnWarning --noBuildLock --source "$theme_dir/exampleSite" --themesDir "$theme_parent" --theme "$theme_name" --destination "$work_dir/example"
grep -q 'href="/adahlen-civic/meetings/2027-01-12-council/"' "$work_dir/example/meetings/index.html"
grep -q 'Call to order' "$work_dir/example/meetings/2027-01-12-council/index.html"
grep -q 'Approved December 8, 2026' "$work_dir/example/meetings/2026-11-10-council/index.html"
printf 'Civic smoke test passed.\n'