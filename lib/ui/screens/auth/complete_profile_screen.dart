import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucare_app/core/constants/app_colors.dart';
import 'package:glucare_app/core/widgets/common/app_text_field.dart';
import 'package:glucare_app/core/widgets/common/primary_button.dart';
import 'package:glucare_app/logic/controllers/complete_profile_controller.dart';
import 'package:glucare_app/logic/services/auth_service.dart';
import 'package:glucare_app/logic/providers/user_provider.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _birthDateController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Initialize controller text if state has initial values
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(completeProfileControllerProvider);
      final user = UserProvider.userNotifier.value;
      
      if (user.name.isNotEmpty && user.name != 'User') {
        _nameController.text = user.name;
      }
      
      if (state.birthDate != null) {
        _birthDateController.text = state.birthDate!;
      }
    });
  }

  @override
  void dispose() {
    _birthDateController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Widget _buildGenderButton(String label, IconData icon, bool isSelected, CompleteProfileController controller, Color activeColor) {
    return GestureDetector(
      onTap: () => controller.setGender(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withValues(alpha: 0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE5E7EB),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? activeColor : const Color(0xFF6B7280),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeColor : const Color(0xFF4B5563),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, CompleteProfileController controller) {
    return TextFormField(
      controller: _birthDateController,
      readOnly: true,
      onTap: () async {
        final DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime(2000),
          firstDate: DateTime(1930),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.primary,
                  onPrimary: Colors.white,
                  onSurface: Colors.black,
                ),
              ),
              child: child!,
            );
          },
        );

        if (pickedDate != null) {
          String formattedDate =
              "${pickedDate.day.toString().padLeft(2, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.year}";
          _birthDateController.text = formattedDate;
          controller.setBirthDate(formattedDate);
        }
      },
      decoration: InputDecoration(
        hintText: "DD-MM-YYYY",
        hintStyle: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF9CA3AF)),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        suffixIcon: const Icon(Icons.calendar_today_rounded, color: Color(0xFF9CA3AF), size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      style: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFF111827)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(completeProfileControllerProvider);
    final controller = ref.read(completeProfileControllerProvider.notifier);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Dekorasi Lingkaran Kanan Atas ──
          Positioned(
            top: -size.width * 0.2,
            right: -size.width * 0.1,
            child: Container(
              width: size.width * 0.6,
              height: size.width * 0.6,
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD).withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // Tombol Back
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () async {
                        // Karena ini mandatory, menekan kembali berarti logout/batal
                        await AuthService.logout();
                        if (context.mounted) {
                          Navigator.pushReplacementNamed(context, '/auth-choice');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        color: Colors.transparent,
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Header Teks & Logo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Lengkapi\nProfil Anda',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF15224F),
                          height: 1.3,
                        ),
                      ),
                      Image.asset(
                        'assets/images/logo/logo glucare.png',
                        width: 56,
                        height: 56,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.water_drop,
                          color: AppColors.primary,
                          size: 56,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lengkapi data dirimu untuk hasil\nanalisis yang lebih akurat.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey.shade500,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Form Fields
                  AppTextField(
                    controller: _nameController,
                    labelText: 'Nama Lengkap',
                    hintText: 'Masukkan nama lengkap',
                  ),
                  const SizedBox(height: 20),
                  
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('Tanggal Lahir',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF15224F))),
                  ),
                  _buildDatePicker(context, controller),
                  const SizedBox(height: 20),

                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('Jenis Kelamin',
                        style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF15224F))),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildGenderButton(
                          'Laki-laki', 
                          Icons.male_rounded, 
                          state.gender == 'Laki-laki', 
                          controller,
                          AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildGenderButton(
                          'Perempuan', 
                          Icons.female_rounded, 
                          state.gender == 'Perempuan', 
                          controller,
                          Colors.pink,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),

                  PrimaryButton(
                    text: 'Lanjut',
                    isLoading: state.isLoading,
                    onPressed: () => controller.saveProfile(
                      context: context,
                      fullName: _nameController.text,
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
