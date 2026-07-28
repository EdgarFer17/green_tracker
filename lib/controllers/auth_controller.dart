import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';

class AuthController extends ChangeNotifier {
  final AuthService _authService = AuthService.instance;

  StreamSubscription<AuthState>? _authSubscription;

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  User? get user => _authService.currentUser;

  bool get isAuthenticated => _authService.isAuthenticated;

  AuthController() {
    _authSubscription =
        _authService.authStateChanges.listen((authState) {
      notifyListeners();
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    try {
      _errorMessage = null;

      await _authService.signUp(
        name: name,
        email: email,
        password: password,
      );

      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Não foi possível criar a conta.';
      debugPrint('Erro no cadastro: $error');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);

    try {
      _errorMessage = null;

      await _authService.signIn(
        email: email,
        password: password,
      );

      return true;
    } on AuthException catch (error) {
      _errorMessage = error.message;
      return false;
    } catch (error) {
      _errorMessage = 'Não foi possível entrar na conta.';
      debugPrint('Erro no login: $error');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);

    try {
      _errorMessage = null;
      await _authService.signOut();
    } on AuthException catch (error) {
      _errorMessage = error.message;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  Future<bool> sendPasswordReset(
  String email,
) async {
  _setLoading(true);

  try {
    _errorMessage = null;

    await _authService.sendPasswordReset(
      email,
    );

    return true;
  } on AuthException catch (error) {
    _errorMessage = error.message;
    return false;
  } catch (error) {
    _errorMessage =
        'Não foi possível enviar a recuperação de senha.';

    debugPrint(
      'Erro ao recuperar senha: $error',
    );

    return false;
  } finally {
    _setLoading(false);
  }
}

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}