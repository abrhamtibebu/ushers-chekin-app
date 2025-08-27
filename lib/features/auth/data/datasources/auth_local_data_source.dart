import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/storage_service.dart';
import '../models/user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheToken(String token);
  Future<String?> getToken();
  Future<void> clearToken();
  Future<void> cacheUser(UserModel user);
  Future<UserModel?> getCachedUser();
  Future<void> clearUser();
  Future<void> clearAll();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final StorageService storageService;

  AuthLocalDataSourceImpl(this.storageService);

  @override
  Future<void> cacheToken(String token) async {
    try {
      await storageService.setToken(token);
    } catch (e) {
      throw CacheException(message: 'Failed to cache token: $e');
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      return storageService.getToken();
    } catch (e) {
      throw CacheException(message: 'Failed to get token: $e');
    }
  }

  @override
  Future<void> clearToken() async {
    try {
      await storageService.clearToken();
    } catch (e) {
      throw CacheException(message: 'Failed to clear token: $e');
    }
  }

  @override
  Future<void> cacheUser(UserModel user) async {
    try {
      await storageService.setUser(user.toJson());
    } catch (e) {
      throw CacheException(message: 'Failed to cache user: $e');
    }
  }

  @override
  Future<UserModel?> getCachedUser() async {
    try {
      final userData = storageService.getUser();
      if (userData != null) {
        return UserModel.fromJson(userData);
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached user: $e');
    }
  }

  @override
  Future<void> clearUser() async {
    try {
      await storageService.clearUser();
    } catch (e) {
      throw CacheException(message: 'Failed to clear user: $e');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await storageService.clearAll();
    } catch (e) {
      throw CacheException(message: 'Failed to clear all data: $e');
    }
  }
}
