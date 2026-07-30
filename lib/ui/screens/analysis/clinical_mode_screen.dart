import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/core/widgets/common/app_text_field.dart';

class ClinicalModeScreen extends StatefulWidget {
  final bool isOnboarding;
  const ClinicalModeScreen({super.key, this.isOnboarding = false});

  @override
  State<ClinicalModeScreen> createState() => _ClinicalModeScreenState();
}

class _ClinicalModeScreenState extends State<ClinicalModeScreen> {
  final TextEditingController _usiaController = TextEditingController();
  final TextEditingController _gulaDarahController = TextEditingController();
  final TextEditingController _beratBadanController = TextEditingController();
  final TextEditingController _tinggiBadanController = TextEditingController();
  final TextEditingController _lingkarPinggangController = TextEditingController();
  final TextEditingController _hdlController = TextEditingController();
  final TextEditingController _trigliseridaController = TextEditingController();
  final TextEditingController _sistolikController = TextEditingController();
  final TextEditingController _diastolikController = TextEditingController();
  
  int _calculatedAge = 0;
  double _progress = 0.0;
  int _filledFields = 0;

  @override
  void initState() {
    super.initState();
    _calculateAge();
    
    final controllers = [
      _gulaDarahController, _beratBadanController, _tinggiBadanController,
      _lingkarPinggangController, _hdlController, _trigliseridaController,
      _sistolikController, _diastolikController
    ];
    for (var c in controllers) {
      c.addListener(_updateProgress);
    }
  }

  void _updateProgress() {
    int filled = 0;
    if (_gulaDarahController.text.isNotEmpty) filled++;
    if (_beratBadanController.text.isNotEmpty) filled++;
    if (_tinggiBadanController.text.isNotEmpty) filled++;
    if (_lingkarPinggangController.text.isNotEmpty) filled++;
    if (_hdlController.text.isNotEmpty) filled++;
    if (_trigliseridaController.text.isNotEmpty) filled++;
    if (_sistolikController.text.isNotEmpty) filled++;
    if (_diastolikController.text.isNotEmpty) filled++;
    
    setState(() {
      _filledFields = filled;
      _progress = filled / 8;
    });
  }

  void _autoFill(String type) {
    setState(() {
      if (type == 'Normal') {
        _gulaDarahController.text = '90';
        _beratBadanController.text = '60';
        _tinggiBadanController.text = '165';
        _lingkarPinggangController.text = '80';
        _hdlController.text = '60';
        _trigliseridaController.text = '100';
        _sistolikController.text = '110';
        _diastolikController.text = '75';
      } else if (type == 'Prediabetes') {
        _gulaDarahController.text = '110';
        _beratBadanController.text = '75';
        _tinggiBadanController.text = '165';
        _lingkarPinggangController.text = '95';
        _hdlController.text = '45';
        _trigliseridaController.text = '160';
        _sistolikController.text = '130';
        _diastolikController.text = '85';
      } else if (type == 'Diabetes') {
        _gulaDarahController.text = '140';
        _beratBadanController.text = '85';
        _tinggiBadanController.text = '165';
        _lingkarPinggangController.text = '105';
        _hdlController.text = '35';
        _trigliseridaController.text = '200';
        _sistolikController.text = '145';
        _diastolikController.text = '95';
      }
    });
    // Panggil manual update progress agar state memperbarui tombol CTA
    _updateProgress();
  }

