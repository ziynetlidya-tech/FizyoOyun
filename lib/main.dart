import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FizyoOyunApp());
}

enum UserAgeGroup { child, adult }

enum ActiveHand { right, left }

enum FatigueLevel { comfortable, mildFatigue, painOrTired }

/// Seçilebilir denizaltı balık karakterleri (Nemo, Dori, Mercan, Zümrüt!)
class FishCharacter {
  final String id;
  final String name;
  final String species;
  final Color bodyColor;
  final Color stripeColor;
  final Color finColor;
  final bool hasClownStripes;

  const FishCharacter({
    required this.id,
    required this.name,
    required this.species,
    required this.bodyColor,
    required this.stripeColor,
    required this.finColor,
    this.hasClownStripes = false,
  });

  static const List<FishCharacter> all = [
    FishCharacter(
      id: 'nemo',
      name: 'Nemo',
      species: 'Palyaço Balığı',
      bodyColor: Color(0xFFFF6B00),
      stripeColor: Colors.white,
      finColor: Color(0xFFEA580C),
      hasClownStripes: true,
    ),
    FishCharacter(
      id: 'dori',
      name: 'Dori',
      species: 'Mavi Tang',
      bodyColor: Color(0xFF1D4ED8),
      stripeColor: Color(0xFF0F172A),
      finColor: Color(0xFFFACC15),
    ),
    FishCharacter(
      id: 'mercan',
      name: 'Mercan',
      species: 'Pembe Melek',
      bodyColor: Color(0xFFEC4899),
      stripeColor: Color(0xFFFDE047),
      finColor: Color(0xFFF472B6),
      hasClownStripes: true,
    ),
    FishCharacter(
      id: 'zumrut',
      name: 'Zümrüt',
      species: 'Tropik Balık',
      bodyColor: Color(0xFF10B981),
      stripeColor: Color(0xFFCCFBF1),
      finColor: Color(0xFF0284C7),
    ),
  ];
}

/// Seçilebilir 4 farklı uzay aracı şekli (Klasik Roket, Turbo Şimşek, UFO, Galaksi Mekiği)
class RocketCharacter {
  final String id;
  final String name;
  final String typeLabel;
  final String shape; // 'classic', 'turbo', 'ufo', 'shuttle'
  final Color bodyColor;
  final Color accentColor;
  final Color windowColor;

  const RocketCharacter({
    required this.id,
    required this.name,
    required this.typeLabel,
    required this.shape,
    required this.bodyColor,
    required this.accentColor,
    required this.windowColor,
  });

  static const List<RocketCharacter> all = [
    RocketCharacter(
      id: 'kizil',
      name: 'Kızıl Yıldız',
      typeLabel: 'Klasik Roket',
      shape: 'classic',
      bodyColor: Colors.white,
      accentColor: Color(0xFFEF4444),
      windowColor: Color(0xFF38BDF8),
    ),
    RocketCharacter(
      id: 'turbo',
      name: 'Turbo Şimşek',
      typeLabel: 'Hız Roketi',
      shape: 'turbo',
      bodyColor: Color(0xFFFACC15),
      accentColor: Color(0xFF1D4ED8),
      windowColor: Color(0xFFCCFBF1),
    ),
    RocketCharacter(
      id: 'ufo',
      name: 'Zümrüt UFO',
      typeLabel: 'Uçan Daire',
      shape: 'ufo',
      bodyColor: Color(0xFF10B981),
      accentColor: Color(0xFFFDE047),
      windowColor: Color(0xFF7DD3FC),
    ),
    RocketCharacter(
      id: 'mekik',
      name: 'Galaksi Kâşifi',
      typeLabel: 'Uzay Mekiği',
      shape: 'shuttle',
      bodyColor: Color(0xFF9333EA),
      accentColor: Color(0xFFEC4899),
      windowColor: Color(0xFFFEF08A),
    ),
  ];
}

/// Roket şekillerini hem kart önizlemesinde hem oyunda çizen ortak yardımcı
void drawRocketShape(
  Canvas canvas,
  RocketCharacter rocket, {
  required double flamePhase,
  required bool cviMode,
}) {
  final finPaint = Paint()
    ..color = cviMode ? const Color(0xFFFDE047) : rocket.accentColor;
  final bodyPaint = Paint()..color = cviMode ? Colors.white : rocket.bodyColor;
  final windowPaint = Paint()..color = rocket.windowColor;

  // Titreyen motor alevi
  final flameLen = 18 + math.sin(flamePhase * 40) * 7;
  if (rocket.shape == 'ufo') {
    // UFO altından parlayan enerji ışığı
    final glow = Path()
      ..moveTo(-18, 12)
      ..lineTo(-26, 26 + flameLen * 0.5)
      ..lineTo(26, 26 + flameLen * 0.5)
      ..lineTo(18, 12)
      ..close();
    canvas.drawPath(glow, Paint()..color = const Color(0x6638BDF8));
    // Üst cam kubbe
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -4), width: 34, height: 34),
      math.pi,
      math.pi,
      true,
      windowPaint,
    );
    // Geniş uçan daire gövdesi
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 4), width: 64, height: 24),
      bodyPaint,
    );
    // Yanıp sönen ışıklar
    for (final lx in [-18.0, 0.0, 18.0]) {
      canvas.drawCircle(Offset(lx, 4), 4.2, finPaint);
    }
    return;
  }

  // Klasik / Turbo / Mekik alevi
  final flame = Path()
    ..moveTo(-10, 24)
    ..lineTo(0, 26 + flameLen)
    ..lineTo(10, 24)
    ..close();
  canvas.drawPath(flame, Paint()..color = const Color(0xFFF97316));
  final innerFlame = Path()
    ..moveTo(-5, 24)
    ..lineTo(0, 22 + flameLen * 0.65)
    ..lineTo(5, 24)
    ..close();
  canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFDE047));

  if (rocket.shape == 'shuttle') {
    // Geniş delta kanatlı uzay mekiği
    final wings = Path()
      ..moveTo(0, -14)
      ..lineTo(36, 24)
      ..lineTo(-36, 24)
      ..close();
    canvas.drawPath(wings, finPaint);
    final fuselage = Path()
      ..moveTo(0, -36)
      ..quadraticBezierTo(15, -14, 14, 24)
      ..lineTo(-14, 24)
      ..quadraticBezierTo(-15, -14, 0, -36)
      ..close();
    canvas.drawPath(fuselage, bodyPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -14, 14, 12),
        const Radius.circular(6),
      ),
      windowPaint,
    );
    return;
  }

  if (rocket.shape == 'turbo') {
    // Çift katlı hız kanatları
    final topWing = Path()
      ..moveTo(-14, -4)
      ..lineTo(-28, 10)
      ..lineTo(-14, 10)
      ..close();
    final topWingR = Path()
      ..moveTo(14, -4)
      ..lineTo(28, 10)
      ..lineTo(14, 10)
      ..close();
    canvas.drawPath(topWing, finPaint);
    canvas.drawPath(topWingR, finPaint);
  }

  // Alt kanatlar
  final leftFin = Path()
    ..moveTo(-16, 6)
    ..lineTo(-30, 26)
    ..lineTo(-14, 24)
    ..close();
  final rightFin = Path()
    ..moveTo(16, 6)
    ..lineTo(30, 26)
    ..lineTo(14, 24)
    ..close();
  canvas.drawPath(leftFin, finPaint);
  canvas.drawPath(rightFin, finPaint);

  // Gövde
  final body = Path()
    ..moveTo(0, -34)
    ..quadraticBezierTo(20, -10, 17, 24)
    ..lineTo(-17, 24)
    ..quadraticBezierTo(-20, -10, 0, -34)
    ..close();
  canvas.drawPath(body, bodyPaint);

  // Burun konisi
  final nose = Path()
    ..moveTo(0, -34)
    ..quadraticBezierTo(11, -22, 13, -14)
    ..lineTo(-13, -14)
    ..quadraticBezierTo(-11, -22, 0, -34)
    ..close();
  canvas.drawPath(nose, finPaint);

  // Kokpit penceresi
  canvas.drawCircle(const Offset(0, 0), 9, windowPaint);
  canvas.drawCircle(
    const Offset(0, 0),
    9,
    Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2,
  );
}

class RocketPreviewPainter extends CustomPainter {
  final RocketCharacter character;
  const RocketPreviewPainter({required this.character});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(0.56);
    drawRocketShape(canvas, character, flamePhase: 0.3, cviMode: false);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RocketPreviewPainter oldDelegate) =>
      oldDelegate.character.id != character.id;
}

/// Denizaltında yıldız yerine yakalanan özel çizimli Parlayan İstiridye & İnci!
class PearlShellPainter extends CustomPainter {
  final bool cviMode;
  const PearlShellPainter({required this.cviMode});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.42;

    // Dış parıltı halesi
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.15,
      Paint()..color = const Color(0x44FDE047),
    );
    // Pembe / mercan istiridye üst kabuğu
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, cy + 2),
        width: r * 1.9,
        height: r * 1.7,
      ),
      math.pi,
      math.pi,
      true,
      Paint()
        ..color = cviMode ? const Color(0xFFFDE047) : const Color(0xFFF472B6),
    );
    // Alt kabuk
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + r * 0.36),
        width: r * 1.85,
        height: r * 0.72,
      ),
      Paint()
        ..color = cviMode ? const Color(0xFFEAB308) : const Color(0xFFEC4899),
    );
    // Ortadaki parlayan beyaz-altın inci!
    canvas.drawCircle(
      Offset(cx, cy + r * 0.06),
      r * 0.44,
      Paint()..color = const Color(0xFFFEF9C3),
    );
    canvas.drawCircle(
      Offset(cx - r * 0.14, cy - r * 0.06),
      r * 0.14,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant PearlShellPainter oldDelegate) =>
      oldDelegate.cviMode != cviMode;
}

class LevelConfig {
  final int level;
  final String worldName;
  final String rankTitle;
  final int targetReps;
  final int holdSeconds;
  final String missionDescription;
  final List<Color> skyGradient;
  final IconData badgeIcon;

  const LevelConfig({
    required this.level,
    required this.worldName,
    required this.rankTitle,
    required this.targetReps,
    required this.holdSeconds,
    required this.missionDescription,
    required this.skyGradient,
    required this.badgeIcon,
  });

  static LevelConfig forLevel(int level) {
    switch (level) {
      case 1:
        return const LevelConfig(
          level: 1,
          worldName: 'Mercan Resifi',
          rankTitle: 'Minik Kâşif',
          targetReps: 5,
          holdSeconds: 0,
          missionDescription: 'Bugün 5 tekrar tamamla ve 2. seviyeyi aç!',
          skyGradient: [
            Color(0xFFBAE6FD),
            Color(0xFFFEF9C3),
            Color(0xFFDCFCE7),
          ],
          badgeIcon: Icons.water_rounded,
        );
      case 2:
        return const LevelConfig(
          level: 2,
          worldName: 'Sihirli Orman',
          rankTitle: 'Derinlik Kahramanı',
          targetReps: 8,
          holdSeconds: 1,
          missionDescription: 'Bugün 8 tekrar yap (elini 1 sn açık tut)!',
          skyGradient: [
            Color(0xFFBBF7D0),
            Color(0xFFCCFBF1),
            Color(0xFFFEF3C7),
          ],
          badgeIcon: Icons.forest_rounded,
        );
      case 3:
        return const LevelConfig(
          level: 3,
          worldName: 'Galaksi Macerası',
          rankTitle: 'Uzay Pilotu',
          targetReps: 10,
          holdSeconds: 1,
          missionDescription: 'Bugün 10 tekrar yap (farklı oyunları dene)!',
          skyGradient: [
            Color(0xFFE0E7FF),
            Color(0xFFF3E8FF),
            Color(0xFFFCE7F3),
          ],
          badgeIcon: Icons.rocket_launch_rounded,
        );
      case 4:
        return const LevelConfig(
          level: 4,
          worldName: 'Gökkuşağı Adası',
          rankTitle: 'Süper El Ustası',
          targetReps: 12,
          holdSeconds: 2,
          missionDescription: 'Bugün 12 tekrar yap (2 sn sabit tut + iki el)!',
          skyGradient: [
            Color(0xFFFDE68A),
            Color(0xFFFBCFE8),
            Color(0xFFBAE6FD),
          ],
          badgeIcon: Icons.auto_awesome_rounded,
        );
      default:
        final cappedReps = math.min(20, 12 + ((level - 4) * 2));
        return LevelConfig(
          level: level,
          worldName: 'Şampiyonlar Zirvesi',
          rankTitle: 'Efsane Şampiyon',
          targetReps: cappedReps,
          holdSeconds: 2,
          missionDescription:
              'Bugün $cappedReps tekrar tamamla ve rekorunu koru!',
          skyGradient: const [
            Color(0xFFFEF08A),
            Color(0xFFFED7AA),
            Color(0xFFE9D5FF),
          ],
          badgeIcon: Icons.emoji_events_rounded,
        );
    }
  }
}

class TremorSmoother {
  final List<double> _buffer = [];
  final int windowSize;

  TremorSmoother({this.windowSize = 5});

  double filter(double raw, {required bool enabled}) {
    if (!enabled) return raw;
    _buffer.add(raw);
    if (_buffer.length > windowSize) {
      _buffer.removeAt(0);
    }
    return _buffer.reduce((a, b) => a + b) / _buffer.length;
  }

  void reset() => _buffer.clear();
}

class CalibrationProfile {
  final double minOpenness;
  final double maxOpenness;

  const CalibrationProfile({this.minOpenness = 0.15, this.maxOpenness = 0.85});

  double normalize(double rawValue) {
    final span = (maxOpenness - minOpenness).clamp(0.1, 1.0);
    return ((rawValue - minOpenness) / span).clamp(0.0, 1.0);
  }
}

class CalibrationRecord {
  final int minPercent;
  final int maxPercent;
  final int romPercent;
  final DateTime date;

  const CalibrationRecord({
    required this.minPercent,
    required this.maxPercent,
    required this.romPercent,
    required this.date,
  });
}

class ExerciseSession {
  final String exerciseName;
  final ActiveHand hand;
  final bool isBimanual;
  final int repetitions;
  final int durationSeconds;
  final double avgOpennessPercent;
  final double maxRangePercent;
  final FatigueLevel fatigue;
  final DateTime date;

  ExerciseSession({
    required this.exerciseName,
    required this.hand,
    this.isBimanual = false,
    required this.repetitions,
    required this.durationSeconds,
    required this.avgOpennessPercent,
    required this.maxRangePercent,
    required this.fatigue,
    required this.date,
  });
}

