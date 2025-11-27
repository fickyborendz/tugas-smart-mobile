import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.role == UserRole.admin;
  bool get isSupervisor => _user?.role == UserRole.supervisor || _user?.role == UserRole.admin;
  bool get isKasir => _user?.role == UserRole.kasir || _user?.role == UserRole.supervisor || _user?.role == UserRole.admin;

  AuthProvider() {
    initialize();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> initialize() async {
    _setLoading(true);
    try {
      await _authService.initialize();
      _user = _authService.currentUser;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _authService.login(email, password);
      if (user != null) {
        _user = user;
        notifyListeners();
        return true;
      } else {
        _error = 'Login failed';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    String? phone,
    UserRole role = UserRole.kasir,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _authService.register(
        email: email,
        password: password,
        name: name,
        phone: phone,
        role: role,
      );

      if (user != null) {
        _user = user;
        notifyListeners();
        return true;
      } else {
        _error = 'Registration failed';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _authService.loginWithGoogle();
      if (user != null) {
        _user = user;
        notifyListeners();
        return true;
      } else {
        _error = 'Google login failed';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> loginWithPhone(String phoneNumber) async {
    _setLoading(true);
    _error = null;

    try {
      final verificationId = await _authService.loginWithPhone(phoneNumber);
      return verificationId;
    } catch (e) {
      _error = e.toString();
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> verifyOTP(String verificationId, String smsCode) async {
    _setLoading(true);
    _error = null;

    try {
      final user = await _authService.verifyOTP(verificationId, smsCode);
      if (user != null) {
        _user = user;
        notifyListeners();
        return true;
      } else {
        _error = 'OTP verification failed';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetPassword(String email) async {
    _setLoading(true);
    _error = null;

    try {
      await _authService.resetPassword(email);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
      _user = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  bool hasPermission(UserRole requiredRole) {
    return _authService.hasPermission(requiredRole);
  }
}
