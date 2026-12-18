# disnews reads a cached feed when it is fresh, so no network is needed
set -l c $HOME/.cache/spire/disnews
mkdir -p $c
printf '%s\n' '<rss><channel><item><title>Tea &amp; toast</title><link>https://example.org/a</link><pubDate>Tue, 9 Dec 2026 12:00:00 +0000</pubDate></item><item><title><![CDATA[Second]]></title><link>https://example.org/b</link><dc:date>2026-12-01T00:00:00Z</dc:date></item></channel></rss>' > $c/gentoo.xml
printf '%s\n' '<feed><entry><title>v1</title><link rel="self" href="https://example.org/self"/><link rel="alternate" href="https://example.org/v1"/><updated>2026-12-10T08:00:00Z</updated></entry></feed>' > $c/nixos.xml
date +%s > $c/gentoo.time
date +%s > $c/nixos.time
disnews -d gentoo -n 1
disnews -d gentoo
disnews -d nixos
disnews -d frontline
echo rc=$status
disnews -l | string match -r "^(?:arch|gentoo|omarchy|frontline) .*"
