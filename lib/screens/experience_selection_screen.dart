
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constant/constants.dart';
import '../providers/experience_provider.dart';
import '../widgets/experience_card.dart';
import 'onboarding_question_screen.dart';

class ExperienceSelectionScreen extends ConsumerStatefulWidget {
  const ExperienceSelectionScreen({super.key});

  @override
  ConsumerState<ExperienceSelectionScreen> createState() => _ExperienceSelectionScreenState();
}

class _ExperienceSelectionScreenState extends ConsumerState<ExperienceSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    final experiencesAsync = ref.watch(experiencesProvider);
    final selectedIds = ref.watch(selectedExperienceIdsProvider);
    final experienceText = ref.watch(experienceTextProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // 🔹 Header row with Arrow + Half-colored Wave + X icon
          SliverAppBar(
            backgroundColor: AppColors.background,
            expandedHeight: 80,
            pinned: true,
            flexibleSpace: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // ← Arrow
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.textWhite,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    // 🌊 Half colored wave line
                    Expanded(
                      child: CustomPaint(
                        painter: HalfColoredWavePainter(),
                        size: const Size(double.infinity, 18),
                      ),
                    ),
                    // ❌ Close icon
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textWhite,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 🔹 Main Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: experiencesAsync.when(
                data: (experiences) {
                  final selected = experiences.where((e) => selectedIds.contains(e.id)).toList();
                  final isButtonEnabled = selected.isNotEmpty && experienceText.trim().isNotEmpty;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "What kind of experiences do you want to host?",
                        style: AppTextStyles.headingBold,
                      ),

                      const SizedBox(height: 24),
                      // 🔹 Horizontal Cards
                      SizedBox(
                        height: 112,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: experiences.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 16),
                          itemBuilder: (context, index) {
                            final exp = experiences[index];
                            final isSelected = selectedIds.contains(exp.id);
                            return ExperienceCard(
                              experience: exp,
                              isSelected: isSelected,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 32),
                      // 🔹 TextField 250 chars
                      TextField(
                        maxLength: 250,
                        maxLines: 4,
                        style: AppTextStyles.bodyRegular,
                        decoration: InputDecoration(
                          hintText: "Describe your perfect hotspot...",
                          hintStyle: TextStyle(
                            fontSize: 16,
                            color: AppColors.placeholderGray,
                           // fontFamily: GoogleFonts.spaceGrotesk().fontFamily,
                          ),
                          filled: true,
                          fillColor: AppColors.cardFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.borderGray),
                          ),
                          contentPadding: const EdgeInsets.all(16),
                          counterText: "",
                        ),
                        onChanged: (value) => ref.read(experienceTextProvider.notifier).state = value,
                      ),
                      const SizedBox(height: 24),
                      // 🔹 Next Button - Always visible, gray when inactive (Figma match)
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isButtonEnabled ? AppColors.placeholderGray : AppColors.borderGray,
                            foregroundColor: AppColors.textWhite,
                            disabledBackgroundColor: AppColors.borderGray, // Explicit gray for disabled
                            disabledForegroundColor: AppColors.placeholderGray,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: isButtonEnabled ? 2 : 0,
                          ),
                          onPressed: isButtonEnabled ? () {
                            debugPrint("Selected IDs: $selectedIds, Text: $experienceText");
                            if (mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => const OnboardingQuestionScreen()),
                              );
                            }
                          } : null,
                          child: Text("Next", style: AppTextStyles.buttonMedium.copyWith(
                            color: isButtonEnabled ? AppColors.textWhite : AppColors.placeholderGray,
                          )),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (error, stack) => Center(
                  child: Text(
                    error.toString(),
                    style: AppTextStyles.captionRegular,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🎨 Custom painter for half-colored wavy line
class HalfColoredWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    path.moveTo(0, size.height / 2);
    const waveWidth = 14.0;
    const waveHeight = 3.0;
    for (double i = 0; i < size.width; i += waveWidth) {
      path.relativeQuadraticBezierTo(
        waveWidth / 4,
        -waveHeight,
        waveWidth / 2,
        0,
      );
      path.relativeQuadraticBezierTo(
        waveWidth / 4,
        waveHeight,
        waveWidth / 2,
        0,
      );
    }
    final paintPrimary = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final paintFaded = Paint()
      ..color = AppColors.borderGray
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final halfWidth = size.width / 2;
    final clipLeft = Path()..addRect(Rect.fromLTRB(0, 0, halfWidth, size.height));
    final clipRight = Path()..addRect(Rect.fromLTRB(halfWidth, 0, size.width, size.height));
    canvas.save();
    canvas.clipPath(clipLeft);
    canvas.drawPath(path, paintPrimary);
    canvas.restore();
    canvas.save();
    canvas.clipPath(clipRight);
    canvas.drawPath(path, paintFaded);
    canvas.restore();
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}