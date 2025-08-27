import 'package:flutter/foundation.dart';
import 'package:usher_checkin_app/models/user.dart';
import 'package:usher_checkin_app/services/api_service.dart';
import 'package:usher_checkin_app/services/storage_service.dart';

enum AuthState {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

class AuthProvider with ChangeNotifier {
  AuthState _state = AuthState.initial;
  User? _user;
  String? _errorMessage;

  AuthState get state => _state;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _state == AuthState.authenticated && _user != null;
  bool get isLoading => _state == AuthState.loading;

  Future<void> init() async {
    _setState(AuthState.loading);
    
    try {
      final token = await StorageService.getToken();
      if (token != null) {
        final userData = await StorageService.getUser();
        if (userData != null) {
          _user = User.fromJson(userData);
          
          // Verify token is still valid
          try {
            final currentUser = await ApiService.getCurrentUser();
            _user = currentUser;
            await StorageService.setUser(currentUser.toJson());
            _setState(AuthState.authenticated);
          } catch (e) {
            // Token invalid, clear stored data
            await logout();
          }
        } else {
          await logout();
        }
      } else {
        _setState(AuthState.unauthenticated);
      }
    } catch (e) {
      _setError('Failed to initialize authentication: ${e.toString()}');
    }
  }

  Future<bool> login(String email, String password) async {
    _setState(AuthState.loading);
    
    try {
      final response = await ApiService.login(email, password);
      
      if (response['access_token'] != null && response['user'] != null) {
        final token = response['access_token'] as String;
        final userData = response['user'] as Map<String, dynamic>;
        
        _user = User.fromJson(userData);
        
        // Check if user is a usher
        if (!_user!.isUsher && !_user!.isAdmin && !_user!.isOrganizer) {
          _setError('Only ushers, organizers, and admins can use this app');
          return false;
        }
        
        await StorageService.setToken(token);
        await StorageService.setUser(userData);
        
        _setState(AuthState.authenticated);
        return true;
      } else {
        _setError('Invalid response from server');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    _setState(AuthState.loading);
    
    try {
      await ApiService.logout();
    } catch (e) {
      // Ignore logout errors
    }
    
    await StorageService.clearAll();
    _user = null;
    _setState(AuthState.unauthenticated);
  }

  Future<bool> refreshUser() async {
    if (!isAuthenticated) return false;
    
    try {
      final currentUser = await ApiService.getCurrentUser();
      _user = currentUser;
      await StorageService.setUser(currentUser.toJson());
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to refresh user data: ${e.toString()}');
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setState(AuthState newState) {
    _state = newState;
    if (newState != AuthState.error) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  void _setError(String message) {
    _state = AuthState.error;
    _errorMessage = message;
    notifyListeners();
  }
}
