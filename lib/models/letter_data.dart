import 'dart:math' show min, max;

import 'package:flutter/material.dart';

/// Represents a single Arabic letter with all its data
class ArabicLetter {
  final String id;
  final String letter;
  final String name;
  final String exampleWord;
  final String exampleWordMeaning;
  final String imageAsset;
  final List<LetterStroke> strokes;
  final Offset letterCenter;
  final double letterScale;

  const ArabicLetter({
    required this.id,
    required this.letter,
    required this.name,
    required this.exampleWord,
    required this.exampleWordMeaning,
    required this.imageAsset,
    required this.strokes,
    this.letterCenter = Offset.zero,
    this.letterScale = 1.0,
  });

  /// Get the bounding box of all strokes
  Rect get bounds {
    double minX = double.infinity;
    double minY = double.infinity;
    double maxX = double.negativeInfinity;
    double maxY = double.negativeInfinity;

    for (final stroke in strokes) {
      for (final point in stroke.points) {
        minX = min(minX, point.dx);
        minY = min(minY, point.dy);
        maxX = max(maxX, point.dx);
        maxY = max(maxY, point.dy);
      }
    }

    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  /// Get the starting point of the first stroke
  Offset get startPoint => strokes.isNotEmpty ? strokes.first.points.first : Offset.zero;

  /// Check if a point is near the letter path (for tracing validation)
  bool isNearPath(Offset point, {double threshold = 30.0}) {
    for (final stroke in strokes) {
      for (int i = 0; i < stroke.points.length - 1; i++) {
        final p1 = stroke.points[i];
        final p2 = stroke.points[i + 1];
        final distance = _distancePointToLine(point, p1, p2);
        if (distance < threshold) return true;
      }
    }
    return false;
  }

  /// Get progress along the letter path (0.0 to 1.0)
  double getProgress(List<Offset> tracedPoints) {
    if (tracedPoints.isEmpty) return 0.0;

    double totalPathLength = 0;
    for (final stroke in strokes) {
      for (int i = 0; i < stroke.points.length - 1; i++) {
        totalPathLength += (stroke.points[i] - stroke.points[i + 1]).distance;
      }
    }

    if (totalPathLength == 0) return 0.0;

    double tracedLength = 0;
    for (int i = 0; i < tracedPoints.length - 1; i++) {
      tracedLength += (tracedPoints[i] - tracedPoints[i + 1]).distance;
    }

    return (tracedLength / totalPathLength).clamp(0.0, 1.0);
  }

  double _distancePointToLine(Offset point, Offset lineStart, Offset lineEnd) {
    final lineVec = lineEnd - lineStart;
    final pointVec = point - lineStart;
    final lineLen = lineVec.distance;

    if (lineLen == 0) return pointVec.distance;

    final t = (pointVec.dx * lineVec.dx + pointVec.dy * lineVec.dy) / (lineLen * lineLen);
    final clampedT = t.clamp(0.0, 1.0);
    final closest = lineStart + lineVec * clampedT;
    return (point - closest).distance;
  }
}

/// Represents a single stroke in a letter
class LetterStroke {
  final int order;
  final List<Offset> points;
  final Color color;
  final double width;

  const LetterStroke({
    required this.order,
    required this.points,
    this.color = Colors.blue,
    this.width = 8.0,
  });

  /// Get the path for this stroke
  Path get path {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    return path;
  }

  /// Get the starting point of this stroke
  Offset get startPoint => points.isNotEmpty ? points.first : Offset.zero;

