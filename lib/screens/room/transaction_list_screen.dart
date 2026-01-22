import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/room_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/transaction.dart';
import '../../utils/formatters.dart';
import 'add_transaction_screen.dart';
import 'transaction_detail_screen.dart';

class TransactionListScreen extends StatefulWidget {
  final String roomId;

  const TransactionListScreen({super.key, required this.roomId});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupSocketListeners();
    });
  }

  void _setupSocketListeners() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final transactionProvider =
        Provider.of<TransactionProvider>(context, listen: false);
    final socketService = authProvider.socketService;

    socketService.onTransactionCreated((data) {
      transactionProvider.loadTransactions(widget.roomId);
    });

    socketService.onTransactionUpdated((data) {
      transactionProvider.loadTransactions(widget.roomId);
    });

    socketService.onTransactionDeleted((data) {
      transactionProvider.loadTransactions(widget.roomId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TransactionProvider, RoomProvider>(
      builder: (context, transactionProvider, roomProvider, _) {
        final room = roomProvider.currentRoom;
        
        return Column(
          children: [
            _buildViewModeSelector(transactionProvider),
            _buildDateSelector(transactionProvider),
            Expanded(
              child: _buildTransactionList(transactionProvider, room),
            ),
          ],
        );
      },
    );
  }

  Widget _buildViewModeSelector(TransactionProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildModeButton(provider, ViewMode.day, 'Ngày', Icons.calendar_today),
          _buildModeButton(provider, ViewMode.month, 'Tháng', Icons.calendar_view_month),
          _buildModeButton(provider, ViewMode.year, 'Năm', Icons.calendar_view_year),
        ],
      ),
    );
  }

  Widget _buildModeButton(TransactionProvider provider, ViewMode mode, String label, IconData icon) {
    final isSelected = provider.viewMode == mode;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ElevatedButton.icon(
          onPressed: () {
            provider.setViewMode(mode);
            provider.loadTransactions(widget.roomId);
          },
          icon: Icon(icon, size: 18),
          label: Text(label),
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
            foregroundColor: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildDateSelector(TransactionProvider provider) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              _changeDate(provider, -1);
            },
          ),
          TextButton(
            onPressed: () => _selectDate(context, provider),
            child: Text(
              _getDateLabel(provider),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              _changeDate(provider, 1);
            },
          ),
        ],
      ),
    );
  }

  String _getDateLabel(TransactionProvider provider) {
    switch (provider.viewMode) {
      case ViewMode.day:
        return Formatters.formatDate(provider.selectedDate);
      case ViewMode.month:
        return DateFormat('MM/yyyy').format(provider.selectedDate);
      case ViewMode.year:
        return provider.selectedDate.year.toString();
    }
  }

  void _changeDate(TransactionProvider provider, int delta) {
    DateTime newDate;
    switch (provider.viewMode) {
      case ViewMode.day:
        newDate = provider.selectedDate.add(Duration(days: delta));
        break;
      case ViewMode.month:
        newDate = DateTime(
          provider.selectedDate.year,
          provider.selectedDate.month + delta,
        );
        break;
      case ViewMode.year:
        newDate = DateTime(provider.selectedDate.year + delta);
        break;
    }
    provider.setSelectedDate(newDate);
    provider.loadTransactions(widget.roomId);
  }

  Future<void> _selectDate(BuildContext context, TransactionProvider provider) async {
    DateTime? picked;
    switch (provider.viewMode) {
      case ViewMode.day:
        picked = await showDatePicker(
          context: context,
          initialDate: provider.selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        break;
      case ViewMode.month:
        picked = await showDatePicker(
          context: context,
          initialDate: provider.selectedDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
          initialDatePickerMode: DatePickerMode.year,
        );
        break;
      case ViewMode.year:
        final year = await showDialog<int>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Chọn năm'),
              content: SizedBox(
                width: 300,
                height: 300,
                child: YearPicker(
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  selectedDate: provider.selectedDate,
                  onChanged: (date) {
                    Navigator.pop(context, date.year);
                  },
                ),
              ),
            );
          },
        );
        if (year != null) {
          picked = DateTime(year);
        }
        break;
    }

    if (picked != null) {
      provider.setSelectedDate(picked);
      provider.loadTransactions(widget.roomId);
    }
  }

  Widget _buildTransactionList(TransactionProvider provider, room) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Lỗi: ${provider.error}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                provider.loadTransactions(widget.roomId);
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      );
    }

    final groupedTransactions = _groupTransactions(provider.transactions, provider);
    
    if (groupedTransactions.isEmpty) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('Chưa có giao dịch nào'),
          const SizedBox(height: 16),
          FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddTransactionScreen(roomId: widget.roomId),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Thêm giao dịch'),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedTransactions.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddTransactionScreen(roomId: widget.roomId),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Thêm giao dịch'),
          );
        }
        final group = groupedTransactions[index - 1];
        return _buildTransactionGroup(context, group, provider, room);
      },
    );
  }

  List<Map<String, dynamic>> _groupTransactions(List<Transaction> transactions, TransactionProvider provider) {
    final Map<String, List<Transaction>> grouped = {};
    
    for (final transaction in transactions) {
      String key;
      switch (provider.viewMode) {
        case ViewMode.day:
          key = Formatters.formatDateOnly(transaction.date);
          break;
        case ViewMode.month:
          key = Formatters.formatMonthOnly(transaction.date);
          break;
        case ViewMode.year:
          key = Formatters.formatYearOnly(transaction.date);
          break;
      }
      
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(transaction);
    }
    
    final List<Map<String, dynamic>> result = [];
    grouped.forEach((key, value) {
      final income = value
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount);
      final expense = value
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);
      
      result.add({
        'key': key,
        'transactions': value,
        'totalIncome': income,
        'totalExpense': expense,
      });
    });
    
    result.sort((a, b) => b['key'].compareTo(a['key']));
    return result;
  }

  Widget _buildTransactionGroup(BuildContext context, Map<String, dynamic> group, TransactionProvider provider, room) {
    final transactions = group['transactions'] as List<Transaction>;
    final totalIncome = group['totalIncome'] as double;
    final totalExpense = group['totalExpense'] as double;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        title: Text(
          group['key'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Text('Thu: ${Formatters.formatCurrency(totalIncome)}'),
            const SizedBox(width: 16),
            Text('Chi: ${Formatters.formatCurrency(totalExpense)}'),
          ],
        ),
        children: transactions.map((transaction) {
          return _buildTransactionItem(context, transaction, provider, room);
        }).toList(),
      ),
    );
  }

  Widget _buildTransactionItem(BuildContext context, Transaction transaction, TransactionProvider provider, room) {
    final member = room?.members.firstWhere(
      (m) => m.userId == transaction.userId,
      orElse: () => null,
    );
    final color = member?.color ?? '#000000';

    return ListTile(
      leading: Container(
        width: 4,
        height: double.infinity,
        color: Color(int.parse(color.replaceFirst('#', '0xFF'))),
      ),
      title: Text(transaction.description ?? 'Không có mô tả'),
      subtitle: Text(transaction.user?.username ?? 'Unknown'),
      trailing: Text(
        '${transaction.type == TransactionType.income ? '+' : '-'}${Formatters.formatCurrency(transaction.amount)}',
        style: TextStyle(
          color: transaction.type == TransactionType.income
              ? Colors.green
              : Colors.red,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionDetailScreen(transaction: transaction),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
