import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/core/storage/secure_store.dart';
import 'package:shelfmates/features/auth/model/session.dart';

abstract interface class AuthRepository {
  Future<Session?> restore();
  Future<Session> signIn(String email, String password);
  Future<void> signOut();
}

class SecureAuthRepository implements AuthRepository {
  SecureAuthRepository(this._store);

  final SecureStore _store;

  static const tokenKey = 'auth_token';
  static const emailKey = 'auth_email';

  @override
  Future<Session?> restore() async {
    final token = await _store.read(tokenKey);
    final email = await _store.read(emailKey);
    if (token == null || email == null) return null;
    return Session(email: email, token: token);
  }

  @override
  Future<Session> signIn(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final token = 'local-${DateTime.now().millisecondsSinceEpoch}';
    await _store.write(tokenKey, token);
    await _store.write(emailKey, email);
    return Session(email: email, token: token);
  }

  @override
  Future<void> signOut() async {
    await _store.delete(tokenKey);
    await _store.delete(emailKey);
  }
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({Session? initial}) : _session = initial;

  Session? _session;

  @override
  Future<Session?> restore() async => _session;

  @override
  Future<Session> signIn(String email, String password) async {
    if (password == 'wrong-password') {
      throw const UnauthorizedException('Wrong email or password');
    }
    final session = Session(email: email, token: 'fake-token');
    _session = session;
    return session;
  }

  @override
  Future<void> signOut() async {
    _session = null;
  }
}
