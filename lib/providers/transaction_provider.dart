import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/api_service.dart';

enum ViewMode { day, month, year }

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  ViewMode _viewMode = ViewMode.day;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _error;
  String? _currentRoomId;

  List<Transaction> get transactions => _transactions;
  ViewMode get viewMode => _viewMode;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentRoomId => _currentRoomId;

  void setViewMode(ViewMode mode) {
    _viewMode = mode;
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  Future<void> loadTransactions(String roomId) async {
    _currentRoomId = roomId;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      switch (_viewMode) {
        case ViewMode.day:
          final dateStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
          _transactions = await ApiService.getTransactionsByDate(roomId, dateStr);
          break;
        case ViewMode.month:
          final monthStr = '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}';
          _transactions = await ApiService.getTransactionsByMonth(roomId, monthStr);
          break;
        case ViewMode.year:
          _transactions = await ApiService.getTransactionsByYear(roomId, _selectedDate.year.toString());
          break;
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTransaction(
    String roomId,
    String type,
    double amount,
    String? description,
    DateTime date,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final transaction = await ApiService.createTransaction(
        roomId,
        type,
        amount,
        description,
        date,
      );
      _transactions.insert(0, transaction);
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

  Future<bool> updateTransaction(
    String transactionId,
    String? type,
    double? amount,
    String? description,
    DateTime? date,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final transaction = await ApiService.updateTransaction(
        transactionId,
        type,
        amount,
        description,
        date,
      );
      final index = _transactions.indexWhere((t) => t.id == transactionId);
      if (index != -1) {
        _transactions[index] = transaction;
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

  Future<bool> deleteTransaction(String transactionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deleteTransaction(transactionId);
      _transactions.removeWhere((t) => t.id == transactionId);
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

  void addTransactionFromSocket(Transaction transaction) {
    if (transaction.roomId == _currentRoomId) {
      _transactions.insert(0, transaction);
      notifyListeners();
    }
  }

  void updateTransactionFromSocket(Transaction transaction) {
    if (transaction.roomId == _currentRoomId) {
      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
      }
      notifyListeners();
    }
  }

  void removeTransactionFromSocket(String transactionId) {
    _transactions.removeWhere((t) => t.id == transactionId);
    notifyListeners();
  }
}