  void _calculateAge() {
    final user = AuthService().currentUser;
    if (user != null && user.birthDate != null && user.birthDate!.isNotEmpty) {
      try {
        final birthDate = DateTime.parse(user.birthDate!);
        final today = DateTime.now();
        int age = today.year - birthDate.year;
        if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
          age--;
        }
        setState(() {
          _calculatedAge = age;
          _usiaController.text = age.toString();
        });
      } catch (e) {
        debugPrint("Error parsing birthDate: $e");
      }
    }
  }

  @override
  void dispose() {
    _usiaController.dispose();
    _gulaDarahController.dispose();
    _beratBadanController.dispose();
    _tinggiBadanController.dispose();
    _lingkarPinggangController.dispose();
    _hdlController.dispose();
    _trigliseridaController.dispose();
    _sistolikController.dispose();
    _diastolikController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate Live Values
    final double? bb = double.tryParse(_beratBadanController.text);
    final double? tb = double.tryParse(_tinggiBadanController.text);
    double? bmiValue;
    String? bmiLabel;
    bool? bmiWarning;
    if (bb != null && tb != null && tb > 0) {
      final tbM = tb / 100;
      bmiValue = bb / (tbM * tbM);
      if (bmiValue < 18.5) {
        bmiLabel = "Berat Kurang";
        bmiWarning = true;
      } else if (bmiValue < 23) {
        bmiLabel = "Normal";
        bmiWarning = false;
      } else if (bmiValue < 27.5) {
        bmiLabel = "Overweight";
        bmiWarning = true;
      } else {
        bmiLabel = "Obesitas";
        bmiWarning = true;
      }
    }

    final double? hdl = double.tryParse(_hdlController.text);
    final double? tg = double.tryParse(_trigliseridaController.text);
    double? tgHdlValue;
    if (hdl != null && tg != null && hdl > 0) {
      tgHdlValue = tg / hdl;
    }

    final double? sis = double.tryParse(_sistolikController.text);
    final double? dia = double.tryParse(_diastolikController.text);
    double? mapValue;
    if (sis != null && dia != null && sis > 0 && dia > 0) {
      mapValue = (sis + 2 * dia) / 3;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: Navigator.canPop(context) 
          ? GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B)),
            ) 
          : null,
        title: Text(
          'Data Klinis (Lab)',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildProgressBar(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lengkapi hasil pemeriksaan lab Anda untuk mendapatkan analisis AI yang presisi.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Tombol Testing Auto-Fill
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildAutoFillChip('Normal', const Color(0xFF10B981)),
                        const SizedBox(width: 8),
                        _buildAutoFillChip('Prediabetes', const Color(0xFFF59E0B)),
                        const SizedBox(width: 8),
                        _buildAutoFillChip('Diabetes', const Color(0xFFEF4444)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(20),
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
                        _buildSectionHeader('Gula Darah'),
                        _buildMobileInputField('Gula Darah Puasa', _gulaDarahController, 'mg/dL', placeholder: 'Contoh: 95'),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Data Tubuh'),
                        Row(
                          children: [
                            Expanded(child: _buildMobileInputField('Berat Badan', _beratBadanController, 'kg', placeholder: '65')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildMobileInputField('Tinggi', _tinggiBadanController, 'cm', placeholder: '165')),
                          ],
                        ),
                        if (bmiValue != null && bmiLabel != null && bmiWarning != null)
                          _buildLiveBadge('IMT (BMI): ${bmiValue.toStringAsFixed(1)}', bmiLabel, bmiWarning),
                        const SizedBox(height: 16),
                        _buildMobileInputField('Lingkar Pinggang', _lingkarPinggangController, 'cm', placeholder: 'Contoh: 85'),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Profil Lipid'),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildMobileInputField('Kolesterol HDL', _hdlController, 'mg/dL', placeholder: '55')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildMobileInputField('Trigliserida', _trigliseridaController, 'mg/dL', placeholder: '130')),
                          ],
                        ),
                        if (tgHdlValue != null)
                          _buildLiveBadge('Rasio Trigliserida/HDL', tgHdlValue.toStringAsFixed(2), tgHdlValue >= 3),
                        const SizedBox(height: 32),

                        _buildSectionHeader('Tekanan Darah'),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildMobileInputField('Sistolik (Atas)', _sistolikController, 'mmHg', placeholder: '120')),
                            const SizedBox(width: 16),
                            Expanded(child: _buildMobileInputField('Diastolik (Bawah)', _diastolikController, 'mmHg', placeholder: '80')),
                          ],
                        ),
                        if (mapValue != null)
                          _buildLiveBadge('Tekanan Darah Rata-rata', '${mapValue.toStringAsFixed(1)} mmHg', mapValue > 100),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _progress == 1.0 ? () {
                        Navigator.pushNamed(
                          context, 
                          '/analysis-result',
                          arguments: {
                            'isLab': true,
                            'usia': _calculatedAge > 0 ? _calculatedAge : (int.tryParse(_usiaController.text) ?? 0),
                            'gula_darah_puasa': double.tryParse(_gulaDarahController.text) ?? 0,
                            'berat_badan': double.tryParse(_beratBadanController.text) ?? 0,
                            'tinggi_badan': double.tryParse(_tinggiBadanController.text) ?? 0,
                            'lingkar_pinggang': double.tryParse(_lingkarPinggangController.text) ?? 0,
                            'hdl': double.tryParse(_hdlController.text) ?? 0,
                            'trigliserida': double.tryParse(_trigliseridaController.text) ?? 0,
                            'tekanan_sistolik': double.tryParse(_sistolikController.text) ?? 0,
                            'tekanan_diastolik': double.tryParse(_diastolikController.text) ?? 0,
                            'isOnboarding': widget.isOnboarding,
                          },
                        );
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        disabledBackgroundColor: const Color(0xFFE2E8F0),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: const Color(0xFF94A3B8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _progress == 1.0 ? 'Analisis Sekarang' : 'Lengkapi Data ($_filledFields/8)',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoFillChip(String title, Color color) {
    return GestureDetector(
      onTap: () => _autoFill(title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.auto_awesome_rounded, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kelengkapan Data',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
              ),
              Text(
                '$_filledFields/8 Terisi',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: _progress == 1.0 ? const Color(0xFF10B981) : const Color(0xFF3B82F6)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: _progress),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutQuart,
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  backgroundColor: const Color(0xFFF1F5F9),
                  valueColor: AlwaysStoppedAnimation<Color>(_progress == 1.0 ? const Color(0xFF10B981) : const Color(0xFF3B82F6)),
                  minHeight: 8,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _buildMobileInputField(String title, TextEditingController controller, String suffix, {String? placeholder}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: AppTextField(
        controller: controller,
        labelText: title,
        hintText: placeholder ?? '',
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        suffixIcon: suffix.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      suffix,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildLiveBadge(String label, String value, bool isWarning) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isWarning ? const Color(0xFFFFFBEB) : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF475569),
              ),
            ),
          ),
          Row(
            children: [
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: isWarning ? const Color(0xFFD97706) : const Color(0xFF059669),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: isWarning ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isWarning ? "Perlu Perhatian" : "Normal",
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isWarning ? const Color(0xFFB45309) : const Color(0xFF16A34A),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
