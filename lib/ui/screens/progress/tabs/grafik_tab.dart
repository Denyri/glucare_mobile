import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/ui/screens/home/dashboard_screen.dart';

class GrafikTab extends ConsumerStatefulWidget {
  const GrafikTab({super.key});

  @override
  ConsumerState<GrafikTab> createState() => _GrafikTabState();
}

class _GrafikTabState extends ConsumerState<GrafikTab> {
  final PlanService _planService = PlanService();
  bool _isLoading = true;
  Map<String, dynamic>? _planData;
  String _selectedFilter = '7d';

  @override
  void initState() {
    super.initState();
    _fetchPlanData();
  }

  Future<void> _fetchPlanData() async {
    setState(() => _isLoading = true);
    try {
      final user = AuthService().currentUser;
      if (user != null) {
        final data = await _planService.getPlanData(user.uid);
        if (mounted) {
          setState(() {
            _planData = data;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Mengubah data daily (jam tidur, menit jalan, nutrisi) menjadi format grafik
  List<FlSpot> _getDailyLineSpots(List<Map<String, dynamic>> dailyList, String key) {
    if (dailyList.isEmpty) return const [];
    
    // Sortir berdasarkan day_index / day
    final sortedList = List<Map<String, dynamic>>.from(dailyList);
    sortedList.sort((a, b) => (a['day_index'] ?? a['day'] ?? 0).compareTo(b['day_index'] ?? b['day'] ?? 0));

    // Filter berdasarkan rentang waktu
    List<Map<String, dynamic>> filteredList = sortedList;
    if (_selectedFilter == '7d') {
      filteredList = sortedList.length > 7 ? sortedList.sublist(sortedList.length - 7) : sortedList;
    } else if (_selectedFilter == '30d') {
      filteredList = sortedList.length > 30 ? sortedList.sublist(sortedList.length - 30) : sortedList;
    }

    return filteredList.map((d) {
      final x = (d['day_index'] ?? d['day'] ?? 0) as num;
      final y = (d[key] ?? 0) as num;
      return FlSpot(x.toDouble(), y.toDouble());
    }).toList();
  }

  List<BarChartGroupData> _getDailyBarSpots(List<Map<String, dynamic>> dailyList, String key, {bool isBlue = true}) {
    if (dailyList.isEmpty) return const [];
    
    final sortedList = List<Map<String, dynamic>>.from(dailyList);
    sortedList.sort((a, b) => (a['day_index'] ?? a['day'] ?? 0).compareTo(b['day_index'] ?? b['day'] ?? 0));

    List<Map<String, dynamic>> filteredList = sortedList;
    if (_selectedFilter == '7d') {
      filteredList = sortedList.length > 7 ? sortedList.sublist(sortedList.length - 7) : sortedList;
    } else if (_selectedFilter == '30d') {
      filteredList = sortedList.length > 30 ? sortedList.sublist(sortedList.length - 30) : sortedList;
    }

    return filteredList.map((d) {
      final x = (d['day_index'] ?? d['day'] ?? 0) as num;
      final y = (d[key] ?? 0) as num;
      return BarChartGroupData(
        x: x.toInt(),
        barRods: [
          BarChartRodData(
            toY: y.toDouble(),
            color: isBlue ? const Color(0xFF2563EB) : const Color(0xFF10B981),
            width: 14,
            borderRadius: BorderRadius.circular(4),
          )
        ],
      );
    }).toList();
  }

  // Mengubah data glucose menjadi FlSpot
  List<FlSpot> _getGlucoseSpots(List<Map<String, dynamic>> glucoseList) {
    if (glucoseList.isEmpty) return const [];
    
    final sortedList = List<Map<String, dynamic>>.from(glucoseList);
    sortedList.sort((a, b) => (a['day_index'] ?? a['day'] ?? 0).compareTo(b['day_index'] ?? b['day'] ?? 0));

    List<Map<String, dynamic>> filteredList = sortedList;
    if (_selectedFilter == '7d') {
      final currentDay = (_planData?['day'] ?? 1) as num;
      filteredList = sortedList.where((g) {
        final d = (g['day_index'] ?? g['day'] ?? 1) as num;
        return d >= currentDay - 7;
      }).toList();
    } else if (_selectedFilter == '30d') {
      final currentDay = (_planData?['day'] ?? 1) as num;
      filteredList = sortedList.where((g) {
        final d = (g['day_index'] ?? g['day'] ?? 1) as num;
        return d >= currentDay - 30;
      }).toList();
    }

    return filteredList.map((d) {
      final x = (d['day_index'] ?? d['day'] ?? 0) as num;
      final y = (d['glucose_value'] ?? 0) as num;
      return FlSpot(x.toDouble(), y.toDouble());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: Center(child: CircularProgressIndicator(color: Color(0xFF2563EB))),
      );
    }

    if (_planData == null || _planData!['enrolled'] != true) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
        child: Column(
          children: [
            const Icon(Icons.bar_chart_rounded, size: 60, color: Color(0xFF94A3B8)),
            const SizedBox(height: 16),
            Text(
              'Grafik & Tren Kesehatan',
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B)),
            ),
            const SizedBox(height: 8),
            Text(
              'Aktifkan Program 90 Hari untuk memantau grafik visual progres Anda di sini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 13, color: const Color(0xFF64748B), height: 1.5),
            ),
          ],
        ),
      );
    }

    // Mengambil data dari backend
    final dailyListAsync = ref.watch(dailyTrackingProvider);
    final glucoseListAsync = ref.watch(glucoseTrackingProvider);

    return Column(
      children: [
        _buildTimeFilterBar(),
        const SizedBox(height: 20),

        // 1. Gula Darah Chart (Real Database)
        glucoseListAsync.when(
          data: (glucoseList) {
            final spots = _getGlucoseSpots(glucoseList);
            return _buildChartCard(
              title: 'Gula Darah Puasa',
              subtitle: 'Fluktuasi kadar gula (mg/dL)',
              icon: Icons.water_drop_rounded,
              iconBg: const Color(0xFFFEE2E2),
              iconColor: const Color(0xFFEF4444),
              chart: _buildLineChart(spots, const Color(0xFFEF4444)),
              isEmpty: spots.isEmpty,
            );
          },
          loading: () => const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator())),
          error: (_, __) => const SizedBox(),
        ),

        // 4. Tidur Chart (Bar - Real Database)
        dailyListAsync.when(
          data: (dailyList) {
            final spots = _getDailyBarSpots(dailyList, 'sleep_hours', isBlue: true);
            return _buildChartCard(
              title: 'Durasi Tidur',
              subtitle: 'Jam tidur harian',
              icon: Icons.bedtime_rounded,
              iconBg: const Color(0xFFE0E7FF),
              iconColor: const Color(0xFF4F46E5),
              chart: _buildBarChartWidget(spots),
              isEmpty: spots.isEmpty,
            );
          },
          loading: () => const SizedBox(),
          error: (_, __) => const SizedBox(),
        ),

        // 5. Jalan Kaki Chart (Bar - Real Database)
        dailyListAsync.when(
          data: (dailyList) {
            final spots = _getDailyBarSpots(dailyList, 'walking_minutes', isBlue: false);
            return _buildChartCard(
              title: 'Jalan Kaki',
              subtitle: 'Menit aktivitas harian',
              icon: Icons.directions_walk_rounded,
              iconBg: const Color(0xFFD1FAE5),
              iconColor: const Color(0xFF10B981),
              chart: _buildBarChartWidget(spots),
              isEmpty: spots.isEmpty,
            );
          },
          loading: () => const SizedBox(),
          error: (_, __) => const SizedBox(),
        ),

        // 6. Nutrisi Chart (Line - Real Database)
        dailyListAsync.when(
          data: (dailyList) {
            final spots = _getDailyLineSpots(dailyList, 'nutrition_score');
            return _buildChartCard(
              title: 'Skor Nutrisi',
              subtitle: 'Pemenuhan gizi harian',
              icon: Icons.restaurant_rounded,
              iconBg: const Color(0xFFFEF3C7),
              iconColor: const Color(0xFFF59E0B),
              chart: _buildLineChart(spots, const Color(0xFFF59E0B)),
              isEmpty: spots.isEmpty,
            );
          },
          loading: () => const SizedBox(),
          error: (_, __) => const SizedBox(),
        ),

        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildTimeFilterBar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(child: _buildFilterTab('7 Hari', '7d')),
          Expanded(child: _buildFilterTab('30 Hari', '30d')),
          Expanded(child: _buildFilterTab('Semua (90d)', 'all')),
        ],
      ),
    );
  }

  Widget _buildFilterTab(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required Widget chart,
    required bool isEmpty,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF1E293B))),
                    Text(subtitle, style: GoogleFonts.poppins(fontSize: 11, color: const Color(0xFF64748B))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: isEmpty
                ? Center(
                    child: Text(
                      'Belum ada data terekam',
                      style: GoogleFonts.poppins(color: const Color(0xFF94A3B8), fontSize: 13),
                    ),
                  )
                : chart,
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(List<FlSpot> spots, Color lineColor) {
    // Hindari crash jika spots cuma 1 (atau kosong) dengan menambahkan dummy fallback line
    final safeSpots = spots.isEmpty ? [const FlSpot(1, 0), const FlSpot(2, 0)] : (spots.length == 1 ? [spots.first, FlSpot(spots.first.x + 1, spots.first.y)] : spots);
    
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) => FlLine(color: const Color(0xFFF1F5F9), strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: 1,
              getTitlesWidget: (value, meta) {
                return Text('H${value.toInt()}', style: GoogleFonts.poppins(color: const Color(0xFF94A3B8), fontSize: 10));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                return Text(value.toInt().toString(), style: GoogleFonts.poppins(color: const Color(0xFF94A3B8), fontSize: 10));
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: safeSpots,
            isCurved: true,
            color: lineColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: lineColor.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChartWidget(List<BarChartGroupData> barGroups) {
    if (barGroups.isEmpty) return const SizedBox();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (double value, TitleMeta meta) {
                return Text('H${value.toInt()}', style: GoogleFonts.poppins(color: const Color(0xFF94A3B8), fontSize: 10));
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                return Text(value.toInt().toString(), style: GoogleFonts.poppins(color: const Color(0xFF94A3B8), fontSize: 10));
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) => FlLine(color: const Color(0xFFF1F5F9), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        barGroups: barGroups,
      ),
    );
  }
}
