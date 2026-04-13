import 'package:flutter/foundation.dart';
import '../data/api/api_service.dart';
import '../data/db/auth_repository.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final ApiService apiService;
  final AuthRepository authRepository;

  AuthProvider({required this.apiService, required this.authRepository}) {
    checkLoginStatus();
  }

  AuthState _state = AuthState.initial;
  AuthState get state => _state;

  String? _message;
  String? get message => _message;

  bool _isInit = false;
  bool get isInit => _isInit;

  Future<void> checkLoginStatus() async {
    final isLoggedIn = await authRepository.getLoginState();
    if (isLoggedIn) {
      _state = AuthState.authenticated;
    } else {
      _state = AuthState.unauthenticated;
    }
    _isInit = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      final response = await apiService.login(email, password);
      if (!response.error && response.loginResult != null) {
        await authRepository.saveToken(response.loginResult!.token);
        await authRepository.saveUserName(response.loginResult!.name);
        await authRepository.saveLoginState(true);
        _state = AuthState.authenticated;
        _message = response.message;
        notifyListeners();
        return true;
      } else {
        _state = AuthState.unauthenticated;
        _message = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = AuthState.unauthenticated;
      _message = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _state = AuthState.loading;
    notifyListeners();

    try {
      final response = await apiService.register(name, email, password);
      if (!response.error) {
        _state = AuthState.unauthenticated;
        _message = response.message;
        notifyListeners();
        return true;
      } else {
        _state = AuthState.unauthenticated;
        _message = response.message;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = AuthState.unauthenticated;
      _message = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await authRepository.logout();
    _state = AuthState.unauthenticated;
    notifyListeners();
  }
}
