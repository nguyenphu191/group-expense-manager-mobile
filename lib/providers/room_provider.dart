import 'package:flutter/foundation.dart';
import '../models/room.dart';
import '../services/api_service.dart';

class RoomProvider with ChangeNotifier {
  List<Room> _rooms = [];
  Room? _currentRoom;
  bool _isLoading = false;
  String? _error;

  List<Room> get rooms => _rooms;
  Room? get currentRoom => _currentRoom;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadRooms() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _rooms = await ApiService.getRooms();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRoom(String name, String color) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final room = await ApiService.createRoom(name, color);
      _rooms.insert(0, room);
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

  Future<void> loadRoom(String roomId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentRoom = await ApiService.getRoom(roomId);
      // Update room in rooms list
      final index = _rooms.indexWhere((r) => r.id == roomId);
      if (index != -1) {
        _rooms[index] = _currentRoom!;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addMember(String roomId, String userId, String color) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final room = await ApiService.addMember(roomId, userId, color);
      _currentRoom = room;
      final index = _rooms.indexWhere((r) => r.id == roomId);
      if (index != -1) {
        _rooms[index] = room;
      }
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

  Future<bool> updateMemberColor(String roomId, String userId, String color) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final room = await ApiService.updateMemberColor(roomId, userId, color);
      _currentRoom = room;
      final index = _rooms.indexWhere((r) => r.id == roomId);
      if (index != -1) {
        _rooms[index] = room;
      }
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

  Future<bool> removeMember(String roomId, String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final room = await ApiService.removeMember(roomId, userId);
      _currentRoom = room;
      final index = _rooms.indexWhere((r) => r.id == roomId);
      if (index != -1) {
        _rooms[index] = room;
      }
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

  void setCurrentRoom(Room? room) {
    _currentRoom = room;
    notifyListeners();
  }
}
