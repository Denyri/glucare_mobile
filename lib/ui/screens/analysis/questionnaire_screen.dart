import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuestionnaireScreen extends StatefulWidget {
  final bool isOnboarding;
  const QuestionnaireScreen({super.key, this.isOnboarding = false});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_Question> _questions = [
    _Question(
      question: "Berapa kelompok usia Anda?",
      options: ["< 30 tahun", "30 - 39 tahun", "40 - 49 tahun", "50 - 59 tahun", ">= 60 tahun"],
      imagePath: "assets/images/kuesioner.png", // fallback image
    ),
    _Question(
      question: "Apa jenis kelamin Anda?",
      options: ["Laki-laki", "Perempuan"],
      imagePath: "assets/images/kuesioner.png", // fallback image
    ),
    _Question(
      question: "Bagaimana kategori BMI Anda?",
      options: ["Normal", "Overweight", "Obesitas"],
      imagePath: "assets/images/kuesioner/bmi.png",
    ),
    _Question(
      question: "Bagaimana kondisi lingkar pinggang Anda?",
      options: ["Normal", "Berisiko"],
      imagePath: "assets/images/kuesioner/lingkar pingang.png",
    ),
    _Question(
      question: "Apakah Anda memiliki hipertensi?",
      options: ["Ya", "Tidak"],
      imagePath: "assets/images/kuesioner/hipertensi.png",
    ),
    _Question(
      question: "Apakah Anda atau keluarga memiliki riwayat kelebihan berat badan/obesitas?",
      options: ["Ya", "Tidak"],
      imagePath: "assets/images/kuesioner/berat badan.png",
    ),
  ];

  late List<int> _selectedAnswers;

  @override
  void initState() {
    super.initState();
    _selectedAnswers = List.filled(_questions.length, -1);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectAnswer(int questionIndex, int answerIndex) {
    setState(() {
      _selectedAnswers[questionIndex] = answerIndex;
    });
  }

  void _nextPage() {
    if (_currentPage < _questions.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      final ageText = _questions[0].options[_selectedAnswers[0]];
      final genderText = _questions[1].options[_selectedAnswers[1]];
      final bmiText = _questions[2].options[_selectedAnswers[2]];
      final waistText = _questions[3].options[_selectedAnswers[3]];
      final hyperText = _questions[4].options[_selectedAnswers[4]];
      final overweightText = _questions[5].options[_selectedAnswers[5]];

      // Convert age band
      int ageBand = 0;
      if (ageText.contains("30 - 39")) ageBand = 1;
      else if (ageText.contains("40 - 49")) ageBand = 2;
      else if (ageText.contains("50 - 59")) ageBand = 3;
      else if (ageText.contains("60")) ageBand = 4;

      Navigator.pushNamed(
        context, 
        '/analysis-result',
        arguments: {
          'isKuesioner': true,
          'age_band': ageBand,
          'gender': genderText == "Perempuan" ? 0 : 1, // 1 for male, 0 for female typically, depending on API
          'bmi_category': bmiText == "Normal" ? 0 : (bmiText == "Overweight" ? 1 : 2),
          'waist_category': waistText == "Normal" ? 0 : 1,
          'hypertension': hyperText == "Ya" ? 1 : 0,
          'overweight_history': overweightText == "Ya" ? 1 : 0,
          'isOnboarding': widget.isOnboarding,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentPage == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentPage > 0) {
          _pageController.previousPage(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _questions.length,
                itemBuilder: (context, index) {
                  return _buildQuestionContent(index);
                },
              ),
            ),
            _buildBottomAction(),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  if (_currentPage > 0) {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    if (Navigator.canPop(context)) {
                      Navigator.maybePop(context);
                    }
                  }
                },
                child: const Icon(Icons.arrow_back, color: Color(0xFF1E3A8A), size: 28),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentPage + 1}/${_questions.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: List.generate(_questions.length, (index) {
              final isCompleted = index <= _currentPage;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == _questions.length - 1 ? 0 : 6),
                  height: 6,
                  decoration: BoxDecoration(
                    color: isCompleted ? const Color(0xFF3B82F6) : const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionContent(int index) {
    final q = _questions[index];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Mode Kuesioner',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            q.question,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E3A8A),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Image.asset(
              q.imagePath,
              height: 260,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 260,
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image, size: 60, color: Colors.grey),
                );
              },
            ),
          ),
          const SizedBox(height: 32),
          ...List.generate(q.options.length, (optIndex) {
            final isSelected = _selectedAnswers[index] == optIndex;
            return GestureDetector(
              onTap: () => _selectAnswer(index, optIndex),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFCBD5E1),
                          width: isSelected ? 6 : 1.5,
                        ),
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        q.options[optIndex],
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildBottomAction() {
    final isAnswered = _selectedAnswers[_currentPage] != -1;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: isAnswered ? _nextPage : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0066FF),
            disabledBackgroundColor: const Color(0xFF93C5FD),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          child: Text(
            'Selanjutnya',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _Question {
  final String question;
  final List<String> options;
  final String imagePath;

  _Question({
    required this.question,
    required this.options,
    required this.imagePath,
  });
}

