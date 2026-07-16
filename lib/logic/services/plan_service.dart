import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final planDataProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final user = AuthService().currentUser;
  if (user == null || user.uid.isEmpty) return null;
  try {
    return await PlanService().getPlanData(user.uid);
  } catch (e) {
    return null;
  }
});

final dailyTrackingProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = AuthService().currentUser;
  if (user == null || user.uid.isEmpty) return [];
  try {
    return await PlanService().getDailyTracking(user.uid);
  } catch (e) {
    return [];
  }
});

final glucoseTrackingProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = AuthService().currentUser;
  if (user == null || user.uid.isEmpty) return [];
  try {
    return await PlanService().getGlucoseTracking(user.uid);
  } catch (e) {
    return [];
  }
});

class PlanRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void increment() => state++;
}

final planRefreshProvider = NotifierProvider<PlanRefreshNotifier, int>(() {
  return PlanRefreshNotifier();
});

class TodayCompletedNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void complete() {
    state = true;
  }
}

final todayCompletedProvider = NotifierProvider<TodayCompletedNotifier, bool>(() {
  return TodayCompletedNotifier();
});

// ─── Shared Daily Task State ──────────────────────────────────────────────────

class DailyTaskState {
  final bool sleep;
  final bool walk;
  final bool nutrition;
  final bool isSubmitted;
  final bool isSubmitting;

  const DailyTaskState({
    this.sleep = false,
    this.walk = false,
    this.nutrition = false,
    this.isSubmitted = false,
    this.isSubmitting = false,
  });

  bool get allDone => sleep && walk && nutrition;
  int get xpEarned => (sleep ? 40 : 0) + (walk ? 40 : 0) + (nutrition ? 40 : 0);

  DailyTaskState copyWith({
    bool? sleep,
    bool? walk,
    bool? nutrition,
    bool? isSubmitted,
    bool? isSubmitting,
  }) {
    return DailyTaskState(
      sleep: sleep ?? this.sleep,
      walk: walk ?? this.walk,
      nutrition: nutrition ?? this.nutrition,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class DailyTaskNotifier extends Notifier<DailyTaskState> {
  @override
  DailyTaskState build() => const DailyTaskState();

  /// Called once after plan data is loaded from backend
  void initFromBackend(Map<String, dynamic>? todayTracking) {
    if (todayTracking != null) {
      final sleep = todayTracking['sleep_hours'] != null;
      final walk = todayTracking['walking_minutes'] != null;
      final nutrition = todayTracking['nutrition_score'] != null;
      state = DailyTaskState(
        sleep: sleep,
        walk: walk,
        nutrition: nutrition,
        isSubmitted: sleep && walk && nutrition,
      );
    } else {
      state = const DailyTaskState();
    }
  }

  void toggleSleep() {
    if (state.isSubmitted || state.isSubmitting) return;
    state = state.copyWith(sleep: !state.sleep);
  }

  void toggleWalk() {
    if (state.isSubmitted || state.isSubmitting) return;
    state = state.copyWith(walk: !state.walk);
  }

  void toggleNutrition() {
    if (state.isSubmitted || state.isSubmitting) return;
    state = state.copyWith(nutrition: !state.nutrition);
  }

  /// Submit semua misi ke backend, lalu refresh streak
  Future<bool> submitAll({
    required String userId,
    required int day,
    required double sleepHours,
    required int walkMinutes,
    required double nutritionScore,
    required dynamic ref,
  }) async {
    if (state.isSubmitted || state.isSubmitting) return false;
    state = state.copyWith(isSubmitting: true);
    try {
      await PlanService().submitDailyTracking(
        userId: userId,
        day: day,
        sleepHours: state.sleep ? sleepHours : null,
        walkingMinutes: state.walk ? walkMinutes : null,
        nutritionScore: state.nutrition ? nutritionScore : null,
      );

      state = state.copyWith(
        isSubmitted: true,
        isSubmitting: false,
        sleep: true,
        walk: true,
        nutrition: true,
      );

      // Refresh streak providers → kalender streak otomatis update
      ref.invalidate(streakInfoProvider);
      ref.invalidate(streakHistoryProvider);
      ref.invalidate(planDataProvider);
      ref.read(todayCompletedProvider.notifier).complete();

      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false);
      rethrow;
    }
  }
}

final dailyTaskProvider =
    NotifierProvider<DailyTaskNotifier, DailyTaskState>(() {
  return DailyTaskNotifier();
});

class PlanService {
  static final PlanService _instance = PlanService._internal();
  factory PlanService() => _instance;
  PlanService._internal();

  // Endpoint uses AuthService.baseApiUrl
  String get baseUrl => '${AuthService.baseApiUrl}/plan';

  Future<Map<String, dynamic>> getPlanData(String userId) async {
    final url = Uri.parse('$baseUrl/$userId');
    final response = await http.get(url).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal memuat data plan');
    }
  }

  Future<void> enrollPlan({
    required String userId,
    required double sleepTargetHours,
    required int walkingTargetMinutes,
    required String nutritionGoal,
  }) async {
    final url = Uri.parse('$baseUrl/enroll');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'sleep_target_hours': sleepTargetHours,
        'walking_target_minutes': walkingTargetMinutes,
        'nutrition_goal': nutritionGoal,
      }),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal enroll program');
    }
  }

  Future<void> cancelPlan(String userId) async {
    final url = Uri.parse('$baseUrl/cancel');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId}),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal membatalkan program');
    }
  }

  Future<Map<String, dynamic>> submitDailyTracking({
    required String userId,
    required int day,
    double? sleepHours,
    int? walkingMinutes,
    double? nutritionScore,
  }) async {
    final url = Uri.parse('$baseUrl/daily');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'day': day,
        'sleep_hours': sleepHours,
        'walking_minutes': walkingMinutes,
        'nutrition_score': nutritionScore,
      }),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal menyimpan data harian');
    }
  }

  Future<Map<String, dynamic>> submitGlucoseTracking({
    required String userId,
    required int day,
    required double glucoseValue,
  }) async {
    final url = Uri.parse('$baseUrl/glucose');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'day': day,
        'glucose_value': glucoseValue,
      }),
    ).timeout(const Duration(seconds: 5));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal menyimpan data gula darah');
    }
  }

  Future<Map<String, dynamic>> runAssessment(String userId, int days) async {
    final endpoint = days == 30 ? 'assessment30' : 'assessment90';
    final url = Uri.parse('$baseUrl/$endpoint');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['message'] ?? 'Gagal menjalankan evaluasi');
    }
  }

  Future<List<Map<String, dynamic>>> getDailyTracking(String userId) async {
    final url = Uri.parse('$baseUrl/tracking/daily/$userId');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['data'] ?? []);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getGlucoseTracking(String userId) async {
    final url = Uri.parse('$baseUrl/tracking/glucose/$userId');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['data'] ?? []);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getAnalysisHistory(String userId) async {
    final url = Uri.parse('${AuthService.baseApiUrl}/ai/history/$userId');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body) ?? []);
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getAiEvaluations(String userId) async {
    final url = Uri.parse('$baseUrl/evaluations/$userId');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['data'] ?? []);
    }
    return [];
  }
}

