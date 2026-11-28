import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

import '../models/letter_data.dart';
import '../services/progress_service.dart';
import '../services/audio_service.dart';
import '../utils/app_theme.dart';
import 'tracing_screen.dart';

class LetterSelectionScreen extends StatefulWidget {
  const LetterSelectionScreen({super.key});

  @override
  State<LetterSelectionScreen> createState() => _LetterSelectionScreenState();
}

class _LetterSelectionScreenState extends State<LetterSelectionScreen>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String? _lastCompletedLetter;
  bool _showConfetti = false;

  @override
  void initState() {
    super.initState();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();

    // Check for recently completed letter
    _checkLastCompleted();
  }

  void _checkLastCompleted() {
    final completed = ProgressService.getCompletedLetters();
    if (completed.isNotEmpty) {
      _lastCompletedLetter = completed.last;
      // Show confetti for the last completed letter
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() => _showConfetti = true);
          _confettiController.play();
        }
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completedLetters = ProgressService.getCompletedLetters();
    final totalLetters = LetterData.letters.length;
    final progress = ProgressService.getProgressPercentage(totalLetters);
    final currentLetterId = ProgressService.getCurrentLetter();
    final isMuted = ProgressService.isMuted();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFE8F5E9),
                    Color(0xFFF3E5F5),
                    Color(0xFFFCE4EC),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // Confetti
            if (_showConfetti)
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  colors: const [
                    Colors.red,
                    Colors.blue,
                    Colors.green,
                    Colors.yellow,
                    Colors.pink,
                    Colors.orange,
                    Colors.purple,
                  ],
                ),
              ),

            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Header
                  _buildHeader(progress, totalLetters, completedLetters.length),

                  // Resume button (if there's a current letter)
                  if (currentLetterId != null) _buildResumeButton(currentLetterId),

                  // Letter grid
                  Expanded(
                    child: _buildLetterGrid(completedLetters),
                  ),

                  // Bottom bar with stars and mute
                  _buildBottomBar(isMuted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(double progress, int total, int completed) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // App title
              const Text(
                'حروفي العربية',
                style: AppTheme.arabicXLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'تعلم كتابة الحروف بالترتيب',
                style: AppTheme.bodyLarge.copyWith(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 20),

              // Progress bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'التقدم: $completed من $total حرف',
                          style: AppTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${(progress * 100).toInt()}%',
                          style: AppTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        backgroundColor: Colors.grey[300],
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResumeButton(String letterId) {
    final letter = LetterData.getById(letterId);
    if (letter == null) return const SizedBox.shrink();

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: ElevatedButton.icon(
            onPressed: () {
              AudioService.playClick();
              Navigator.pushNamed(
                context,
                '/tracing',
                arguments: letter,
              );
            },
            icon: const Icon(Icons.play_arrow_rounded, size: 24),
            label: Text(
              'متابعة من حرف ${letter.letter}',
              style: AppTheme.titleLarge,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentColor,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLetterGrid(List<String> completedLetters) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.85,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: LetterData.letters.length,
          itemBuilder: (context, index) {
            final letter = LetterData.letters[index];
            final isCompleted = completedLetters.contains(letter.id);
            final isCurrent = ProgressService.getCurrentLetter() == letter.id;
            final isUnlocked = index == 0 || completedLetters.contains(
              LetterData.letters[index - 1].id,
            );

            return _buildLetterCard(
              letter,
              isCompleted: isCompleted,
              isCurrent: isCurrent,
              isUnlocked: isUnlocked,
              index: index,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLetterCard(
    ArabicLetter letter, {
    required bool isCompleted,
    required bool isCurrent,
    required bool isUnlocked,
    required int index,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isUnlocked
              ? () {
                  AudioService.playClick();
                  Navigator.pushNamed(
                    context,
                    '/tracing',
                    arguments: letter,
                  );
                }
              : null,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: isCompleted
                  ? AppTheme.successGradient
                  : (isCurrent
                      ? AppTheme.primaryGradient
                      : (isUnlocked
                          ? LinearGradient(
                              colors: [Colors.white, Colors.grey[100]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(
                              colors: [Colors.grey[200]!, Colors.grey[300]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ))),
              boxShadow: [
                BoxShadow(
                  color: (isCompleted || isCurrent)
                      ? AppTheme.primaryColor.withOpacity(0.3)
                      : Colors.grey.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              border: isCurrent
                  ? Border.all(color: AppTheme.accentColor, width: 3)
                  : null,
            ),
            child: Stack(
              children: [
                // Letter content
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Letter character
                    Text(
                      letter.letter,
                      style: AppTheme.arabicXLarge.copyWith(
                        color: isUnlocked
                            ? (isCompleted || isCurrent
                                ? Colors.white
                                : AppTheme.textPrimary)
                            : Colors.grey[400],
                        shadows: isUnlocked && (isCompleted || isCurrent)
                            ? [
                                Shadow(
                                  color: Colors.black.withOpacity(0.2),
                                  offset: const Offset(0, 2),
                                  blurRadius: 4,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Letter name
                    Text(
                      letter.name,
                      style: AppTheme.bodyMedium.copyWith(
                        color: isUnlocked
                            ? (isCompleted || isCurrent
                                ? Colors.white.withOpacity(0.9)
                                : AppTheme.textSecondary)
                            : Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),

                // Star for completed
                if (isCompleted)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.star_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),

                // Lock for locked
                if (!isUnlocked)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        color: Colors.grey[600],
                        size: 18,
                      ),
                    ),
                  ),

                // Pulse animation for current
                if (isCurrent)
                  Positioned.fill(
                    child: _PulseAnimation(
                      color: AppTheme.accentColor.withOpacity(0.3),
                    ),
                  ),

                // Number badge
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? (isCompleted || isCurrent
                              ? Colors.white.withOpacity(0.3)
                              : AppTheme.primaryColor.withOpacity(0.1))
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked
                            ? (isCompleted || isCurrent
                                ? Colors.white
                                : AppTheme.primaryColor)
                            : Colors.grey[500],
                        fontFamily: 'Amiri',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(bool isMuted) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Stars count
              Row(
                children: [
                  const Icon(
                    Icons.stars_rounded,
                    color: Colors.amber,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${ProgressService.getStars()}',
                    style: AppTheme.headlineSmall.copyWith(
                      color: AppTheme.accentColor,
                    ),
                  ),
                ],
              ),

              // Mute button
              IconButton(
                onPressed: () async {
                  AudioService.playClick();
                  await ProgressService.setMuted(!isMuted);
                  if (mounted) setState(() {});
                },
                icon: Icon(
                  isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  color: isMuted ? Colors.grey : AppTheme.primaryColor,
                  size: 28,
                ),
                tooltip: isMuted ? 'تفعيل الصوت' : 'كتم الصوت',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseAnimation extends StatefulWidget {
  final Color color;

  const _PulseAnimation({required this.color});

  @override
  State<_PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<_PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.color,
              width: 3 * (1 - _animation.value),
            ),
          ),
        );
      },
    );
  }
}