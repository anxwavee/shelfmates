import 'package:flutter/foundation.dart';
import 'package:shelfmates/core/api/api_exception.dart';
import 'package:shelfmates/features/auth/data/auth_repository.dart';
import 'package:shelfmates/features/auth/model/session.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  AuthStatus status = AuthStatus.unknown;
  Session? session;
  bool isBusy = false;
  ApiException? error;

  Future<void> restore() async {
    session = await _repository.restore();
    status = session == null ? AuthStatus.signedOut : AuthStatus.signedIn;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    if (isBusy) return;
    isBusy = true;
    error = null;
    notifyListeners();
    try {
      session = await _repository.signIn(email.trim(), password);
      status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      error = e;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    session = null;
    status = AuthStatus.signedOut;
    notifyListeners();
  }

  Future<String?> token() async => session?.token;

  void onUnauthorized() {
    if (status == AuthStatus.signedIn) signOut();
  }
}
