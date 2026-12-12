# Changelog

All notable changes are written here. Format: [Keep a Changelog](https://keepachangelog.com),
versions: [SemVer](https://semver.org).

## [Unreleased]

## [1.0.0] - 2026-12-14

### Added
- Onboarding on first launch, local login with the token in secure storage,
  an auth gate, sign-out, and a 401 from the API sends the user to login.
- Books: the Gutendex catalogue with infinite scroll over the API's pages and
  search-as-you-type (400 ms debounce) against the API's own search.
- Books work offline from a file cache of the first page, with a stale banner.
- Book detail with a two-pane layout from 600 px, the number of club meetings
  for that book (join with the meetings resource), and "read it free" in the
  browser.
- Meetings: list, detail, create, edit and delete on MockAPI; confirm before
  delete; a 404 shows "gone, go back".
- Settings: light, dark or system theme (saved), About screen with version,
  mode, environment and hosts.
- Fakes for every repository (`--dart-define=USE_FAKES=true`), 43 tests.
- App icon, splash, signed and obfuscated arm64 release.
