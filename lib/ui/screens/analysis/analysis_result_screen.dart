import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/ui/screens/home/dashboard_screen.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/logic/providers/auth_provider.dart';
import 'package:glucare_app/logic/services/notification_service.dart';
import 'package:glucare_app/logic/services/plan_service.dart';
import 'package:glucare_app/core/constants/app_colors.dart';

class AnalysisResultScreen extends ConsumerStatefulWidget {
  final int? gulaDarah;
  final double? berat;
  final double? tinggi;

  const AnalysisResultScreen({
    super.key,
    this.gulaDarah,
    this.berat,
    this.tinggi,
  });

  @override
  ConsumerState<AnalysisResultScreen> createState() => _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends ConsumerState<AnalysisResultScreen> {
  bool _isLoading = true;
  int? _aiScore;
  String _riskLevel = "Normal";
  String _cta = "Jaga pola makan dan aktivitas fisik dengan konsisten.";
  String? _insight;
  Map<String, dynamic>? _pastArgs;
  Map<String, dynamic>? _uiDataCache;
  List<dynamic>? _predictProbaCache;

  bool _hasInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasInit) return;
    _hasInit = true;

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['isHistoryItem'] == true) {
      final historyData = args['historyData'] as Map<String, dynamic>;
      final type = historyData['mode'] == 'clinical' ? 'lab' : 'questionnaire';
      
      if (historyData['aiResult'] != null) {
        _extractScoreFromAiResponse({'aiResult': historyData['aiResult']}, type == 'lab');
      } else {
        final score = historyData['score'] as int? ?? 0;
        _aiScore = score;
        if (score >= 60) {
          _riskLevel = "Diabetes";
        } else if (score >= 30) _riskLevel = "Prediabetes";
        else _riskLevel = "Normal";
      }

      Map<String, dynamic> generatedArgs = {
        'isPast': true,
        'isLab': type == 'lab',
        'isKuesioner': type != 'lab',
      };
      if (type == 'lab') {
        generatedArgs.addAll(historyData);
      } else {
        generatedArgs['answers'] = [
          '',
          historyData['riwayat_keluarga'] == 'Ya, kakek/nenek' || historyData['riwayat_keluarga'] == 'Ya, orang tua' ? 'Ada' : 'Tidak ada',
          historyData['olahraga']?.toString() ?? '',
          historyData['makanan_manis']?.toString() ?? '',
          historyData['lingkar_pinggang']?.toString() ?? '',
          '', '', 
          historyData['tingkat_stress'] == 'Ya' ? 'Tinggi' : 'Rendah',
        ];
        generatedArgs['usia'] = int.tryParse(historyData['usia']?.toString().split('-')[0] ?? '0') ?? 0;
      }
      
      _pastArgs = generatedArgs;
      _isLoading = false;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performAnalysisAndSave();
      });
    }
  }

  void _extractScoreFromAiResponse(Map<String, dynamic> response, bool isLab) {
    debugPrint("AI Response: $response");
    try {
      final aiResult = response['aiResult'];
      final uiData = response['ui_data'];
      
      if (aiResult != null && aiResult is Map && aiResult['predict_proba'] != null) {
        final proba = aiResult['predict_proba'] as List;
        if (proba.isNotEmpty && proba[0] is List) {
           _predictProbaCache = proba[0];
        } else {
           _predictProbaCache = proba;
        }
      }
      
      if (uiData != null && uiData is Map) {
         _uiDataCache = Map<String, dynamic>.from(uiData);
         _aiScore = (uiData['score'] as num?)?.toInt() ?? 25;
         _riskLevel = uiData['riskLevel']?.toString() ?? "Normal";
         _cta = uiData['cta']?.toString() ?? _cta;
         _insight = uiData['insight']?.toString();
      } else if (aiResult != null && aiResult is Map) {
         _cta = aiResult['cta'] ?? _cta;
         _insight = aiResult['insight']?.toString() ?? aiResult['explanation']?.toString();
         
         if (isLab) {
            // 1. Parse predict_proba array
            if (aiResult['predict_proba'] != null) {
               final proba = aiResult['predict_proba'] as List;
               List actualProba = proba;
               if (proba.isNotEmpty && proba[0] is List) {
                 actualProba = proba[0];
               }
               if (actualProba.length >= 3) {
                  _aiScore = (((actualProba[1] as num) + (actualProba[2] as num)) * 100).round();
               }
            }

            // 2. Parse prediction class
            if (_aiScore != null) {
               if (_aiScore! >= 60) _riskLevel = "Diabetes";
               else if (_aiScore! >= 30) _riskLevel = "Prediabetes";
               else _riskLevel = "Normal";
            } else {
               final pred = aiResult['prediction']?.toString().toLowerCase() ?? '';
               if (pred.contains('diabetes') && !pred.contains('pre')) _riskLevel = 'Diabetes';
               else if (pred.contains('prediabetes') || pred == '1' || pred == '[1]') _riskLevel = 'Prediabetes';
               else if (pred == '2' || pred == '[2]') _riskLevel = 'Diabetes';
               else if (aiResult['risk_level'] != null) _riskLevel = aiResult['risk_level'];
               else _riskLevel = 'Normal';
            }

            if (_aiScore == null) {
                if (_riskLevel == "Diabetes" || _riskLevel == "high") {
                  _aiScore = 85;
                } else if (_riskLevel == "Prediabetes" || _riskLevel == "medium") _aiScore = 55;
                else _aiScore = 25;
            }
         } else {
             _riskLevel = aiResult['risk_level'] ?? "Normal";
             if (_riskLevel == "Diabetes" || _riskLevel == "high") {
                _aiScore = 85;
                _riskLevel = "Diabetes";
             } else if (_riskLevel == "Prediabetes" || _riskLevel == "medium") {
                _aiScore = 55;
                _riskLevel = "Prediabetes";
             } else {
                _aiScore = 25;
                _riskLevel = "Normal";
             }
         }
      }
    } catch (e) {
      debugPrint("Error extracting score: $e");
    }
  }

  Future<void> _performAnalysisAndSave() async {
    final startTime = DateTime.now();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    try {
      final authService = AuthService();

      if (args != null) {
        debugPrint("[AnalysisResult] args received: $args");
        if (args['isPast'] == true) {
          final latest = await ref.read(latestAnalysisProvider.future);
          if (latest != null) {
             final type = latest['type'];
             final data = latest['data'] as Map<String, dynamic>;
             
             if (latest['ai_result'] != null) {
               _extractScoreFromAiResponse(latest['ai_result'], type == 'lab');
             } else {
               // Fallback just in case
               final score = data['score'] as int? ?? 0;
               _aiScore = score;
               if (score >= 60) {
                 _riskLevel = "Diabetes";
               } else if (score >= 30) _riskLevel = "Prediabetes";
               else _riskLevel = "Normal";
             }

             Map<String, dynamic> generatedArgs = {
                'isPast': true,
                'isLab': type == 'lab',
                'isKuesioner': type != 'lab',
             };
             if (type == 'lab') {
                generatedArgs.addAll(data);
             } else {
                generatedArgs['answers'] = [
                   '',
                   data['riwayat_keluarga'] == 'Ya, kakek/nenek' || data['riwayat_keluarga'] == 'Ya, orang tua' ? 'Ada' : 'Tidak ada',
                   data['olahraga']?.toString() ?? '',
                   data['makanan_manis']?.toString() ?? '',
                   data['lingkar_pinggang']?.toString() ?? '',
                   '', '', 
                   data['tingkat_stress'] == 'Ya' ? 'Tinggi' : 'Rendah',
                ];
                generatedArgs['usia'] = int.tryParse(data['usia']?.toString().split('-')[0] ?? '0') ?? 0;
             }
             if (mounted) {
                setState(() {
                   _pastArgs = generatedArgs;
                });
             }
          }
        } else if (args['isKuesioner'] == true) {
          final aiResponse = await authService.getQuestionnairePrediction(
            bmiCategory: args['bmi_category'] as int? ?? 0,
            waistCategory: args['waist_category'] as int? ?? 0,
            hypertension: args['hypertension'] as int? ?? 0,
            overweightHistory: args['overweight_history'] as int? ?? 0,
          );
          _extractScoreFromAiResponse(aiResponse, false);
        } else if (args['isLab'] == true) {
          final aiResponse = await authService.getClinicalPrediction(
            gulaDarahPuasa: (args['gula_darah_puasa'] as num?)?.toInt() ?? 108,
            beratBadan: (args['berat_badan'] as num?)?.toDouble() ?? 72.0,
            tinggiBadan: (args['tinggi_badan'] as num?)?.toDouble() ?? 168.0,
            lingkarPinggang: (args['lingkar_pinggang'] as num?)?.toDouble() ?? 85.0,
            hdl: (args['hdl'] as num?)?.toDouble() ?? 50.0,
            trigliserida: (args['trigliserida'] as num?)?.toDouble() ?? 150.0,
            sistolik: (args['tekanan_sistolik'] as num?)?.toDouble() ?? 120.0,
            diastolik: (args['tekanan_diastolik'] as num?)?.toDouble() ?? 80.0,
            riwayatKeluarga: 'Tidak ada',
            riwayatDiabetes: 'Tidak ada',
            usia: args['usia'] as int? ?? 30,
          );

          _extractScoreFromAiResponse(aiResponse, true);
        }
      }
      ref.invalidate(latestLabResultProvider);
      ref.invalidate(latestAnalysisProvider);

      if (args != null && args['isPast'] != true) {
        await NotificationService().showNotification(
          id: 2,
          title: 'Analisis Selesai',
          body: 'Hasil analisis kesehatanmu sudah keluar. Cek skor risikomu sekarang!',
        );
      }
    } catch (e) {
      debugPrint("Error saving assessment to backend: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Analisis AI gagal: $e"),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }

    final isHistoryOrPast = args != null && (args['isHistoryItem'] == true || args['isPast'] == true);
    if (!isHistoryOrPast) {
      final elapsed = DateTime.now().difference(startTime);
      final remaining = const Duration(milliseconds: 4000) - elapsed;
      if (remaining > Duration.zero) {
        await Future.delayed(remaining);
      }
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const _AILoadingView();
    }

    final routeArgs = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final args = _pastArgs ?? routeArgs;

    final planDataAsync = ref.watch(planDataProvider);
    final isEnrolled = planDataAsync.maybeWhen(
      data: (data) => data != null && data['enrolled'] == true,
      orElse: () => false,
    );
    
    int score = _aiScore ?? 0;
    String riskLevel = _riskLevel;

    final isKuesioner = args?['isKuesioner'] == true;
    
    List<Map<String, dynamic>> faktorRisiko = [];
    double bmi = 0.0;
    int gulaDarah = 0;

    String riskStatus = 'Rendah';
    String riskDescription = 'Normal / Aman';
    Color riskColor = const Color(0xFF10B981); // Green

    if (_uiDataCache != null) {
       riskStatus = _uiDataCache!['riskStatus'] ?? riskStatus;
       riskDescription = _uiDataCache!['riskDescription'] ?? riskDescription;
       
       String hexColor = _uiDataCache!['riskColor']?.toString() ?? "0xFF10B981";
       if (hexColor.startsWith("0xFF") || hexColor.startsWith("#")) {
          hexColor = hexColor.replaceAll("#", "0xFF");
          riskColor = Color(int.parse(hexColor));
       }
       
       if (_uiDataCache!['faktorRisiko'] != null) {
          faktorRisiko = List<Map<String, dynamic>>.from(_uiDataCache!['faktorRisiko']);
       }

       if (!isKuesioner) {
           final gdpVal = (args?['gula_darah_puasa'] as num?)?.toDouble() ?? widget.gulaDarah?.toDouble() ?? 0.0;
           final beratVal = (args?['berat_badan'] as num?)?.toDouble() ?? widget.berat ?? 0.0;
           final tinggiVal = (args?['tinggi_badan'] as num?)?.toDouble() ?? widget.tinggi ?? 0.0;
           
           final tinggiM = tinggiVal / 100;
           bmi = tinggiM > 0 ? beratVal / (tinggiM * tinggiM) : 0.0;
           gulaDarah = gdpVal.toInt();
       }
    } else {
       // OLD LOGIC FALLBACK
       if (isKuesioner) {
          final bmiCat = args?['bmi_category'] as int? ?? 0;
          final waistCat = args?['waist_category'] as int? ?? 0;
          final hyper = args?['hypertension'] as int? ?? 0;
          final owHist = args?['overweight_history'] as int? ?? 0;
          
          if (bmiCat == 1) faktorRisiko.add({'text': 'Kategori BMI Overweight', 'isWarning': true});
          if (bmiCat == 2) faktorRisiko.add({'text': 'Kategori BMI Obesitas', 'isWarning': true});
          if (waistCat == 1) faktorRisiko.add({'text': 'Lingkar pinggang berisiko', 'isWarning': true});
          if (hyper == 1) faktorRisiko.add({'text': 'Memiliki hipertensi', 'isWarning': true});
          if (owHist == 1) faktorRisiko.add({'text': 'Ada riwayat kelebihan berat badan', 'isWarning': true});

          if (faktorRisiko.isEmpty) faktorRisiko.add({'text': 'Gaya hidup relatif sehat', 'isWarning': false});
          
       } else {
          final gdpVal = (args?['gula_darah_puasa'] as num?)?.toDouble() ?? widget.gulaDarah?.toDouble() ?? 0.0;
          final beratVal = (args?['berat_badan'] as num?)?.toDouble() ?? widget.berat ?? 0.0;
          final tinggiVal = (args?['tinggi_badan'] as num?)?.toDouble() ?? widget.tinggi ?? 0.0;
          final hdlVal = (args?['hdl'] as num?)?.toDouble() ?? 0.0;
          final tgVal = (args?['trigliserida'] as num?)?.toDouble() ?? 0.0;
          final sistolikVal = (args?['tekanan_sistolik'] as num?)?.toDouble() ?? 0.0;
          final diastolikVal = (args?['tekanan_diastolik'] as num?)?.toDouble() ?? 0.0;
          
          final tinggiM = tinggiVal / 100;
          bmi = tinggiM > 0 ? beratVal / (tinggiM * tinggiM) : 0.0;
          final tgHdl = hdlVal > 0 ? tgVal / hdlVal : 0.0;

          if (gdpVal >= 126) {
            faktorRisiko.add({'text': 'Gula Darah Puasa (${gdpVal.toInt()} mg/dL) mengindikasikan level Diabetes.', 'isWarning': true});
          } else if (gdpVal >= 100) faktorRisiko.add({'text': 'Gula Darah Puasa (${gdpVal.toInt()} mg/dL) berada di zona Prediabetes.', 'isWarning': true});
          
          if (bmi >= 27.5) {
            faktorRisiko.add({'text': 'Kategori BMI Obesitas (${bmi.toStringAsFixed(1)}) meningkatkan risiko metabolik secara signifikan.', 'isWarning': true});
          } else if (bmi >= 23) faktorRisiko.add({'text': 'Kategori BMI Overweight (${bmi.toStringAsFixed(1)}) memicu risiko metabolik.', 'isWarning': true});
          
          if (tgHdl >= 3) faktorRisiko.add({'text': 'Rasio TG/HDL tinggi (${tgHdl.toStringAsFixed(1)}) mengindikasikan kemungkinan resistensi insulin.', 'isWarning': true});
          if (sistolikVal >= 130 || diastolikVal >= 85) faktorRisiko.add({'text': 'Tekanan darah (${sistolikVal.toInt()}/${diastolikVal.toInt()} mmHg) berada di atas rentang optimal.', 'isWarning': true});
          
          final lingkarPinggang = (args?['lingkar_pinggang'] as num?)?.toDouble() ?? 85.0;
          if (lingkarPinggang > 90) faktorRisiko.add({'text': 'Lingkar pinggang (${lingkarPinggang.toInt()} cm) berisiko tinggi.', 'isWarning': true});

          if (faktorRisiko.isEmpty) faktorRisiko.add({'text': 'Tidak ada parameter klinis spesifik yang memicu risiko tinggi.', 'isWarning': false});

          gulaDarah = gdpVal.toInt();
       }

       if (riskLevel == 'Diabetes' || riskLevel == 'high' || riskLevel.toLowerCase() == 'tinggi') {
         riskStatus = 'Tinggi';
         riskDescription = 'Indikasi Diabetes';
         riskColor = const Color(0xFFEF4444); // Red
       } else if (riskLevel == 'Prediabetes' || riskLevel == 'medium' || riskLevel.toLowerCase() == 'sedang') {
         riskStatus = 'Sedang';
         riskDescription = 'Indikasi Prediabetes';
         riskColor = const Color(0xFFF59E0B); // Orange
       }
    }

    String insightText = _insight ?? (_uiDataCache?['insight']?.toString() ?? '');
    if (insightText.isEmpty) {
      if (riskStatus == 'Tinggi') {
        insightText = "Analisis AI mendeteksi parameter yang mengarah pada intoleransi glukosa atau diabetes. Intervensi gaya hidup terstruktur dan pendampingan rutin disarankan untuk mengendalikan glukosa darah.";
      } else if (riskStatus == 'Sedang') {
        insightText = "Analisis AI mendeteksi tanda dini resistensi insulin (Prediabetes). Anda berada di fase emas: dengan Program 90 Hari menjaga pola tidur, aktivitas fisik, dan nutrisi, kadar gula darah sangat berpeluang kembali normal.";
      } else {
        insightText = "Analisis AI menunjukkan metabolisme glukosa dan parameter kesehatan Anda dalam rentang optimal. Pertahankan gaya hidup sehat untuk pencegahan jangka panjang.";
      }
    }

    List<Map<String, dynamic>> clinicalBreakdown = [];
    if (!isKuesioner) {
       final gdpVal = (args?['gula_darah_puasa'] as num?)?.toDouble() ?? (args?['glucose_fasting'] as num?)?.toDouble() ?? widget.gulaDarah?.toDouble() ?? 0.0;
       final hdlVal = (args?['hdl'] as num?)?.toDouble() ?? 0.0;
       final tgVal = (args?['trigliserida'] as num?)?.toDouble() ?? (args?['triglycerides'] as num?)?.toDouble() ?? 0.0;
       final sistolikVal = (args?['tekanan_sistolik'] as num?)?.toDouble() ?? (args?['bp_systolic'] as num?)?.toDouble() ?? 0.0;
       final diastolikVal = (args?['tekanan_diastolik'] as num?)?.toDouble() ?? (args?['bp_diastolic'] as num?)?.toDouble() ?? 0.0;
       final beratVal = (args?['berat_badan'] as num?)?.toDouble() ?? (args?['berat'] as num?)?.toDouble() ?? widget.berat ?? 0.0;
       final tinggiVal = (args?['tinggi_badan'] as num?)?.toDouble() ?? (args?['tinggi'] as num?)?.toDouble() ?? widget.tinggi ?? 0.0;
       final lingkarPinggang = (args?['lingkar_pinggang'] as num?)?.toDouble() ?? (args?['waist_cm'] as num?)?.toDouble() ?? 0.0;

       final tinggiM = tinggiVal / 100;
       final calcBmi = (args?['bmi'] as num?)?.toDouble() ?? (tinggiM > 0 ? beratVal / (tinggiM * tinggiM) : 0.0);
       final calcTgHdl = (args?['tg_hdl_ratio'] as num?)?.toDouble() ?? (hdlVal > 0 ? tgVal / hdlVal : 0.0);
       final calcMap = (args?['map_pressure'] as num?)?.toDouble() ?? (sistolikVal > 0 && diastolikVal > 0 ? (2 * diastolikVal + sistolikVal) / 3.0 : 0.0);

       // 1. Gula Darah Puasa
       String gdpStatus = 'Normal';
       Color gdpColor = const Color(0xFF10B981);
       if (gdpVal >= 126) {
         gdpStatus = 'Tinggi';
         gdpColor = const Color(0xFFEF4444);
       } else if (gdpVal >= 100) {
         gdpStatus = 'Prediabetes';
         gdpColor = const Color(0xFFF59E0B);
       }
       if (gdpVal > 0) {
         clinicalBreakdown.add({
           'name': 'Gula Darah Puasa',
           'status': gdpStatus,
           'color': gdpColor,
           'value': '${gdpVal.toInt()} mg/dL',
           'valueNum': '${gdpVal.toInt()}',
           'valueUnit': 'mg/dL',
           'icon': Icons.water_drop_rounded,
         });
       }

       // 2. HDL
       String hdlStatus = 'Baik';
       Color hdlColor = const Color(0xFF10B981);
       if (hdlVal > 0 && hdlVal < 45) {
         hdlStatus = 'Rendah';
         hdlColor = const Color(0xFFF59E0B);
       }
       if (hdlVal > 0) {
         clinicalBreakdown.add({
           'name': 'HDL (Kolesterol Baik)',
           'status': hdlStatus,
           'color': hdlColor,
           'value': '${hdlVal.toInt()} mg/dL',
           'valueNum': '${hdlVal.toInt()}',
           'valueUnit': 'mg/dL',
           'icon': Icons.health_and_safety_rounded,
         });
       }

       // 3. Trigliserida
       String tgStatus = 'Normal';
       Color tgColor = const Color(0xFF10B981);
       if (tgVal >= 200) {
         tgStatus = 'Sangat Tinggi';
         tgColor = const Color(0xFFEF4444);
       } else if (tgVal >= 150) {
         tgStatus = 'Perlu Diperhatikan';
         tgColor = const Color(0xFFF59E0B);
       }
       if (tgVal > 0) {
         clinicalBreakdown.add({
           'name': 'Trigliserida',
           'status': tgStatus,
           'color': tgColor,
           'value': '${tgVal.toInt()} mg/dL',
           'valueNum': '${tgVal.toInt()}',
           'valueUnit': 'mg/dL',
           'icon': Icons.opacity_rounded,
         });
       }

       // 4. Rasio TG/HDL
       String tgHdlStatus = 'Normal';
       Color tgHdlColor = const Color(0xFF10B981);
       if (calcTgHdl >= 3.5) {
         tgHdlStatus = 'Berisiko';
         tgHdlColor = const Color(0xFFEF4444);
       } else if (calcTgHdl >= 2.0) {
         tgHdlStatus = 'Sedang';
         tgHdlColor = const Color(0xFFF59E0B);
       }
       if (calcTgHdl > 0) {
         clinicalBreakdown.add({
           'name': 'Rasio TG/HDL',
           'status': tgHdlStatus,
           'color': tgHdlColor,
           'value': calcTgHdl.toStringAsFixed(1),
           'valueNum': calcTgHdl.toStringAsFixed(1),
           'valueUnit': '',
           'icon': Icons.analytics_rounded,
         });
       }

       // 5. Tekanan Darah
       String tdStatus = 'Normal';
       Color tdColor = const Color(0xFF10B981);
       if (sistolikVal >= 140 || diastolikVal >= 90) {
         tdStatus = 'Hipertensi';
         tdColor = const Color(0xFFEF4444);
       } else if (sistolikVal >= 120 || diastolikVal >= 80) {
         tdStatus = 'Pra-Hipertensi';
         tdColor = const Color(0xFFF59E0B);
       }
       if (sistolikVal > 0 && diastolikVal > 0) {
         clinicalBreakdown.add({
           'name': 'Tekanan Darah',
           'status': tdStatus,
           'color': tdColor,
           'value': '${sistolikVal.toInt()}/${diastolikVal.toInt()} mmHg',
           'valueNum': '${sistolikVal.toInt()}/${diastolikVal.toInt()}',
           'valueUnit': 'mmHg',
           'icon': Icons.favorite_rounded,
         });
       }

       // 6. Tekanan Arteri Rata²
       String mapStatus = 'Normal';
       Color mapColor = const Color(0xFF10B981);
       if (calcMap > 100 || calcMap < 70) {
         mapStatus = 'Perlu Diperhatikan';
         mapColor = const Color(0xFFF59E0B);
       }
       if (calcMap > 0) {
         clinicalBreakdown.add({
           'name': 'Tekanan Arteri Rata²',
           'status': mapStatus,
           'color': mapColor,
           'value': '${calcMap.round()} mmHg',
           'valueNum': '${calcMap.round()}',
           'valueUnit': 'mmHg',
           'icon': Icons.speed_rounded,
         });
       }

       // 7. BMI
       String bmiStatus = 'Normal';
       Color bmiColor = const Color(0xFF10B981);
       if (calcBmi >= 27.5) {
         bmiStatus = 'Obesitas';
         bmiColor = const Color(0xFFEF4444);
       } else if (calcBmi >= 23) {
         bmiStatus = 'Overweight';
         bmiColor = const Color(0xFFF59E0B);
       }
       if (calcBmi > 0) {
         clinicalBreakdown.add({
           'name': 'BMI',
           'status': bmiStatus,
           'color': bmiColor,
           'value': calcBmi.toStringAsFixed(1),
           'valueNum': calcBmi.toStringAsFixed(1),
           'valueUnit': '',
           'icon': Icons.monitor_weight_rounded,
         });
       }

       // 8. Lingkar Pinggang
       String lpStatus = 'Normal';
       Color lpColor = const Color(0xFF10B981);
       if (lingkarPinggang > 90) {
         lpStatus = 'Tinggi';
         lpColor = const Color(0xFFEF4444);
       } else if (lingkarPinggang > 80 && (args?['gender'] == 'Perempuan')) {
         lpStatus = 'Tinggi';
         lpColor = const Color(0xFFEF4444);
       }
       if (lingkarPinggang > 0) {
         clinicalBreakdown.add({
           'name': 'Lingkar Pinggang',
           'status': lpStatus,
           'color': lpColor,
           'value': '${lingkarPinggang.toInt()} cm',
           'valueNum': '${lingkarPinggang.toInt()}',
           'valueUnit': 'cm',
           'icon': Icons.straighten_rounded,
         });
       }
    }

    String rekomendasiText = _uiDataCache?['recommendation']?.toString() ?? '';
    if (rekomendasiText.isEmpty && !isKuesioner) {
      if (riskStatus == 'Tinggi') {
        rekomendasiText = "Berdasarkan hasil ini, Program 90 Hari GluCare akan difokuskan pada perbaikan sensitivitas insulin dan regulasi glukosa darah melalui aktivitas fisik bertahap serta pengendalian pola makan untuk menurunkan gula darah dan lingkar pinggang secara terukur.";
      } else if (riskStatus == 'Sedang') {
        rekomendasiText = "Berdasarkan hasil ini, Program 90 Hari akan difokuskan pada peningkatan rutin berjalan kaki dan pola makan seimbang untuk mengembalikan sensitivitas insulin dan menurunkan parameter borderline secara bertahap.";
      } else {
        rekomendasiText = "Berdasarkan hasil ini, Program 90 Hari akan difokuskan pada pemeliharaan kebiasaan aktif harian, pola makan nutrisi seimbang, dan kebugaran tubuh agar kondisi normal ini tetap terjaga dalam jangka panjang.";
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: _buildNewMockupAppBar(context),
            ),
            Expanded(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                      child: Column(
                        children: [
                          _buildMockupScoreCard(score, riskStatus, riskDescription, riskColor, insightText),
                          const SizedBox(height: 20),
                          _buildProbabilitasAICard(args),
                          const SizedBox(height: 20),
                          _buildSummaryCard(_getStandardFactorsList(isKuesioner, clinicalBreakdown, args, bmi, gulaDarah), insightText),
                          const SizedBox(height: 24),
                          _buildMockupRecommendationAndCTA(rekomendasiText, score, riskStatus, riskColor, bmi, gulaDarah, args, isEnrolled),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getStandardFactorsList(bool isKuesioner, List<Map<String, dynamic>> clinicalBreakdown, Map<String, dynamic>? args, double bmi, int gulaDarah) {
    if (!isKuesioner && clinicalBreakdown.isNotEmpty) {
      return clinicalBreakdown;
    }
    List<Map<String, dynamic>> list = [];
    
    // 1. Gula Darah
    String gdpStatus = 'Terjaga';
    String gdpValue = 'Normal';
    if (_riskLevel == 'Tinggi' || _riskLevel == 'high' || gulaDarah >= 126) {
      gdpStatus = 'Berisiko Tinggi';
      gdpValue = 'Perlu Perhatian Medis';
    } else if (_riskLevel == 'Prediabetes' || _riskLevel == 'medium' || gulaDarah >= 100) {
      gdpStatus = 'Waspada';
      gdpValue = 'Indikasi Prediabetes';
    }
    list.add({'name': 'Potensi Gula Darah', 'status': gdpStatus, 'value': gdpValue});

    // 2. Lingkar Pinggang
    String lpStatus = 'Aman';
    String lpValue = 'Ideal';
    final lpVal = (args?['lingkar_pinggang'] as num?)?.toDouble() ?? 85.0;
    final waistCat = args?['waist_category'] as int? ?? 0;
    if (waistCat == 1 || lpVal > 90 || _riskLevel == 'Tinggi' || _riskLevel == 'high') {
      lpStatus = 'Berisiko';
      lpValue = 'Di Atas Normal';
    }
    list.add({'name': 'Kondisi Lingkar Pinggang', 'status': lpStatus, 'value': lpValue});

    // 3. BMI (Berat Badan)
    String bmiStatus = 'Ideal';
    String bmiValue = 'Sehat';
    final bmiCat = args?['bmi_category'] as int? ?? 0;
    if (bmiCat == 2 || bmi >= 27.5) {
      bmiStatus = 'Obesitas';
      bmiValue = 'Berlebih Ekstra';
    } else if (bmiCat == 1 || bmi >= 23) {
      bmiStatus = 'Overweight';
      bmiValue = 'Berlebih Ringan';
    }
    list.add({'name': 'Postur Tubuh (BMI)', 'status': bmiStatus, 'value': bmiValue});

    // 4. Riwayat / Tekanan Darah
    String bpStatus = 'Aman';
    String bpValue = 'Normal';
    final hyper = args?['hypertension'] as int? ?? 0;
    if (hyper == 1 || _riskLevel == 'Tinggi') {
      bpStatus = 'Hipertensi';
      bpValue = 'Risiko Turunan/Gaya Hidup';
    }
    list.add({'name': 'Tekanan Darah', 'status': bpStatus, 'value': bpValue});

    return list;
  }

  Widget _buildNewMockupAppBar(BuildContext context) {
    final now = DateTime.now();
    final months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final dateStr = '${now.day} ${months[now.month - 1]} ${now.year} • $timeStr';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B), size: 24),
          ),
        ),
        Column(
          children: [
            Text(
              'Hasil Analisis',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F172A),
              ),
            ),
            Text(
              dateStr,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF64748B),
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Membuka menu bagikan hasil analisis...'), duration: Duration(seconds: 2)),
            );
          },
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: Icon(Icons.share_outlined, color: Color(0xFF0F172A), size: 24),
          ),
        ),
      ],
    );
  }

  Widget _buildMockupScoreCard(int score, String riskStatus, String riskDescription, Color riskColor, String insightText) {
    String pillLabel = 'Risiko $riskStatus';
    Color pillText;
    
    if (riskStatus == 'Tinggi') {
      pillText = const Color(0xFFDC2626);
    } else if (riskStatus == 'Sedang') {
      pillLabel = 'Risiko Sedang';
      pillText = const Color(0xFFD97706);
    } else {
      pillLabel = 'Risiko Rendah';
      pillText = const Color(0xFF047857);
    }

    String bottomText = riskDescription.isNotEmpty ? riskDescription : 'Risiko prediabetes Anda sangat rendah.';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Skor Kesehatan',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$score',
                          style: GoogleFonts.poppins(
                            fontSize: 52,
                            fontWeight: FontWeight.w800,
                            color: pillText,
                            height: 1.0,
                          ),
                        ),
                        Text(
                          ' /100',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      pillLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: pillText,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: SizedBox(
                  height: 100,
                  child: CustomPaint(
                    painter: _SemiCircleGaugePainter(score / 100.0, pillText),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: pillText.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: pillText,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    riskStatus == 'Tinggi' || riskStatus == 'Sedang' 
                        ? Icons.warning_rounded 
                        : Icons.check_rounded, 
                    color: Colors.white, 
                    size: 16,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    bottomText,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF1E293B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProbabilitasAICard(Map<String, dynamic>? args) {
    double pNormal = 0.97;
    double pPre = 0.02;
    double pDia = 0.01;
    
    List? actualProba = _predictProbaCache;

    if (actualProba == null && args != null) {
      Map<String, dynamic>? aiRes;
      if (args['aiResult'] is Map) {
        aiRes = args['aiResult'] as Map<String, dynamic>;
      } else if (args['ai_result'] is Map) {
        aiRes = args['ai_result'] as Map<String, dynamic>;
      } else {
        aiRes = args;
      }

      if (aiRes['predict_proba'] != null) {
        final probaList = aiRes['predict_proba'] as List;
        actualProba = probaList;
        if (probaList.isNotEmpty && probaList[0] is List) {
          actualProba = probaList[0];
        }
      }
    }

    if (actualProba != null && actualProba.length >= 3) {
      pNormal = (actualProba[0] as num).toDouble();
      pPre = (actualProba[1] as num).toDouble();
      pDia = (actualProba[2] as num).toDouble();
    }

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Probabilitas AI',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF64748B)),
            ],
          ),
          const SizedBox(height: 20),
          _buildProbabilityRow('Normal', pNormal, const Color(0xFF3B82F6), '${(pNormal * 100).round()}%'),
          const SizedBox(height: 16),
          _buildProbabilityRow('Pre-diabetes', pPre, const Color(0xFFF59E0B), '${(pPre * 100).round()}%'),
          const SizedBox(height: 16),
          _buildProbabilityRow('Diabetes', pDia, const Color(0xFFEF4444), '${(pDia * 100).round()}%'),
        ],
      ),
    );
  }

  Widget _buildProbabilityRow(String label, double value, Color color, String percentage) {
    return Row(
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E293B),
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 8,
              backgroundColor: const Color(0xFFF1F5F9),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 36,
          child: Text(
            percentage,
            textAlign: TextAlign.right,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(List<Map<String, dynamic>> indicators, String insightText) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Kondisi Anda',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 20),
          ...indicators.asMap().entries.map((entry) {
            final idx = entry.key;
            final ind = entry.value;
            final name = ind['name']?.toString() ?? ind['text']?.toString() ?? 'Indikator';
            final status = ind['status']?.toString() ?? 'Sedang';
            final valueStr = ind['value']?.toString() ?? '-';

            IconData icon = Icons.water_drop_outlined;
            if (name.toLowerCase().contains('lingkar') || name.toLowerCase().contains('waist')) {
              icon = Icons.straighten_outlined;
            } else if (name.toLowerCase().contains('bmi') || name.toLowerCase().contains('berat')) {
              icon = Icons.monitor_weight_outlined;
            } else if (name.toLowerCase().contains('hdl') || name.toLowerCase().contains('kolesterol')) {
              icon = Icons.health_and_safety_outlined;
            } else if (name.toLowerCase().contains('trigliserida') || name.toLowerCase().contains('tg')) {
              icon = Icons.favorite_border_outlined;
            }

            Color pillBg;
            Color pillColor;

            if (status.toLowerCase().contains('sangat tinggi') || status.toLowerCase().contains('buruk')) {
              pillBg = const Color(0xFFFEE2E2);
              pillColor = const Color(0xFFDC2626); // Dark Red
            } else if (status.toLowerCase().contains('tinggi') ||
                status.toLowerCase().contains('hipertensi') ||
                status.toLowerCase().contains('obesitas') ||
                status.toLowerCase().contains('berisiko')) {
              pillBg = const Color(0xFFFEE2E2);
              pillColor = const Color(0xFFEF4444); // Red
            } else if (status.toLowerCase().contains('sedang') ||
                status.toLowerCase().contains('overweight') ||
                status.toLowerCase().contains('prehipertensi') ||
                status.toLowerCase().contains('prediabetes') ||
                status.toLowerCase().contains('kurang')) {
              pillBg = const Color(0xFFFFEDD5);
              pillColor = const Color(0xFFF59E0B); // Orange
            } else if (status.toLowerCase().contains('baik')) {
              pillBg = const Color(0xFFD1FAE5);
              pillColor = const Color(0xFF059669); // Emerald
            } else {
              pillBg = const Color(0xFFDCFCE7);
              pillColor = const Color(0xFF16A34A); // Green
            }

            return Column(
              children: [
                _IndicatorRowItem(
                  icon: icon,
                  name: name,
                  valueStr: valueStr,
                  status: status,
                  pillBg: pillBg,
                  pillColor: pillColor,
                ),
                if (idx < indicators.length - 1)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: Color(0xFFF2F4F7), height: 1, thickness: 1),
                  ),
              ],
            );
          }),
          const SizedBox(height: 20),
          // Insight AI Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.smart_toy_outlined, color: Color(0xFF3B82F6), size: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Insight AI',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        insightText.isNotEmpty ? insightText : 'Semua indikator kesehatan Anda berada dalam batas normal. Pertahankan pola hidup sehat dan konsisten.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFF475569),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMockupRecommendationAndCTA(String rekomendasiText, int score, String riskStatus, Color riskColor, double bmi, int gulaDarah, Map<String, dynamic>? args, bool isEnrolled) {
    return Column(
      children: [
        // Tombol 1: Mulai Program 90 Hari
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              if (args?['isHistoryItem'] == true || isEnrolled) {
                Navigator.pushNamedAndRemoveUntil(context, '/recommendation', (route) => false);
              } else {
                DashboardContent.hasRiskDataNotifier.value = true;
                DashboardContent.analysisDataNotifier.value = {
                  'score': score,
                  'riskStatus': riskStatus,
                  'riskColor': riskColor,
                  'bmi': bmi,
                  'gulaDarah': gulaDarah,
                };
                Navigator.pushNamed(context, '/setup-program');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              args?['isHistoryItem'] == true || isEnrolled ? 'Ke Halaman Program' : 'Mulai Program 90 Hari',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Tombol 2: Lihat Rekomendasi
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) {
                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE2E8F0),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.smart_toy_rounded, color: Color(0xFF2563EB), size: 24),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              'Insight & Rekomendasi AI',
                              style: GoogleFonts.poppins(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Color(0xFFF1F5F9)),
                        const SizedBox(height: 12),
                        Text(
                          'Rekomendasi Program 90 Hari:',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rekomendasiText.isNotEmpty ? rekomendasiText : 'Mulai Program 90 Hari yang dirancang khusus untuk menurunkan resistensi insulin melalui panduan nutrisi harian, aktivitas fisik terukur, dan pemantauan klinis berkala.',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF475569),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            child: Text(
                              'Mengerti & Tutup',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  );
                },
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Lihat Rekomendasi',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2563EB),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AILoadingView extends StatefulWidget {
  const _AILoadingView();

  @override
  State<_AILoadingView> createState() => _AILoadingViewState();
}

