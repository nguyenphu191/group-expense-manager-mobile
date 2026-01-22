import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/transaction.dart';
import 'storage_service.dart';
import '../utils/constants.dart';

class SocketService {
  IO.Socket? _socket;
  String? _currentRoomId;

  IO.Socket? get socket => _socket;

  Future<void> connect(String token) async {
    if (_socket?.connected == true) return;

    _socket = IO.io(
      AppConstants.baseUrl.replaceAll('/api', ''),
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!.connect();

    _socket!.onConnect((_) {
      print('Socket connected');
    });

    _socket!.onDisconnect((_) {
      print('Socket disconnected');
    });

    _socket!.onError((error) {
      print('Socket error: $error');
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _currentRoomId = null;
  }

  void joinRoom(String roomId) {
    if (_socket?.connected == true) {
      _socket!.emit('joinRoom', roomId);
      _currentRoomId = roomId;
    }
  }

  void leaveRoom(String roomId) {
    if (_socket?.connected == true) {
      _socket!.emit('leaveRoom', roomId);
      if (_currentRoomId == roomId) {
        _currentRoomId = null;
      }
    }
  }

  void onTransactionCreated(Function(Map<String, dynamic>) callback) {
    _socket?.on('transactionCreated', (data) {
      callback(data);
    });
  }

  void onTransactionUpdated(Function(Map<String, dynamic>) callback) {
    _socket?.on('transactionUpdated', (data) {
      callback(data);
    });
  }

  void onTransactionDeleted(Function(Map<String, dynamic>) callback) {
    _socket?.on('transactionDeleted', (data) {
      callback(data);
    });
  }

  void onMemberJoined(Function(Map<String, dynamic>) callback) {
    _socket?.on('memberJoined', (data) {
      callback(data);
    });
  }

  void onMemberLeft(Function(Map<String, dynamic>) callback) {
    _socket?.on('memberLeft', (data) {
      callback(data);
    });
  }

  void off(String event) {
    _socket?.off(event);
  }

  bool get isConnected => _socket?.connected ?? false;
}
