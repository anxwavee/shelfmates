# Shelfmates: proposal

| Section | |
|---|---|
| **The user and the sentence** | "A KBTU book club organiser picks a free classic from Project Gutenberg and schedules a club meeting to discuss it, so every member knows what to read, where and when." |
| **Features** | `auth` (login, token, gate) · `books` (catalogue: infinite scroll + search) · `meetings` (CRUD) · `settings` (theme, about, sign out). Owner of all four: Anel. |
| **Screens** | 1. Onboarding: what the app does (no states, one action) · 2. Login: form, busy, error · 3. Books: loading / empty (no match → clear search) / error / data + stale banner · 4. Book detail: book + "meetings for this book" (join) · 5. Meetings: loading / empty (→ find a book) / error / data · 6. Meeting detail: data / 404 "gone, go back" / deleting · 7. Meeting form: validation beside fields, saving · 8. Settings · 9. About: version, mode, environment, hosts |
| **Data** | Catalogue: **Gutendex** `https://gutendex.com/books/?page=N&search=Q` (public, no key; paging through `next`). Collection: **MockAPI** resource `meetings`. Models: `Book(id, title, authors[] {name, birth_year?, death_year?}, subjects[], languages[], download_count, formats{} → coverUrl?, readUrl?)` (authors nested, years and cover nullable); `Meeting(id, bookId, bookTitle, bookAuthor?, date, place, note?, status)` (note and author nullable). |
| **Storage and device** | token → secure storage; theme + onboarding flag → SharedPreferences; first catalogue page → file cache (with `savedAt`). Device feature: open the book in the phone's browser (url_launcher). |
| **Split** | Solo project: Anel owns every feature, `core/`, release and docs, and demos all of them. |
| **Risks** | 1. Gutendex is slow or down → 20 s timeout, file cache + stale banner, and `USE_FAKES=true` runs the whole app offline. 2. MockAPI free tier limits (resources, 100 items) → one resource only; fakes cover every screen for the demo. |

Scope changes after approval are written below with a date.
