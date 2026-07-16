import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:glucare_app/logic/services/plan_service.dart';

class StreakDetailScreen extends ConsumerStatefulWidget {
  const StreakDetailScreen({super.key});

  @override
  ConsumerState<StreakDetailScreen> createState() => _StreakDetailScreenState();
}

class _StreakDetailScreenState extends ConsumerState<StreakDetailScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  String _getMonthTitle(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return 'Kalender ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final streakInfoAsync = ref.watch(streakInfoProvider);
    final streakHistoryAsync = ref.watch(streakHistoryProvider(_selectedMonth));

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Color(0xFF1E3A8A)),
        title: Text(
          'Detail Streak',
          style: GoogleFonts.poppins(
            color: const Color(0xFF1E3A8A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(streakInfoProvider);
          ref.invalidate(streakHistoryProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: streakInfoAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(80),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Center(
            child: Text('Gagal memuat data', style: GoogleFonts.poppins()),
          ),
          data: (info) {
            final currentStreak = info['current_streak'] as int? ?? 0;
            final longestStreak = info['longest_streak'] as int? ?? 0;
            final freezeCount = info['freeze_count'] as int? ?? 0;
            final status = info['status'] as String? ?? 'broken';
            final hoursLeft = info['hours_until_break'] as int?;
            final isActive = status == 'active';
            final isAtRisk = status == 'at_risk';
            // Api berwarna & animasi saat status aktif ATAU memiliki streak > 0
            final isFireVibrant = isActive || currentStreak > 0;

            return Column(
              children: [
                const SizedBox(height: 24),

                // ── Fire Animation ─────────────────────────────────────────
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Builder(builder: (context) {
                      return Lottie.asset(
                        'assets/images/fire/fire.json',
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                        animate: false, // Statis berwarna (tanpa animasi)
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),

                // ── Streak Count ───────────────────────────────────────────
                Text(
                  '$currentStreak Hari',
                  style: GoogleFonts.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                Text(
                  'Streak Saat Ini',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: const Color(0xFF6B7280),
                  ),
                ),

                // ── At-Risk Warning ────────────────────────────────────────
                if (isAtRisk && hoursLeft != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF59E0B)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.access_time_rounded,
                            color: Color(0xFFF59E0B), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Streak hangus $hoursLeft jam lagi!',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF92400E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // ── Stats Row ──────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      _buildStatCard(
                        icon: Icons.emoji_events_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        bgColor: const Color(0xFFFEF3C7),
                        label: 'Terpanjang',
                        value: '$longestStreak hari',
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.ac_unit_rounded,
                        iconColor: const Color(0xFF3B82F6),
                        bgColor: const Color(0xFFEFF6FF),
                        label: 'Freeze Tersisa',
                        value: '$freezeCount / 3',
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        icon: Icons.local_fire_department_rounded,
                        iconColor: const Color(0xFFF97316),
                        bgColor: const Color(0xFFFFF7ED),
                        label: 'Status',
                        value: isActive
                            ? 'Aktif 🔥'
                            : isAtRisk
                                ? 'Bahaya ⚠️'
                                : 'Putus 💔',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Calendar Card ──────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _selectedMonth = DateTime(_selectedMonth.year,
                                      _selectedMonth.month - 1, 1);
                                });
                              },
                              icon: const Icon(Icons.chevron_left_rounded,
                                  color: Color(0xFF1E3A8A), size: 28),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            Text(
                              _getMonthTitle(_selectedMonth),
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF1F2937),
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _selectedMonth = DateTime(_selectedMonth.year,
                                      _selectedMonth.month + 1, 1);
                                });
                              },
                              icon: const Icon(Icons.chevron_right_rounded,
                                  color: Color(0xFF1E3A8A), size: 28),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // ── Legend ─────────────────────────────────────────
                        Row(
                          children: [
                            _buildLegendColor(const Color(0xFFF97316), 'Checkin'),
                            const SizedBox(width: 16),
                            _buildLegendColor(const Color(0xFF3B82F6), 'Freeze'),
                            const SizedBox(width: 16),
                            _buildLegendColor(const Color(0xFFF3F4F6), 'Absen'),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // ── Calendar Grid ──────────────────────────────────
                        streakHistoryAsync.when(
                          loading: () => const Center(
                              child: CircularProgressIndicator()),
                          error: (e, _) => Center(
                            child: Text('Gagal memuat kalender',
                                style: GoogleFonts.poppins(fontSize: 12)),
                          ),
                          data: (calendar) =>
                              _buildCalendarGrid(calendar),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ── Motivational Card ──────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events_rounded,
                            color: Colors.white, size: 40),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isActive ? 'Streak Aktif! 🔥' : 'Ayo Mulai Lagi! 💪',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isActive
                                    ? 'Pertahankan konsistensimu besok!'
                                    : 'Setiap hari adalah kesempatan baru.',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            );
          },
        ),
      ),
    ),
  );
}

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration:
                  BoxDecoration(color: bgColor, shape: BoxShape.circle),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 9,
                color: const Color(0xFF9CA3AF),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendColor(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
              fontSize: 10, color: const Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildCalendarGrid(List<Map<String, dynamic>> calendar) {
    // Urutkan kalender secara kronologis (dari tanggal 1 ke tanggal akhir bulan)
    final sorted = List<Map<String, dynamic>>.from(calendar);
    sorted.sort((a, b) => (a['date'] as String? ?? '').compareTo(b['date'] as String? ?? ''));
    const dayLabels = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];

    // Hitung offset kolom berdasarkan hari pertama (Minggu = 0, Senin = 1, ..., Sabtu = 6)
    int offset = 0;
    if (sorted.isNotEmpty) {
      final firstDateStr = sorted.first['date'] as String? ?? '';
      final firstDate = DateTime.tryParse(firstDateStr);
      if (firstDate != null) {
        offset = firstDate.weekday % 7;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header hari
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: dayLabels.map((d) {
            return SizedBox(
              width: 36,
              child: Center(
                child: Text(
                  d,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 8),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: offset + sorted.length,
          itemBuilder: (context, index) {
            if (index < offset) {
              return const SizedBox.shrink(); // Empty cell untuk alignment hari
            }

            final item = sorted[index - offset];
            final type = item['type'] as String? ?? 'missed';
            final dateStr = item['date'] as String? ?? '';
            final isToday = type == 'today';
            final isCheckin = type == 'checkin';
            final isFreeze = type == 'freeze_used';
            final isFuture = type == 'future';

            // Ambil tanggal (hari saja) untuk label
            String dayLabel = '';
            try {
              final parts = dateStr.split('-');
              if (parts.length == 3) dayLabel = parts[2];
            } catch (_) {}

            return _buildCalendarCell(
              dayLabel: dayLabel,
              isCheckin: isCheckin,
              isFreeze: isFreeze,
              isToday: isToday,
              isFuture: isFuture,
            );
          },
        ),
      ],
    );
  }

  Widget _buildCalendarCell({
    required String dayLabel,
    required bool isCheckin,
    required bool isFreeze,
    required bool isToday,
    required bool isFuture,
  }) {
    Color bg;
    Color textColor;

    if (isCheckin) {
      bg = const Color(0xFFF97316); // Warna oranye (warna api) tanpa logo api
      textColor = Colors.white;
    } else if (isFreeze) {
      bg = const Color(0xFF3B82F6); // Warna biru untuk freeze
      textColor = Colors.white;
    } else if (isFuture) {
      bg = const Color(0xFFF8FAFC);
      textColor = const Color(0xFFCBD5E1);
    } else {
      bg = isToday ? const Color(0xFFFEF3C7) : const Color(0xFFF3F4F6);
      textColor = isToday
          ? const Color(0xFF92400E)
          : const Color(0xFF9CA3AF);
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: isToday
            ? Border.all(color: const Color(0xFFF97316), width: 2)
            : null,
      ),
      child: Center(
        child: Text(
          dayLabel,
          style: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: (isToday || isCheckin || isFreeze)
                ? FontWeight.bold
                : FontWeight.normal,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