class _AILoadingViewState extends State<_AILoadingView> with TickerProviderStateMixin {
  double _progress = 0.0;
  late AnimationController _progressController;

  final List<String> _steps = [
    'Data Pribadi',
    'Kondisi Kesehatan',
    'Menganalisis Pola Gaya Hidup',
    'Riwayat Keluarga',
  ];

  final List<String> _processingTasks = [
    'Risiko Prediabetes',
    'BMI',
    'Rasio TG/HDL',
    'Mean Arterial Pressure (MAP)',
    'Skor Kesehatan'
  ];

  final List<String> _microTexts = [
    'Menghitung BMI...',
    'Menganalisis tekanan darah...',
    'Menghasilkan Skor Kesehatan...',
    'Menyusun rekomendasi...',
  ];

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    )..addListener(() {
        if (mounted) {
          setState(() {
            _progress = _progressController.value;
          });
        }
      });
    _progressController.forward();
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int currentStep = (_progress * _steps.length).floor().clamp(0, _steps.length - 1);
    if (_progress == 1.0) currentStep = _steps.length;

    int currentTask = (_progress * _processingTasks.length).floor().clamp(0, _processingTasks.length - 1);
    if (_progress == 1.0) currentTask = _processingTasks.length;

    int currentMicro = (_progress * _microTexts.length).floor().clamp(0, _microTexts.length - 1);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              // Top Section
              Center(
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF3B82F6),
                    BlendMode.srcATop,
                  ),
                  child: Lottie.asset(
                    'assets/images/Sparkles Loop Loader ai.json',
                    width: 72,
                    height: 72,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'AI sedang menganalisis\nkondisi kesehatan Anda',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Beberapa detik lagi hasil analisis akan siap.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Section 1: Checklist
              ...List.generate(_steps.length, (index) {
                final isDone = currentStep > index;
                final isCurrent = currentStep == index;

                Widget icon;
                if (isDone) {
                  icon = const Icon(Icons.check_circle_rounded, key: ValueKey('done'), color: Color(0xFF10B981), size: 24);
                } else if (isCurrent) {
                  icon = const SizedBox(
                    key: ValueKey('current'),
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
                    ),
                  );
                } else {
                  icon = const Icon(Icons.radio_button_unchecked_rounded, key: ValueKey('upcoming'), color: Color(0xFFCBD5E1), size: 24);
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: icon,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        _steps[index],
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: isDone || isCurrent ? FontWeight.w600 : FontWeight.w400,
                          color: isDone || isCurrent ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              
              const SizedBox(height: 16),
              const Divider(color: Color(0xFFF1F5F9), thickness: 1),
              const SizedBox(height: 24),

              // Section 2: AI Processing
              Text(
                'Sedang dihitung',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _processingTasks.length,
                  itemBuilder: (context, index) {
                    final show = currentTask >= index;
                    return AnimatedOpacity(
                      duration: const Duration(milliseconds: 400),
                      opacity: show ? 1.0 : 0.0,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Row(
                          children: [
                            const SizedBox(width: 8),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF3B82F6),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _processingTasks[index],
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Bottom Section: Progress Bar & Micro text
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _microTexts[currentMicro],
                      key: ValueKey<int>(currentMicro),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Container(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _progress,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3B82F6),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${(_progress * 100).toInt()}%',
                          textAlign: TextAlign.right,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SemiCircleGaugePainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color activeColor;

  _SemiCircleGaugePainter(this.progress, this.activeColor);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 10);
    final radius = (size.width / 2) - 12;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final strokeWidth = 16.0;

    // Track
    final trackPaint = Paint()
      ..color = activeColor.withValues(alpha: 0.15) // Light tinted track
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi, math.pi, false, trackPaint);

    // Progress Arc
    final progressPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final sweepAngle = math.pi * progress.clamp(0.0, 1.0);
    canvas.drawArc(rect, -math.pi, sweepAngle, false, progressPaint);

    // Draw needle
    final angle = -math.pi + sweepAngle;
    final needleLength = radius - 16;
    final needleEnd = Offset(
      center.dx + needleLength * math.cos(angle),
      center.dy + needleLength * math.sin(angle),
    );

    final needlePaint = Paint()
      ..color = const Color(0xFF1E293B) // Dark slate needle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, needleEnd, needlePaint);

    // Center pivot circle
    final pivotOuter = Paint()..color = const Color(0xFF1E293B);
    canvas.drawCircle(center, 8.0, pivotOuter);
    final pivotInner = Paint()..color = Colors.white;
    canvas.drawCircle(center, 3.5, pivotInner);
  }

  @override
  bool shouldRepaint(covariant _SemiCircleGaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.activeColor != activeColor;
  }
}

class _IndicatorRowItem extends StatefulWidget {
  final IconData icon;
  final String name;
  final String valueStr;
  final String status;
  final Color pillBg;
  final Color pillColor;

  const _IndicatorRowItem({
    required this.icon,
    required this.name,
    required this.valueStr,
    required this.status,
    required this.pillBg,
    required this.pillColor,
  });

  @override
  State<_IndicatorRowItem> createState() => _IndicatorRowItemState();
}

class _IndicatorRowItemState extends State<_IndicatorRowItem> {
  bool _isRevealed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _isRevealed = !_isRevealed),
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(widget.icon, color: const Color(0xFF3B82F6), size: 16),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF334155),
                  ),
                ),
              ),
              Container(
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.pillBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  widget.status,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: widget.pillColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                _isRevealed ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                color: const Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _isRevealed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 8, left: 44, right: 28),
              child: Text(
                widget.valueStr,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
