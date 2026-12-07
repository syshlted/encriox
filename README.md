# encriox

**encriox** is a browser for an encri vault: a fork of Firefox for Android. Its downloads, extension packages and session snapshots
would land in the vault, and its live stores, such as cookies, history and the cache, would stay off disk or be
encrypted with a key only the unlocked vault can give it. It reaches the vault through the
[encri-api](https://github.com/syshlted/encri-api) client library, as Encri Images does.

**Pre-release.** encriox's own series is [`patches/`](patches/) on **Firefox 161.0**, `FIREFOX_161_0_RELEASE`, as
[`firefox-release`](firefox-release) names it, made into a checkout and built by `scripts/fetch` and `scripts/build`
([W26](docs/decisions/W026-encriox-s-series-begins.md),
[W30](docs/decisions/W030-encriox-s-series-on-firefox-161.md)): `com.systemhalted.encriox`, which opens only with the
vault, keeps the profile's keys under a secret from it, seals history, bookmarks, logins and cards, writes downloads
into it, and closes at a lock. Its icons, Mozilla's services and the rest of the first usable build are still to
come, so nothing of it is used yet. What is built and measured are the spikes, throwaways, on four
phones ([`scripts/spike/`](scripts/spike/stage-1/README.md)). The design is the Firefox fork that
[`docs/feasibility-study.md`](docs/feasibility-study.md) found the most feasible of three, chosen in
[W1](docs/decisions/W001-a-firefox-fork-reaching-the-vault-through-encri-api.md). See [`ROADMAP.md`](ROADMAP.md) for
what comes next: encriox's first usable build, planned in
[`docs/first-usable-build.md`](docs/first-usable-build.md) and accepted in
[W17](docs/decisions/W017-encriox-s-first-usable-build.md).

Its sibling on Chromium is encrimium, a project of its own, still to come.

## Licence

Licensed under the [Mozilla Public License 2.0](LICENSE), every file
([W2](docs/decisions/W002-mpl-2-0-for-the-whole-repository.md)). encri-client, the library it reaches the vault
through, is Apache-2.0. The logo, [`branding/`](branding/), is CC BY-SA 4.0
([W36](docs/decisions/W036-a-site-on-github-pages-a-privacy-notice-of-its-own-and-a-logo-under-cc-by-sa.md)).
