# Shelfmates

> A KBTU book club organiser picks a free classic from Project Gutenberg and
> schedules a club meeting to discuss it, so every member knows what to read,
> where and when.

| Books | Book detail | Meetings | About |
|---|---|---|---|
| ![](docs/screenshot_books.png) | ![](docs/screenshot_detail.png) | ![](docs/screenshot_meetings.png) | ![](docs/screenshot_about_release.png) |

Screen recording of the main flow (2 min): `docs/demo.mp4`

## Run

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true                 # no network needed
flutter run --dart-define-from-file=env/dev.json         # real Gutendex + MockAPI
```

Runs on Android (the release target) and on iOS (simulator or iPhone).

## Test and check

```bash
flutter test            # 43 tests, offline, a few seconds
flutter analyze         # 0 issues
dart format .           # no changes
./tool/check_layers.sh  # empty output
```

## Build the release

```bash
./tool/release.sh        # dist/shelfmates-vX.Y.Z-arm64.apk + dist/symbols-vX.Y.Z.zip
./tool/release.sh fakes  # the same build with USE_FAKES=true, a backup for the exam
```

Signed with `android/key.properties` (not in git), obfuscated, with
`--split-debug-info`; the symbols zip goes on the GitHub Release.

## Architecture in five lines

1. `lib/features/<feature>/` = `model/` (plain Dart) → `data/` (repository: interface, Fake, real) → `state/` (ChangeNotifier) → `ui/` (screens).
2. `lib/core/` is shared: `ApiClient` (the only `http` user), the sealed `ApiException`, storage helpers, the four state views.
3. `main.dart` is the only place that picks fake or real repositories (`USE_FAKES`).
4. Screens read state with `provider` (`watch` / `select`) and never see http.
5. `tool/check_layers.sh` fails loudly if any import breaks these rules.

Features: `auth`, `books` (Gutendex), `meetings` (MockAPI), `settings`.
**Tests: 43** (unit + one widget test per feature + the auth gate).

## Team

| Member | Owns | Demos |
|---|---|---|
| Anel Bakhtygereyeva | `core/`, `auth`, `books`, `meetings`, `settings`, release | all features |

Solo project. Backends and the shortlog are in [TEAM.md](TEAM.md).

## Decisions

See [docs/decisions.md](docs/decisions.md).

## Release checklist (v1.1.0)

- [ ] 1. `flutter analyze` reports 0 issues
- [ ] 2. `dart format .` changes nothing
- [ ] 3. `./tool/check_layers.sh` prints nothing
- [ ] 4. `flutter test` is green, offline, under 15 s
- [ ] 5. no `print()`, no `!` without a comment, no `build()` over 60 lines, no empty `catch`
- [ ] 6. version bumped in `pubspec.yaml` and a CHANGELOG entry written
- [ ] 7. own applicationId `kz.kbtu.anel.shelfmates`, name, icon and splash
- [ ] 8. release signed with the upload key (`key.properties` and `.jks` not in git)
- [ ] 9. built with `--obfuscate --split-debug-info`, symbols zipped per version
- [ ] 10. runs with `USE_FAKES=true` end to end
- [ ] 11. runs against the real APIs (Gutendex + MockAPI)
- [ ] 12. installed from the APK on a real phone over mobile data
- [ ] 13. About shows version, mode, environment and host (`docs/screenshot_about_release.png`)
- [ ] 14. GitHub Release with the arm64 APK, the symbols zip and the notes

---

## One-time setup (for the author)

1. **Platform folder.** `flutter create --org kz.kbtu.anel --project-name shelfmates --platforms android .`
   then `dart run tool/setup_android.dart` (adds signing, INTERNET, label, https query).
2. **Icon and splash.** `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`.
3. **MockAPI.** In mockapi.io create a resource `meetings` with fields
   `bookId` (Number), `bookTitle`, `bookAuthor`, `date`, `place`, `note`, `status` (all String),
   and put the project URL into `env/dev.json`, `env/prod.json` and `TEAM.md`.
4. **Upload key.**
   `keytool -genkey -v -keystore ~/shelfmates-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
   and `android/key.properties`:
   ```
   storePassword=...
   keyPassword=...
   keyAlias=upload
   storeFile=/Users/<you>/shelfmates-upload.jks
   ```
