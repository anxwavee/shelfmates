import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shelfmates/app.dart';
import 'package:shelfmates/features/auth/data/auth_repository.dart';
import 'package:shelfmates/features/auth/model/session.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';
import 'package:shelfmates/features/books/data/fake_books_repository.dart';
import 'package:shelfmates/features/books/state/books_notifier.dart';
import 'package:shelfmates/features/meetings/data/fake_meetings_repository.dart';
import 'package:shelfmates/features/meetings/state/meetings_notifier.dart';
import 'package:shelfmates/features/settings/data/settings_repository.dart';
import 'package:shelfmates/features/settings/model/app_settings.dart';
import 'package:shelfmates/features/settings/state/settings_notifier.dart';

const testSession = Session(email: 'anel@kbtu.kz', token: 'fake-token');

class TestApp {
  TestApp({Session? session, bool onboardingSeen = true})
      : auth = AuthNotifier(FakeAuthRepository(initial: session)),
        settings = SettingsNotifier(
          FakeSettingsRepository(AppSettings(onboardingSeen: onboardingSeen)),
        );

  final AuthNotifier auth;
  final SettingsNotifier settings;
  final booksRepo = FakeBooksRepository(delay: Duration.zero);
  final meetingsRepo = FakeMeetingsRepository(delay: Duration.zero);
  late final books = BooksNotifier(booksRepo, debounce: Duration.zero);
  late final meetings = MeetingsNotifier(meetingsRepo);

  Future<void> init() async {
    await settings.load();
    await auth.restore();
  }

  Widget wrap(Widget screen) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: books),
          ChangeNotifierProvider.value(value: meetings),
        ],
        child: MaterialApp(home: screen),
      );

  Widget app() => ShelfmatesApp(
        auth: auth,
        settings: settings,
        books: books,
        meetings: meetings,
      );
}