class HandMath {
  static double _dist(Landmark a, Landmark b) {
    final dx = a.x - b.x;
    final dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  /// 3 boyutlu eklem bükülme açısı (derece): 0° = tam düz/açık, 90°-100° = tam bükülü.
  /// MediaPipe x ve z değerleri görüntü genişliğine, y değeri yüksekliğe normalize olduğu için
  /// dikey kamera oranı (4:3 -> 1.33) y eksenine uygulanır.
  static double _jointFlexionDeg(Landmark a, Landmark b, Landmark c) {
    const double yScale = 1.33;
    final ux = b.x - a.x;
    final uy = (b.y - a.y) * yScale;
    final uz = b.z - a.z;
    final vx = c.x - b.x;
    final vy = (c.y - b.y) * yScale;
    final vz = c.z - b.z;
    final magU = math.sqrt(ux * ux + uy * uy + uz * uz);
    final magV = math.sqrt(vx * vx + vy * vy + vz * vz);
    if (magU < 1e-6 || magV < 1e-6) return 0.0;
    final cosAngle = ((ux * vx + uy * vy + uz * vz) / (magU * magV)).clamp(
      -1.0,
      1.0,
    );
    return math.acos(cosAngle) * (180.0 / math.pi);
  }

  /// ASSH / AAOS Total Active Motion (TAM) klinik standardına göre bir parmağın
  /// toplam bükülme açısı (MCP + PIP + DIP, derece).
  /// - AAOS normal ROM: MCP 0-90°, PIP 0-100°, DIP 0-90° (ASSH normal TAM = 260°).
  /// - Hume et al. (1990) fonksiyonel kavrama/yumruk toplam arkı ≈ 208°.
  static double _fingerTotalFlexionDeg(
    Landmark wrist,
    Landmark mcp,
    Landmark pip,
    Landmark dip,
    Landmark tip,
  ) {
    final mcpDeg = _jointFlexionDeg(wrist, mcp, pip);
    final pipDeg = _jointFlexionDeg(mcp, pip, dip);
    final dipDeg = _jointFlexionDeg(pip, dip, tip);
    return mcpDeg + pipDeg + dipDeg;
  }

  /// 4 parmağın (işaret, orta, yüzük, serçe) ortalama 3B eklem bükülme açısı (derece).
  static double computeAverageFlexionDeg(List<Landmark> lm) {
    if (lm.length < 21) return 208.0;
    final w = lm[0];
    final indexDeg = _fingerTotalFlexionDeg(w, lm[5], lm[6], lm[7], lm[8]);
    final middleDeg = _fingerTotalFlexionDeg(w, lm[9], lm[10], lm[11], lm[12]);
    final ringDeg = _fingerTotalFlexionDeg(w, lm[13], lm[14], lm[15], lm[16]);
    final pinkyDeg = _fingerTotalFlexionDeg(w, lm[17], lm[18], lm[19], lm[20]);
    return (indexDeg + middleDeg + ringDeg + pinkyDeg) / 4.0;
  }

  /// Avuç ekseni işaretli izdüşümü (Signed Palm-Axis Projection):
  /// Parmak ucunun kendi tarak eklemini (MCP) avuç ekseni boyunca ne kadar aştığını ölçer.
  /// - Yumrukta parmak uçları MCP'nin altına (avuca) girer -> <= 0.0 (%0)
  /// - Kameraya doğru C şeklinde kıvrık elde MCP hizasındadır -> ~0.25 (%30)
  /// - Tam açık elde anatomik parmak/avuç oranı (~0.80+) yakalanır -> >= 0.80 (%100)
  static double _fingerPalmProjection(
    Landmark wrist,
    Landmark mcp,
    Landmark tip,
  ) {
    const double yScale = 1.33;
    final px = mcp.x - wrist.x;
    final py = (mcp.y - wrist.y) * yScale;
    final palmLenSq = px * px + py * py;
    if (palmLenSq < 1e-5) return 0.0;
    final fx = tip.x - mcp.x;
    final fy = (tip.y - mcp.y) * yScale;
    final proj = (fx * px + fy * py) / palmLenSq;
    return (proj / 0.80).clamp(0.0, 1.0);
  }

  /// Tek lensli ön kamerada derinlik hatasından etkilenmeyen avuç ekseni izdüşümü ile
  /// el açıklığı (0.0 .. 1.0). Mesafe ve el dönüşünden bağımsızdır.
  static double computeOpenness(List<Landmark> lm) {
    if (lm.length < 21) return 0.0;
    final w = lm[0];
    final i = _fingerPalmProjection(w, lm[5], lm[8]);
    final m = _fingerPalmProjection(w, lm[9], lm[12]);
    final r = _fingerPalmProjection(w, lm[13], lm[16]);
    final p = _fingerPalmProjection(w, lm[17], lm[20]);
    return ((i + m + r + p) / 4.0).clamp(0.0, 1.0);
  }

  /// Elin kameradaki yatay konumu (-0.82 sol .. +0.82 sağ, yüksek hassasiyetli ayna görünümü).
  static double computeHorizontalPosition(List<Landmark> lm) {
    if (lm.length < 21) return 0.0;
    // 0.20..0.80 aralığını tam ekran genişliğine yayar ki el hafif kayınca balık rahatça gitsin.
    return ((0.5 - lm[9].x) * 3.0).clamp(-0.82, 0.82);
  }

  /// Yalnızca başparmak ucu (4) ile işaret parmağı ucu (8) mesafesini ölçer.
  /// Diğer 3 parmak açık kalsa bile iki parmak birleşince %0-%15'e iner, açılınca %80-%100'e çıkar!
  static double computeThumbPinchOpenness(List<Landmark> lm) {
    if (lm.length < 21) return 0.0;
    final palmRef = _dist(lm[0], lm[9]);
    if (palmRef < 0.01) return 0.0;
    final thumbIndexDist = _dist(lm[4], lm[8]);
    final ratio = thumbIndexDist / palmRef;
    return ((ratio - 0.22) / 0.55).clamp(0.0, 1.0);
  }

  /// Parmaklardan tamamen bağımsız saf bilek hareketi açısı (-45° sol .. +45° sağ).
  /// Yalnızca bilek (0) ile avuç içi kemik merkezi (5, 9, 13, 17 ortalaması) arasındaki ekseni ölçer;
  /// parmaklar açık ya da yumruk olsa da yalnızca bileği sağa/sola yatırmaya tepki verir.
  static double computeWristAngleDegrees(List<Landmark> lm) {
    if (lm.length < 21) return 0.0;
    final palmX = (lm[5].x + lm[9].x + lm[13].x + lm[17].x) / 4.0;
    final palmY = (lm[5].y + lm[9].y + lm[13].y + lm[17].y) / 4.0;
    final dx = lm[0].x - palmX; // Ön kamera ayna düzeltmesi: sağa yatırınca (+40° -> SAĞ), sola yatırınca (-40° -> SOL)
    final dy = palmY - lm[0].y;
    final palmLen = math.sqrt(dx * dx + dy * dy);
    if (palmLen < 0.02) return 0.0;
    final bend =
        dx / palmLen; // -1.0 (sola yatık) .. 0.0 (dik) .. +1.0 (sağa yatık)
    return (bend * 90.0).clamp(-60.0, 60.0);
  }
}

const List<String> kTurkishDaysFull = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

const List<String> kTurkishDaysShort = [
  'Pzt',
  'Sal',
  'Çar',
  'Per',
  'Cum',
  'Cmt',
  'Paz',
];

const List<String> kTurkishMonthsShort = [
  'Oca',
  'Şub',
  'Mar',
  'Nis',
  'May',
  'Haz',
  'Tem',
  'Ağu',
  'Eyl',
  'Eki',
  'Kas',
  'Ara',
];

String formatTurkishTodayDate(DateTime d) {
  final dayName = kTurkishDaysFull[d.weekday - 1];
  final monthName = kTurkishMonthsShort[d.month - 1];
  return '${d.day} $monthName $dayName';
}

String formatDuration(int totalSeconds) {
  final mins = totalSeconds ~/ 60;
  final secs = totalSeconds % 60;
  return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
}

String formatShortBarDuration(int totalSeconds) {
  if (totalSeconds <= 0) return '-';
  if (totalSeconds < 60) return '${totalSeconds}sn';
  final mins = totalSeconds / 60.0;
  return '${mins.toStringAsFixed(mins < 10 ? 1 : 0)}dk';
}

String fatigueLabel(FatigueLevel level) {
  switch (level) {
    case FatigueLevel.comfortable:
      return 'Rahat';
    case FatigueLevel.mildFatigue:
      return 'Hafif Yorgun';
    case FatigueLevel.painOrTired:
      return 'Ağrı / Yorgun';
  }
}

/// KALICI SQLITE VERİTABANI SERVİSİ (Uygulama kapansa da tüm veriler telefonda saklanır)
class FizyoDatabase {
  FizyoDatabase._();
  static final FizyoDatabase instance = FizyoDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, 'fizyo_oyun.db');
    _db = await openDatabase(
      dbPath,
      version: 4,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          try {
            await db.execute(
              "ALTER TABLE user_state ADD COLUMN selectedRocketId TEXT NOT NULL DEFAULT 'kizil'",
            );
          } catch (_) {}
        }
        if (oldVersion < 3) {
          try {
            await db.execute(
              "ALTER TABLE user_state ADD COLUMN darkMode INTEGER NOT NULL DEFAULT 0",
            );
          } catch (_) {}
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS calibration_history (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              minPercent INTEGER NOT NULL,
              maxPercent INTEGER NOT NULL,
              romPercent INTEGER NOT NULL,
              dateIso TEXT NOT NULL
            )
          ''');
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            exerciseName TEXT NOT NULL,
            hand TEXT NOT NULL,
            isBimanual INTEGER NOT NULL,
            repetitions INTEGER NOT NULL,
            durationSeconds INTEGER NOT NULL,
            avgOpennessPercent REAL NOT NULL,
            maxRangePercent REAL NOT NULL,
            fatigue TEXT NOT NULL,
            dateIso TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE user_state (
            id INTEGER PRIMARY KEY,
            currentLevel INTEGER NOT NULL,
            levelProgressReps INTEGER NOT NULL,
            minOpenness REAL NOT NULL,
            maxOpenness REAL NOT NULL,
            selectedFishId TEXT NOT NULL,
            selectedRocketId TEXT NOT NULL DEFAULT 'kizil',
            ageGroup TEXT NOT NULL,
            activeHand TEXT NOT NULL,
            cviMode INTEGER NOT NULL,
            tremorFilter INTEGER NOT NULL,
            darkMode INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE calibration_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            minPercent INTEGER NOT NULL,
            maxPercent INTEGER NOT NULL,
            romPercent INTEGER NOT NULL,
            dateIso TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> insertSession(ExerciseSession s) async {
    final db = await database;
    await db.insert('sessions', {
      'exerciseName': s.exerciseName,
      'hand': s.hand.name,
      'isBimanual': s.isBimanual ? 1 : 0,
      'repetitions': s.repetitions,
      'durationSeconds': s.durationSeconds,
      'avgOpennessPercent': s.avgOpennessPercent,
      'maxRangePercent': s.maxRangePercent,
      'fatigue': s.fatigue.name,
      'dateIso': s.date.toIso8601String(),
    });
  }

  Future<List<ExerciseSession>> loadSessions() async {
    final db = await database;
    final rows = await db.query('sessions', orderBy: 'id DESC');
    return rows.map((r) {
      return ExerciseSession(
        exerciseName: r['exerciseName'] as String,
        hand: ActiveHand.values.firstWhere(
          (e) => e.name == r['hand'],
          orElse: () => ActiveHand.right,
        ),
        isBimanual: (r['isBimanual'] as int) == 1,
        repetitions: r['repetitions'] as int,
        durationSeconds: r['durationSeconds'] as int,
        avgOpennessPercent: (r['avgOpennessPercent'] as num).toDouble(),
        maxRangePercent: (r['maxRangePercent'] as num).toDouble(),
        fatigue: FatigueLevel.values.firstWhere(
          (e) => e.name == r['fatigue'],
          orElse: () => FatigueLevel.comfortable,
        ),
        date: DateTime.tryParse(r['dateIso'] as String) ?? DateTime.now(),
      );
    }).toList();
  }

  Future<void> saveUserState({
    required int currentLevel,
    required int levelProgressReps,
    required CalibrationProfile calibration,
    required String selectedFishId,
    required String selectedRocketId,
    required UserAgeGroup ageGroup,
    required ActiveHand activeHand,
    required bool cviMode,
    required bool tremorFilter,
    required bool darkMode,
  }) async {
    final db = await database;
    await db.insert('user_state', {
      'id': 1,
      'currentLevel': currentLevel,
      'levelProgressReps': levelProgressReps,
      'minOpenness': calibration.minOpenness,
      'maxOpenness': calibration.maxOpenness,
      'selectedFishId': selectedFishId,
      'selectedRocketId': selectedRocketId,
      'ageGroup': ageGroup.name,
      'activeHand': activeHand.name,
      'cviMode': cviMode ? 1 : 0,
      'tremorFilter': tremorFilter ? 1 : 0,
      'darkMode': darkMode ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, Object?>?> loadUserState() async {
    final db = await database;
    final rows = await db.query('user_state', where: 'id = ?', whereArgs: [1]);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> insertCalibrationRecord(CalibrationRecord rec) async {
    final db = await database;
    await db.insert('calibration_history', {
      'minPercent': rec.minPercent,
      'maxPercent': rec.maxPercent,
      'romPercent': rec.romPercent,
      'dateIso': rec.date.toIso8601String(),
    });
  }

  Future<List<CalibrationRecord>> loadCalibrationHistory() async {
    final db = await database;
    final rows = await db.query('calibration_history', orderBy: 'id ASC');
    return rows.map((r) {
      return CalibrationRecord(
        minPercent: r['minPercent'] as int,
        maxPercent: r['maxPercent'] as int,
        romPercent: r['romPercent'] as int,
        date: DateTime.tryParse(r['dateIso'] as String) ?? DateTime.now(),
      );
    }).toList();
  }
}

/// Tüm ekranlarda anında geçiş sağlayan Koyu Tema kontrolcüsü
final ValueNotifier<bool> appDarkMode = ValueNotifier<bool>(false);

class FizyoOyunApp extends StatelessWidget {
  const FizyoOyunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appDarkMode,
      builder: (context, isDark, _) {
        return MaterialApp(
          title: 'FizyoOyun',
          debugShowCheckedModeBanner: false,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0EA5E9),
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF38BDF8),
              brightness: Brightness.dark,
              surface: const Color(0xFF0F172A),
            ),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            useMaterial3: true,
          ),
          home: const MainShellScreen(),
        );
      },
    );
  }
}

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;
  UserAgeGroup _ageGroup = UserAgeGroup.child;
  ActiveHand _activeHand = ActiveHand.right;
  CalibrationProfile _calibration = const CalibrationProfile();
  FishCharacter _selectedFish = FishCharacter.all.first;
  RocketCharacter _selectedRocket = RocketCharacter.all.first;

  bool _cviHighContrast = false;
  bool _tremorFilterEnabled = true;
  bool _darkMode = false;

  int _currentLevel = 1;
  int _levelProgressReps = 0;
  final List<ExerciseSession> _sessions = [];
  final List<CalibrationRecord> _calibrationHistory = [];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    try {
      final savedSessions = await FizyoDatabase.instance.loadSessions();
      final savedHistory = await FizyoDatabase.instance
          .loadCalibrationHistory();
      final savedState = await FizyoDatabase.instance.loadUserState();
      if (!mounted) return;
      setState(() {
        _sessions
          ..clear()
          ..addAll(savedSessions);
        _calibrationHistory
          ..clear()
          ..addAll(savedHistory);
        if (savedState != null) {
          _currentLevel = (savedState['currentLevel'] as int?) ?? 1;
          _levelProgressReps = (savedState['levelProgressReps'] as int?) ?? 0;
          _calibration = CalibrationProfile(
            minOpenness:
                (savedState['minOpenness'] as num?)?.toDouble() ?? 0.15,
            maxOpenness:
                (savedState['maxOpenness'] as num?)?.toDouble() ?? 0.85,
          );
          final fishId = savedState['selectedFishId'] as String?;
          if (fishId != null) {
            _selectedFish = FishCharacter.all.firstWhere(
              (f) => f.id == fishId,
              orElse: () => FishCharacter.all.first,
            );
          }
          final rocketId = savedState['selectedRocketId'] as String?;
          if (rocketId != null) {
            _selectedRocket = RocketCharacter.all.firstWhere(
              (r) => r.id == rocketId,
              orElse: () => RocketCharacter.all.first,
            );
          }
          _ageGroup = UserAgeGroup.values.firstWhere(
            (g) => g.name == savedState['ageGroup'],
            orElse: () => UserAgeGroup.child,
          );
          _activeHand = ActiveHand.values.firstWhere(
            (h) => h.name == savedState['activeHand'],
            orElse: () => ActiveHand.right,
          );
          _cviHighContrast = ((savedState['cviMode'] as int?) ?? 0) == 1;
          _tremorFilterEnabled =
              ((savedState['tremorFilter'] as int?) ?? 1) == 1;
          _darkMode = ((savedState['darkMode'] as int?) ?? 0) == 1;
          appDarkMode.value = _darkMode;
        }
      });
    } catch (_) {}
  }

  Future<void> _persistState() async {
    try {
      await FizyoDatabase.instance.saveUserState(
        currentLevel: _currentLevel,
        levelProgressReps: _levelProgressReps,
        calibration: _calibration,
        selectedFishId: _selectedFish.id,
        selectedRocketId: _selectedRocket.id,
        ageGroup: _ageGroup,
        activeHand: _activeHand,
        cviMode: _cviHighContrast,
        tremorFilter: _tremorFilterEnabled,
        darkMode: _darkMode,
      );
    } catch (_) {}
  }

  int get _dailyTargetMinutes => _ageGroup == UserAgeGroup.child ? 30 : 40;

  int get _todayDurationSeconds {
    final now = DateTime.now();
    return _sessions
        .where(
          (s) =>
              s.date.year == now.year &&
              s.date.month == now.month &&
              s.date.day == now.day,
        )
        .fold(0, (sum, s) => sum + s.durationSeconds);
  }

  int get _totalStars => _sessions.fold(0, (sum, s) => sum + s.repetitions);

  void _addSession(ExerciseSession session) {
    final cfg = LevelConfig.forLevel(_currentLevel);
    bool leveledUp = false;

    setState(() {
      _sessions.insert(0, session);
      _levelProgressReps += session.repetitions;
      if (_levelProgressReps >= cfg.targetReps) {
        _levelProgressReps = 0;
        _currentLevel++;
        leveledUp = true;
      }
    });
    // SQLite veritabanına kalıcı olarak kaydet!
    FizyoDatabase.instance.insertSession(session);
    _persistState();

    if (leveledUp) {
      final nextCfg = LevelConfig.forLevel(_currentLevel);
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          title: Row(
            children: [
              Icon(nextCfg.badgeIcon, color: const Color(0xFFF59E0B), size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'SEVİYE ATLADIN! (Sv.${nextCfg.level})',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
          content: Text(
            'Tebrikler ${nextCfg.rankTitle}! Yeni dünya açıldı: "${nextCfg.worldName}".\n\nYeni görevin: ${nextCfg.missionDescription}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Harika, Devam Et!'),
            ),
          ],
        ),
      );
    } else if (session.repetitions > 0) {
      final remaining = (cfg.targetReps - _levelProgressReps).clamp(
        0,
        cfg.targetReps,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '+${session.repetitions} yıldız kazandın! Sv.${_currentLevel + 1} için $remaining tekrar daha kaldı.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final levelCfg = LevelConfig.forLevel(_currentLevel);

    final pages = [
      GameIslandHomePage(
        levelConfig: levelCfg,
        levelProgressReps: _levelProgressReps,
        selectedFish: _selectedFish,
        selectedRocket: _selectedRocket,
        ageGroup: _ageGroup,
        activeHand: _activeHand,
        calibration: _calibration,
        calibrationHistory: _calibrationHistory,
        cviMode: _cviHighContrast,
        tremorFilter: _tremorFilterEnabled,
        darkMode: _darkMode,
        dailyTargetMinutes: _dailyTargetMinutes,
        todayDurationSeconds: _todayDurationSeconds,
        totalStars: _totalStars,
        onFishSelected: (f) {
          setState(() => _selectedFish = f);
          _persistState();
        },
        onRocketSelected: (r) {
          setState(() => _selectedRocket = r);
          _persistState();
        },
        onAgeGroupChanged: (g) {
          setState(() => _ageGroup = g);
          _persistState();
        },
        onHandChanged: (h) {
          setState(() => _activeHand = h);
          _persistState();
        },
        onCviChanged: (v) {
          setState(() => _cviHighContrast = v);
          _persistState();
        },
        onTremorChanged: (v) {
          setState(() => _tremorFilterEnabled = v);
          _persistState();
        },
        onDarkModeChanged: (v) {
          setState(() => _darkMode = v);
          appDarkMode.value = v;
          _persistState();
        },
        onCalibrationUpdated: (c) {
          final minPct = (c.minOpenness * 100).round();
          final maxPct = (c.maxOpenness * 100).round();
          final rec = CalibrationRecord(
            minPercent: minPct,
            maxPercent: maxPct,
            romPercent: (maxPct - minPct).clamp(0, 100),
            date: DateTime.now(),
          );
          setState(() {
            _calibration = c;
            _calibrationHistory.add(rec);
          });
          FizyoDatabase.instance.insertCalibrationRecord(rec);
          _persistState();
        },
        onSessionCompleted: _addSession,
      ),
      ProgressPage(
        sessions: _sessions,
        dailyTargetMinutes: _dailyTargetMinutes,
        ageGroup: _ageGroup,
        currentLevel: _currentLevel,
        calibration: _calibration,
        calibrationHistory: _calibrationHistory,
      ),
      const DailyGuidePage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: _cviHighContrast
            ? Colors.black
            : (_darkMode ? const Color(0xFF1E293B) : Colors.white),
        indicatorColor: _darkMode
            ? const Color(0xFF334155)
            : const Color(0xFFFEF08A),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.rocket_launch_outlined),
            selectedIcon: Icon(Icons.rocket_launch, color: Color(0xFFD97706)),
            label: 'Oyun Adası',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart, color: Color(0xFF0D9488)),
            label: 'Gelişim',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book, color: Color(0xFF7C3AED)),
            label: 'Rehber',
          ),
        ],
      ),
    );
  }
}

/// 1. EKRAN: OYUN ADASI (NEMO & ARKADAŞLARI SEÇİMİ + 4 CANLI OYUN PORTALI)
class GameIslandHomePage extends StatefulWidget {
  final LevelConfig levelConfig;
  final int levelProgressReps;
  final FishCharacter selectedFish;
  final RocketCharacter selectedRocket;
  final UserAgeGroup ageGroup;
  final ActiveHand activeHand;
  final CalibrationProfile calibration;
  final List<CalibrationRecord> calibrationHistory;
  final bool cviMode;
  final bool tremorFilter;
  final bool darkMode;
  final int dailyTargetMinutes;
  final int todayDurationSeconds;
  final int totalStars;
  final ValueChanged<FishCharacter> onFishSelected;
  final ValueChanged<RocketCharacter> onRocketSelected;
  final ValueChanged<UserAgeGroup> onAgeGroupChanged;
  final ValueChanged<ActiveHand> onHandChanged;
  final ValueChanged<bool> onCviChanged;
  final ValueChanged<bool> onTremorChanged;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<CalibrationProfile> onCalibrationUpdated;
  final ValueChanged<ExerciseSession> onSessionCompleted;

  const GameIslandHomePage({
    super.key,
    required this.levelConfig,
    required this.levelProgressReps,
    required this.selectedFish,
    required this.selectedRocket,
    required this.ageGroup,
    required this.activeHand,
    required this.calibration,
    required this.calibrationHistory,
    required this.cviMode,
    required this.tremorFilter,
    required this.darkMode,
    required this.dailyTargetMinutes,
    required this.todayDurationSeconds,
    required this.totalStars,
    required this.onFishSelected,
    required this.onRocketSelected,
    required this.onAgeGroupChanged,
    required this.onHandChanged,
    required this.onCviChanged,
    required this.onTremorChanged,
    required this.onDarkModeChanged,
    required this.onCalibrationUpdated,
    required this.onSessionCompleted,
  });

  @override
  State<GameIslandHomePage> createState() => _GameIslandHomePageState();
}

class _GameIslandHomePageState extends State<GameIslandHomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _swimCtrl;

  @override
  void initState() {
    super.initState();
    _swimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _swimCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.levelConfig;
    final double levelProgress = (widget.levelProgressReps / cfg.targetReps)
        .clamp(0.0, 1.0);
    final bool cvi = widget.cviMode;
    final bool dark = widget.darkMode;
    final bool darkOrCvi = cvi || dark;
    final todayText = formatTurkishTodayDate(DateTime.now());

    return Container(
      decoration: cvi
          ? const BoxDecoration(color: Colors.black)
          : BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? const [
                        Color(0xFF0F172A),
                        Color(0xFF1E1B4B),
                        Color(0xFF0F172A),
                      ]
                    : cfg.skyGradient,
              ),
            ),
      child: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cvi
                            ? const Color(0xFFFDE047)
                            : const Color(0xFFFF6B00),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        cfg.badgeIcon,
                        color: cvi ? Colors.black : Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FizyoOyun',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: cvi
                                ? const Color(0xFFFDE047)
                                : (dark
                                      ? Colors.white
                                      : const Color(0xFF0F172A)),
                          ),
                        ),
                        Text(
                          '$todayText • ${cfg.rankTitle}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: darkOrCvi
                                ? const Color(0xFF7DD3FC)
                                : const Color(0xFF0369A1),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: dark ? 'Açık Tema' : 'Koyu Tema',
                      onPressed: () => widget.onDarkModeChanged(!dark),
                      style: IconButton.styleFrom(
                        backgroundColor: darkOrCvi
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                      ),
                      icon: Icon(
                        dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        color: dark
                            ? const Color(0xFFFDE047)
                            : const Color(0xFF334155),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: darkOrCvi
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFF59E0B),
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: Color(0xFFF59E0B),
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.totalStars}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: darkOrCvi
                                  ? const Color(0xFFFDE047)
                                  : const Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF3C7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Sv.${cfg.level}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // SEVİYE GÖREV KARTI (Yüzen Nemo maskotuyla!)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cvi ? const Color(0xFF111827) : null,
                gradient: cvi
                    ? null
                    : const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF0284C7), Color(0xFF7C3AED)],
                      ),
                borderRadius: BorderRadius.circular(26),
                border: cvi
                    ? Border.all(color: const Color(0xFFFDE047), width: 2.5)
                    : null,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      AnimatedBuilder(
                        animation: _swimCtrl,
                        builder: (context, _) => SizedBox(
                          width: 72,
                          height: 60,
                          child: CustomPaint(
                            painter: RealisticFishPainter(
                              character: widget.selectedFish,
                              swimPhase: _swimCtrl.value,
                              facingRight: true,
                              cviMode: cvi,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Seviye ${cfg.level}: ${cfg.worldName}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cfg.missionDescription,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFE0F2FE),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFFDE047),
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: LinearProgressIndicator(
                            value: levelProgress,
                            minHeight: 12,
                            backgroundColor: const Color(0x55FFFFFF),
                            color: const Color(0xFFFDE047),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${widget.levelProgressReps}/${cfg.targetReps}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // BALIK KARAKTERİ SEÇİMİ (NEMO, DORI, MERCAN, ZÜMRÜT!)
            Text(
              'Deniz Arkadaşını Seç',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: cvi
                    ? const Color(0xFFFDE047)
                    : (dark ? Colors.white : const Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: FishCharacter.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final f = FishCharacter.all[idx];
                  final selected = f.id == widget.selectedFish.id;
                  return GestureDetector(
                    onTap: () => widget.onFishSelected(f),
                    child: Container(
                      width: 96,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: darkOrCvi
                            ? const Color(0xFF1E293B)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFFFF6B00)
                              : const Color(0xFFE2E8F0),
                          width: selected ? 3 : 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 56,
                            height: 42,
                            child: CustomPaint(
                              painter: RealisticFishPainter(
                                character: f,
                                swimPhase: 0.4,
                                facingRight: true,
                                cviMode: false,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            f.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: darkOrCvi
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // UZAY ARACI / ROKET ŞEKLİ SEÇİMİ
            Text(
              'Uzay Aracını Seç',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: cvi
                    ? const Color(0xFFFDE047)
                    : (dark ? Colors.white : const Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: RocketCharacter.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final r = RocketCharacter.all[idx];
                  final selected = r.id == widget.selectedRocket.id;
                  return GestureDetector(
                    onTap: () => widget.onRocketSelected(r),
                    child: Container(
                      width: 102,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cvi
                            ? const Color(0xFF111827)
                            : const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFFFACC15)
                              : const Color(0xFF334155),
                          width: selected ? 3 : 1.5,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 52,
                            height: 44,
                            child: CustomPaint(
                              painter: RocketPreviewPainter(character: r),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // 30 SN EL ISITMA
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => WarmupScreen(cviMode: cvi)),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: darkOrCvi ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: cvi
                        ? const Color(0xFFFDE047)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: Color(0xFFCCFBF1),
                      child: Icon(
                        Icons.self_improvement_rounded,
                        size: 20,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Oyun Öncesi 30 sn El Isıtma & Nefes',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: darkOrCvi
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.play_circle_outline_rounded,
                      color: cvi
                          ? const Color(0xFFFDE047)
                          : const Color(0xFF0D9488),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            Text(
              'Oyun Portalları',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: cvi
                    ? const Color(0xFFFDE047)
                    : (dark ? Colors.white : const Color(0xFF0F172A)),
              ),
            ),
            const SizedBox(height: 12),

            // 1. OYUN: MERCAN RESİFİ (NEMO & ARKADAŞLARI — SAĞA-SOLA + YUKARI-AŞAĞI)
            _PlayfulGameBanner(
              cviMode: cvi,
              title: 'Mercan Resifi (${widget.selectedFish.name})',
              subtitle: 'Denizde yukarı-aşağı ve sağa-sola yüz, parlayan incileri topla!',
              exerciseTag: '1. Oyun • Parmak + El-Göz',
              gradientColors: const [Color(0xFF0284C7), Color(0xFF06B6D4)],
              shadowColor: const Color(0xFF0369A1),
              mainIcon: Icons.water_rounded,
              onPlay: () async {
                final result = await Navigator.push<ExerciseSession>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OceanFishGameScreen(
                      character: widget.selectedFish,
                      activeHand: widget.activeHand,
                      calibration: widget.calibration,
                      cviMode: cvi,
                      tremorFilter: widget.tremorFilter,
                      holdSeconds: cfg.holdSeconds,
                    ),
                  ),
                );
                if (result != null) widget.onSessionCompleted(result);
              },
            ),
            const SizedBox(height: 14),

            // 2. OYUN: UZAY ROKETİ (6 FARKLI GEZEGEN + BİLEK DİREKSİYONU)
            _PlayfulGameBanner(
              cviMode: cvi,
              title: 'Uzay Roketi & Gezegenler',
              subtitle:
                  'Satürn, Mars ve Dünya arasından geç, yıldızları topla!',
              exerciseTag: '2. Oyun • Bilek Direksiyonu',
              gradientColors: const [Color(0xFF312E81), Color(0xFFEA580C)],
              shadowColor: const Color(0xFF1E1B4B),
              mainIcon: Icons.rocket_launch_rounded,
              onPlay: () async {
                final result = await Navigator.push<ExerciseSession>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SpaceRocketGameScreen(
                      character: widget.selectedRocket,
                      activeHand: widget.activeHand,
                      cviMode: cvi,
                      tremorFilter: widget.tremorFilter,
                    ),
                  ),
                );
                if (result != null) widget.onSessionCompleted(result);
              },
            ),
            const SizedBox(height: 14),

            // 3. OYUN: CANLI BALON KARNAVALI (ÇOKLU YÜKSELEN BALONLAR + KONFETİ)
            _PlayfulGameBanner(
              cviMode: cvi,
              title: 'Sihirli Balon Karnavalı',
              subtitle:
                  'Gökyüzüne uçan renkli balonları başparmağını açıp patlat!',
              exerciseTag: '3. Oyun • Başparmak & Kıskaç',
              gradientColors: const [Color(0xFF8B5CF6), Color(0xFFEC4899)],
              shadowColor: const Color(0xFF6D28D9),
              mainIcon: Icons.celebration_rounded,
              onPlay: () async {
                final result = await Navigator.push<ExerciseSession>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BalloonPopCarnivalScreen(
                      activeHand: widget.activeHand,
                      cviMode: cvi,
                      tremorFilter: widget.tremorFilter,
                    ),
                  ),
                );
                if (result != null) widget.onSessionCompleted(result);
              },
            ),
            const SizedBox(height: 14),

            // 4. OYUN: GÖKKUŞAĞI SANDIĞI (İKİ EL BİRLİKTE + HAREKETLİ GÖKYÜZÜ)
            _PlayfulGameBanner(
              cviMode: cvi,
              title: 'Gökkuşağı Sandığı',
              subtitle: 'İki elini aynı anda aç, dev gökkuşağı ve hazine sandığı açılsın!',
              exerciseTag: '4. Oyun • İki El (Bimanual)',
              gradientColors: const [Color(0xFF10B981), Color(0xFF06B6D4)],
              shadowColor: const Color(0xFF047857),
              mainIcon: Icons.card_giftcard_rounded,
              onPlay: () async {
                final result = await Navigator.push<ExerciseSession>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BimanualChestGameScreen(
                      cviMode: cvi,
                      tremorFilter: widget.tremorFilter,
                    ),
                  ),
                );
                if (result != null) widget.onSessionCompleted(result);
              },
            ),
            const SizedBox(height: 20),

            // VELİ & KLİNİK ERİŞİLEBİLİRLİK PANELİ
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: darkOrCvi
                    ? const Color(0xFF1E293B)
                    : const Color(0xEEFFFFFF),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: cvi
                      ? const Color(0xFFFDE047)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Veli, Klinik ve Erişilebilirlik Ayarları',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: cvi
                          ? const Color(0xFFFDE047)
                          : (dark ? Colors.white : const Color(0xFF334155)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _CompactToggle(
                    leftText: 'Sol El',
                    rightText: 'Sağ El',
                    isLeft: widget.activeHand == ActiveHand.left,
                    onLeft: () => widget.onHandChanged(ActiveHand.left),
                    onRight: () => widget.onHandChanged(ActiveHand.right),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Koyu Tema (Gece Modu)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: darkOrCvi
                            ? Colors.white
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    value: widget.darkMode,
                    onChanged: widget.onDarkModeChanged,
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Yüksek Kontrast / CVI Modu',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: darkOrCvi
                            ? Colors.white
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    value: widget.cviMode,
                    onChanged: widget.onCviChanged,
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Titreme (Ataksi) Yumuşatma Filtresi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: darkOrCvi
                            ? Colors.white
                            : const Color(0xFF1E293B),
                      ),
                    ),
                    value: widget.tremorFilter,
                    onChanged: widget.onTremorChanged,
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final updated =
                            await Navigator.push<CalibrationProfile>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CalibrationScreen(
                                  initial: widget.calibration,
                                  history: widget.calibrationHistory,
                                ),
                              ),
                            );
                        if (updated != null) {
                          widget.onCalibrationUpdated(updated);
                        }
                      },
                      icon: const Icon(Icons.back_hand_outlined, size: 18),
                      label: Text(
                        'Kişisel El Kalibrasyonu (%${(widget.calibration.minOpenness * 100).round()} – %${(widget.calibration.maxOpenness * 100).round()})',
                        style: const TextStyle(fontSize: 12.5),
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
}

/// ÖZEL ÇİZİMLİ CANLI NEMO / TROPİK BALIK
class RealisticFishPainter extends CustomPainter {
  final FishCharacter character;
  final double swimPhase;
  final bool facingRight;
  final bool cviMode;

  RealisticFishPainter({
    required this.character,
    required this.swimPhase,
    required this.facingRight,
    required this.cviMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(size.width, size.height) * 0.36;

    canvas.save();
    canvas.translate(cx, cy);
    if (!facingRight) {
      canvas.scale(-1, 1);
    }

    final bodyPaint = Paint()
      ..color = cviMode ? const Color(0xFFFDE047) : character.bodyColor;
    final finPaint = Paint()
      ..color = cviMode ? const Color(0xFFEAB308) : character.finColor;
    final stripePaint = Paint()
      ..color = cviMode ? Colors.black : character.stripeColor;

    // Dalgalanan kuyruk yüzgeci
    final tailWag = math.sin(swimPhase * math.pi * 2) * r * 0.32;
    final tail = Path()
      ..moveTo(-r * 0.95, 0)
      ..quadraticBezierTo(
        -r * 1.45,
        -r * 0.85 + tailWag,
        -r * 1.65,
        -r * 0.5 + tailWag,
      )
      ..quadraticBezierTo(
        -r * 1.35,
        tailWag * 0.5,
        -r * 1.65,
        r * 0.5 + tailWag,
      )
      ..quadraticBezierTo(-r * 1.45, r * 0.85 + tailWag, -r * 0.95, 0)
      ..close();
    canvas.drawPath(tail, finPaint);

    // Üst sırt yüzgeci
    final topFin = Path()
      ..moveTo(-r * 0.45, -r * 0.65)
      ..quadraticBezierTo(0, -r * 1.25, r * 0.42, -r * 0.62)
      ..close();
    canvas.drawPath(topFin, finPaint);

    // Alt yüzgeç
    final bottomFin = Path()
      ..moveTo(-r * 0.30, r * 0.65)
      ..quadraticBezierTo(-r * 0.05, r * 1.08, r * 0.25, r * 0.65)
      ..close();
    canvas.drawPath(bottomFin, finPaint);

    // Balık gövdesi
    final bodyRect = Rect.fromCenter(
      center: Offset.zero,
      width: r * 2.25,
      height: r * 1.55,
    );
    canvas.drawOval(bodyRect, bodyPaint);

    // Nemo beyaz şeritleri (veya Dori şeridi)
    if (character.hasClownStripes) {
      canvas.save();
      canvas.clipPath(Path()..addOval(bodyRect));
      final outlinePaint = Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final s1 = Rect.fromLTWH(-r * 0.55, -r, r * 0.34, r * 2);
      final s2 = Rect.fromLTWH(r * 0.12, -r, r * 0.34, r * 2);
      canvas.drawRect(s1, stripePaint);
      canvas.drawRect(s1, outlinePaint);
      canvas.drawRect(s2, stripePaint);
      canvas.drawRect(s2, outlinePaint);
      canvas.restore();
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(-r * 0.1, 0),
          width: r * 1.2,
          height: r * 0.9,
        ),
        -0.8,
        1.6,
        false,
        Paint()
          ..color = stripePaint.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Yan yüzgeç (hareketli)
    final sideFin = Path()
      ..moveTo(0, r * 0.08)
      ..quadraticBezierTo(
        -r * 0.35,
        r * 0.45 + tailWag * 0.4,
        -r * 0.05,
        r * 0.58,
      )
      ..quadraticBezierTo(r * 0.20, r * 0.35, 0, r * 0.08);
    canvas.drawPath(sideFin, finPaint);

    // Büyük sevimli göz
    final eyeCenter = Offset(r * 0.62, -r * 0.16);
    canvas.drawCircle(eyeCenter, r * 0.28, Paint()..color = Colors.white);
    canvas.drawCircle(
      eyeCenter + Offset(r * 0.05, 0),
      r * 0.15,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      eyeCenter + Offset(r * 0.10, -r * 0.06),
      r * 0.05,
      Paint()..color = Colors.white,
    );

    // Gülümseyen ağız
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(r * 0.85, r * 0.18),
        width: r * 0.35,
        height: r * 0.25,
      ),
      0.2,
      2.2,
      false,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RealisticFishPainter oldDelegate) =>
      oldDelegate.swimPhase != swimPhase ||
      oldDelegate.character.id != character.id ||
      oldDelegate.facingRight != facingRight ||
      oldDelegate.cviMode != cviMode;
}

/// CANLI HAREKETLİ OKYANUS ARKA PLANI (IŞIK HÜZMELERİ, BALONCUKLAR, MERCANLAR, YOSUNLAR)
class AnimatedOceanBackdropPainter extends CustomPainter {
  final double progress;
  final bool cviMode;

  AnimatedOceanBackdropPainter({required this.progress, required this.cviMode});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (cviMode) {
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.black);
      return;
    }

    // Derin okyanus gradyanı
    final oceanPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF06B6D4), Color(0xFF0284C7), Color(0xFF1E3A8A)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), oceanPaint);

    // Yüzeyden süzülen güneş ışınları (god rays)
    final rayPaint = Paint()..color = const Color(0x1EFFFFFF);
    for (int i = 0; i < 4; i++) {
      final shift = math.sin((progress + i * 0.25) * 2 * math.pi) * 18;
      final ray = Path()
        ..moveTo(w * (0.12 + i * 0.24) + shift, 0)
        ..lineTo(w * (0.20 + i * 0.24) + shift, 0)
        ..lineTo(w * (0.32 + i * 0.22) + shift, h * 0.85)
        ..lineTo(w * (0.16 + i * 0.22) + shift, h * 0.85)
        ..close();
      canvas.drawPath(ray, rayPaint);
    }

    // Arka planda yüzen minik balık sürüsü
    final tinyPaint = Paint()..color = const Color(0x38FFFFFF);
    for (int i = 0; i < 5; i++) {
      final fx = (((progress * 1.4 + i * 0.19) % 1.2) - 0.1) * w;
      final fy = h * (0.22 + (i % 3) * 0.16);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(fx, fy), width: 16, height: 8),
        tinyPaint,
      );
    }

    // Sürekli yukarı yükselen parıltılı su baloncukları
    final bubbleStroke = Paint()
      ..color = const Color(0x88E0F2FE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (int i = 0; i < 14; i++) {
      final bx =
          ((i * 67) % 92 + 4) / 100.0 * w +
          math.sin((progress + i) * 4 * math.pi) * 6;
      final by =
          h * (1.0 - ((progress * (0.8 + (i % 3) * 0.3) + i * 0.17) % 1.0));
      final br = 4.0 + (i % 4) * 2.5;
      canvas.drawCircle(Offset(bx, by), br, bubbleStroke);
    }

    // Deniz tabanı kum tepesi
    final sand = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.87)
      ..quadraticBezierTo(w * 0.35, h * 0.80, w * 0.65, h * 0.88)
      ..quadraticBezierTo(w * 0.85, h * 0.92, w, h * 0.85)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(sand, Paint()..color = const Color(0xFFFDE68A));

    // Dalgalanan yeşil deniz yosunları
    final sway = math.sin(progress * 4 * math.pi) * 10;
    final kelpPaint = Paint()
      ..color = const Color(0xFF10B981)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    for (final kx in [w * 0.12, w * 0.20, w * 0.82, w * 0.90]) {
      final kp = Path()
        ..moveTo(kx, h * 0.90)
        ..quadraticBezierTo(kx + sway, h * 0.78, kx - sway * 0.6, h * 0.68);
      canvas.drawPath(kp, kelpPaint);
    }

    // Renkli mercanlar
    canvas.drawCircle(
      Offset(w * 0.30, h * 0.88),
      18,
      Paint()..color = const Color(0xFFFB7185),
    );
    canvas.drawCircle(
      Offset(w * 0.35, h * 0.86),
      14,
      Paint()..color = const Color(0xFFF43F5E),
    );
    canvas.drawCircle(
      Offset(w * 0.70, h * 0.88),
      16,
      Paint()..color = const Color(0xFFA855F7),
    );
  }

  @override
  bool shouldRepaint(covariant AnimatedOceanBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.cviMode != cviMode;
}

/// 1. OYUN: MERCAN RESİFİ — NEMO & ARKADAŞLARI (SAĞDAN GELEN İNCİLERİ YAKALA!)
class _OceanPearl {
  double x; // 1.15 (sağ) -> -1.15 (sol)
  double y; // -0.68 (üst) .. +0.58 (alt)
  bool collected = false;

  _OceanPearl({required this.x, required this.y});
}

class OceanFishGameScreen extends StatefulWidget {
  final FishCharacter character;
  final ActiveHand activeHand;
  final CalibrationProfile calibration;
  final bool cviMode;
  final bool tremorFilter;
  final int holdSeconds;

  const OceanFishGameScreen({
    super.key,
    required this.character,
    required this.activeHand,
    required this.calibration,
    required this.cviMode,
    required this.tremorFilter,
    required this.holdSeconds,
  });

  @override
  State<OceanFishGameScreen> createState() => _OceanFishGameScreenState();
}

class _OceanFishGameScreenState extends State<OceanFishGameScreen>
    with TickerProviderStateMixin {
  final TremorSmoother _openSmoother = TremorSmoother();
  final TremorSmoother _xSmoother = TremorSmoother();
  final math.Random _rng = math.Random();
  late final AnimationController _oceanCtrl;
  late final AnimationController _swimCtrl;
  Timer? _timer;
  bool _timerRunning = false;

  double _openness = 0.25;
  double _fishX = -0.35; // -0.78 (sol) .. +0.78 (sağ)
  bool _facingRight = true;
  int _elapsedSeconds = 0;
  int _repetitions = 0;
  int _spawnTick = 0;
  bool _spawnHighNext =
      true; // Bir üstte (el açık), bir altta (yumruk) inci gelir!
  double _maxOpenness = 0.0;
  double _opennessSum = 0.0;
  int _opennessSamples = 0;
  bool _showRestReminder = false;
  String _feedback =
      'Kamerayı başlat veya denizde sürükle — sağdan gelen altın incileri yut!';

  final List<_OceanPearl> _pearls = [_OceanPearl(x: 0.75, y: -0.48)];

  bool _useCamera = false;
  bool _cameraReady = false;
  String? _cameraError;
  CameraController? _cameraController;
  HandLandmarkerPlugin? _handPlugin;
  StreamSubscription<List<Hand>>? _handSub;

  @override
  void initState() {
    super.initState();
    _oceanCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..addListener(_tickOcean)
          ..repeat();
    _swimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  void _ensureTimerStarted() {
    if (_timerRunning) return;
    _timerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _tickOcean() {
    if (!mounted || !_timerRunning) return;
    _spawnTick++;

    // Her ~1.6 saniyede bir sağdan yeni altın inci yüzer (bir üstte el açık, bir altta yumruk!)
    if (_spawnTick % 95 == 0) {
      final yPos = _spawnHighNext
          ? (-0.62 + _rng.nextDouble() * 0.24) // Üst (elini aç!)
          : (0.25 + _rng.nextDouble() * 0.30); // Alt (yumruk yap!)
      _spawnHighNext = !_spawnHighNext;
      _pearls.add(_OceanPearl(x: 1.12, y: yPos));
    }

    final norm = widget.calibration.normalize(_openness);
    final double fishY = 0.62 - (norm * 1.28);

    for (final p in _pearls) {
      if (p.collected) continue;
      p.x -= 0.011; // İnciler sağdan sola balığa doğru gelir!

      // Gerçek çarpışma: Balık inciye dokunduğunda yutar!
      if ((p.x - _fishX).abs() < 0.24 && (p.y - fishY).abs() < 0.24) {
        p.collected = true;
        _repetitions++;
        _showRestReminder = _repetitions % 5 == 0;
        _feedback = _showRestReminder
            ? 'Süpersin! $_repetitions inci topladın — 15 sn elini dinlendir!'
            : 'Harika! $_repetitions. altın inciyi yakaladın!';
      }
    }

    _pearls.removeWhere((p) => p.collected || p.x < -1.2);

    // Canlı yönlendirme: sıradaki inci üstteyse "Elini AÇ", alttaysa "Elini KAPAT"!
    if (!_showRestReminder && _pearls.isNotEmpty) {
      final upcoming = _pearls
          .where((p) => !p.collected && p.x > _fishX - 0.1)
          .toList();
      if (upcoming.isNotEmpty) {
        upcoming.sort((a, b) => a.x.compareTo(b.x));
        final nextP = upcoming.first;
        _feedback = nextP.y < 0
            ? 'Üstte inci geliyor! Elini AÇ (yukarı yüz)!'
            : 'Altta inci geliyor! Elini KAPAT / yumruk yap (aşağı in)!';
      }
    }
  }

  Future<void> _startCamera() async {
    setState(() {
      _useCamera = true;
      _cameraError = null;
      _openSmoother.reset();
      _xSmoother.reset();
      _feedback = 'Kamera açılıyor...';
    });
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      final plugin = HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.5,
        delegate: HandLandmarkerDelegate.cpu,
      );
      await ctrl.initialize();
      _handSub = plugin.landmarkStream.listen((hands) {
        if (!mounted || !_useCamera || hands.isEmpty) return;
        final lm = hands.first.landmarks;
        final rawOpen = HandMath.computeOpenness(lm);
        final rawX = HandMath.computeHorizontalPosition(lm);
        _onHandChanged(
          _openSmoother.filter(rawOpen, enabled: widget.tremorFilter),
          _xSmoother.filter(rawX, enabled: widget.tremorFilter),
        );
      });
      await ctrl.startImageStream((img) {
        if (!_useCamera) return;
        try {
          plugin.processFrame(img, ctrl.description.sensorOrientation);
        } catch (_) {}
      });
      if (!mounted) {
        await ctrl.dispose();
        plugin.dispose();
        return;
      }
      _ensureTimerStarted();
      setState(() {
        _cameraController = ctrl;
        _handPlugin = plugin;
        _cameraReady = true;
        _feedback =
            'Kamera aktif! Elini açıp kapatarak sağdan gelen incileri yut!';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _useCamera = false;
        _cameraReady = false;
        _cameraError =
            'Kamera açılamadı (Denizde sürükleyerek oynayabilirsin).';
      });
    }
  }

  Future<void> _stopCamera() async {
    await _handSub?.cancel();
    _handSub = null;
    try {
      await _cameraController?.stopImageStream();
    } catch (_) {}
    await _cameraController?.dispose();
    _cameraController = null;
    _handPlugin?.dispose();
    _handPlugin = null;
    if (mounted) {
      setState(() {
        _useCamera = false;
        _cameraReady = false;
      });
    }
  }

  @override
  void dispose() {
    _oceanCtrl.dispose();
    _swimCtrl.dispose();
    _timer?.cancel();
    _handSub?.cancel();
    _cameraController?.dispose();
    _handPlugin?.dispose();
    super.dispose();
  }

  void _onHandChanged(double rawOpen, double xPos) {
    _ensureTimerStarted();
    setState(() {
      // İnciler sağdan geldiği için balık her zaman ileri (sağa) bakar, ters dönmez.
      _facingRight = true;
      _openness = rawOpen;
      _fishX = xPos.clamp(-0.78, 0.78);
      _opennessSum += rawOpen;
      _opennessSamples++;
      if (rawOpen > _maxOpenness) _maxOpenness = rawOpen;
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    await _stopCamera();
    if (!mounted) return;
    final fatigue =
        await showFatigueDialog(context) ?? FatigueLevel.comfortable;
    if (!mounted) return;
    final avg = _opennessSamples > 0
        ? ((_opennessSum / _opennessSamples) * 100).roundToDouble()
        : (_openness * 100).roundToDouble();
    Navigator.pop(
      context,
      ExerciseSession(
        exerciseName: 'Mercan Resifi (${widget.character.name})',
        hand: widget.activeHand,
        repetitions: _repetitions,
        durationSeconds: _elapsedSeconds,
        avgOpennessPercent: avg,
        maxRangePercent: (_maxOpenness * 100).roundToDouble(),
        fatigue: fatigue,
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cvi = widget.cviMode;
    final norm = widget.calibration.normalize(_openness);
    final double fishY = 0.62 - (norm * 1.28);

    return Scaffold(
      backgroundColor: cvi ? Colors.black : const Color(0xFF0C4A6E),
      appBar: AppBar(
        backgroundColor: cvi ? Colors.black : const Color(0xFF0C4A6E),
        foregroundColor: Colors.white,
        title: Text('${widget.character.name} ile Deniz Macerası'),
        actions: [
          FilledButton.tonalIcon(
            onPressed: _finish,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Bitir'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    _timerRunning
                        ? Icons.timer_rounded
                        : Icons.pause_circle_outline,
                    size: 18,
                  ),
                  label: Text(
                    _timerRunning
                        ? formatDuration(_elapsedSeconds)
                        : '00:00 (Bekliyor)',
                  ),
                ),
                Chip(label: Text('İnci: $_repetitions')),
                Chip(label: Text('Açıklık: %${(_openness * 100).round()}')),
              ],
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: _useCamera ? _stopCamera : _startCamera,
              icon: Icon(
                _useCamera
                    ? Icons.videocam_off_rounded
                    : Icons.videocam_rounded,
              ),
              label: Text(
                _useCamera
                    ? 'Kamerayı Kapat (Dokunmatik / Simülatör)'
                    : 'Kamerayla El Takibini Başlat',
              ),
            ),
            if (_cameraError != null)
              Text(
                _cameraError!,
                style: const TextStyle(color: Colors.amber, fontSize: 12),
              ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => GestureDetector(
                  onPanUpdate: _useCamera
                      ? null
                      : (details) {
                          final xNorm =
                              ((details.localPosition.dx /
                                              constraints.maxWidth) *
                                          2.0 -
                                      1.0)
                                  .clamp(-0.78, 0.78);
                          final openNorm =
                              (1.0 -
                                      (details.localPosition.dy /
                                          constraints.maxHeight))
                                  .clamp(0.0, 1.0);
                          _onHandChanged(openNorm, xNorm);
                        },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: AnimatedBuilder(
                      animation: _oceanCtrl,
                      builder: (context, _) => Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: AnimatedOceanBackdropPainter(
                                progress: _oceanCtrl.value,
                                cviMode: cvi,
                              ),
                            ),
                          ),
                          // Sağdan sola balığa doğru yüzen altın inciler!
                          ..._pearls
                              .where((p) => !p.collected)
                              .map(
                                (p) => Align(
                                  alignment: Alignment(p.x, p.y),
                                  child: SizedBox(
                                    width: 54,
                                    height: 54,
                                    child: CustomPaint(
                                      painter: PearlShellPainter(cviMode: cvi),
                                    ),
                                  ),
                                ),
                              ),
                          if (_cameraReady && _cameraController != null)
                            Positioned(
                              top: 12,
                              left: 12,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  width: 88,
                                  height: 116,
                                  child: CameraPreview(_cameraController!),
                                ),
                              ),
                            ),
                          // Yüzen Nemo / Dori balığı
                          AnimatedAlign(
                            duration: const Duration(milliseconds: 90),
                            alignment: Alignment(_fishX, fishY),
                            child: AnimatedBuilder(
                              animation: _swimCtrl,
                              builder: (context, _) => SizedBox(
                                width: 104,
                                height: 78,
                                child: CustomPaint(
                                  painter: RealisticFishPainter(
                                    character: widget.character,
                                    swimPhase: _swimCtrl.value,
                                    facingRight: _facingRight,
                                    cviMode: cvi,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _showRestReminder
                                    ? const Color(0xFFFEF08A)
                                    : (cvi
                                          ? const Color(0xFF1F2937)
                                          : const Color(0xEEFFFFFF)),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                _feedback,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: cvi && !_showRestReminder
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!_useCamera) ...[
              const SizedBox(height: 6),
              const Text(
                'İpucu: Deniz ekranında parmağınla/fareyle balığı sürükleyip gelen incilere değdir!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 11.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 2. OYUN: UZAY ROKETİ + 6 FARKLI GEZEGEN (SATÜRN, MARS, DÜNYA, JÜPİTER, NEPTÜN, MOR GEZEGEN)
class _SpaceItem {
  double x;
  double y;
  final bool isMeteor;
  bool collected = false;

  _SpaceItem({required this.x, required this.y, required this.isMeteor});
}

class _SpacePlanet {
  final double x;
  double y;
  final double radius;
  final int type; // 0: Satürn, 1: Mars, 2: Dünya, 3: Jüpiter, 4: Neptün, 5: Mor

  _SpacePlanet({
    required this.x,
    required this.y,
    required this.radius,
    required this.type,
  });
}

class _SpaceRocketPainter extends CustomPainter {
  final RocketCharacter character;
  final double rocketX;
  final double wristAngleDeg;
  final double animPhase;
  final bool shieldFlash;
  final List<_SpaceItem> items;
  final List<_SpacePlanet> planets;
  final bool cviMode;

  _SpaceRocketPainter({
    required this.character,
    required this.rocketX,
    required this.wristAngleDeg,
    required this.animPhase,
    required this.shieldFlash,
    required this.items,
    required this.planets,
    required this.cviMode,
  });

  void _drawStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (int i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.46;
      final a = (i * math.pi / 5) - math.pi / 2;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawPlanet(Canvas canvas, Offset c, double r, int type) {
    switch (type % 6) {
      case 0: // Satürn (Altın halkalı)
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFFF59E0B));
        canvas.drawOval(
          Rect.fromCenter(center: c, width: r * 3.1, height: r * 0.72),
          Paint()
            ..color = const Color(0xCCFDE047)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4,
        );
        break;
      case 1: // Mars (Kızıl kraterli)
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFFDC2626));
        canvas.drawCircle(
          c + Offset(-r * 0.3, -r * 0.2),
          r * 0.22,
          Paint()..color = const Color(0xFF991B1B),
        );
        canvas.drawCircle(
          c + Offset(r * 0.3, r * 0.25),
          r * 0.16,
          Paint()..color = const Color(0xFF991B1B),
        );
        break;
      case 2: // Dünya (Mavi okyanus + yeşil kıtalar)
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFF0284C7));
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(-r * 0.25, -r * 0.15),
            width: r * 0.7,
            height: r * 0.45,
          ),
          Paint()..color = const Color(0xFF22C55E),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: c + Offset(r * 0.28, r * 0.25),
            width: r * 0.55,
            height: r * 0.4,
          ),
          Paint()..color = const Color(0xFF16A34A),
        );
        break;
      case 3: // Jüpiter (Çizgili dev)
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFFEA580C));
        canvas.drawRect(
          Rect.fromCenter(
            center: c + Offset(0, -r * 0.2),
            width: r * 1.8,
            height: r * 0.25,
          ),
          Paint()..color = const Color(0xFFFED7AA),
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: c + Offset(0, r * 0.25),
            width: r * 1.7,
            height: r * 0.22,
          ),
          Paint()..color = const Color(0xFFFDBA74),
        );
        break;
      case 4: // Neptün (Buz mavisi)
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFF2563EB));
        canvas.drawCircle(
          c + Offset(-r * 0.2, -r * 0.2),
          r * 0.3,
          Paint()..color = const Color(0x5538BDF8),
        );
        break;
      default: // Mor Galaksi Gezegeni
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFF9333EA));
        canvas.drawOval(
          Rect.fromCenter(center: c, width: r * 2.5, height: r * 0.55),
          Paint()
            ..color = const Color(0x99F472B6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (cviMode) {
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.black);
    } else {
      final bg = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF020617), Color(0xFF1E1B4B), Color(0xFF312E81)],
        ).createShader(Rect.fromLTWH(0, 0, w, h));
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bg);

      final dotPaint = Paint()..color = const Color(0xBBFFFFFF);
      for (int i = 0; i < 30; i++) {
        final sx = ((i * 73) % 100) / 100.0 * w;
        final sy = (((i * 41) / 100.0 + animPhase * (1 + (i % 3))) % 1.0) * h;
        canvas.drawCircle(Offset(sx, sy), (i % 3 == 0) ? 2.4 : 1.3, dotPaint);
      }

      // Roketin yolundan akıp geçen 6 farklı gezegen!
      for (final p in planets) {
        final px = p.x * w;
        final py = p.y * h;
        _drawPlanet(canvas, Offset(px, py), p.radius, p.type);
      }
    }

    for (final item in items) {
      if (item.collected) continue;
      final ix = (item.x + 1.0) / 2.0 * w;
      final iy = item.y * h;
      if (item.isMeteor) {
        canvas.drawCircle(
          Offset(ix, iy),
          20,
          Paint()
            ..color = cviMode
                ? const Color(0xFFEF4444)
                : const Color(0xFF94A3B8),
        );
        canvas.drawCircle(
          Offset(ix - 6, iy - 5),
          5,
          Paint()..color = const Color(0xFF475569),
        );
        canvas.drawCircle(
          Offset(ix + 7, iy + 4),
          4,
          Paint()..color = const Color(0xFF475569),
        );
      } else {
        canvas.drawCircle(
          Offset(ix, iy),
          24,
          Paint()..color = const Color(0x33FDE047),
        );
        _drawStar(canvas, Offset(ix, iy), 19, const Color(0xFFFDE047));
      }
    }

    final rx = (rocketX + 1.0) / 2.0 * w;
    final ry = h * 0.78;
    canvas.save();
    canvas.translate(rx, ry);
    canvas.rotate((wristAngleDeg * 0.14) * (math.pi / 180));

    if (shieldFlash) {
      canvas.drawCircle(
        Offset.zero,
        46,
        Paint()..color = const Color(0x5538BDF8),
      );
      canvas.drawCircle(
        Offset.zero,
        46,
        Paint()
          ..color = const Color(0xFF38BDF8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    drawRocketShape(canvas, character, flamePhase: animPhase, cviMode: cviMode);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SpaceRocketPainter oldDelegate) => true;
}

class SpaceRocketGameScreen extends StatefulWidget {
  final RocketCharacter character;
  final ActiveHand activeHand;
  final bool cviMode;
  final bool tremorFilter;

  const SpaceRocketGameScreen({
    super.key,
    required this.character,
    required this.activeHand,
    required this.cviMode,
    required this.tremorFilter,
  });

  @override
  State<SpaceRocketGameScreen> createState() => _SpaceRocketGameScreenState();
}

class _SpaceRocketGameScreenState extends State<SpaceRocketGameScreen>
    with SingleTickerProviderStateMixin {
  final TremorSmoother _smoother = TremorSmoother(windowSize: 4);
  final math.Random _rng = math.Random();
  late final AnimationController _gameLoopCtrl;
  Timer? _secTimer;
  bool _timerRunning = false;

  int _elapsedSeconds = 0;
  double _wristAngle = 0.0;
  final List<double> _baselineSamples = [];
  double _autoBaseline = 0.0; // İlk 8 karede çocuğun doğal kol eğimini otomatik ve sessizce dengeler
  double _rocketX = 0.0;
  double _maxAngle = 0.0;
  double _angleSum = 0.0;
  int _angleSamples = 0;
  int _starsCollected = 0;
  int _meteorsDodged = 0;
  bool _shieldFlash = false;
  int _spawnTick = 0;
  String _feedback =
      'Kamerayı başlat veya bilek direksiyonunu çevir — gezegen yolculuğu başlasın!';

  final List<_SpaceItem> _items = [];
  final List<_SpacePlanet> _planets = [
    _SpacePlanet(x: 0.20, y: 0.16, radius: 26, type: 0), // Satürn
    _SpacePlanet(x: 0.82, y: 0.48, radius: 22, type: 2), // Dünya
    _SpacePlanet(x: 0.28, y: 0.78, radius: 20, type: 1), // Mars
  ];
  int _nextPlanetType = 3;

  bool _useCamera = false;
  bool _cameraReady = false;
  CameraController? _cameraController;
  HandLandmarkerPlugin? _handPlugin;
  StreamSubscription<List<Hand>>? _handSub;

  @override
  void initState() {
    super.initState();
    _gameLoopCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(_tickGame)
          ..repeat();
    _items.add(_SpaceItem(x: 0.45, y: 0.08, isMeteor: false));
  }

  void _ensureTimerStarted() {
    if (_timerRunning) return;
    _timerRunning = true;
    _secTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _tickGame() {
    if (!mounted) return;
    final targetX = (_wristAngle / 45.0 * 0.78).clamp(-0.78, 0.78);
    _rocketX += (targetX - _rocketX) * 0.18;

    // Gezegenler arka planda hep yavaşça akıp gider!
    for (final p in _planets) {
      p.y += 0.0022;
      if (p.y > 1.15) {
        p.y = -0.15;
      }
    }

    if (!_timerRunning) return;
    _spawnTick++;

    if (_spawnTick % 240 == 0 && _planets.length < 5) {
      _planets.add(
        _SpacePlanet(
          x: 0.15 + _rng.nextDouble() * 0.70,
          y: -0.15,
          radius: 18 + _rng.nextDouble() * 14,
          type: _nextPlanetType++,
        ),
      );
    }

    if (_spawnTick % 55 == 0) {
      final isMeteor = (_spawnTick % 165 == 0);
      const lanes = [-0.62, 0.0, 0.62];
      final laneX = lanes[_rng.nextInt(lanes.length)];
      _items.add(_SpaceItem(x: laneX, y: -0.05, isMeteor: isMeteor));
    }

    for (final item in _items) {
      if (item.collected) continue;
      item.y += item.isMeteor ? 0.0085 : 0.0075;

      if ((item.y - 0.78).abs() < 0.085 && (item.x - _rocketX).abs() < 0.22) {
        item.collected = true;
        if (item.isMeteor) {
          _shieldFlash = true;
          _feedback = 'Kalkan korudu! Meteorlardan bileğini çevirip kaç!';
          Future.delayed(const Duration(milliseconds: 550), () {
            if (mounted) setState(() => _shieldFlash = false);
          });
        } else {
          _starsCollected++;
          _feedback = 'Süper pilot! $_starsCollected. uzay yıldızını kaptın!';
        }
      } else if (item.y > 1.05 && item.isMeteor && !item.collected) {
        item.collected = true;
        _meteorsDodged++;
      }
    }

    _items.removeWhere((i) => i.y > 1.12 || i.collected);

    // Canlı yönlendirme: sıradaki yıldız/meteora göre bileğini sola veya sağa çevir!
    if (!_shieldFlash && _items.isNotEmpty) {
      final upcoming = _items.where((i) => !i.collected && i.y < 0.78).toList();
      if (upcoming.isNotEmpty) {
        upcoming.sort((a, b) => b.y.compareTo(a.y)); // En yakın olan önce
        final target = upcoming.first;
        if (target.isMeteor && (target.x - _rocketX).abs() < 0.25) {
          _feedback = 'DİKKAT! Meteor geliyor — bileğini YANA çevir!';
        } else if (!target.isMeteor) {
          if (target.x < _rocketX - 0.16) {
            _feedback = 'Yıldız SOLDA! Bileğini SOLA çevir!';
          } else if (target.x > _rocketX + 0.16) {
            _feedback = 'Yıldız SAĞDA! Bileğini SAĞA çevir!';
          } else {
            _feedback = 'Süper hiza! Böyle tut, yıldızı yakalıyorsun!';
          }
        }
      }
    }
  }

  Future<void> _startCamera() async {
    setState(() {
      _useCamera = true;
      _smoother.reset();
      _feedback = 'Kamera açılıyor...';
    });
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      final plugin = HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.4,
        delegate: HandLandmarkerDelegate.cpu,
      );
      await ctrl.initialize();
      _baselineSamples.clear();
      _autoBaseline = 0.0;
      _handSub = plugin.landmarkStream.listen((hands) {
        if (!mounted || !_useCamera || hands.isEmpty) return;
        final raw = HandMath.computeWristAngleDegrees(hands.first.landmarks);
        // İlk 8 karede çocuğun kolunun doğal açısını düğmesiz, otomatik dengele (en fazla ±18°).
        if (_baselineSamples.length < 8) {
          _baselineSamples.add(raw);
          final avg =
              _baselineSamples.reduce((a, b) => a + b) /
              _baselineSamples.length;
          _autoBaseline = avg.clamp(-18.0, 18.0);
        }
        final relative = raw - _autoBaseline;
        // ±4° küçük ölü bölge + 1.6x hassasiyet: 20° bilek bükülmesi roketi tam sağa/sola taşır.
        final double adjusted = relative.abs() < 4.0
            ? 0.0
            : ((relative - (relative.sign * 4.0)) * 1.6).clamp(-45.0, 45.0);
        _onAngleChanged(
          _smoother.filter(adjusted, enabled: widget.tremorFilter),
        );
      });
      await ctrl.startImageStream((img) {
        if (!_useCamera) return;
        try {
          plugin.processFrame(img, ctrl.description.sensorOrientation);
        } catch (_) {}
      });
      if (!mounted) {
        await ctrl.dispose();
        plugin.dispose();
        return;
      }
      _ensureTimerStarted();
      setState(() {
        _cameraController = ctrl;
        _handPlugin = plugin;
        _cameraReady = true;
        _feedback =
            'Kamera aktif! Gezegenlerin arasından geçip yıldızları kap!';
      });
    } catch (_) {
      if (mounted) setState(() => _useCamera = false);
    }
  }

  Future<void> _stopCamera() async {
    await _handSub?.cancel();
    _handSub = null;
    try {
      await _cameraController?.stopImageStream();
    } catch (_) {}
    await _cameraController?.dispose();
    _cameraController = null;
    _handPlugin?.dispose();
    _handPlugin = null;
    if (mounted) {
      setState(() {
        _useCamera = false;
        _cameraReady = false;
      });
    }
  }

  @override
  void dispose() {
    _gameLoopCtrl.dispose();
    _secTimer?.cancel();
    _handSub?.cancel();
    _cameraController?.dispose();
    _handPlugin?.dispose();
    super.dispose();
  }

  void _onAngleChanged(double angle) {
    _ensureTimerStarted();
    setState(() {
      _wristAngle = angle;
      _angleSum += angle.abs();
      _angleSamples++;
      if (angle.abs() > _maxAngle) _maxAngle = angle.abs();
    });
  }

  Future<void> _finish() async {
    _secTimer?.cancel();
    await _stopCamera();
    if (!mounted) return;
    final fatigue =
        await showFatigueDialog(context) ?? FatigueLevel.comfortable;
    if (!mounted) return;
    final avg = _angleSamples > 0
        ? (((_angleSum / _angleSamples) / 45.0) * 100)
              .clamp(0, 100)
              .roundToDouble()
        : 0.0;
    Navigator.pop(
      context,
      ExerciseSession(
        exerciseName: 'Uzay Roketi & Gezegenler',
        hand: widget.activeHand,
        repetitions: _starsCollected,
        durationSeconds: _elapsedSeconds,
        avgOpennessPercent: avg,
        maxRangePercent: ((_maxAngle / 45.0) * 100)
            .clamp(0, 100)
            .roundToDouble(),
        fatigue: fatigue,
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cvi = widget.cviMode;

    return Scaffold(
      backgroundColor: cvi ? Colors.black : const Color(0xFF020617),
      appBar: AppBar(
        backgroundColor: cvi ? Colors.black : const Color(0xFF020617),
        foregroundColor: Colors.white,
        title: Text('${widget.character.name} • Uzay Yolculuğu'),
        actions: [
          FilledButton.tonalIcon(
            onPressed: _finish,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Bitir'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    _timerRunning
                        ? Icons.timer_rounded
                        : Icons.pause_circle_outline,
                    size: 18,
                  ),
                  label: Text(
                    _timerRunning
                        ? formatDuration(_elapsedSeconds)
                        : '00:00 (Bekliyor)',
                  ),
                ),
                Chip(
                  avatar: const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFD97706),
                  ),
                  label: Text('Yıldız: $_starsCollected'),
                ),
                Chip(label: Text('Kaçılan: $_meteorsDodged')),
                Chip(label: Text('Açı: ${_wristAngle.round()}°')),
              ],
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: _useCamera ? _stopCamera : _startCamera,
              icon: Icon(
                _useCamera
                    ? Icons.videocam_off_rounded
                    : Icons.videocam_rounded,
              ),
              label: Text(
                _useCamera
                    ? 'Kamerayı Kapat'
                    : 'Kamerayla Bilek Direksiyonunu Başlat',
              ),
            ),
            const SizedBox(height: 6),
            // Canlı Bilek Yön Göstergesi (SOL ◀ ● ▶ SAĞ)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  const Text(
                    '◀ SOL',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Align(
                        alignment: Alignment(
                          (_wristAngle / 45.0).clamp(-1.0, 1.0),
                          0,
                        ),
                        child: Container(
                          width: 18,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDE047),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'SAĞ ▶',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _gameLoopCtrl,
                        builder: (context, _) => CustomPaint(
                          painter: _SpaceRocketPainter(
                            character: widget.character,
                            rocketX: _rocketX,
                            wristAngleDeg: _wristAngle,
                            animPhase: _gameLoopCtrl.value,
                            shieldFlash: _shieldFlash,
                            items: _items,
                            planets: _planets,
                            cviMode: cvi,
                          ),
                        ),
                      ),
                    ),
                    if (_cameraReady && _cameraController != null)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 88,
                            height: 116,
                            child: CameraPreview(_cameraController!),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xDD1E293B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF38BDF8)),
                        ),
                        child: Text(
                          _feedback,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_useCamera) ...[
              const SizedBox(height: 6),
              Slider(
                value: _wristAngle,
                min: -45,
                max: 45,
                onChanged: _onAngleChanged,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 3. OYUN: CANLI ÇOKLU BALON KARNAVALI (SÜREKLİ YÜKSELEN BALONLAR + KONFETİ + HAREKETLİ BULUTLAR)
class _FloatingBalloon {
  double x; // 0.15 .. 0.85
  double y; // 1.15 -> -0.15
  final double speed;
  final Color color;
  final double size;

  _FloatingBalloon({
    required this.x,
    required this.y,
    required this.speed,
    required this.color,
    required this.size,
  });
}

class _ConfettiBurst {
  final double x;
  final double y;
  double age = 0.0; // 0.0 .. 1.0

  _ConfettiBurst({required this.x, required this.y});
}

class _MultiBalloonCarnivalPainter extends CustomPainter {
  final double bgPhase;
  final double pinchOpen;
  final List<_FloatingBalloon> balloons;
  final List<_ConfettiBurst> bursts;
  final bool cviMode;

  _MultiBalloonCarnivalPainter({
    required this.bgPhase,
    required this.pinchOpen,
    required this.balloons,
    required this.bursts,
    required this.cviMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (cviMode) {
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.black);
    } else {
      final bg = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF38BDF8), Color(0xFFC4B5FD), Color(0xFFFCE7F3)],
        ).createShader(Rect.fromLTWH(0, 0, w, h));
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bg);

      // Hareketli karnaval bulutları
      final cx1 = ((bgPhase * (w + 140)) % (w + 140)) - 70;
      final cx2 = (((bgPhase + 0.5) * (w + 160)) % (w + 160)) - 80;
      final cp = Paint()..color = const Color(0xDDFFFFFF);
      canvas.drawCircle(Offset(cx1, h * 0.16), 20, cp);
      canvas.drawCircle(Offset(cx1 + 22, h * 0.14), 24, cp);
      canvas.drawCircle(Offset(cx2, h * 0.28), 18, cp);
      canvas.drawCircle(Offset(cx2 + 20, h * 0.26), 22, cp);

      // Alt yeşil karnaval çimleri
      canvas.drawRect(
        Rect.fromLTWH(0, h * 0.88, w, h * 0.12),
        Paint()..color = const Color(0xFF4ADE80),
      );
    }

    // Sıradaki hedef balonu belirle (ekranın ortasına y=0.45 en yakın olan!)
    int targetIdx = 0;
    double bestDist = 999.0;
    for (int i = 0; i < balloons.length; i++) {
      final d = (balloons[i].y - 0.45).abs();
      if (d < bestDist) {
        bestDist = d;
        targetIdx = i;
      }
    }

    // Yükselen parlak 3B çoklu balonlar
    for (int idx = 0; idx < balloons.length; idx++) {
      final b = balloons[idx];
      final isTarget = idx == targetIdx;
      final sway = math.sin((bgPhase * 6 + idx) * math.pi) * 8;
      final center = Offset(b.x * w + sway, b.y * h);
      final r = b.size * (isTarget ? (1.0 + pinchOpen * 0.30) : 0.90);

      // Sıradaki hedef balonun etrafında parlayan altın hedef halkası!
      if (isTarget) {
        canvas.drawCircle(
          center,
          r * 1.38,
          Paint()
            ..color = const Color(0xFFFDE047)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.8,
        );
      }

      // İp
      final sp = Path()
        ..moveTo(center.dx, center.dy + r * 1.15)
        ..quadraticBezierTo(
          center.dx - 10,
          center.dy + r * 1.55,
          center.dx + 6,
          center.dy + r * 1.95,
        );
      canvas.drawPath(
        sp,
        Paint()
          ..color = cviMode ? Colors.white : const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );

      // Gövde
      canvas.drawOval(
        Rect.fromCenter(center: center, width: r * 1.7, height: r * 2.05),
        Paint()..color = cviMode ? const Color(0xFFFDE047) : b.color,
      );
      // 3B beyaz parıltı
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(center.dx - r * 0.34, center.dy - r * 0.40),
          width: r * 0.30,
          height: r * 0.55,
        ),
        Paint()..color = const Color(0x88FFFFFF),
      );
      // Sevimli yıldız işareti
      canvas.drawCircle(
        center,
        r * 0.16,
        Paint()..color = const Color(0x55FFFFFF),
      );
    }

    // Konfeti patlamaları!
    const confettiColors = [
      Color(0xFFFDE047),
      Color(0xFFFB7185),
      Color(0xFF38BDF8),
      Color(0xFF4ADE80),
      Color(0xFFC084FC),
      Color(0xFFF97316),
    ];
    for (final burst in bursts) {
      final bc = Offset(burst.x * w, burst.y * h);
      final spread = 16 + burst.age * 78;
      for (int i = 0; i < 14; i++) {
        final a = (i * math.pi * 2) / 14;
        final pt = Offset(
          bc.dx + math.cos(a) * spread,
          bc.dy + math.sin(a) * spread + burst.age * 20,
        );
        canvas.drawCircle(
          pt,
          (1.0 - burst.age) * 7.5,
          Paint()..color = confettiColors[i % confettiColors.length],
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MultiBalloonCarnivalPainter oldDelegate) =>
      true;
}

class BalloonPopCarnivalScreen extends StatefulWidget {
  final ActiveHand activeHand;
  final bool cviMode;
  final bool tremorFilter;

  const BalloonPopCarnivalScreen({
    super.key,
    required this.activeHand,
    required this.cviMode,
    required this.tremorFilter,
  });

  @override
  State<BalloonPopCarnivalScreen> createState() =>
      _BalloonPopCarnivalScreenState();
}

class _BalloonPopCarnivalScreenState extends State<BalloonPopCarnivalScreen>
    with SingleTickerProviderStateMixin {
  static const List<Color> _palette = [
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFF97316),
    Color(0xFF8B5CF6),
    Color(0xFFEAB308),
  ];

  final math.Random _rng = math.Random();
  final TremorSmoother _smoother = TremorSmoother(windowSize: 2);
  bool _handVisible = false;
  late final AnimationController _loopCtrl;
  Timer? _timer;
  bool _timerRunning = false;
  int _elapsedSeconds = 0;
  double _pinchOpen = 0.2;
  double _maxOpen = 0.0;
  int _poppedCount = 0;
  bool _readyToPop = true;

  final List<_FloatingBalloon> _balloons = [];
  final List<_ConfettiBurst> _bursts = [];

  bool _useCamera = false;
  bool _cameraReady = false;
  CameraController? _cameraController;
  HandLandmarkerPlugin? _handPlugin;
  StreamSubscription<List<Hand>>? _handSub;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 5; i++) {
      _balloons.add(
        _FloatingBalloon(
          x: 0.18 + (i * 0.16),
          y: 0.30 + (i * 0.18),
          speed: 0.0025 + (i % 3) * 0.001,
          color: _palette[i % _palette.length],
          size: 28 + (i % 3) * 5.0,
        ),
      );
    }
    _loopCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..addListener(_tickBalloons)
          ..repeat();
  }

  void _tickBalloons() {
    if (!mounted) return;
    for (final b in _balloons) {
      b.y -= b.speed;
      if (b.y < -0.15) {
        b.y = 1.12;
        b.x = 0.16 + _rng.nextDouble() * 0.68;
      }
    }
    for (final burst in _bursts) {
      burst.age += 0.035;
    }
    _bursts.removeWhere((b) => b.age >= 1.0);
  }

  void _ensureTimerStarted() {
    if (_timerRunning) return;
    _timerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  void _popBestBalloon() {
    if (_balloons.isEmpty) return;
    // Ekrandaki en görünür balonu patlatıp konfeti çıkar!
    _FloatingBalloon target = _balloons.first;
    for (final b in _balloons) {
      if ((b.y - 0.45).abs() < (target.y - 0.45).abs()) {
        target = b;
      }
    }
    _bursts.add(_ConfettiBurst(x: target.x, y: target.y));
    target.y = 1.15;
    target.x = 0.16 + _rng.nextDouble() * 0.68;
    _poppedCount++;
  }

  Future<void> _startCamera() async {
    setState(() {
      _useCamera = true;
      _smoother.reset();
    });
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      final plugin = HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.35,
        delegate: HandLandmarkerDelegate.cpu,
      );
      await ctrl.initialize();
      _handSub = plugin.landmarkStream.listen((hands) {
        if (!mounted || !_useCamera) return;
        if (hands.isEmpty) {
          if (_handVisible) setState(() => _handVisible = false);
          return;
        }
        _handVisible = true;
        final lm = hands.first.landmarks;
        // Yalnızca başparmak (4) ve işaret parmağı (8) açıklığını okur (diğer parmaklar açık kalsa da %92'de takılmaz!)
        final thumbOpen = HandMath.computeThumbPinchOpenness(lm);
        _onPinchChanged(
          _smoother.filter(thumbOpen, enabled: widget.tremorFilter),
        );
      });
      await ctrl.startImageStream((img) {
        if (!_useCamera) return;
        try {
          plugin.processFrame(img, ctrl.description.sensorOrientation);
        } catch (_) {}
      });
      if (!mounted) {
        await ctrl.dispose();
        plugin.dispose();
        return;
      }
      _ensureTimerStarted();
      setState(() {
        _cameraController = ctrl;
        _handPlugin = plugin;
        _cameraReady = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _useCamera = false;
          _cameraReady = false;
        });
      }
    }
  }

  Future<void> _stopCamera() async {
    await _handSub?.cancel();
    _handSub = null;
    try {
      await _cameraController?.stopImageStream();
    } catch (_) {}
    await _cameraController?.dispose();
    _cameraController = null;
    _handPlugin?.dispose();
    _handPlugin = null;
    if (mounted) {
      setState(() {
        _useCamera = false;
        _cameraReady = false;
      });
    }
  }

  @override
  void dispose() {
    _loopCtrl.dispose();
    _timer?.cancel();
    _handSub?.cancel();
    _cameraController?.dispose();
    _handPlugin?.dispose();
    super.dispose();
  }

  void _onPinchChanged(double val) {
    _ensureTimerStarted();
    setState(() {
      _pinchOpen = val;
      if (val > _maxOpen) _maxOpen = val;
      if (val >= 0.55 && _readyToPop) {
        _popBestBalloon();
        _readyToPop = false;
      } else if (val <= 0.42 && !_readyToPop) {
        _readyToPop = true;
      }
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    await _stopCamera();
    if (!mounted) return;
    final fatigue =
        await showFatigueDialog(context) ?? FatigueLevel.comfortable;
    if (!mounted) return;
    Navigator.pop(
      context,
      ExerciseSession(
        exerciseName: 'Sihirli Balon Karnavalı',
        hand: widget.activeHand,
        repetitions: _poppedCount,
        durationSeconds: _elapsedSeconds,
        avgOpennessPercent: (_pinchOpen * 100).roundToDouble(),
        maxRangePercent: (_maxOpen * 100).roundToDouble(),
        fatigue: fatigue,
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cvi = widget.cviMode;
    final bool darkOrCvi = cvi || appDarkMode.value;

    return Scaffold(
      backgroundColor: cvi ? Colors.black : null,
      appBar: AppBar(
        backgroundColor: cvi ? Colors.black : null,
        foregroundColor: cvi ? const Color(0xFFFDE047) : null,
        title: const Text('Sihirli Balon Karnavalı'),
        actions: [
          FilledButton.tonalIcon(
            onPressed: _finish,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Bitir'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    _timerRunning
                        ? Icons.timer_rounded
                        : Icons.pause_circle_outline,
                    size: 18,
                  ),
                  label: Text(
                    _timerRunning
                        ? formatDuration(_elapsedSeconds)
                        : '00:00 (Bekliyor)',
                  ),
                ),
                Chip(label: Text('Patlayan: $_poppedCount')),
                Chip(label: Text('Başparmak: %${(_pinchOpen * 100).round()}')),
              ],
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: _useCamera ? _stopCamera : _startCamera,
              icon: Icon(
                _useCamera
                    ? Icons.videocam_off_rounded
                    : Icons.videocam_rounded,
              ),
              label: Text(
                _useCamera
                    ? 'Kamerayı Kapat (Simülatör)'
                    : 'Kamerayla Başparmak Takibi',
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _loopCtrl,
                        builder: (context, _) => CustomPaint(
                          painter: _MultiBalloonCarnivalPainter(
                            bgPhase: _loopCtrl.value,
                            pinchOpen: _pinchOpen,
                            balloons: _balloons,
                            bursts: _bursts,
                            cviMode: cvi,
                          ),
                        ),
                      ),
                    ),
                    if (_cameraReady && _cameraController != null)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 88,
                            height: 116,
                            child: CameraPreview(_cameraController!),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: darkOrCvi
                              ? const Color(0xFF1E293B)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          !_timerRunning
                              ? 'Kamerayı başlat (veya kaydırıcıyı oynat) — balonları patlat!'
                              : (_useCamera && !_handVisible
                                    ? 'Elini kameranın önüne yaklaştırıp göster!'
                                    : (_readyToPop
                                          ? 'Şimdi parmaklarını AÇ — sarı halkalı balon patlasın!'
                                          : 'PATLADI! Yeni balon için parmaklarını KAPAT (Birleştir)!')),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: cvi ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_useCamera)
              Slider(
                value: _pinchOpen,
                min: 0.0,
                max: 1.0,
                onChanged: _onPinchChanged,
              ),
          ],
        ),
      ),
    );
  }
}

/// 4. OYUN: GÖKKUŞAĞI SANDIĞI (7 RENKLİ GÖKKUŞAĞI + HAREKETLİ BULUTLAR + AÇILAN ALTIN SANDIK)
class RainbowChestPainter extends CustomPainter {
  final double progress;
  final bool chestOpen;
  final double animPhase;
  final bool cviMode;

  RainbowChestPainter({
    required this.progress,
    required this.chestOpen,
    required this.animPhase,
    required this.cviMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    if (cviMode) {
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Colors.black);
    } else {
      final bg = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7DD3FC), Color(0xFFE0F2FE), Color(0xFFDCFCE7)],
        ).createShader(Rect.fromLTWH(0, 0, w, h));
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bg);

      // Hareketli üst bulut
      final cx = ((animPhase * (w + 120)) % (w + 120)) - 60;
      canvas.drawCircle(
        Offset(cx, h * 0.13),
        18,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(cx + 20, h * 0.11),
        22,
        Paint()..color = Colors.white,
      );
    }

    const rainbowColors = [
      Color(0xFFEF4444),
      Color(0xFFF97316),
      Color(0xFFFACC15),
      Color(0xFF22C55E),
      Color(0xFF0EA5E9),
      Color(0xFF6366F1),
      Color(0xFFA855F7),
    ];

    final sweep = (math.pi * progress).clamp(0.08, math.pi);
    final arcCenter = Offset(w * 0.5, h * 0.64);
    for (int i = 0; i < rainbowColors.length; i++) {
      final radius = (w * 0.44) - (i * 11.0);
      if (radius <= 20) continue;
      final paint = Paint()
        ..color = cviMode && !chestOpen
            ? const Color(0x88FDE047)
            : rainbowColors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: arcCenter, radius: radius),
        math.pi,
        sweep,
        false,
        paint,
      );
    }

    if (!cviMode) {
      final cp = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(w * 0.14, h * 0.64), 22, cp);
      canvas.drawCircle(Offset(w * 0.22, h * 0.62), 26, cp);
      canvas.drawCircle(Offset(w * 0.78, h * 0.62), 26, cp);
      canvas.drawCircle(Offset(w * 0.86, h * 0.64), 22, cp);
    }

    final chestCenter = Offset(w * 0.5, h * 0.69);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(chestCenter.dx, chestCenter.dy + 16),
          width: 112,
          height: 62,
        ),
        const Radius.circular(12),
      ),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(chestCenter.dx, chestCenter.dy + 16),
        width: 112,
        height: 10,
      ),
      Paint()..color = const Color(0xFFFACC15),
    );

    if (chestOpen) {
      canvas.drawCircle(
        Offset(chestCenter.dx, chestCenter.dy - 14),
        44 + math.sin(animPhase * 8 * math.pi) * 6,
        Paint()..color = const Color(0x55FDE047),
      );
      for (int i = -2; i <= 2; i++) {
        canvas.drawCircle(
          Offset(chestCenter.dx + i * 16.0, chestCenter.dy - 12),
          11,
          Paint()..color = const Color(0xFFFACC15),
        );
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(chestCenter.dx, chestCenter.dy - 36),
            width: 116,
            height: 24,
          ),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFF92400E),
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(chestCenter.dx, chestCenter.dy - 12),
            width: 116,
            height: 26,
          ),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFF92400E),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(chestCenter.dx, chestCenter.dy + 2),
            width: 22,
            height: 24,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFFFACC15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant RainbowChestPainter oldDelegate) => true;
}

class BimanualChestGameScreen extends StatefulWidget {
  final bool cviMode;
  final bool tremorFilter;

  const BimanualChestGameScreen({
    super.key,
    required this.cviMode,
    required this.tremorFilter,
  });

  @override
  State<BimanualChestGameScreen> createState() =>
      _BimanualChestGameScreenState();
}

class _BimanualChestGameScreenState extends State<BimanualChestGameScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  Timer? _timer;
  bool _timerRunning = false;
  int _elapsedSeconds = 0;
  double _leftOpen = 0.2;
  double _rightOpen = 0.2;
  double _maxBoth = 0.0;
  int _chestsOpened = 0;
  bool _ready = true;

  bool _useCamera = false;
  bool _cameraReady = false;
  CameraController? _cameraController;
  HandLandmarkerPlugin? _handPlugin;
  StreamSubscription<List<Hand>>? _handSub;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  void _ensureTimerStarted() {
    if (_timerRunning) return;
    _timerRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
  }

  Future<void> _startCamera() async {
    setState(() => _useCamera = true);
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      final plugin = HandLandmarkerPlugin.create(
        numHands: 2,
        minHandDetectionConfidence: 0.45,
        delegate: HandLandmarkerDelegate.cpu,
      );
      await ctrl.initialize();
      _handSub = plugin.landmarkStream.listen((hands) {
        if (!mounted || !_useCamera || hands.isEmpty) return;
        final double h1 = HandMath.computeOpenness(hands[0].landmarks);
        final double h2 = hands.length > 1
            ? HandMath.computeOpenness(hands[1].landmarks)
            : 0.0;
        _updateHands(h1, h2);
      });
      await ctrl.startImageStream((img) {
        if (!_useCamera) return;
        try {
          plugin.processFrame(img, ctrl.description.sensorOrientation);
        } catch (_) {}
      });
      if (!mounted) {
        await ctrl.dispose();
        plugin.dispose();
        return;
      }
      _ensureTimerStarted();
      setState(() {
        _cameraController = ctrl;
        _handPlugin = plugin;
        _cameraReady = true;
      });
    } catch (_) {
      if (mounted) setState(() => _useCamera = false);
    }
  }

  Future<void> _stopCamera() async {
    await _handSub?.cancel();
    _handSub = null;
    try {
      await _cameraController?.stopImageStream();
    } catch (_) {}
    await _cameraController?.dispose();
    _cameraController = null;
    _handPlugin?.dispose();
    _handPlugin = null;
    if (mounted) {
      setState(() {
        _useCamera = false;
        _cameraReady = false;
      });
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _timer?.cancel();
    _handSub?.cancel();
    _cameraController?.dispose();
    _handPlugin?.dispose();
    super.dispose();
  }

  void _updateHands(double left, double right) {
    _ensureTimerStarted();
    setState(() {
      _leftOpen = left;
      _rightOpen = right;
      final minHand = math.min(left, right);
      if (minHand > _maxBoth) _maxBoth = minHand;
      if (left >= 0.60 && right >= 0.60 && _ready) {
        _chestsOpened++;
        _ready = false;
      } else if (left <= 0.45 && right <= 0.45 && !_ready) {
        _ready = true;
      }
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    await _stopCamera();
    if (!mounted) return;
    final fatigue =
        await showFatigueDialog(context) ?? FatigueLevel.comfortable;
    if (!mounted) return;
    Navigator.pop(
      context,
      ExerciseSession(
        exerciseName: 'Gökkuşağı Sandığı (İki El)',
        hand: ActiveHand.right,
        isBimanual: true,
        repetitions: _chestsOpened,
        durationSeconds: _elapsedSeconds,
        avgOpennessPercent: (((_leftOpen + _rightOpen) / 2) * 100)
            .roundToDouble(),
        maxRangePercent: (_maxBoth * 100).roundToDouble(),
        fatigue: fatigue,
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cvi = widget.cviMode;
    final bool darkOrCvi = cvi || appDarkMode.value;
    final double rainbowProgress = ((_leftOpen + _rightOpen) / 2.0).clamp(
      0.0,
      1.0,
    );
    final bool bothOpen = _leftOpen >= 0.60 && _rightOpen >= 0.60;

    return Scaffold(
      backgroundColor: cvi ? Colors.black : null,
      appBar: AppBar(
        backgroundColor: cvi ? Colors.black : null,
        foregroundColor: cvi ? const Color(0xFFFDE047) : null,
        title: const Text('Gökkuşağı Sandığı (İki El)'),
        actions: [
          FilledButton.tonalIcon(
            onPressed: _finish,
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Bitir'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  avatar: Icon(
                    _timerRunning
                        ? Icons.timer_rounded
                        : Icons.pause_circle_outline,
                    size: 18,
                  ),
                  label: Text(
                    _timerRunning
                        ? formatDuration(_elapsedSeconds)
                        : '00:00 (Bekliyor)',
                  ),
                ),
                Chip(label: Text('Sandık: $_chestsOpened')),
                Chip(
                  label: Text(
                    'Sol %${(_leftOpen * 100).round()} • Sağ %${(_rightOpen * 100).round()}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: _useCamera ? _stopCamera : _startCamera,
              icon: Icon(
                _useCamera
                    ? Icons.videocam_off_rounded
                    : Icons.videocam_rounded,
              ),
              label: Text(
                _useCamera
                    ? 'Kamerayı Kapat (Simülatör)'
                    : 'Kamerayla 2 El Takibini Başlat',
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _animCtrl,
                        builder: (context, _) => CustomPaint(
                          painter: RainbowChestPainter(
                            progress: rainbowProgress,
                            chestOpen: bothOpen,
                            animPhase: _animCtrl.value,
                            cviMode: cvi,
                          ),
                        ),
                      ),
                    ),
                    if (_cameraReady && _cameraController != null)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 88,
                            height: 116,
                            child: CameraPreview(_cameraController!),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 12,
                      left: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: darkOrCvi
                              ? const Color(0xFF1E293B)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          !_timerRunning
                              ? 'Kamerayı başlat (veya iki kaydırıcıyı oynat)!'
                              : (!_ready
                                    ? 'AÇILDI! Yeni sandık için İKİ ELİNİ BİRLİKTE KAPAT (Yumruk yap)!'
                                    : ((_leftOpen >= 0.60 || _rightOpen >= 0.60)
                                          ? 'Çok iyi! Şimdi DİĞER ELİNİ DE AÇ — ikisi birlikte olsun!'
                                          : 'Şimdi İKİ ELİNİ BİRLİKTE AÇ — gökkuşağı ve sandık açılsın!')),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: cvi ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_useCamera) ...[
              Row(
                children: [
                  const Text('Sol El'),
                  Expanded(
                    child: Slider(
                      value: _leftOpen,
                      onChanged: (v) => _updateHands(v, _rightOpen),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Sağ El'),
                  Expanded(
                    child: Slider(
                      value: _rightOpen,
                      onChanged: (v) => _updateHands(_leftOpen, v),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// ORTAK YARDIMCI BİLEŞENLER VE EKRANLAR
class _PlayfulGameBanner extends StatelessWidget {
  final bool cviMode;
  final String title;
  final String subtitle;
  final String exerciseTag;
  final List<Color> gradientColors;
  final Color shadowColor;
  final IconData mainIcon;
  final VoidCallback onPlay;

  const _PlayfulGameBanner({
    required this.cviMode,
    required this.title,
    required this.subtitle,
    required this.exerciseTag,
    required this.gradientColors,
    required this.shadowColor,
    required this.mainIcon,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPlay,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cviMode ? const Color(0xFF111827) : null,
          gradient: cviMode
              ? null
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
          borderRadius: BorderRadius.circular(26),
          border: cviMode
              ? Border.all(color: const Color(0xFFFDE047), width: 2.5)
              : null,
          boxShadow: cviMode
              ? null
              : [BoxShadow(color: shadowColor, offset: const Offset(0, 5))],
        ),
        child: Row(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: cviMode ? const Color(0xFFFDE047) : Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                mainIcon,
                size: 36,
                color: cviMode ? Colors.black : gradientColors.first,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exerciseTag,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: cviMode
                          ? const Color(0xFFFDE047)
                          : const Color(0xFFE0F2FE),
                    ),
                  ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFFF8FAFC),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFDE047),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'OYNA',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 12.5,
                  color: Color(0xFF713F12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactToggle extends StatelessWidget {
  final String leftText;
  final String rightText;
  final bool isLeft;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  const _CompactToggle({
    required this.leftText,
    required this.rightText,
    required this.isLeft,
    required this.onLeft,
    required this.onRight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: isLeft ? const Color(0xFF0EA5E9) : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  leftText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: isLeft ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onRight,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 7),
                decoration: BoxDecoration(
                  color: !isLeft ? const Color(0xFF0EA5E9) : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  rightText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: !isLeft ? Colors.white : const Color(0xFF475569),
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

class WarmupScreen extends StatefulWidget {
  final bool cviMode;
  const WarmupScreen({super.key, required this.cviMode});

  @override
  State<WarmupScreen> createState() => _WarmupScreenState();
}

class _WarmupScreenState extends State<WarmupScreen> {
  Timer? _timer;
  int _remaining = 30;
  bool _running = false;

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_remaining <= 1) {
          _timer?.cancel();
          setState(() {
            _remaining = 0;
            _running = false;
          });
        } else {
          setState(() => _remaining--);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cvi = widget.cviMode;
    final bool darkOrCvi = cvi || appDarkMode.value;
    final String stepText = _remaining > 20
        ? '1. Ön kolunu rahatça masaya yasla ve derin bir nefes al.'
        : (_remaining > 10
              ? '2. Diğer elinle parmaklarını ve avucunu nazikçe sıvazla.'
              : '3. Bileğini yavaşça gevşet — artık oyuna hazırsın!');

    return Scaffold(
      backgroundColor: cvi ? Colors.black : const Color(0xFFE6F4F1),
      appBar: AppBar(
        title: const Text('30 sn El Isıtma & Nefes'),
        backgroundColor: cvi ? Colors.black : const Color(0xFFE6F4F1),
        foregroundColor: cvi ? const Color(0xFFFDE047) : Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: darkOrCvi ? const Color(0xFF1E293B) : Colors.white,
                border: Border.all(
                  color: cvi
                      ? const Color(0xFFFDE047)
                      : const Color(0xFF0D9488),
                  width: 6,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '$_remaining sn',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: cvi
                      ? const Color(0xFFFDE047)
                      : const Color(0xFF0F766E),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              stepText,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: darkOrCvi ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _remaining == 0
                    ? () => Navigator.pop(context)
                    : _toggle,
                icon: Icon(
                  _remaining == 0
                      ? Icons.check_rounded
                      : (_running ? Icons.pause : Icons.play_arrow_rounded),
                ),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    _remaining == 0
                        ? 'Isınma Bitti, Oyuna Dön!'
                        : (_running ? 'Duraklat' : 'Isınmayı Başlat'),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CalibrationScreen extends StatefulWidget {
  final CalibrationProfile initial;
  final List<CalibrationRecord> history;
  const CalibrationScreen({
    super.key,
    required this.initial,
    required this.history,
  });

  @override
  State<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends State<CalibrationScreen> {
  late double _minVal = widget.initial.minOpenness.clamp(0.0, 0.50);
  late double _maxVal = widget.initial.maxOpenness.clamp(0.35, 1.0);

  bool _useCamera = false;
  bool _cameraReady = false;
  bool _handSeen = false;
  double _liveOpenness = 0.0;
  double _liveFlexionDeg = 0.0;
  String? _cameraError;
  CameraController? _cameraController;
  HandLandmarkerPlugin? _handPlugin;
  StreamSubscription<List<Hand>>? _handSub;

  Future<void> _startCamera() async {
    setState(() {
      _useCamera = true;
      _cameraError = null;
    });
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final ctrl = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      final plugin = HandLandmarkerPlugin.create(
        numHands: 1,
        minHandDetectionConfidence: 0.4,
        delegate: HandLandmarkerDelegate.cpu,
      );
      await ctrl.initialize();
      _handSub = plugin.landmarkStream.listen((hands) {
        if (!mounted || !_useCamera) return;
        if (hands.isEmpty) {
          if (_handSeen) setState(() => _handSeen = false);
          return;
        }
        final lm = hands.first.landmarks;
        final openness = HandMath.computeOpenness(lm);
        final flexDeg = HandMath.computeAverageFlexionDeg(lm);
        setState(() {
          _handSeen = true;
          _liveOpenness = openness;
          _liveFlexionDeg = flexDeg;
        });
      });
      await ctrl.startImageStream((img) {
        if (!_useCamera) return;
        try {
          plugin.processFrame(img, ctrl.description.sensorOrientation);
        } catch (_) {}
      });
      if (!mounted) {
        await ctrl.dispose();
        plugin.dispose();
        return;
      }
      setState(() {
        _cameraController = ctrl;
        _handPlugin = plugin;
        _cameraReady = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _useCamera = false;
        _cameraReady = false;
        _cameraError =
            'Kamera açılamadı; alttaki çubuklardan elle ayarlayabilirsin.';
      });
    }
  }

  Future<void> _stopCamera() async {
    await _handSub?.cancel();
    _handSub = null;
    try {
      await _cameraController?.stopImageStream();
    } catch (_) {}
    await _cameraController?.dispose();
    _cameraController = null;
    _handPlugin?.dispose();
    _handPlugin = null;
    if (mounted) {
      setState(() {
        _useCamera = false;
        _cameraReady = false;
        _handSeen = false;
      });
    }
  }

  @override
  void dispose() {
    _handSub?.cancel();
    _cameraController?.dispose();
    _handPlugin?.dispose();
    super.dispose();
  }

  void _captureClosedHand() {
    setState(() {
      _minVal = _liveOpenness.clamp(0.0, 0.50);
      if (_maxVal < _minVal + 0.15) {
        _maxVal = (_minVal + 0.15).clamp(0.35, 1.0);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Yumruk sınırı kameradan kaydedildi: %${(_minVal * 100).round()}',
        ),
      ),
    );
  }

  void _captureOpenHand() {
    setState(() {
      _maxVal = _liveOpenness.clamp(_minVal + 0.15, 1.0);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Maksimum el açıklığı kameradan kaydedildi: %${(_maxVal * 100).round()}',
        ),
      ),
    );
  }

  Future<void> _saveAndClose() async {
    await _stopCamera();
    if (!mounted) return;
    Navigator.pop(
      context,
      CalibrationProfile(minOpenness: _minVal, maxOpenness: _maxVal),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Kamerayla El Kalibrasyonu')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Her çocuğun kas açıklığı farklıdır. Kamerayı açıp önce yumruk, sonra açabildiğin en geniş el halini kaydet; oyunlar otomatik olarak sana uyarlanır.',
              style: TextStyle(
                fontSize: 13.5,
                color: isDark ? Colors.white : const Color(0xFF0C4A6E),
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _useCamera ? _stopCamera : _startCamera,
            icon: Icon(
              _useCamera ? Icons.videocam_off_rounded : Icons.videocam_rounded,
            ),
            label: Text(
              _useCamera ? 'Kamerayı Kapat' : 'Kamerayla Kas Açıklığını Ölç',
            ),
          ),
          if (_cameraError != null) ...[
            const SizedBox(height: 6),
            Text(
              _cameraError!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
          if (_cameraReady && _cameraController != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: 112,
                    height: 148,
                    child: CameraPreview(_cameraController!),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _handSeen
                            ? 'Canlı El Açıklığı: %${(_liveOpenness * 100).round()} • ${_liveFlexionDeg.round()}°'
                            : 'Elini kameraya göster...',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _handSeen ? _liveOpenness : 0,
                          minHeight: 12,
                          color: const Color(0xFF0D9488),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          onPressed: _handSeen ? _captureClosedHand : null,
                          child: const Text('1. Yumruk Olarak Kaydet'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          onPressed: _handSeen ? _captureOpenHand : null,
                          child: const Text('2. En Açık El Kaydet'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 22),
          Text(
            'Yumruk (Kapalı) Sınırı: %${(_minVal * 100).round()}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: _minVal,
            min: 0.0,
            max: 0.50,
            onChanged: (v) {
              setState(() {
                _minVal = v;
                if (_maxVal < _minVal + 0.15) {
                  _maxVal = (_minVal + 0.15).clamp(0.35, 1.0);
                }
              });
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Maksimum Açıklık Sınırı: %${(_maxVal * 100).round()}',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: _maxVal,
            min: 0.35,
            max: 1.0,
            onChanged: (v) {
              setState(() {
                _maxVal = v < _minVal + 0.15
                    ? (_minVal + 0.15).clamp(0.35, 1.0)
                    : v;
              });
            },
          ),
          const SizedBox(height: 12),
          _CalibrationRangeChartCard(
            calibration: CalibrationProfile(
              minOpenness: _minVal,
              maxOpenness: _maxVal,
            ),
            history: widget.history,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saveAndClose,
              icon: const Icon(Icons.check_rounded),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text(
                  'Kalibrasyonu Kaydet',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<FatigueLevel?> showFatigueDialog(BuildContext context) {
  return showDialog<FatigueLevel>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Elin Nasıl Hissediyor?',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: const Text(
        'Klinik takip için seans sonu yorgunluk veya ağrı durumunu seç:',
      ),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => Navigator.pop(ctx, FatigueLevel.comfortable),
              icon: const Icon(
                Icons.sentiment_very_satisfied,
                color: Color(0xFF0D9488),
              ),
              label: const Text('Çok Rahatım (Ağrı Yok)'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.pop(ctx, FatigueLevel.mildFatigue),
              icon: const Icon(
                Icons.sentiment_neutral,
                color: Color(0xFFD97706),
              ),
              label: const Text('Hafif Yoruldum (Mola İyi Olur)'),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.pop(ctx, FatigueLevel.painOrTired),
              icon: const Icon(
                Icons.sentiment_dissatisfied,
                color: Color(0xFFDC2626),
              ),
              label: const Text('Ağrı / Çok Yorgunum (Dinlenmeliyim)'),
            ),
          ],
        ),
      ],
    ),
  );
}

enum _HandFilter { all, right, left, bimanual }

class ProgressPage extends StatefulWidget {
  final List<ExerciseSession> sessions;
  final int dailyTargetMinutes;
  final UserAgeGroup ageGroup;
  final int currentLevel;
  final CalibrationProfile calibration;
  final List<CalibrationRecord> calibrationHistory;

  const ProgressPage({
    super.key,
    required this.sessions,
    required this.dailyTargetMinutes,
    required this.ageGroup,
    required this.currentLevel,
    required this.calibration,
    required this.calibrationHistory,
  });

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  _HandFilter _selectedFilter = _HandFilter.all;

  String _filterLabel(_HandFilter f) {
    switch (f) {
      case _HandFilter.all:
        return 'Tümü';
      case _HandFilter.right:
        return 'Sağ El';
      case _HandFilter.left:
        return 'Sol El';
      case _HandFilter.bimanual:
        return 'İki El';
    }
  }

  List<ExerciseSession> get _filteredSessions {
    switch (_selectedFilter) {
      case _HandFilter.all:
        return widget.sessions;
      case _HandFilter.right:
        return widget.sessions
            .where((s) => !s.isBimanual && s.hand == ActiveHand.right)
            .toList();
      case _HandFilter.left:
        return widget.sessions
            .where((s) => !s.isBimanual && s.hand == ActiveHand.left)
            .toList();
      case _HandFilter.bimanual:
        return widget.sessions.where((s) => s.isBimanual).toList();
    }
  }

  void _showTherapistReport(
    BuildContext context,
    List<ExerciseSession> activeSessions,
  ) {
    final totalSec = activeSessions.fold(0, (s, e) => s + e.durationSeconds);
    final totalReps = activeSessions.fold(0, (s, e) => s + e.repetitions);
    final avgRom = activeSessions.isEmpty
        ? 0
        : (activeSessions.fold(0.0, (s, e) => s + e.maxRangePercent) /
                  activeSessions.length)
              .round();
    final painCount = activeSessions
        .where((e) => e.fatigue == FatigueLevel.painOrTired)
        .length;

    final rightSessions = widget.sessions
        .where((s) => !s.isBimanual && s.hand == ActiveHand.right)
        .toList();
    final leftSessions = widget.sessions
        .where((s) => !s.isBimanual && s.hand == ActiveHand.left)
        .toList();
    final bimanualSessions = widget.sessions
        .where((s) => s.isBimanual)
        .toList();

    int avgOf(List<ExerciseSession> list) => list.isEmpty
        ? 0
        : (list.fold(0.0, (s, e) => s + e.maxRangePercent) / list.length)
              .round();

    final reportText =
        '''FizyoOyun Haftalık Fizyoterapist Özeti
Tarih: ${formatTurkishTodayDate(DateTime.now())}
Profil: Çocuk (Seviye ${widget.currentLevel}) • Filtre: ${_filterLabel(_selectedFilter)}
Toplam Seans: ${activeSessions.length}
Toplam Egzersiz Süresi: ${formatDuration(totalSec)}
Toplam Tekrar: $totalReps
Ortalama Maks. El Açıklığı (ROM): %$avgRom
Sağ El: ${rightSessions.length} seans (Ort. %${avgOf(rightSessions)})
Sol El: ${leftSessions.length} seans (Ort. %${avgOf(leftSessions)})
İki El: ${bimanualSessions.length} seans (Ort. %${avgOf(bimanualSessions)})
Ağrı / Aşırı Yorgunluk Bildirimi: $painCount seans''';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Fizyoterapist Raporu',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(reportText, style: const TextStyle(height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kapat'),
          ),
          FilledButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: reportText));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Klinik özet panoya kopyalandı!')),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Kopyala'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final DateTime monday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final List<DateTime> weekDays = List.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    );
    final int todayIndex = now.weekday - 1;

    final List<ExerciseSession> activeSessions = _filteredSessions;
    final List<int> dailySeconds = [];
    final List<double> dailyOpenness = [];

    for (final day in weekDays) {
      final daySessions = activeSessions.where(
        (s) =>
            s.date.year == day.year &&
            s.date.month == day.month &&
            s.date.day == day.day,
      );

      dailySeconds.add(
        daySessions.fold(0, (sum, s) => sum + s.durationSeconds),
      );

      if (daySessions.isEmpty) {
        dailyOpenness.add(0);
      } else {
        final double avgMax =
            daySessions.fold(0.0, (sum, s) => sum + s.maxRangePercent) /
            daySessions.length;
        dailyOpenness.add(avgMax);
      }
    }

    final int maxSec = dailySeconds.fold(60, math.max);
    final String filterTag = _selectedFilter == _HandFilter.all
        ? 'Tüm Eller'
        : _filterLabel(_selectedFilter);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Haftalık Gelişim',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2FE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 18,
                  color: Color(0xFF0369A1),
                ),
                const SizedBox(width: 8),
                Text(
                  'Bugün: ${formatTurkishTodayDate(now)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0C4A6E),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _HandFilter.values.map((filter) {
                final bool selected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(
                      _filterLabel(filter),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? Colors.white
                            : (isDark
                                  ? const Color(0xFFE2E8F0)
                                  : const Color(0xFF1E293B)),
                      ),
                    ),
                    selected: selected,
                    selectedColor: const Color(0xFF0D9488),
                    backgroundColor: isDark
                        ? const Color(0xFF1E293B)
                        : Colors.white,
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF0D9488)
                          : (isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFCBD5E1)),
                    ),
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => _showTherapistReport(context, activeSessions),
            icon: const Icon(Icons.medical_information_outlined),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Fizyoterapist İçin Haftalık Özeti Görüntüle / Kopyala',
              ),
            ),
          ),
          const SizedBox(height: 16),
          _WeeklyDurationChartCard(
            title: 'Bu Haftanın Egzersiz Süresi ($filterTag)',
            subtitle:
                'Pazartesi–Pazar • Günlük hedef: ${widget.dailyTargetMinutes} dk',
            labels: kTurkishDaysShort,
            todayIndex: todayIndex,
            secondsList: dailySeconds,
            maxSeconds: maxSec,
            barColor: const Color(0xFF0D9488),
          ),
          const SizedBox(height: 16),
          _WeeklyPercentChartCard(
            title: 'Bu Haftanın El Açıklığı İlerlemesi ($filterTag)',
            subtitle: 'Günlük maksimum hareket açıklığı ortalaması (%)',
            labels: kTurkishDaysShort,
            todayIndex: todayIndex,
            values: dailyOpenness,
            barColor: const Color(0xFFF97316),
          ),
          const SizedBox(height: 16),
          _CalibrationRangeChartCard(
            calibration: widget.calibration,
            history: widget.calibrationHistory,
          ),
          const SizedBox(height: 24),
          Text(
            'Tamamlanan Seanslar ($filterTag)',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (activeSessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                _selectedFilter == _HandFilter.all
                    ? 'Henüz tamamlanmış seans yok. Oyun Adası’ndan ilk macerana başla!'
                    : '$filterTag için henüz tamamlanmış seans yok.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
            ),
          ...activeSessions.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                tileColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE6F4F1),
                  child: Icon(Icons.check_circle, color: Color(0xFF0D9488)),
                ),
                title: Text(
                  s.isBimanual
                      ? s.exerciseName
                      : '${s.exerciseName} • ${s.hand == ActiveHand.right ? 'Sağ El' : 'Sol El'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${formatTurkishTodayDate(s.date)} • Süre: ${formatDuration(s.durationSeconds)} • Tekrar: ${s.repetitions} • Açıklık: %${s.maxRangePercent.round()} • ${fatigueLabel(s.fatigue)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyDurationChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> labels;
  final int todayIndex;
  final List<int> secondsList;
  final int maxSeconds;
  final Color barColor;

  const _WeeklyDurationChartCard({
    required this.title,
    required this.subtitle,
    required this.labels,
    required this.todayIndex,
    required this.secondsList,
    required this.maxSeconds,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(labels.length, (i) {
                final sec = secondsList[i];
                final isToday = i == todayIndex;
                final double ratio = maxSeconds > 0
                    ? (sec / maxSeconds).clamp(0.0, 1.0)
                    : 0;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        formatShortBarDuration(sec),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 22,
                        height: sec > 0 ? math.max(16, ratio * 92) : 6,
                        decoration: BoxDecoration(
                          color: sec > 0 ? barColor : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFF0D9488)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isToday
                                ? FontWeight.w900
                                : FontWeight.w600,
                            color: isToday
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyPercentChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> labels;
  final int todayIndex;
  final List<double> values;
  final Color barColor;

  const _WeeklyPercentChartCard({
    required this.title,
    required this.subtitle,
    required this.labels,
    required this.todayIndex,
    required this.values,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(labels.length, (i) {
                final val = values[i];
                final isToday = i == todayIndex;
                final double ratio = (val / 100.0).clamp(0.0, 1.0);
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        val > 0 ? '%${val.round()}' : '-',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 22,
                        height: val > 0 ? math.max(16, ratio * 92) : 6,
                        decoration: BoxDecoration(
                          color: val > 0 ? barColor : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isToday
                              ? const Color(0xFFF97316)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isToday
                                ? FontWeight.w900
                                : FontWeight.w600,
                            color: isToday
                                ? Colors.white
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalibrationRangeChartCard extends StatelessWidget {
  final CalibrationProfile calibration;
  final List<CalibrationRecord> history;

  const _CalibrationRangeChartCard({
    required this.calibration,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final int minPct = (calibration.minOpenness * 100).round();
    final int maxPct = (calibration.maxOpenness * 100).round();
    final int romPct = (maxPct - minPct).clamp(0, 100);
    final labelColor = isDark
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF334155);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Kas Açıklığı Kalibrasyon Grafiği',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            'Aktif hareket açıklığı (ROM): %$romPct • Yumruk %$minPct → Açık %$maxPct',
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),
          // 1. Yumruk (Kapalı) Çubuğu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Yumruk (Kapalı Sınır)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
              Text(
                '%$minPct',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF97316),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: calibration.minOpenness.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              color: const Color(0xFFF97316),
            ),
          ),
          const SizedBox(height: 14),
          // 2. Maksimum El Açıklığı Çubuğu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'En Açık El Sınırı',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
              Text(
                '%$maxPct',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0D9488),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: calibration.maxOpenness.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              color: const Color(0xFF0D9488),
            ),
          ),
          const SizedBox(height: 14),
          // 3. Aktif Hareket Aralığı (ROM) Çubuğu
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aktif Hareket Aralığı (İlerleme)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: labelColor,
                ),
              ),
              Text(
                '%$romPct',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0EA5E9),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (romPct / 100.0).clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              color: const Color(0xFF0EA5E9),
            ),
          ),
          if (history.isNotEmpty) ...[
            const SizedBox(height: 18),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Geçmiş Ölçümler ve İlerleme',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                ),
                Builder(
                  builder: (_) {
                    final delta =
                        history.last.romPercent - history.first.romPercent;
                    final sign = delta >= 0 ? '+' : '';
                    final badgeColor = delta >= 0
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF97316);
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        history.length == 1
                            ? 'İlk Ölçüm'
                            : 'İlerleme: $sign%$delta',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 118,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: () {
                  final recent = history.length > 6
                      ? history.sublist(history.length - 6)
                      : history;
                  return List.generate(recent.length, (i) {
                    final r = recent[i];
                    final ratio = (r.romPercent / 100.0).clamp(0.0, 1.0);
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '%${r.romPercent}',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: labelColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            width: 24,
                            height: math.max(14, ratio * 64),
                            decoration: BoxDecoration(
                              color: i == recent.length - 1
                                  ? const Color(0xFF0D9488)
                                  : const Color(0xFF38BDF8),
                              borderRadius: BorderRadius.circular(7),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ö.${history.length - recent.length + i + 1}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    );
                  });
                }(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DailyGuidePage extends StatelessWidget {
  const DailyGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Egzersiz Süre Rehberi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Kısa, sık ve oyunlaştırılmış ev egzersizleri beyindeki motor öğrenmeyi destekler; yorgunluğu önlemek için set aralarında mola verilmelidir.',
            style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 18),
          _GuideCard(
            icon: Icons.child_care,
            color: const Color(0xFF0D9488),
            bgColor: const Color(0xFFE6F4F1),
            title: 'Çocuklar (Serebral Palsi / İnce Motor)',
            bullets: const [
              'Günlük hedef: Haftada 6–7 gün, toplam 30 dakika.',
              'Seans bölme: Dikkat süresini korumak için 2 × 15 dk veya 3 × 10 dk kısa oyun seanslarına bölün.',
              'Kalibrasyon ve mola: Her 5 tekrardan sonra kısa dinlenme verin; tam açıklığa ulaşamasa da çabasını ödüllendirin.',
            ],
          ),
          const SizedBox(height: 16),
          _GuideCard(
            icon: Icons.family_restroom_rounded,
            color: const Color(0xFFD97706),
            bgColor: const Color(0xFFFEF3C7),
            title: 'Ebeveyn & Ev Egzersizi İpuçları',
            bullets: const [
              'Hareket kalitesi: Hız yerine çocuğun elini ve bileğini ağrısız en geniş açıda kontrollü hareket ettirmesine odaklanın.',
              'İki el ve tek el dengesi: Fizyoterapistin önerisine göre Sağ El, Sol El ve İki El (Gökkuşağı Sandığı) oyunlarını dönüşümlü oynatın.',
              'Yorgunluk takibi: Seans sonu sorusunda ağrı veya aşırı yorgunluk seçildiyse mola verip fizyoterapistinize bilgi verin.',
            ],
          ),
          const SizedBox(height: 16),
          Builder(
            builder: (context) {
              final isDark = Theme.of(context).brightness == Brightness.dark;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: isDark
                          ? const Color(0xFFCBD5E1)
                          : const Color(0xFF334155),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Klinik Bilgilendirme: Bu rehber genel ev egzersizi bilgilendirmesi sunar. Kişiye özel günlük süre, tekrar sayısı ve egzersiz seçimi mutlaka bir fizyoterapist veya uzman hekim tarafından belirlenmelidir.',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF334155),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String title;
  final List<String> bullets;

  const _GuideCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.title,
    required this.bullets,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...bullets.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(fontWeight: FontWeight.bold, color: color),
                  ),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
