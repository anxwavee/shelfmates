import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shelfmates/app.dart';
import 'package:shelfmates/core/api/api_client.dart';
import 'package:shelfmates/core/config/env.dart';
import 'package:shelfmates/core/storage/file_cache.dart';
import 'package:shelfmates/core/storage/key_value_store.dart';
import 'package:shelfmates/core/storage/secure_store.dart';
import 'package:shelfmates/features/auth/data/auth_repository.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';
import 'package:shelfmates/features/books/data/books_repository.dart';
import 'package:shelfmates/features/books/data/fake_books_repository.dart';
import 'package:shelfmates/features/books/data/gutendex_books_repository.dart';
import 'package:shelfmates/features/books/state/books_notifier.dart';
import 'package:shelfmates/features/meetings/data/fake_meetings_repository.dart';
import 'package:shelfmates/features/meetings/data/meetings_repository.dart';
import 'package:shelfmates/features/meetings/data/mockapi_meetings_repository.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/settings/data/settings_repository.dart';
import 'package:shelfmates/features/settings/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final settings = SettingsNotifier(
    PrefsSettingsRepository(PrefsStore(prefs)),
  );
  final auth = AuthNotifier(SecureAuthRepository(FlutterSecureStore()));
  await Future.wait([settings.load(), auth.restore()]);

  final BooksRepository books;
  final MeetingsRepository meetings;
  if (Env.useFakes) {
    books = FakeBooksRepository();
    meetings = FakeMeetingsRepository();
  } else {
    books = GutendexBooksRepository(
      ApiClient(baseUrl: Env.booksBaseUrl),
      DiskFileCache(),
    );
    meetings = MockApiMeetingsRepository(
      ApiClient(
        baseUrl: Env.meetingsBaseUrl,
        tokenProvider: auth.token,
        onUnauthorized: auth.onUnauthorized,
      ),
    );
  }

  runApp(
    ShelfmatesApp(
      auth: auth,
      settings: settings,
      books: BooksNotifier(books),
      meetings: MeetingsNotifier(meetings),
    ),
  );
}
