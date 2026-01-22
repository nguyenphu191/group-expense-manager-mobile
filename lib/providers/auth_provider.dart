import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/socket_service.dart';
import 'dart:convert';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  final SocketService _socketService = SocketService();

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final token = await ApiService.getToken();
    if (token != null) {
      try {
        _user = await ApiService.getProfile();
        await _socketService.connect(token);
        notifyListeners();
      } catch (e) {
        await ApiService.clearToken();
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.login(email, password);
      _user = User.fromJson(data['user']);
      await StorageService.setString('user_data', json.encode(_user!.toJson()));
      await _socketService.connect(data['token']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String username) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.register(email, password, username);
      _user = User.fromJson(data['user']);
      await StorageService.setString('user_data', json.encode(_user!.toJson()));
      await _socketService.connect(data['token']);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _socketService.disconnect();
    await ApiService.clearToken();
    await StorageService.remove('user_data');
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(String username) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await ApiService.updateProfile(username);
      await StorageService.setString('user_data', json.encode(_user!.toJson()));
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> uploadAvatar(String imagePath) async {
    _isLoading = true;
    notifyListeners();

    try {
      _user = await ApiService.uploadAvatar(imagePath);
      await StorageService.setString('user_data', json.encode(_user!.toJson()));
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    notifyListeners();

    try {
      await ApiService.changePassword(currentPassword, newPassword);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  SocketService get socketService => _socketService;
}
