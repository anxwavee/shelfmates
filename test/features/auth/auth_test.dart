import 'package:flutter_test/flutter_test.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/storage/secure_store.dart';
import 'package:shelfmates/features/auth/data/auth_repository.dart';
import 'package:shelfmates/features/auth/model/session.dart';
import 'package:shelfmates/features/auth/state/auth_notifier.dart';

void main() {
  test('sign in puts the token in secure storage, sign out clears it',
      () async {
    final store = MemorySecureStore();
    final auth = AuthNotifier(SecureAuthRepository(store));
    await auth.restore();
    expect(auth.status, AuthStatus.signedOut);

    await auth.signIn('anel@kbtu.kz', 'secret1');
    expect(auth.status, AuthStatus.signedIn);
    expect(store.values[SecureAuthRepository.tokenKey], isNotNull);

    await auth.signOut();
    expect(auth.status, AuthStatus.signedOut);
    expect(store.values, isEmpty);
  });

  test('a saved token opens the app signed in', () async {
    final store = MemorySecureStore()
      ..values[SecureAuthRepository.tokenKey] = 't'
      ..values[SecureAuthRepository.emailKey] = 'anel@kbtu.kz';
    final auth = AuthNotifier(SecureAuthRepository(store));
    await auth.restore();
    expect(auth.status, AuthStatus.signedIn);
    expect(await auth.token(), 't');
  });

  test('a 401 from the API signs the user out', () async {
    final auth = AuthNotifier(FakeAuthRepository(
      initial: const Session(email: 'a@b.kz', token: 'old'),
    ));
    await auth.restore();
    auth.onUnauthorized();
    await Future<void>.delayed(Duration.zero);
    expect(auth.status, AuthStatus.signedOut);
  });

  test('a rejected sign-in keeps the error and stays signed out', () async {
    final auth = AuthNotifier(FakeAuthRepository());
    await auth.restore();
    await auth.signIn('a@b.kz', 'wrong-password');
    expect(auth.status, AuthStatus.signedOut);
    expect(auth.error, isA<UnauthorizedException>());
    expect(auth.isBusy, isFalse);
  });

  test('email and password validators', () {
    expect(validateEmail(''), isNotNull);
    expect(validateEmail('anel'), isNotNull);
    expect(validateEmail('anel@kbtu.kz'), isNull);
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });
}
