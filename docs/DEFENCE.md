# Defence notes (for me)

## The 2-minute demo (USE_FAKES build if the Wi-Fi is down)

Login → Books: scroll down (the next page loads), type "austen" (search) →
Pride and Prejudice → the "club meetings for this book" card → Schedule
meeting → try saving empty (errors under the fields) → pick a date, place → Save →
Meetings tab → open it → Edit → Delete (it asks first) → Settings → Dark → About.

## Where things are

| Question | Answer, file |
|---|---|
| Where does a 401 go? | `ApiClient._decode` calls `onUnauthorized` → `AuthNotifier.onUnauthorized` → `signOut()` → `_ShelfmatesAppState._onAuthChanged` pops to the gate → Login. |
| Where is each error message? | `core/ui/error_message.dart`, one exhaustive `switch` on the sealed class. |
| Why does an old search result not overwrite a new one? | `_generation` in `BooksNotifier`: every new first-page load bumps it, late answers check it and return. |
| How does the list grow? | `_BooksListState._onScroll` → `loadMore()` → `fetchPage(page: _page + 1)`; `hasMore` comes from Gutendex's `next`. |
| Debounce? | `BooksNotifier.search`: a `Timer` that is cancelled on every keystroke. |
| Offline catalogue? | `GutendexBooksRepository`: page 1 without a query is written to a file with `savedAt`; on `NoConnectionException` it is read back with `isStale: true` → `StaleBanner`. |
| The join? | `BookClubSummary.forBook(bookId, meetings, now)` in `meetings/model`, shown on book detail, tested in `meetings_test.dart`. |
| Why can't a request crash after leaving a screen? | Notifiers live above `MaterialApp` (not in the screen), and check `_disposed` before `notifyListeners`; forms use `mounted` / captured `Navigator` and `ScaffoldMessenger`. |
| Fakes? | `main.dart` picks `Fake...Repository` when `USE_FAKES=true`; fakes have fixed data and `failWith` for tests. |
| Storage? | token → `SecureStore` (Keystore), theme + onboarding → `KeyValueStore` (SharedPreferences), catalogue → `FileCache` (cache dir). |
| Adaptive? | `LayoutBuilder` at 600 px in `books_screen.dart` (list → grid), `book_detail_screen.dart` (column → row), `app.dart` (bottom bar → rail). |

## Pool tasks: where each change goes

1. **Nullable field** → `Meeting` (field, `fromJson` with `readNullable`, `toJson`), `_MeetingInfo` in `meeting_detail_screen.dart`, a test in `meetings_test.dart`.
2. **New status (e.g. 429)** → new `final class` in `api_exception.dart`, a branch in `ApiClient._decode`, then `flutter analyze` shows the non-exhaustive switch in `error_message.dart` (and `state_views.dart` icon switch has a `_`).
3. **Derived value** → getter on `MeetingsNotifier` (e.g. `int get upcomingCount`), test it, show with `context.select<MeetingsNotifier, int>((m) => m.upcomingCount)` in the AppBar.
4. **Filter chips** → a `MeetingStatus? filter` + `List<Meeting> get visible => items.where(...)` in the notifier (never change `_items`), a `ChoiceChip` row above the list.
5. **Cross-field validator** → `meeting_validators.dart` (see `validateMeetingDate`, which already depends on status); wire it in `meeting_form_screen.dart`.
6. **Empty state action by reason** → `_BooksBody` already switches: search → "Clear search", otherwise "Reload"; meetings → "Find a book".
7. **Cache age** → `BooksNotifier.cacheSavedAt` is already parsed back; format `DateTime.now().difference(savedAt)` in `StaleBanner`.
8. **Share as text** → `Clipboard.setData(ClipboardData(text: ...))` with a String built from `Meeting` in `meeting_detail_screen.dart`.
9. **Survive leaving the screen** → the `_disposed` / `mounted` checks above.
10. **Widget test 503** → already in `test/features/books/books_screen_test.dart`.
11. **Move a value to the right storage** → the three interfaces in `core/storage/`.
12. **Patch bump** → `pubspec.yaml` `version: 1.1.1+3`, `./tool/release.sh`, install, About shows it.