  /// Get the ending point of this stroke
  Offset get endPoint => points.isNotEmpty ? points.last : Offset.zero;
}

/// All Arabic letters data
class LetterData {
  static const List<ArabicLetter> letters = [
    // ا - Alif
    ArabicLetter(
      id: 'alef',
      letter: 'ا',
      name: 'ألف',
      exampleWord: 'أسد',
      exampleWordMeaning: 'Lion',
      imageAsset: 'assets/images/asad.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(0, -120),
            const Offset(0, 120),
          ],
          color: Colors.red,
        ),
      ],
    ),
    // ب - Ba
    ArabicLetter(
      id: 'ba',
      letter: 'ب',
      name: 'بَاء',
      exampleWord: 'بطة',
      exampleWordMeaning: 'Duck',
      imageAsset: 'assets/images/batta.png',
      letterCenter: const Offset(-15, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 60),
            const Offset(0, 80),
            const Offset(50, 60),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.blue,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-15, 0),
            const Offset(-15, 15),
          ],
          color: Colors.blue,
        ),
      ],
    ),
    // ت - Ta
    ArabicLetter(
      id: 'ta',
      letter: 'ت',
      name: 'تَاء',
      exampleWord: 'تفاح',
      exampleWordMeaning: 'Apple',
      imageAsset: 'assets/images/tuffah.png',
      letterCenter: const Offset(-15, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 60),
            const Offset(0, 80),
            const Offset(50, 60),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.green,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-30, 30),
            const Offset(-30, 45),
          ],
          color: Colors.green,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(0, 30),
            const Offset(0, 45),
          ],
          color: Colors.green,
        ),
      ],
    ),
    // ث - Tha
    ArabicLetter(
      id: 'tha',
      letter: 'ث',
      name: 'ثَاء',
      exampleWord: 'ثعلب',
      exampleWordMeaning: 'Fox',
      imageAsset: 'assets/images/thaleb.png',
      letterCenter: const Offset(-15, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 60),
            const Offset(0, 80),
            const Offset(50, 60),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.orange,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-40, 30),
            const Offset(-40, 45),
          ],
          color: Colors.orange,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(-15, 30),
            const Offset(-15, 45),
          ],
          color: Colors.orange,
        ),
        LetterStroke(
          order: 4,
          points: [
            const Offset(10, 30),
            const Offset(10, 45),
          ],
          color: Colors.orange,
        ),
      ],
    ),
    // ج - Jim
    ArabicLetter(
      id: 'jim',
      letter: 'ج',
      name: 'جِيم',
      exampleWord: 'جمل',
      exampleWordMeaning: 'Camel',
      imageAsset: 'assets/images/jamal.png',
      letterCenter: const Offset(-10, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-50, -10),
            const Offset(-30, -40),
            const Offset(0, -50),
            const Offset(30, -40),
            const Offset(50, -10),
            const Offset(30, 30),
            const Offset(0, 50),
            const Offset(-30, 30),
            const Offset(-50, -10),
          ],
          color: Colors.purple,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, 0),
            const Offset(-10, 15),
          ],
          color: Colors.purple,
        ),
      ],
    ),
    // ح - Ha
    ArabicLetter(
      id: 'ha',
      letter: 'ح',
      name: 'حَاء',
      exampleWord: 'حوت',
      exampleWordMeaning: 'Whale',
      imageAsset: 'assets/images/hout.png',
      letterCenter: const Offset(-15, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 60),
            const Offset(0, 80),
            const Offset(50, 60),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.teal,
        ),
      ],
    ),
    // خ - Kha
    ArabicLetter(
      id: 'kha',
      letter: 'خ',
      name: 'خَاء',
      exampleWord: 'خروف',
      exampleWordMeaning: 'Sheep',
      imageAsset: 'assets/images/kharouf.png',
      letterCenter: const Offset(-15, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 60),
            const Offset(0, 80),
            const Offset(50, 60),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.brown,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-30, 30),
            const Offset(-30, 45),
          ],
          color: Colors.brown,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(0, 30),
            const Offset(0, 45),
          ],
          color: Colors.brown,
        ),
      ],
    ),
    // د - Dal
    ArabicLetter(
      id: 'dal',
      letter: 'د',
      name: 'دَال',
      exampleWord: 'دجاجة',
      exampleWordMeaning: 'Chicken',
      imageAsset: 'assets/images/dajaja.png',
      letterCenter: const Offset(0, 20),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-50, -60),
            const Offset(0, 0),
            const Offset(-50, 60),
          ],
          color: Colors.pink,
        ),
      ],
    ),
    // ذ - Thal
    ArabicLetter(
      id: 'thal',
      letter: 'ذ',
      name: 'ذَال',
      exampleWord: 'ذئب',
      exampleWordMeaning: 'Wolf',
      imageAsset: 'assets/images/dhiab.png',
      letterCenter: const Offset(0, 20),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-50, -60),
            const Offset(0, 0),
            const Offset(-50, 60),
          ],
          color: Colors.deepOrange,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-15, 0),
            const Offset(-15, 15),
          ],
          color: Colors.deepOrange,
        ),
      ],
    ),
    // ر - Ra
    ArabicLetter(
      id: 'ra',
      letter: 'ر',
      name: 'رَاء',
      exampleWord: 'رمان',
      exampleWordMeaning: 'Pomegranate',
      imageAsset: 'assets/images/rumman.png',
      letterCenter: const Offset(0, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -30),
            const Offset(0, 10),
            const Offset(-40, 50),
          ],
          color: Colors.cyan,
        ),
      ],
    ),
    // ز - Zay
    ArabicLetter(
      id: 'zay',
      letter: 'ز',
      name: 'زَاي',
      exampleWord: 'زهر',
      exampleWordMeaning: 'Flower',
      imageAsset: 'assets/images/zahr.png',
      letterCenter: const Offset(0, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -30),
            const Offset(0, 10),
            const Offset(-40, 50),
          ],
          color: Colors.lime,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-15, -5),
            const Offset(-15, 10),
          ],
          color: Colors.lime,
        ),
      ],
    ),
    // س - Sin
    ArabicLetter(
      id: 'sin',
      letter: 'س',
      name: 'سِين',
      exampleWord: 'سمكة',
      exampleWordMeaning: 'Fish',
      imageAsset: 'assets/images/samaka.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-70, 10),
            const Offset(-40, -30),
            const Offset(-10, 10),
            const Offset(20, -30),
            const Offset(50, 10),
          ],
          color: Colors.indigo,
        ),
      ],
    ),
    // ش - Shin
    ArabicLetter(
      id: 'shin',
      letter: 'ش',
      name: 'شِين',
      exampleWord: 'شمس',
      exampleWordMeaning: 'Sun',
      imageAsset: 'assets/images/shams.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-70, 10),
            const Offset(-40, -30),
            const Offset(-10, 10),
            const Offset(20, -30),
            const Offset(50, 10),
          ],
          color: Colors.amber,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-55, 25),
            const Offset(-55, 40),
          ],
          color: Colors.amber,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(-25, 25),
            const Offset(-25, 40),
          ],
          color: Colors.amber,
        ),
        LetterStroke(
          order: 4,
          points: [
            const Offset(5, 25),
            const Offset(5, 40),
          ],
          color: Colors.amber,
        ),
      ],
    ),
    // ص - Sad
    ArabicLetter(
      id: 'sad',
      letter: 'ص',
      name: 'صَاد',
      exampleWord: 'صقر',
      exampleWordMeaning: 'Falcon',
      imageAsset: 'assets/images/saqr.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 50),
            const Offset(0, 70),
            const Offset(50, 50),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.deepPurple,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, -40),
            const Offset(-10, -10),
            const Offset(20, -10),
            const Offset(20, -40),
            const Offset(-10, -40),
          ],
          color: Colors.deepPurple,
        ),
      ],
    ),
    // ض - Dad
    ArabicLetter(
      id: 'dad',
      letter: 'ض',
      name: 'ضَاد',
      exampleWord: 'ضفدع',
      exampleWordMeaning: 'Frog',
      imageAsset: 'assets/images/difda.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 50),
            const Offset(0, 70),
            const Offset(50, 50),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.redAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, -40),
            const Offset(-10, -10),
            const Offset(20, -10),
            const Offset(20, -40),
            const Offset(-10, -40),
          ],
          color: Colors.redAccent,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(25, -10),
            const Offset(25, 5),
          ],
          color: Colors.redAccent,
        ),
      ],
    ),
    // ط - Ta (emphatic)
    ArabicLetter(
      id: 'ta_em',
      letter: 'ط',
      name: 'طَاء',
      exampleWord: 'طائر',
      exampleWordMeaning: 'Bird',
      imageAsset: 'assets/images/tair.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 50),
            const Offset(0, 70),
            const Offset(50, 50),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.orangeAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, -40),
            const Offset(-10, -10),
            const Offset(20, -10),
            const Offset(20, -40),
            const Offset(-10, -40),
          ],
          color: Colors.orangeAccent,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(25, -5),
            const Offset(25, 35),
          ],
          color: Colors.orangeAccent,
        ),
      ],
    ),
    // ظ - Za (emphatic)
    ArabicLetter(
      id: 'za_em',
      letter: 'ظ',
      name: 'ظَاء',
      exampleWord: 'ظبي',
      exampleWordMeaning: 'Gazelle',
      imageAsset: 'assets/images/zabi.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 50),
            const Offset(0, 70),
            const Offset(50, 50),
            const Offset(50, -20),
            const Offset(-60, -20),
          ],
          color: Colors.tealAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, -40),
            const Offset(-10, -10),
            const Offset(20, -10),
            const Offset(20, -40),
            const Offset(-10, -40),
          ],
          color: Colors.tealAccent,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(25, -5),
            const Offset(25, 35),
          ],
          color: Colors.tealAccent,
        ),
        LetterStroke(
          order: 4,
          points: [
            const Offset(-30, 20),
            const Offset(-30, 35),
          ],
          color: Colors.tealAccent,
        ),
      ],
    ),
    // ع - Ain
    ArabicLetter(
      id: 'ain',
      letter: 'ع',
      name: 'عَيْن',
      exampleWord: 'عنب',
      exampleWordMeaning: 'Grapes',
      imageAsset: 'assets/images/inab.png',
      letterCenter: const Offset(-10, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -30),
            const Offset(-20, -50),
            const Offset(10, -40),
            const Offset(30, -10),
            const Offset(10, 30),
            const Offset(-20, 50),
            const Offset(-40, 30),
            const Offset(-50, 0),
            const Offset(-40, -30),
          ],
          color: Colors.blueGrey,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, 10),
            const Offset(-10, 25),
          ],
          color: Colors.blueGrey,
        ),
      ],
    ),
    // غ - Ghain
    ArabicLetter(
      id: 'ghain',
      letter: 'غ',
      name: 'غَيْن',
      exampleWord: 'غزال',
      exampleWordMeaning: 'Deer',
      imageAsset: 'assets/images/ghazal.png',
      letterCenter: const Offset(-10, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -30),
            const Offset(-20, -50),
            const Offset(10, -40),
            const Offset(30, -10),
            const Offset(10, 30),
            const Offset(-20, 50),
            const Offset(-40, 30),
            const Offset(-50, 0),
            const Offset(-40, -30),
          ],
          color: Colors.greenAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, 10),
            const Offset(-10, 25),
          ],
          color: Colors.greenAccent,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(15, 15),
            const Offset(15, 30),
          ],
          color: Colors.greenAccent,
        ),
      ],
    ),
    // ف - Fa
    ArabicLetter(
      id: 'fa',
      letter: 'ف',
      name: 'فَاء',
      exampleWord: 'فيل',
      exampleWordMeaning: 'Elephant',
      imageAsset: 'assets/images/fil.png',
      letterCenter: const Offset(-20, -10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -50),
            const Offset(-20, -20),
            const Offset(0, -50),
            const Offset(-20, -20),
            const Offset(-40, 10),
          ],
          color: Colors.pinkAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-10, -35),
            const Offset(-10, -20),
          ],
          color: Colors.pinkAccent,
        ),
      ],
    ),
    // ق - Qaf
    ArabicLetter(
      id: 'qaf',
      letter: 'ق',
      name: 'قَاف',
      exampleWord: 'قمر',
      exampleWordMeaning: 'Moon',
      imageAsset: 'assets/images/qamar.png',
      letterCenter: const Offset(-10, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -30),
            const Offset(-20, -50),
            const Offset(10, -40),
            const Offset(30, -10),
            const Offset(10, 30),
            const Offset(-20, 50),
            const Offset(-40, 30),
            const Offset(-50, 0),
            const Offset(-40, -30),
          ],
          color: Colors.lightBlue,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(15, 20),
            const Offset(15, 35),
          ],
          color: Colors.lightBlue,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(-5, 20),
            const Offset(-5, 35),
          ],
          color: Colors.lightBlue,
        ),
      ],
    ),
    // ك - Kaf
    ArabicLetter(
      id: 'kaf',
      letter: 'ك',
      name: 'كَاف',
      exampleWord: 'كتاب',
      exampleWordMeaning: 'Book',
      imageAsset: 'assets/images/kitab.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -30),
            const Offset(-20, 10),
            const Offset(-60, 50),
          ],
          color: Colors.amberAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-20, 10),
            const Offset(30, -20),
            const Offset(30, 40),
            const Offset(-20, 10),
          ],
          color: Colors.amberAccent,
        ),
      ],
    ),
    // ل - Lam
    ArabicLetter(
      id: 'lam',
      letter: 'ل',
      name: 'لَام',
      exampleWord: 'ليمون',
      exampleWordMeaning: 'Lemon',
      imageAsset: 'assets/images/laymun.png',
      letterCenter: const Offset(-20, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-30, -60),
            const Offset(-30, 40),
            const Offset(30, 40),
          ],
          color: Colors.lightGreen,
        ),
      ],
    ),
    // م - Mim
    ArabicLetter(
      id: 'mim',
      letter: 'م',
      name: 'مِيم',
      exampleWord: 'موز',
      exampleWordMeaning: 'Banana',
      imageAsset: 'assets/images/muz.png',
      letterCenter: const Offset(0, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -10),
            const Offset(-20, -40),
            const Offset(0, -10),
            const Offset(20, -40),
            const Offset(40, -10),
          ],
          color: Colors.deepPurpleAccent,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(40, -10),
            const Offset(40, 40),
            const Offset(-40, 40),
            const Offset(-40, -10),
          ],
          color: Colors.deepPurpleAccent,
        ),
      ],
    ),
    // ن - Nun
    ArabicLetter(
      id: 'nun',
      letter: 'ن',
      name: 'نُون',
      exampleWord: 'نحلة',
      exampleWordMeaning: 'Bee',
      imageAsset: 'assets/images/nahla.png',
      letterCenter: const Offset(-15, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-60, -20),
            const Offset(-60, 50),
            const Offset(-10, 70),
            const Offset(40, 50),
            const Offset(40, -20),
            const Offset(-60, -20),
          ],
          color: Colors.brown,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-15, 0),
            const Offset(-15, 15),
          ],
          color: Colors.brown,
        ),
      ],
    ),
    // هـ - Ha (final form)
    ArabicLetter(
      id: 'ha_final',
      letter: 'هـ',
      name: 'هَاء',
      exampleWord: 'هدية',
      exampleWordMeaning: 'Gift',
      imageAsset: 'assets/images/hadiya.png',
      letterCenter: const Offset(0, 0),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-40, -30),
            const Offset(-10, -50),
            const Offset(20, -30),
            const Offset(40, 0),
            const Offset(20, 30),
            const Offset(-10, 50),
            const Offset(-40, 30),
            const Offset(-50, 0),
            const Offset(-40, -30),
          ],
          color: Colors.cyanAccent,
        ),
      ],
    ),
    // و - Waw
    ArabicLetter(
      id: 'waw',
      letter: 'و',
      name: 'وَاو',
      exampleWord: 'وردة',
      exampleWordMeaning: 'Rose',
      imageAsset: 'assets/images/warda.png',
      letterCenter: const Offset(0, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-20, -60),
            const Offset(0, -40),
            const Offset(20, -60),
            const Offset(30, -30),
            const Offset(20, 0),
            const Offset(0, -20),
            const Offset(-20, 0),
            const Offset(-30, -30),
            const Offset(-20, -60),
          ],
          color: Colors.orange,
        ),
      ],
    ),
    // ي - Ya
    ArabicLetter(
      id: 'ya',
      letter: 'ي',
      name: 'يَاء',
      exampleWord: 'يد',
      exampleWordMeaning: 'Hand',
      imageAsset: 'assets/images/yad.png',
      letterCenter: const Offset(-10, 10),
      letterScale: 1.0,
      strokes: [
        LetterStroke(
          order: 1,
          points: [
            const Offset(-50, -30),
            const Offset(-20, -10),
            const Offset(10, -30),
            const Offset(30, 0),
            const Offset(10, 30),
            const Offset(-20, 10),
            const Offset(-50, 30),
          ],
          color: Colors.purple,
        ),
        LetterStroke(
          order: 2,
          points: [
            const Offset(-30, -20),
            const Offset(-30, -5),
          ],
          color: Colors.purple,
        ),
        LetterStroke(
          order: 3,
          points: [
            const Offset(0, -20),
            const Offset(0, -5),
          ],
          color: Colors.purple,
        ),
      ],
    ),
  ];

  /// Get letter by ID
  static ArabicLetter? getById(String id) {
    try {
      return letters.firstWhere((l) => l.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get letter index
  static int getIndex(String id) {
    return letters.indexWhere((l) => l.id == id);
  }

  /// Get next letter
  static ArabicLetter? getNext(String id) {
    final index = getIndex(id);
    if (index >= 0 && index < letters.length - 1) {
      return letters[index + 1];
    }
    return null;
  }

  /// Get previous letter
  static ArabicLetter? getPrevious(String id) {
    final index = getIndex(id);
    if (index > 0) {
      return letters[index - 1];
    }
    return null;
  }
}