import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

import '../models/letter_data.dart';
import '../services/progress_service.dart';
import '../services/audio_service.dart';
import '../utils/app_theme.dart';
import 'reward_screen.dart';

class TracingScreen extends StatefulWidget {
  const TracingScreen({super.key});

  @override
  State<TracingScreen> createState() => _TracingScreenState();
}

class _TracingScreenState extends State<TracingScreen>
    with TickerProviderStateMixin {
  late ArabicLetter _letter;
  late ConfettiController _confettiController;
  late AnimationController _pulseController;
  late AnimationController _hintController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _hintAnimation;

  // Tracing state
  List<List<Offset>> _tracedStrokes = [];
  List<Offset> _currentStrokePoints = [];
  int _currentStrokeIndex = 0;
  double _strokeProgress = 0.0;
  bool _isCompleted = false;
  bool _showHint = false;
  bool _isMuted = false;
  Offset? _lastTouchPoint;

  // Settings
  static const double _traceThreshold = 35.0; // Distance threshold for valid tracing
  static const int _minPointsPerStroke = 10; // Minimum points to consider stroke attempted

  @override
  void initState() {
    super.initState();

    // Get letter from arguments
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is ArabicLetter) {
        setState(() {
          _letter = args;
        });
        _initializeLetter();
      }
    });

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _hintController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _hintAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _hintController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
  }

  void _initializeLetter() {
    _tracedStrokes = List.generate(_letter.strokes.length, (_) => <Offset>[]);
    _currentStrokeIndex = 0;
    _currentStrokePoints = [];
    _strokeProgress = 0.0;
    _isCompleted = false;
    _showHint = false;

    // Save current letter for resume
    ProgressService.setCurrentLetter(_letter.id);

    // Start hint timer
    _startHintTimer();

    // Play letter name
    AudioService.playLetterName(_letter.name);
  }

  void _startHintTimer() {
    _hintController.stop();
    _hintController.reset();
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_isCompleted && _currentStrokePoints.isEmpty) {
        setState(() => _showHint = true);
        _hintController.repeat(reverse: true);
        AudioService.playGuide();
      }
    });
  }

  void _resetHintTimer() {
    _hintController.stop();
    _hintController.reset();
    setState(() => _showHint = false);
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_isCompleted && _currentStrokePoints.isEmpty) {
        setState(() => _showHint = true);
        _hintController.repeat(reverse: true);
        AudioService.playGuide();
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _pulseController.dispose();
    _hintController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_letter == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentStroke = _letter.strokes[_currentStrokeIndex];
    final isLastStroke = _currentStrokeIndex == _letter.strokes.length - 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Stack(
          children: [
            // Background
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFAFAFA), Color(0xFFF5F5F5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // Confetti
            if (_isCompleted)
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
                  particleDrag: 0.05,
                  emissionFrequency: 0.02,
                  numberOfParticles: 50,
                  gravity: 0.1,
                ),
              ),

            // Main content
            SafeArea(
              child: Column(
                children: [
                  // Top bar
                  _buildTopBar(),

                  // Letter display and tracing area
                  Expanded(
                    child: _buildTracingArea(currentStroke, isLastStroke),
                  ),

                  // Bottom controls
                  _buildBottomControls(),
                ],
              ),
            ),

            // Completion overlay
            if (_isCompleted) _buildCompletionOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Back button
          IconButton(
            onPressed: () {
              AudioService.playClick();
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back_rounded, size: 28),
            tooltip: 'العودة',
          ),

          // Letter indicator
          Expanded(
            child: Column(
              children: [
                Text(
                  _letter.letter,
                  style: AppTheme.arabicXLarge.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  _letter.name,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          // Progress dots
          _buildStrokeProgressDots(),

          // Mute button
          IconButton(
            onPressed: () async {
              AudioService.playClick();
              final muted = !ProgressService.isMuted();
              await ProgressService.setMuted(muted);
              setState(() => _isMuted = muted);
            },
            icon: Icon(
              _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
              color: _isMuted ? Colors.grey : AppTheme.primaryColor,
              size: 28,
            ),
            tooltip: _isMuted ? 'تفعيل الصوت' : 'كتم الصوت',
          ),
        ],
      ),
    );
  }

  Widget _buildStrokeProgressDots() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_letter.strokes.length, (index) {
        final isCompleted = index < _currentStrokeIndex ||
            (index == _currentStrokeIndex && _strokeProgress > 0.9);
        final isCurrent = index == _currentStrokeIndex && !_isCompleted;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isCurrent ? 16 : 10,
          height: isCurrent ? 16 : 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? AppTheme.successColor
                : (isCurrent ? AppTheme.primaryColor : Colors.grey[300]),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: AppTheme.primaryColor.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }

  Widget _buildTracingArea(LetterStroke currentStroke, bool isLastStroke) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calculate scale to fit letter in available space
        final letterBounds = _letter.bounds;
        final availableWidth = constraints.maxWidth * 0.85;
        final availableHeight = constraints.maxHeight * 0.75;
        final scaleX = availableWidth / letterBounds.width;
        final scaleY = availableHeight / letterBounds.height;
        final scale = math.min(scaleX, scaleY) * _letter.letterScale;

        final centerX = constraints.maxWidth / 2;
        final centerY = constraints.maxHeight / 2;

        return GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          child: CustomPaint(
            size: Size(constraints.maxWidth, constraints.maxHeight),
            painter: _TracingPainter(
              letter: _letter,
              tracedStrokes: _tracedStrokes,
              currentStrokePoints: _currentStrokePoints,
              currentStrokeIndex: _currentStrokeIndex,
              strokeProgress: _strokeProgress,
              scale: scale,
              center: Offset(centerX, centerY),
              showHint: _showHint,
              hintAnimation: _hintAnimation,
              pulseAnimation: _pulseAnimation,
              currentStrokeStart: currentStroke.startPoint,
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomControls() {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Retry button
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _resetTracing,
              icon: const Icon(Icons.refresh_rounded, size: 22),
              label: Text('إعادة', style: AppTheme.titleLarge),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Next/Skip stroke button (if multi-stroke)
          if (_letter.strokes.length > 1)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _nextStroke,
                icon: const Icon(Icons.skip_next_rounded, size: 22),
                label: Text('التالي', style: AppTheme.titleLarge),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

          const SizedBox(width: 16),

          // Home button
          Expanded(
            child: TextButton.icon(
              onPressed: () {
                AudioService.playClick();
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              icon: const Icon(Icons.home_rounded, size: 22),
              label: Text('الرئيسية', style: AppTheme.bodyLarge),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Celebration animation
            ScaleTransition(
              scale: _pulseAnimation,
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: AppTheme.rewardGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentColor.withOpacity(0.5),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.stars_rounded,
                  color: Colors.white,
                  size: 80,
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'أحسنت! 🎉',
              style: AppTheme.arabicXLarge.copyWith(
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'لقد أكملت حرف ${_letter.letter}',
              style: AppTheme.headlineMedium.copyWith(
                color: Colors.white.withOpacity(0.9),
              ),
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Replay letter
                ElevatedButton.icon(
                  onPressed: () {
                    AudioService.playClick();
                    _resetTracing();
                  },
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('مرة أخرى'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Continue to reward
                ElevatedButton.icon(
                  onPressed: _goToReward,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('متابعة'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.accentColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _onPanStart(DragStartDetails details) {
    if (_isCompleted) return;

    _resetHintTimer();
    _lastTouchPoint = details.localPosition;
    _currentStrokePoints = [details.localPosition];
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isCompleted) return;

    final currentPoint = details.localPosition;

    // Check if point is near the target path
    if (_isNearTargetPath(currentPoint)) {
      _currentStrokePoints.add(currentPoint);
      _lastTouchPoint = currentPoint;
      _updateStrokeProgress();
      setState(() {});
    } else if (_lastTouchPoint != null) {
      // Gentle guide back - add a point towards the path
      final nearestPoint = _getNearestPointOnPath(currentPoint);
      if (nearestPoint != null) {
        // Add intermediate points to guide back
        final dx = nearestPoint.dx - _lastTouchPoint!.dx;
        final dy = nearestPoint.dy - _lastTouchPoint!.dy;
        final steps = (math.sqrt(dx * dx + dy * dy) / 10).ceil();

        for (int i = 1; i <= steps; i++) {
          final t = i / steps;
          _currentStrokePoints.add(Offset(
            _lastTouchPoint!.dx + dx * t,
            _lastTouchPoint!.dy + dy * t,
          ));
        }
        _lastTouchPoint = nearestPoint;
        setState(() {});
      }
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isCompleted) return;

    _checkStrokeCompletion();
  }

  bool _isNearTargetPath(Offset point) {
    final currentStroke = _letter.strokes[_currentStrokeIndex];
    final painterScale = 1.0; // We'll calculate this in painter

    // Check distance to current stroke path
    for (int i = 0; i < currentStroke.points.length - 1; i++) {
      final p1 = currentStroke.points[i];
      final p2 = currentStroke.points[i + 1];
      final distance = _distancePointToLine(point, p1, p2);
      if (distance < _traceThreshold) return true;
    }

    return false;
  }

  Offset? _getNearestPointOnPath(Offset point) {
    final currentStroke = _letter.strokes[_currentStrokeIndex];
    Offset? nearest;
    double minDist = double.infinity;

    for (int i = 0; i < currentStroke.points.length - 1; i++) {
      final p1 = currentStroke.points[i];
      final p2 = currentStroke.points[i + 1];
      final dist = _distancePointToLine(point, p1, p2);
      if (dist < minDist) {
        minDist = dist;
        // Project point onto line segment
        final lineVec = p2 - p1;
        final pointVec = point - p1;
        final lineLen = lineVec.distance;
        if (lineLen > 0) {
          final t = ((pointVec.dx * lineVec.dx + pointVec.dy * lineVec.dy) /
              (lineLen * lineLen)).clamp(0.0, 1.0);
          nearest = p1 + lineVec * t;
        }
      }
    }

    return nearest;
  }

  double _distancePointToLine(Offset point, Offset lineStart, Offset lineEnd) {
    final lineVec = lineEnd - lineStart;
    final pointVec = point - lineStart;
    final lineLen = lineVec.distance;

    if (lineLen == 0) return pointVec.distance;

    final t = (pointVec.dx * lineVec.dx + pointVec.dy * lineVec.dy) /
        (lineLen * lineLen);
    final clampedT = t.clamp(0.0, 1.0);
    final closest = lineStart + lineVec * clampedT;
    return (point - closest).distance;
  }

  void _updateStrokeProgress() {
    if (_currentStrokePoints.length < 2) return;

    final currentStroke = _letter.strokes[_currentStrokeIndex];

    // Calculate how much of the stroke has been traced
    double tracedLength = 0;
    for (int i = 0; i < _currentStrokePoints.length - 1; i++) {
      tracedLength += (_currentStrokePoints[i] - _currentStrokePoints[i + 1]).distance;
    }

    double totalStrokeLength = 0;
    for (int i = 0; i < currentStroke.points.length - 1; i++) {
      totalStrokeLength += (currentStroke.points[i] - currentStroke.points[i + 1]).distance;
    }

    if (totalStrokeLength > 0) {
      _strokeProgress = (tracedLength / totalStrokeLength).clamp(0.0, 1.0);
    }
  }

  void _checkStrokeCompletion() {
    if (_currentStrokePoints.length < _minPointsPerStroke) {
      // Not enough points, reset current stroke
      _currentStrokePoints = [];
      _strokeProgress = 0.0;
      _resetHintTimer();
      setState(() {});
      return;
    }

    // Check if stroke is sufficiently complete
    if (_strokeProgress >= 0.7) {
      // Stroke completed!
      _tracedStrokes[_currentStrokeIndex] = List.from(_currentStrokePoints);

      if (_currentStrokeIndex < _letter.strokes.length - 1) {
        // Move to next stroke
        _currentStrokeIndex++;
        _currentStrokePoints = [];
        _strokeProgress = 0.0;
        _resetHintTimer();

        // Play sound for next stroke
        AudioService.playClick();

        // Speak stroke number
        AudioService.speak('السطر ${_currentStrokeIndex + 1}');
      } else {
        // All strokes completed!
        _completeLetter();
      }
    } else {
      // Not complete enough, reset current stroke
      _currentStrokePoints = [];
      _strokeProgress = 0.0;
      _resetHintTimer();
      AudioService.playGuide();
    }

    setState(() {});
  }

  void _completeLetter() async {
    _isCompleted = true;
    _confettiController.play();

    // Mark as completed in progress
    await ProgressService.markCompleted(_letter.id);
    await ProgressService.clearCurrentLetter();

    // Play success sound and letter name
    await AudioService.playSuccess();
    await AudioService.playLetterName(_letter.name);
    await AudioService.playExampleWord(_letter.exampleWord);

    setState(() {});
  }

  void _resetTracing() {
    AudioService.playClick();
    _tracedStrokes = List.generate(_letter.strokes.length, (_) => <Offset>[]);
    _currentStrokeIndex = 0;
    _currentStrokePoints = [];
    _strokeProgress = 0.0;
    _isCompleted = false;
    _showHint = false;
    _hintController.stop();
    _hintController.reset();
    _resetHintTimer();
    setState(() {});
  }

  void _nextStroke() {
    if (_currentStrokeIndex < _letter.strokes.length - 1) {
      AudioService.playClick();
      _tracedStrokes[_currentStrokeIndex] = List.from(_currentStrokePoints);
      _currentStrokeIndex++;
      _currentStrokePoints = [];
      _strokeProgress = 0.0;
      _resetHintTimer();
      AudioService.speak('السطر ${_currentStrokeIndex + 1}');
      setState(() {});
    }
  }

  void _goToReward() {
    Navigator.pushReplacementNamed(
      context,
      '/reward',
      arguments: _letter,
    );
  }
}

class _TracingPainter extends CustomPainter {
  final ArabicLetter letter;
  final List<List<Offset>> tracedStrokes;
  final List<Offset> currentStrokePoints;
  final int currentStrokeIndex;
  final double strokeProgress;
  final double scale;
  final Offset center;
  final bool showHint;
  final Animation<double> hintAnimation;
  final Animation<double> pulseAnimation;
  final Offset currentStrokeStart;

  _TracingPainter({
    required this.letter,
    required this.tracedStrokes,
    required this.currentStrokePoints,
    required this.currentStrokeIndex,
    required this.strokeProgress,
    required this.scale,
    required this.center,
    required this.showHint,
    required this.hintAnimation,
    required this.pulseAnimation,
    required this.currentStrokeStart,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate letter center offset
    final letterBounds = letter.bounds;
    final letterCenter = Offset(
      center.dx - (letterBounds.center.dx * scale),
      center.dy - (letterBounds.center.dy * scale),
    );

    // 1. Draw completed strokes (colored)
    for (int i = 0; i < tracedStrokes.length; i++) {
      if (tracedStrokes[i].isNotEmpty) {
        final stroke = letter.strokes[i];
        _drawStrokePath(
          canvas,
          tracedStrokes[i],
          stroke.color,
          stroke.width * scale * 0.8,
          isCompleted: true,
        );
      }
    }

    // 2. Draw remaining strokes as dotted paths
    for (int i = currentStrokeIndex; i < letter.strokes.length; i++) {
      final stroke = letter.strokes[i];
      final isCurrent = i == currentStrokeIndex;

      if (isCurrent) {
        // Draw current stroke with progress
        _drawDottedPath(canvas, stroke, letterCenter, stroke.color.withOpacity(0.3));
        // Draw traced portion
        if (currentStrokePoints.length > 1) {
          _drawStrokePath(
            canvas,
            currentStrokePoints,
            stroke.color,
            stroke.width * scale,
            isCompleted: false,
          );
        }
      } else {
        // Draw future strokes as faint dotted
        _drawDottedPath(
          canvas,
          stroke,
          letterCenter,
          stroke.color.withOpacity(0.15),
        );
      }
    }

    // 3. Draw starting point indicator for current stroke
    if (!letter.strokes[currentStrokeIndex].points.isEmpty) {
      _drawStartPoint(canvas, letterCenter);
    }

    // 4. Draw direction arrows for current stroke
    if (showHint) {
      _drawDirectionArrows(canvas, letterCenter);
    }

    // 5. Draw finger cue animation
    if (showHint && currentStrokePoints.isEmpty) {
      _drawFingerCue(canvas, letterCenter);
    }
  }

  void _drawStrokePath(
    Canvas canvas,
    List<Offset> points,
    Color color,
    double width, {
    required bool isCompleted,
  }) {
    if (points.length < 2) return;

    final path = Path();
    path.moveTo(points.first.dx, points.first.dy);

    // Smooth the path using quadratic Bezier curves
    for (int i = 1; i < points.length - 1; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final p2 = points[i + 1];
      final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
      path.quadraticBezierTo(p1.dx, p1.dy, mid.dx, mid.dy);
    }

    // Handle last point
    if (points.length > 1) {
      path.lineTo(points.last.dx, points.last.dy);
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (isCompleted) {
      paint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    }

    canvas.drawPath(path, paint);
  }

  void _drawDottedPath(
    Canvas canvas,
    LetterStroke stroke,
    Offset letterCenter,
    Color color,
  ) {
    final path = Path();
    final points = stroke.points;

    for (int i = 0; i < points.length; i++) {
      final p = Offset(
        letterCenter.dx + points[i].dx * scale,
        letterCenter.dy + points[i].dy * scale,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke.width * scale * 0.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Draw as dashed line
    final dashPath = _createDashedPath(path);
    canvas.drawPath(dashPath, paint);
  }

  Path _createDashedPath(Path source) {
    final dashPath = Path();
    final metrics = source.computeMetrics();

    for (final metric in metrics) {
      double distance = 0;
      const dashLength = 15.0;
      const gapLength = 10.0;

      while (distance < metric.length) {
        final extractPath = metric.extractPath(distance, distance + dashLength);
        dashPath.addPath(extractPath, Offset.zero);
        distance += dashLength + gapLength;
      }
    }

    return dashPath;
  }

  void _drawStartPoint(Canvas canvas, Offset letterCenter) {
    final startPoint = Offset(
      letterCenter.dx + currentStrokeStart.dx * scale,
      letterCenter.dy + currentStrokeStart.dy * scale,
    );

    // Pulsing circle
    final pulseRadius = 16 * pulseAnimation.value * scale;

    // Outer glow
    final glowPaint = Paint()
      ..color = AppTheme.primaryColor.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(startPoint, pulseRadius, glowPaint);

    // Inner circle
    final innerPaint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(startPoint, 10 * scale, innerPaint);

    // White center
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(startPoint, 5 * scale, centerPaint);

    // Number label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${currentStrokeIndex + 1}',
        style: TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 16 * scale,
          fontWeight: FontWeight.bold,
          fontFamily: 'Amiri',
        ),
      ),
      textDirection: TextDirection.rtl,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        startPoint.dx - textPainter.width / 2,
        startPoint.dy - textPainter.height / 2 - 20 * scale,
      ),
    );
  }

  void _drawDirectionArrows(Canvas canvas, Offset letterCenter) {
    final currentStroke = letter.strokes[currentStrokeIndex];
    final points = currentStroke.points;

    if (points.length < 2) return;

    // Draw arrows along the path
    for (int i = 0; i < points.length - 1; i += 3) {
      final p1 = Offset(
        letterCenter.dx + points[i].dx * scale,
        letterCenter.dy + points[i].dy * scale,
      );
      final p2 = Offset(
        letterCenter.dx + points[i + 1].dx * scale,
        letterCenter.dy + points[i + 1].dy * scale,
      );

      _drawArrow(canvas, p1, p2, currentStroke.color.withOpacity(0.6));
    }
  }

  void _drawArrow(Canvas canvas, Offset from, Offset to, Color color) {
    final direction = (to - from) / (to - from).distance;
    final midPoint = from + direction * (to - from).distance / 2;
    final arrowSize = 12.0;

    final path = Path();
    path.moveTo(midPoint.dx, midPoint.dy);
    path.lineTo(
      midPoint.dx - direction.dx * arrowSize + direction.dy * arrowSize / 2,
      midPoint.dy - direction.dy * arrowSize - direction.dx * arrowSize / 2,
    );
    path.moveTo(midPoint.dx, midPoint.dy);
    path.lineTo(
      midPoint.dx - direction.dx * arrowSize - direction.dy * arrowSize / 2,
      midPoint.dy - direction.dy * arrowSize + direction.dx * arrowSize / 2,
    );

    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, paint);
  }

  void _drawFingerCue(Canvas canvas, Offset letterCenter) {
    final startPoint = Offset(
      letterCenter.dx + currentStrokeStart.dx * scale,
      letterCenter.dy + currentStrokeStart.dy * scale,
    );

    // Animated finger pointing
    final offsetY = math.sin(hintAnimation.value * 2 * math.pi) * 20 * scale;

    // Simple finger icon (circle with line)
    final fingerPaint = Paint()
      ..color = AppTheme.accentColor
      ..style = PaintingStyle.fill;

    // Finger tip
    canvas.drawCircle(
      Offset(startPoint.dx, startPoint.dy - 40 * scale - offsetY),
      12 * scale,
      fingerPaint,
    );

    // Finger line
    final linePaint = Paint()
      ..color = AppTheme.accentColor
      ..strokeWidth = 8 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(startPoint.dx, startPoint.dy - 25 * scale - offsetY),
      Offset(startPoint.dx, startPoint.dy - 45 * scale - offsetY),
      linePaint,
    );

    // Bounce animation indicator
    final bouncePaint = Paint()
      ..color = AppTheme.accentColor.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(startPoint.dx, startPoint.dy - 40 * scale - offsetY),
      (18 + 5 * hintAnimation.value) * scale,
      bouncePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TracingPainter oldDelegate) {
    return oldDelegate.tracedStrokes != tracedStrokes ||
        oldDelegate.currentStrokePoints != currentStrokePoints ||
        oldDelegate.currentStrokeIndex != currentStrokeIndex ||
        oldDelegate.strokeProgress != strokeProgress ||
        oldDelegate.showHint != showHint ||
        oldDelegate.hintAnimation.value != hintAnimation.value ||
        oldDelegate.pulseAnimation.value != pulseAnimation.value;
  }
}