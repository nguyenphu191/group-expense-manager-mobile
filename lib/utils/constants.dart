import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  // API Base URL - Loaded from .env file
  static String baseUrl = dotenv.get('API_BASE_URL', fallback: 'http://localhost:5000/api');
  // For Android emulator, use: http://10.0.2.2:5000/api
  // For iOS simulator, use: http://localhost:5000/api
  // For real device, use your computer's IP: http://192.168.x.x:5000/api

  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Default colors for room members
  static const List<String> defaultColors = [
    '#FF6B6B', // Red
    '#4ECDC4', // Teal
    '#45B7D1', // Blue
    '#FFA07A', // Light Salmon
    '#98D8C8', // Mint
    '#F7DC6F', // Yellow
    '#BB8FCE', // Purple
    '#85C1E2', // Sky Blue
    '#F8B739', // Orange
    '#52BE80', // Green
    '#EC7063', // Coral
    '#5DADE2', // Light Blue
  ];
}
