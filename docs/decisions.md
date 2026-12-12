# Decisions

One line each: what was chosen, who owns it, and what was rejected.

1. **Gutendex for the catalogue**, not Open Library: it has real paging (`next`) and search, needs no key, and the books are free to read. Owner: Anel. Rejected: Open Library (already used in Lab 2).
2. **MockAPI for meetings**, not a local Mockoon: the release APK works on a phone over mobile data. Owner: Anel. Rejected: Mockoon (needs a laptop on the same network).
3. **A sealed `ApiException`** with five subclasses, so `errorMessage()` is an exhaustive switch. Owner: Anel. Rejected: one exception class with a status code (no compiler help).
4. **`ApiClient` is the only class that imports `http`**, checked by `tool/check_layers.sh`. Owner: Anel. Rejected: calling `http.get` inside repositories.
5. **Local sign-in**: the token is made on the device and kept in secure storage, because MockAPI has no auth. Owner: Anel. Rejected: a fake `/login` resource on MockAPI (would store passwords in a public mock).
6. **401 → `AuthNotifier.onUnauthorized` passed into `ApiClient`**, and the app pops to the gate. Owner: Anel. Rejected: checking for 401 in every screen.
7. **Infinite scroll on Gutendex pages + a "Load more" footer**, for short lists that cannot scroll. Owner: Anel. Rejected: fetching everything and filtering locally (not allowed, and 70 000 books).
8. **A generation counter in `BooksNotifier`**, so an old search answer that arrives late is ignored. Owner: Anel. Rejected: cancelling http requests (the http package cannot).
9. **Only the first unfiltered page is cached to a file**, with `savedAt`. Owner: Anel. Rejected: caching every search (grows without limit, rarely useful offline).
10. **Meetings keep a copy of the book title and author**, so the list does not call Gutendex once per row. Owner: Anel. Rejected: joining every row live (N+1 requests, breaks offline).
11. **The join lives in a model, `BookClubSummary.forBook`**, tested without Flutter. Owner: Anel. Rejected: counting inside the widget.
12. **Theme and the onboarding flag go to SharedPreferences; the token goes to secure storage; the catalogue to a file.** Owner: Anel. Rejected: everything in SharedPreferences (the token would be readable in a backup).
13. **New meetings start from a book** ("Schedule meeting" on book detail), so `bookId` is always real. Owner: Anel. Rejected: a free-text book field in the form (breaks the join).
14. **`provider` + `ChangeNotifier`**, as in the course; screens use `select` to rebuild only what changed. Owner: Anel. Rejected: Riverpod / BLoC (outside the course).
