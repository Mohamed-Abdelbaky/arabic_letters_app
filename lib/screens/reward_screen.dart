import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

import '../models/letter_data.dart';
import '../services/progress_service.dart';
import '../services/audio_service.dart';
import '../utils/app_theme.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen>
    with TickerProviderStateMixin {
  late ArabicLetter _letter;
  late ConfettiController _confettiController;
  late AnimationController _mainAnimationController;
  late AnimationController _starAnimationController;
  late AnimationController _bounceController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _starScaleAnimation;
  late Animation<double> _bounceAnimation;

  bool _hasPlayedAudio = false;

  @override
  void initState() {
    super.initState();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 4),
    );

    _mainAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _starAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _mainAnimationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _mainAnimationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _mainAnimationController, curve: Curves.easeOutCubic),
    );

    _starScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _starAnimationController, curve: Curves.elasticOut),
    );

    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.bounceOut),
    );

    // Get letter from arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is ArabicLetter) {
        setState(() {
          _letter = args;
        });
        _startAnimations();
      }
    });
  }

  void _startAnimations() async {
    _confettiController.play();
    _mainAnimationController.forward();

    // Play audio sequence
    if (!_hasPlayedAudio) {
      _hasPlayedAudio = true;
      await AudioService.playSuccess();
      await Future.delayed(const Duration(milliseconds: 300));
      await AudioService.playLetterName(_letter.name);
      await Future.delayed(const Duration(milliseconds: 500));
      await AudioService.playExampleWord(_letter.exampleWord);
    }

    // Star animation
    await Future.delayed(const Duration(milliseconds: 500));
    _starAnimationController.forward();

    // Bounce animation for letter
    await Future.delayed(const Duration(milliseconds: 800));
    _bounceController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _mainAnimationController.dispose();
    _starAnimationController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_letter == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isLastLetter = LetterData.getIndex(_letter.id) == LetterData.letters.length - 1;
    final nextLetter = LetterData.getNext(_letter.id);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // Background gradient
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF667EEA),
                    const Color(0xFF764BA2),
                    const Color(0xFFF093FB),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // Confetti
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: true,
                colors: const [
                  Colors.red,
                  Colors.blue,
                  Colors.green,
                  Colors.yellow,
                  Colors.pink,
                  Colors.orange,
                  Colors.purple,
                  Colors.white,
                ],
                particleDrag: 0.02,
                emissionFrequency: 0.015,
                numberOfParticles: 30,
                gravity: 0.05,
                minimumSize: const Size(8, 8),
                maximumSize: const Size(20, 20),
              ),
            ),

            // Main content
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),

                          // Celebration text
                          ScaleTransition(
                            scale: _scaleAnimation,
                            child: Column(
                              children: [
                                Text(
                                  'ممتاز! 🎉',
                                  style: AppTheme.arabicXLarge.copyWith(
                                    color: Colors.white,
                                    fontSize: 48,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(0, 3),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'لقد تعلمت حرف',
                                  style: AppTheme.headlineMedium.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Big letter with bounce
                          AnimatedBuilder(
                            animation: _bounceAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, -15 * _bounceAnimation.value),
                                child: ScaleTransition(
                                  scale: _scaleAnimation,
                                  child: Container(
                                    padding: const EdgeInsets.all(32),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.3),
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 20,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _letter.letter,
                                      style: AppTheme.arabicXLarge.copyWith(
                                        color: Colors.white,
                                        fontSize: 96,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black.withOpacity(0.3),
                                            offset: const Offset(0, 4),
                                            blurRadius: 8,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // Letter name
                          ScaleTransition(
                            scale: _fadeAnimation,
                            child: Text(
                              _letter.name,
                              style: AppTheme.arabicLarge.copyWith(
                                color: Colors.white,
                                fontSize: 36,
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Star reward
                          ScaleTransition(
                            scale: _starScaleAnimation,
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                gradient: AppTheme.rewardGradient,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.accentColor.withOpacity(0.5),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.white,
                                    size: 48,
                                  ),
                                  const SizedBox(width: 16),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'نجمة جديدة!',
                                        style: AppTheme.headlineSmall.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        'المجموع: ${ProgressService.getStars()} نجوم',
                                        style: AppTheme.bodyLarge.copyWith(
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Example word card
                          ScaleTransition(
                            scale: _fadeAnimation,
                            child: _buildExampleWordCard(),
                          ),

                          const SizedBox(height: 32),

                          // Navigation buttons
                          ScaleTransition(
                            scale: _fadeAnimation,
                            child: _buildNavigationButtons(isLastLetter, nextLetter),
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExampleWordCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Example word
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _letter.exampleWord,
                style: AppTheme.arabicXLarge.copyWith(
                  color: AppTheme.primaryColor,
                  fontSize: 56,
                ),
              ),
              const SizedBox(width: 16),
              // Speaker button for word
              IconButton(
                onPressed: () => AudioService.playExampleWord(_letter.exampleWord),
                icon: const Icon(
                  Icons.volume_up_rounded,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
                tooltip: 'نطق الكلمة',
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Word meaning
          Text(
            _letter.exampleWordMeaning,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 20),

          // Divider
          Container(
            height: 2,
            width: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor.withOpacity(0.3),
                  AppTheme.primaryColor,
                  AppTheme.primaryColor.withOpacity(0.3),
                ],
              ),
              borderRadius: BorderRadius.circular(1),
            ),
          ),

          const SizedBox(height: 20),

          // Letter + word combination
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLetterBubble(_letter.letter, AppTheme.primaryColor),
              const SizedBox(width: 12),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.textSecondary,
                size: 24,
              ),
              const SizedBox(width: 12),
              _buildLetterBubble(_letter.exampleWord, AppTheme.secondaryColor),
            ],
          ),

          const SizedBox(height: 16),

          // Speaker for letter
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'اضغط لسماع الحرف والكلمة:',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () async {
                  await AudioService.playLetterName(_letter.name);
                  await Future.delayed(const Duration(milliseconds: 500));
                  await AudioService.playExampleWord(_letter.exampleWord);
                },
                icon: const Icon(
                  Icons.play_circle_filled_rounded,
                  color: AppTheme.primaryColor,
                  size: 28,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLetterBubble(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Text(
        text,
        style: AppTheme.arabicLarge.copyWith(
          color: color,
          fontSize: 28,
        ),
      ),
    );
  }

  Widget _buildNavigationButtons(bool isLastLetter, ArabicLetter? nextLetter) {
    return Column(
      children: [
        // Primary action button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              AudioService.playClick();
              if (isLastLetter) {
                // All letters completed - go to main with celebration
                Navigator.popUntil(context, (route) => route.isFirst);
                _showCompletionDialog();
              } else if (nextLetter != null) {
                Navigator.pushReplacementNamed(
                  context,
                  '/tracing',
                  arguments: nextLetter,
                );
              }
            },
            icon: Icon(
              isLastLetter ? Icons.celebration_rounded : Icons.arrow_forward_rounded,
              size: 24,
            ),
            label: Text(
              isLastLetter ? 'لقد أكملت جميع الحروف! 🎉' : 'الحرف التالي: ${nextLetter?.letter ?? ''}',
              style: AppTheme.titleLarge,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              elevation: 4,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Secondary buttons row
        Row(
          children: [
            // Retry current letter
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  AudioService.playClick();
                  Navigator.pushReplacementNamed(
                    context,
                    '/tracing',
                    arguments: _letter,
                  );
                },
                icon: const Icon(Icons.replay_rounded, size: 20),
                label: const Text('إعادة'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Back to letters
            Expanded(
              child: TextButton.icon(
                onPressed: () {
                  AudioService.playClick();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(Icons.grid_view_rounded, size: 20),
                label: const Text('الحروف'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'تهانينا! 🏆',
          textAlign: TextAlign.center,
          style: AppTheme.arabicLarge,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              color: Colors.amber,
              size: 80,
            ),
            const SizedBox(height: 16),
            Text(
              'لقد أكملت تعلم جميع الحروف العربية الـ 28!',
              textAlign: TextAlign.center,
              style: AppTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'مجموع النجوم: ${ProgressService.getStars()} ⭐',
              textAlign: TextAlign.center,
              style: AppTheme.headlineSmall.copyWith(
                color: AppTheme.accentColor,
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                AudioService.playClick();
                Navigator.pop(context); // Close dialog
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('البدء من جديد'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
        actionsPadding: const EdgeInsets.only(bottom: 16),
      ),
    );
  }
}