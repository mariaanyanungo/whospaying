import 'package:flutter/material.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository authRepository;
  
  AuthViewModel({required this.authRepository});
  
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _currentUsername;
  String? _errorMessage;
  
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get currentUsername => _currentUsername;
  String? get errorMessage => _errorMessage;
  
  Future<void> checkSession() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _isLoggedIn = await authRepository.isLoggedIn();
      if (_isLoggedIn) {
        _currentUsername = await authRepository.getCurrentUsername();
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> login(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      await authRepository.login(username, password);
      _isLoggedIn = true;
      _currentUsername = await authRepository.getCurrentUsername();
    } catch (e) {
      if (e is ArgumentError) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> signUp(String username, String password, String confirmPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      await authRepository.signUp(username, password, confirmPassword);
      _isLoggedIn = true;
      _currentUsername = await authRepository.getCurrentUsername();
    } catch (e) {
      if (e is ArgumentError) {
        _errorMessage = e.message;
      } else {
        _errorMessage = e.toString();
      }
      _isLoggedIn = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await authRepository.clearSession();
      _isLoggedIn = false;
      _currentUsername = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
