import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/enums/view_status.dart';
import '../providers/analytics_provider.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    Provider.of<AnalyticsProvider>(context, listen: false).loadAnalyticsData(_startDate, _endDate);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Trends'),
          ],
        ),
        actions: [IconButton(icon: const Icon(Icons.calendar_today), onPressed: _selectDateRange)],
      ),
      body: Consumer<AnalyticsProvider>(
        builder: (context, provider, child) {
          if (provider.status == ViewStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.status == ViewStatus.failure) {
            return Center(child: Text('Error: ${provider.error}'));
          }

          if (provider.totalExpense == 0) {
            return const Center(child: Text('No expense data for selected period'));
          }

          return TabBarView(
            controller: _tabController,
            children: [_buildOverviewTab(provider), _buildTrendsTab(provider)],
          );
        },
      ),
    );
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _loadData();
    }
  }

  Widget _buildOverviewTab(AnalyticsProvider provider) {
    final data = provider.categoryBreakdown;
    final total = provider.totalExpense;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 300,
          child: PieChart(
            PieChartData(
              sections: data.entries.map((e) {
                final percentage = (e.value / total) * 100;
                return PieChartSectionData(
                  value: e.value,
                  title: '${percentage.toStringAsFixed(1)}%',
                  color: Colors.primaries[data.keys.toList().indexOf(e.key) % Colors.primaries.length],
                  radius: 100,
                  titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }).toList(),
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
        const SizedBox(height: 24),
        ...data.entries.map((e) {
          final percentage = (e.value / total) * 100;
          final color = Colors.primaries[data.keys.toList().indexOf(e.key) % Colors.primaries.length];
          return ListTile(
            leading: CircleAvatar(backgroundColor: color, radius: 8),
            title: Text(e.key),
            trailing: Text('${NumberFormat.currency(symbol: '₹').format(e.value)} (${percentage.toStringAsFixed(1)}%)'),
          );
        }),
      ],
    );
  }

  Widget _buildTrendsTab(AnalyticsProvider provider) {
    final data = provider.dailyTrend;
    final sortedKeys = data.keys.toList()..sort();

    if (sortedKeys.isEmpty) return const Center(child: Text('No data'));

    return Padding(
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: data.values.reduce((a, b) => a > b ? a : b) * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final date = sortedKeys[group.x.toInt()];
                return BarTooltipItem(
                  '${DateFormat('MMM d').format(date)}\n',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  children: [TextSpan(text: NumberFormat.currency(symbol: '₹').format(rod.toY))],
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < sortedKeys.length) {
                    if (index % (sortedKeys.length > 7 ? sortedKeys.length ~/ 7 : 1) == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(DateFormat('M/d').format(sortedKeys[index]), style: const TextStyle(fontSize: 10)),
                      );
                    }
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          barGroups: sortedKeys.asMap().entries.map((entry) {
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: data[entry.value]!,
                  color: Colors.blue,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
