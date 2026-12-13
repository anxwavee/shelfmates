# Shelfmates

> A KBTU book club organiser picks a free classic from Project Gutenberg and
> schedules a club meeting to discuss it, so every member knows what to read,
> where and when.

This is my final project for the Mobile Development course (Flutter).

## Screenshots

| Books | Book detail | Meetings | About (release build) |
|---|---|---|---|
| ![Books](docs/screenshot_books.png) | ![Book detail](docs/screenshot_detail.png) | ![Meetings](docs/screenshot_meetings.png) | ![About](docs/screenshot_about_release.png) |

Screen recording of the main flow (2 min): [docs/demo.mp4](docs/demo.mp4)

## How to run

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true            # fakes, works without internet
flutter run --dart-define-from-file=env/dev.json    # real Gutendex + MockAPI
flutter test                                        # all tests, offline
```

## How to build the release

```bash
./tool/release.sh   # signed, obfuscated arm64 APK + symbols zip in dist/
```

It needs `android/key.properties` with my upload key. That file is not in git.

## Architecture in five lines

1. Every feature is a folder in `lib/features/`: `model/` → `data/` (repository with a Fake and a real one) → `state/` (ChangeNotifier) → `ui/` (screens).
2. `lib/core/` has the shared parts: `ApiClient` (the only class that uses `http`), the sealed `ApiException`, storage, and the loading/empty/error views.
3. `main.dart` is the only place that chooses fake or real repositories (`USE_FAKES`).
4. Screens only talk to the ChangeNotifiers through `provider`, never to the network.
5. `tool/check_layers.sh` prints any import that breaks these rules.

Features: `auth`, `books` (Gutendex catalogue), `meetings` (MockAPI CRUD), `settings`.

**Tests: 43.**

## Team

| Member | Feature folders | Demos |
|---|---|---|
| Anel Bakhtygereyeva | `core`, `auth`, `books`, `meetings`, `settings`, release | all features |

I did this project alone. Backends and `git shortlog` are in [TEAM.md](TEAM.md).

## Decisions

[Decisions](docs/decisions.md)

## Release checklist

- [x] 1. `flutter analyze` shows 0 issues
- [x] 2. `dart format .` changes nothing
- [x] 3. `./tool/check_layers.sh` prints nothing
- [x] 4. `flutter test` is green, offline, under 15 s
- [x] 5. no `print()`, no `!` without a comment, no `build()` over 60 lines, no empty `catch`
- [x] 6. version bumped in `pubspec.yaml` and written in `CHANGELOG.md`
- [x] 7. own applicationId (`kz.kbtu.anel.shelfmates`), name, icon and splash
- [x] 8. signed with my upload key, `key.properties` and `.jks` not in git
- [x] 9. built with `--obfuscate --split-debug-info`, symbols saved for this version
- [x] 10. works with `USE_FAKES=true`
- [x] 11. works with the real APIs
- [x] 12. release APK installed on a phone and used over mobile data
- [x] 13. About shows version, mode, environment and hosts
- [x] 14. GitHub Release with the arm64 APK, the symbols zip and notes
