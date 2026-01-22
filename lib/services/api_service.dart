import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/user.dart';
import '../models/room.dart';
import '../models/transaction.dart';
import '../models/statistics.dart';
import 'storage_service.dart';

class ApiService {
  static String? _token;

  static Future<String?> getToken() async {
    _token ??= StorageService.getString(AppConstants.tokenKey);
    return _token;
  }

  static Future<void> setToken(String token) async {
    _token = token;
    await StorageService.setString(AppConstants.tokenKey, token);
  }

  static Future<void> clearToken() async {
    _token = null;
    await StorageService.remove(AppConstants.tokenKey);
  }

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
      };

  static Future<Map<String, String>> get _authHeaders async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> _handleResponse(
      http.Response response) async {
    final data = json.decode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data['data'] ?? data;
    } else {
      throw Exception(data['error'] ?? 'An error occurred');
    }
  }

  // Auth endpoints
  static Future<Map<String, dynamic>> register(
      String email, String password, String username) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/register'),
      headers: _headers,
      body: json.encode({
        'email': email,
        'password': password,
        'username': username,
      }),
    );

    final data = await _handleResponse(response);
    await setToken(data['token']);
    return data;
  }

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/auth/login'),
      headers: _headers,
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    final data = await _handleResponse(response);
    await setToken(data['token']);
    return data;
  }

  // User endpoints
  static Future<User> getProfile() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/users/profile'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return User.fromJson(data);
  }

  static Future<User> updateProfile(String username) async {
    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/users/profile'),
      headers: await _authHeaders,
      body: json.encode({'username': username}),
    );

    final data = await _handleResponse(response);
    return User.fromJson(data);
  }

  static Future<User> uploadAvatar(String imagePath) async {
    final token = await getToken();
    final request = http.MultipartRequest(
      'PUT',
      Uri.parse('${AppConstants.baseUrl}/users/avatar'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('avatar', imagePath));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    final data = await _handleResponse(response);
    return User.fromJson(data);
  }

  static Future<void> changePassword(
      String currentPassword, String newPassword) async {
    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/users/password'),
      headers: await _authHeaders,
      body: json.encode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    final data = await _handleResponse(response);
    if (data['token'] != null) {
      await setToken(data['token']);
    }
  }

  static Future<User> getUserByCode(String code) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/users/by-code/$code'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return User.fromJson(data);
  }

  static Future<User> getUserByEmail(String email) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/users/by-email/$email'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return User.fromJson(data);
  }

  // Room endpoints
  static Future<Room> createRoom(String name, String color) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/rooms'),
      headers: await _authHeaders,
      body: json.encode({
        'name': name,
        'color': color,
      }),
    );

    final data = await _handleResponse(response);
    return Room.fromJson(data);
  }

  static Future<List<Room>> getRooms() async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/rooms'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return (data as List).map((r) => Room.fromJson(r)).toList();
  }

  static Future<Room> getRoom(String roomId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/rooms/$roomId'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return Room.fromJson(data);
  }

  static Future<Room> addMember(String roomId, String userId, String color) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/rooms/$roomId/members'),
      headers: await _authHeaders,
      body: json.encode({
        'userId': userId,
        'color': color,
      }),
    );

    final data = await _handleResponse(response);
    return Room.fromJson(data);
  }

  static Future<Room> updateMemberColor(
      String roomId, String userId, String color) async {
    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/rooms/$roomId/members/$userId/color'),
      headers: await _authHeaders,
      body: json.encode({'color': color}),
    );

    final data = await _handleResponse(response);
    return Room.fromJson(data);
  }

  static Future<Room> removeMember(String roomId, String userId) async {
    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}/rooms/$roomId/members/$userId'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return Room.fromJson(data);
  }

  // Transaction endpoints
  static Future<Transaction> createTransaction(
    String roomId,
    String type,
    double amount,
    String? description,
    DateTime date,
  ) async {
    final response = await http.post(
      Uri.parse('${AppConstants.baseUrl}/transactions'),
      headers: await _authHeaders,
      body: json.encode({
        'roomId': roomId,
        'type': type,
        'amount': amount,
        'description': description,
        'date': date.toIso8601String(),
      }),
    );

    final data = await _handleResponse(response);
    return Transaction.fromJson(data);
  }

  static Future<List<Transaction>> getTransactionsByRoom(String roomId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/transactions/room/$roomId'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return (data as List).map((t) => Transaction.fromJson(t)).toList();
  }

  static Future<List<Transaction>> getTransactionsByDate(
      String roomId, String date) async {
    final response = await http.get(
      Uri.parse(
          '${AppConstants.baseUrl}/transactions/room/$roomId/date/$date'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return (data as List).map((t) => Transaction.fromJson(t)).toList();
  }

  static Future<List<Transaction>> getTransactionsByMonth(
      String roomId, String month) async {
    final response = await http.get(
      Uri.parse(
          '${AppConstants.baseUrl}/transactions/room/$roomId/month/$month'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return (data as List).map((t) => Transaction.fromJson(t)).toList();
  }

  static Future<List<Transaction>> getTransactionsByYear(
      String roomId, String year) async {
    final response = await http.get(
      Uri.parse(
          '${AppConstants.baseUrl}/transactions/room/$roomId/year/$year'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return (data as List).map((t) => Transaction.fromJson(t)).toList();
  }

  static Future<Transaction> getTransaction(String transactionId) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/transactions/$transactionId'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return Transaction.fromJson(data);
  }

  static Future<Transaction> updateTransaction(
    String transactionId,
    String? type,
    double? amount,
    String? description,
    DateTime? date,
  ) async {
    final body = <String, dynamic>{};
    if (type != null) body['type'] = type;
    if (amount != null) body['amount'] = amount;
    if (description != null) body['description'] = description;
    if (date != null) body['date'] = date.toIso8601String();

    final response = await http.put(
      Uri.parse('${AppConstants.baseUrl}/transactions/$transactionId'),
      headers: await _authHeaders,
      body: json.encode(body),
    );

    final data = await _handleResponse(response);
    return Transaction.fromJson(data);
  }

  static Future<void> deleteTransaction(String transactionId) async {
    final response = await http.delete(
      Uri.parse('${AppConstants.baseUrl}/transactions/$transactionId'),
      headers: await _authHeaders,
    );

    await _handleResponse(response);
  }

  // Statistics endpoints
  static Future<MonthStatistics> getStatisticsByMonth(
      String roomId, String month) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/statistics/room/$roomId/month/$month'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return MonthStatistics.fromJson(data);
  }

  static Future<YearStatistics> getStatisticsByYear(
      String roomId, String year) async {
    final response = await http.get(
      Uri.parse('${AppConstants.baseUrl}/statistics/room/$roomId/year/$year'),
      headers: await _authHeaders,
    );

    final data = await _handleResponse(response);
    return YearStatistics.fromJson(data);
  }
}
