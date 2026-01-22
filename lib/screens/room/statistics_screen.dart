import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/room_provider.dart';
import '../../services/api_service.dart';
import '../../models/statistics.dart';
import '../../utils/formatters.dart';

class StatisticsScreen extends StatefulWidget {
  final String roomId;

  const StatisticsScreen({super.key, required this.roomId});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool _isMonthView = true;
  String _selectedPeriod = '';
  MonthStatistics? _monthStats;
  YearStatistics? _yearStats;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    if (_isMonthView) {
      _selectedPeriod = '${now.year}-${now.month.toString().padLeft(2, '0')}';
      _loadMonthStatistics();
    } else {
      _selectedPeriod = now.year.toString();
      _loadYearStatistics();
    }
  }

  Future<void> _loadMonthStatistics() async {
    setState(() => _isLoading = true);
    try {
      final stats = await ApiService.getStatisticsByMonth(widget.roomId, _selectedPeriod);
      setState(() {
        _monthStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  Future<void> _loadYearStatistics() async {
    setState(() => _isLoading = true);
    try {
      final stats = await ApiService.getStatisticsByYear(widget.roomId, _selectedPeriod);
      setState(() {
        _yearStats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPeriodSelector(),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _isMonthView
                  ? _buildMonthStatistics()
                  : _buildYearStatistics(),
        ),
      ],
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Theo tháng')),
                ButtonSegment(value: false, label: Text('Theo năm')),
              ],
              selected: {_isMonthView},
              onSelectionChanged: (Set<bool> newSelection) {
                setState(() {
                  _isMonthView = newSelection.first;
                  final now = DateTime.now();
                  if (_isMonthView) {
                    _selectedPeriod = '${now.year}-${now.month.toString().padLeft(2, '0')}';
                    _loadMonthStatistics();
                  } else {
                    _selectedPeriod = now.year.toString();
                    _loadYearStatistics();
                  }
                });
              },
            ),
          ),
          const SizedBox(width: 16),
          TextButton(
            onPressed: () => _selectPeriod(),
            child: Text(_selectedPeriod),
          ),
        ],
      ),
    );
  }

  Future<void> _selectPeriod() async {
    if (_isMonthView) {
      final date = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
        initialDatePickerMode: DatePickerMode.year,
      );
      if (date != null) {
        setState(() {
          _selectedPeriod = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        });
        _loadMonthStatistics();
      }
    } else {
      final year = await showDialog<int>(
        context: context,
        builder: (context) {
          final currentYear = DateTime.now().year;
          return AlertDialog(
            title: const Text('Chọn năm'),
            content: SizedBox(
              width: 300,
              height: 300,
              child: YearPicker(
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
                selectedDate: DateTime(int.parse(_selectedPeriod)),
                onChanged: (date) {
                  Navigator.pop(context, date.year);
                },
              ),
            ),
          );
        },
      );
      if (year != null) {
        setState(() {
          _selectedPeriod = year.toString();
        });
        _loadYearStatistics();
      }
    }
  }

  Widget _buildMonthStatistics() {
    if (_monthStats == null) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSummaryCard(
            'Tổng thu',
            Formatters.formatCurrency(_monthStats!.totalIncome),
            Colors.green,
          ),
          const SizedBox(height: 16),
          _buildSummaryCard(
            'Tổng chi',
            Formatters.formatCurrency(_monthStats!.totalExpense),
            Colors.red,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: _buildDailyChart(_monthStats!.dailyStats),
          ),
          const SizedBox(height: 24),
          _buildUserStatsList(_monthStats!.userStats),
        ],
      ),
    );
  }

  Widget _buildYearStatistics() {
    if (_yearStats == null) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSummaryCard(
            'Tổng thu',
            Formatters.formatCurrency(_yearStats!.totalIncome),
            Colors.green,
          ),
          const SizedBox(height: 16),
          _buildSummaryCard(
            'Tổng chi',
            Formatters.formatCurrency(_yearStats!.totalExpense),
            Colors.red,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 300,
            child: _buildMonthlyChart(_yearStats!.monthlyStats),
          ),
          const SizedBox(height: 24),
          _buildUserStatsList(_yearStats!.userStats),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String amount, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(
              amount,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyChart(List<DailyStat> dailyStats) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: dailyStats.isEmpty
            ? 100
            : dailyStats.map((d) => d.dayIncome + d.dayExpense).reduce((a, b) => a > b ? a : b) * 1.2,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < dailyStats.length) {
                  return Text(
                    dailyStats[index].date.split('-')[2],
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: dailyStats.asMap().entries.map((entry) {
          final index = entry.key;
          final stat = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: stat.dayIncome,
                color: Colors.green,
                width: 8,
              ),
              BarChartRodData(
                toY: stat.dayExpense,
                color: Colors.red,
                width: 8,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMonthlyChart(List<MonthlyStat> monthlyStats) {
    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: monthlyStats.isEmpty
            ? 100
            : monthlyStats.map((m) => m.monthIncome + m.monthExpense).reduce((a, b) => a > b ? a : b) * 1.2,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < monthlyStats.length) {
                  return Text(
                    monthlyStats[index].month.split('-')[1],
                    style: const TextStyle(fontSize: 10),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: monthlyStats.asMap().entries.map((entry) {
          final index = entry.key;
          final stat = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: stat.monthIncome,
                color: Colors.green,
                width: 12,
              ),
              BarChartRodData(
                toY: stat.monthExpense,
                color: Colors.red,
                width: 12,
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildUserStatsList(List<UserStat> userStats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Thống kê theo thành viên',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ...userStats.map((stat) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(int.parse(stat.color.replaceFirst('#', '0xFF'))),
                  child: Text(
                    stat.username[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(stat.username),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Thu: ${Formatters.formatCurrency(stat.income)}'),
                    Text('Chi: ${Formatters.formatCurrency(stat.expense)}'),
                  ],
                ),
              ),
            )),
      ],
    );
  }
}