// ─── Streak Service ──────────────────────────────────────────────────────────

class StreakService {
  static final StreakService _instance = StreakService._internal();
  factory StreakService() => _instance;
  StreakService._internal();

  String get baseUrl => '${AuthService.baseApiUrl}/streak';

  Future<Map<String, dynamic>> getStreakInfo(String userId) async {
    final url = Uri.parse('$baseUrl/$userId');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return Map<String, dynamic>.from(body['data'] ?? {});
    }
    return {};
  }

  Future<List<Map<String, dynamic>>> getStreakHistory(
      String userId, {bool month = true, int days = 30, int? year, int? monthNum}) async {
    String query = 'month=$month&days=$days';
    if (year != null) query += '&year=$year';
    if (monthNum != null) query += '&m=$monthNum';
    final url = Uri.parse('$baseUrl/$userId/history?$query');
    final response = await http.get(url).timeout(const Duration(seconds: 5));
    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(body['data']['calendar'] ?? []);
    }
    return [];
  }
}

// Provider: info streak (current_streak, freeze_count, status, dll)
final streakInfoProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final user = AuthService().currentUser;
  if (user == null || user.uid.isEmpty) return {};
  try {
    return await StreakService().getStreakInfo(user.uid);
  } catch (e) {
    return {};
  }
});

// Provider: kalender riwayat streak bulan tertentu (Opsi A dengan navigasi bulan)
final streakHistoryProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, DateTime>((ref, targetMonth) async {
  final user = AuthService().currentUser;
  if (user == null || user.uid.isEmpty) return [];
  try {
    return await StreakService().getStreakHistory(
      user.uid,
      month: true,
      year: targetMonth.year,
      monthNum: targetMonth.month,
    );
  } catch (e) {
    return [];
  }
});

