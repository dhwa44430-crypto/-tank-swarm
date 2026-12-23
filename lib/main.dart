import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF101318),
        body: GameWidget(game: TankSwarmGame()),
      ),
    ),
  );
}

class Orb {
  Vector2 pos;
  double value;
  Color color;
  Orb(this.pos, this.value, this.color);
}

class Bullet {
  Vector2 pos;
  Vector2 vel;
  bool fromPlayer;
  double damage;
  double life = 3.0;
  final bool isShell;
  final bool isAltShell;
  final bool isThirdShell;
  final bool isFourthShell;
  final bool isFifthShell;
  final bool isSixthShell;
  final bool isSeventhShell;
  final bool isEighthShell;
  final bool isNinthShell;
  final bool isTenthShell;
  final bool isEleventhShell;
  final bool isTwelfthShell;
  final bool isThirteenthShell;
  final bool isFourteenthShell;
  final bool isFifteenthBullet;
  int twelfthFrameIndex = 0;
  double twelfthFrameTimer = 0;
  double flightTime = 0;
  double arcDuration = 1.0;
  double trailTimer = 0;
  Bullet(this.pos, this.vel, this.fromPlayer, this.damage,
      {this.isShell = false, this.isAltShell = false, this.isThirdShell = false, this.isFourthShell = false, this.isFifthShell = false, this.isSixthShell = false, this.isSeventhShell = false, this.isEighthShell = false, this.isNinthShell = false, this.isTenthShell = false, this.isEleventhShell = false, this.isTwelfthShell = false, this.isThirteenthShell = false, this.isFourteenthShell = false, this.isFifteenthBullet = false, this.arcDuration = 1.0});
}

class EffectParticle {
  Vector2 pos;
  Vector2 vel;
  Color color;
  double life;
  final double maxLife;
  double radius;
  final bool isSmoke;
  final bool isGroundMark;
  EffectParticle(this.pos, this.vel, this.color, this.life, this.radius,
      {this.isSmoke = false, this.isGroundMark = false})
      : maxLife = life;
}

class Tank {
  String name;
  Vector2 pos;
  double radius;
  double mass; // يمثل النمو/الطاقة
  double bodyAngle = 0;
  double turretAngle = 0;
  // سرعة متراكمة حتى تتحرك الدبابة بثقل ولا تتوقف أو تنعطف فوراً.
  Vector2 velocity = Vector2.zero();
  double hp;
  double maxHp;
  double fireCooldown = 0;
  double fireShake = 0;
  bool turretInCombat = false;
  bool isPlayer;
  bool usesPlayerSkin;
  bool usesSecondSkin;
  bool usesThirdSkin;
  bool usesFourthSkin;
  bool usesFifthSkin;
  bool usesSixthSkin;
  bool usesSeventhSkin;
  bool usesEighthSkin;
  bool usesNinthSkin;
  bool usesTenthSkin;
  bool usesEleventhSkin;
  bool usesTwelfthSkin;
  bool usesThirteenthSkin;
  bool usesFourteenthSkin;
  bool usesFifteenthSkin;
  int twelfthFrameIndex = 0;
  double twelfthFrameTimer = 0;
  int eleventhFrameIndex = 0;
  double eleventhFrameTimer = 0;
  int eleventhBurstRemaining = 0;
  double eleventhBurstDelay = 0;
  double eleventhBurstRestTimer = 0;
  int eighthFrameIndex = 0;
  double eighthFrameTimer = 0;
  int ninthFrameIndex = 0;
  double ninthFrameTimer = 0;
  double ninthFireTimer = 0;
  double sixthBlinkTimer = 3.0;
  double sixthBlinkClosedTimer = 0;
  bool sixthEyesClosed = false;
  double seventhBlinkTimer = 2.0;
  double seventhBlinkClosedTimer = 0;
  bool seventhEyesClosed = false;
  Color color;
  Vector2 aiTarget = Vector2.zero();
  double aiTimer = 0;

  Tank({
    required this.name,
    required this.pos,
    required this.isPlayer,
    this.usesPlayerSkin = false,
    this.usesSecondSkin = false,
    this.usesThirdSkin = false,
    this.usesFourthSkin = false,
    this.usesFifthSkin = false,
    this.usesSixthSkin = false,
    this.usesSeventhSkin = false,
    this.usesEighthSkin = false,
    this.usesNinthSkin = false,
    this.usesTenthSkin = false,
    this.usesEleventhSkin = false,
    this.usesTwelfthSkin = false,
    this.usesThirteenthSkin = false,
    this.usesFourteenthSkin = false,
    this.usesFifteenthSkin = false,
    required this.color,
    this.mass = 20,
  })  : radius = 16 + sqrt(mass) * 1.4,
        maxHp = 100 + mass * 2,
        hp = 100 + mass * 2;

  void addMass(double amount) {
    mass += amount;
    final prevMax = maxHp;
    radius = (16 + sqrt(mass) * 1.4).clamp(16, 62);
    maxHp = 100 + mass * 2;
    hp = min(maxHp, hp + (maxHp - prevMax) * 0.6 + amount * 0.8);
  }
}

class TankSwarmGame extends FlameGame with PanDetector, TapDetector {
  static const double worldSize = 2400;
  final Random rng = Random();

  late Tank player;
  late ui.Image playerBodySprite;
  late ui.Image playerTurretSprite;
  late ui.Image shellSprite;
  late ui.Image secondBotBodySprite;
  late ui.Image secondBotTurretSprite;
  late ui.Image secondBotShellSprite;
  late ui.Image thirdBotBodySprite;
  late ui.Image thirdBotTurretSprite;
  late ui.Image thirdBotShellSprite;
  late ui.Image fourthBotBodySprite;
  late ui.Image fourthBotTurretSprite;
  late ui.Image fourthBotShellSprite;
  late ui.Image fifthBotBodySprite;
  late ui.Image fifthBotTurretSprite;
  late ui.Image fifthBotShellSprite;
  late ui.Image sixthBotBodySprite;
  late ui.Image sixthBotTurretSprite;
  late ui.Image sixthBotBodyClosedSprite;
  late ui.Image sixthBotTurretClosedSprite;
  late ui.Image sixthBotShellSprite;
  late ui.Image seventhBotBodySprite;
  late ui.Image seventhBotTurretSprite;
  late ui.Image seventhBotBodyClosedSprite;
  late ui.Image seventhBotTurretClosedSprite;
  late ui.Image seventhBotShellSprite;
  late ui.Image eighthBotShellSprite;
  late ui.Image ninthBotShellSprite;
  late ui.Image tenthBotBodySprite;
  late ui.Image tenthBotTurretSprite;
  late ui.Image tenthBotShellSprite;
  late ui.Image eleventhBotShellSprite;
  late ui.Image thirteenthBotBodySprite;
  late ui.Image thirteenthBotTurretSprite;
  late ui.Image thirteenthBotShellSprite;
  late ui.Image fourteenthBotBodySprite;
  late ui.Image fourteenthBotTurretSprite;
  late ui.Image fourteenthBotShellSprite;
  late ui.Image fifteenthBotBodySprite;
  late ui.Image fifteenthBotTurretSprite;
  late ui.Image fifteenthBotBulletSprite;
  final List<ui.Image> twelfthBotFrames = [];
  final List<Duration> twelfthBotFrameDurations = [];
  final List<ui.Image> twelfthProjectileFrames = [];
  final List<Duration> twelfthProjectileFrameDurations = [];
  final List<ui.Image> eleventhBotFrames = [];
  final List<Duration> eleventhBotFrameDurations = [];
  final List<ui.Image> eighthBotWalkFrames = [];
  final List<Duration> eighthBotFrameDurations = [];
  final List<ui.Image> ninthBotFrames = [];
  final List<Duration> ninthBotFrameDurations = [];
  static const double playerSightRange = 420;
  final List<Tank> bots = [];
  final List<Orb> orbs = [];
  final List<Bullet> bullets = [];
  final List<EffectParticle> effects = [];

  Vector2? dragStart;
  Vector2 moveDir = Vector2.zero();
  int kills = 0;
  bool gameOver = false;

  @override
  Future<void> onLoad() async {
    playerBodySprite = await images.load('1797608707479.png');
    playerTurretSprite = await images.load('1797608712142.png');
    shellSprite = await images.load('file_000000007d1881f4b02ac5a33a69a468 (1).png');
    secondBotBodySprite = await images.load('1797676984727.png');
    secondBotTurretSprite = await images.load('1797676888994.png');
    secondBotShellSprite = await images.load('1797677040587.png');
    thirdBotBodySprite = await images.load('1797696242804.png');
    thirdBotTurretSprite = await images.load('1797696444412.png');
    thirdBotShellSprite = await images.load('1797696465419.png');
    fourthBotBodySprite = await images.load('1797700540785.png');
    fourthBotTurretSprite = await images.load('1797700545029.png');
    fourthBotShellSprite = await images.load('1797700549337.png');
    fifthBotBodySprite = await images.load('1797703774707.png');
    fifthBotTurretSprite = await images.load('1797703781258.png');
    fifthBotShellSprite = await images.load('1797703785537.png');
    sixthBotBodySprite = await images.load('1797786325786.png');
    sixthBotTurretSprite = await images.load('1797786331710.png');
    sixthBotBodyClosedSprite = await images.load('1797789424345.png');
    sixthBotTurretClosedSprite = await images.load('1797789426292.png');
    sixthBotShellSprite = await images.load('1797786336825.png');
    seventhBotBodySprite = await images.load('1797790824211.png');
    seventhBotBodyClosedSprite = await images.load('1797790812399.png');
    seventhBotShellSprite = await images.load('1797788926037.png');
    seventhBotTurretSprite = await images.load('1797788921685.png');
    seventhBotTurretClosedSprite = await images.load('1797790722586.png');
    eighthBotShellSprite = await images.load('file_0000000069b08210bc9cac290979323e.png');
    ninthBotShellSprite = await images.load('1797864890867.png');
    tenthBotBodySprite = await images.load('1797932267930.png');
    tenthBotTurretSprite = await images.load('1797932272468.png');
    tenthBotShellSprite = await images.load('1797932276581.png');
    eleventhBotShellSprite = await images.load('1797956255542.png');
    thirteenthBotBodySprite = await images.load('1798020636223.png');
    thirteenthBotTurretSprite = await images.load('1798020697332.png');
    thirteenthBotShellSprite = await images.load('1798020731521.png');
    fourteenthBotBodySprite = await images.load('1798040179186.png');
    fourteenthBotTurretSprite = await images.load('1798040054665.png');
    fourteenthBotShellSprite = await images.load('1798040086540.png');
    fifteenthBotBodySprite = await images.load('1798043644189.png');
    fifteenthBotTurretSprite = await images.load('1798043751111.png');
    fifteenthBotBulletSprite = await images.load('1798048584674.png');
    final twelfthBodyData = await rootBundle.load('assets/images/ezgif.com-remove-background (5).gif');
    final twelfthBodyCodec = await ui.instantiateImageCodec(
      twelfthBodyData.buffer.asUint8List(twelfthBodyData.offsetInBytes, twelfthBodyData.lengthInBytes),
      targetWidth: 320,
      targetHeight: 427,
    );
    for (var frame = 0; frame < twelfthBodyCodec.frameCount; frame++) {
      final frameInfo = await twelfthBodyCodec.getNextFrame();
      twelfthBotFrames.add(frameInfo.image);
      twelfthBotFrameDurations.add(frameInfo.duration);
    }
    twelfthBodyCodec.dispose();
    final twelfthProjectileData = await rootBundle.load('assets/images/ezgif.com-remove-background (6).gif');
    final twelfthProjectileCodec = await ui.instantiateImageCodec(
      twelfthProjectileData.buffer.asUint8List(twelfthProjectileData.offsetInBytes, twelfthProjectileData.lengthInBytes),
      targetWidth: 128,
      targetHeight: 128,
    );
    for (var frame = 0; frame < twelfthProjectileCodec.frameCount; frame++) {
      final frameInfo = await twelfthProjectileCodec.getNextFrame();
      twelfthProjectileFrames.add(frameInfo.image);
      twelfthProjectileFrameDurations.add(frameInfo.duration);
    }
    twelfthProjectileCodec.dispose();
    final eleventhData = await rootBundle.load('assets/images/ezgif.com-remove-background (4).gif');
    final eleventhCodec = await ui.instantiateImageCodec(
      eleventhData.buffer.asUint8List(eleventhData.offsetInBytes, eleventhData.lengthInBytes),
    );
    for (var frame = 0; frame < eleventhCodec.frameCount; frame++) {
      final frameInfo = await eleventhCodec.getNextFrame();
      eleventhBotFrames.add(frameInfo.image);
      eleventhBotFrameDurations.add(frameInfo.duration);
    }
    eleventhCodec.dispose();
    final scorpionData = await rootBundle.load('assets/images/ezgif.com-remove-background.gif');
    final scorpionCodec = await ui.instantiateImageCodec(
      scorpionData.buffer.asUint8List(scorpionData.offsetInBytes, scorpionData.lengthInBytes),
    );
    for (var frame = 0; frame < scorpionCodec.frameCount; frame++) {
      final frameInfo = await scorpionCodec.getNextFrame();
      // الملف الجديد شفاف أصلاً؛ نحتفظ بإطاراته كما هي حتى لا نخسر الشفافية أو الجودة.
      ninthBotFrames.add(frameInfo.image);
      ninthBotFrameDurations.add(frameInfo.duration);
    }
    scorpionCodec.dispose();
    final spiderData = await rootBundle.load('assets/images/file_0000000017dc81f4b6edf8b6d1134315.gif');
    final spiderCodec = await ui.instantiateImageCodec(
      spiderData.buffer.asUint8List(spiderData.offsetInBytes, spiderData.lengthInBytes),
    );
    for (var frame = 0; frame < spiderCodec.frameCount; frame++) {
      final frameInfo = await spiderCodec.getNextFrame();
      eighthBotWalkFrames.add(frameInfo.image);
      eighthBotFrameDurations.add(frameInfo.duration);
    }
    spiderCodec.dispose();
    _resetGame();
  }

  Future<ui.Image> _removeWhiteBackground(ui.Image source) async {
    final data = await source.toByteData(format: ui.ImageByteFormat.rawRgba);
    final bytes = data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    for (int i = 0; i < bytes.length; i += 4) {
      if (bytes[i] >= 250 && bytes[i + 1] >= 250 && bytes[i + 2] >= 250) {
        bytes[i + 3] = 0;
      }
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      bytes,
      source.width,
      source.height,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  void _resetGame() {
    bots.clear();
    orbs.clear();
    bullets.clear();
    effects.clear();
    kills = 0;
    gameOver = false;
    moveDir = Vector2.zero();

    player = Tank(
      name: 'أنت',
      pos: Vector2(worldSize / 2, worldSize / 2),
      isPlayer: true,
      color: const Color(0xFF22C55E),
      mass: 25,
    );

    for (int i = 1; i <= 15; i++) {
      _spawnBot(i);
    }
    for (int i = 0; i < 180; i++) {
      _spawnOrb();
    }
  }

  void _spawnBot(int idx) {
    final palette = [
      const Color(0xFFEF4444),
      const Color(0xFFF59E0B),
      const Color(0xFF3B82F6),
      const Color(0xFFA855F7),
      const Color(0xFFEC4899),
      const Color(0xFFB91C1C),
    ];
    bots.add(
      Tank(
        name: 'Bot $idx',
        pos: Vector2(
          rng.nextDouble() * worldSize,
          rng.nextDouble() * worldSize,
        ),
        isPlayer: false,
        usesPlayerSkin: idx == 1,
        usesSecondSkin: idx == 2,
        usesThirdSkin: idx == 3,
        usesFourthSkin: idx == 4,
        usesFifthSkin: idx == 5,
        usesSixthSkin: idx == 6,
        usesSeventhSkin: idx == 7,
        usesEighthSkin: idx == 8,
        usesNinthSkin: idx == 9,
        usesTenthSkin: idx == 10,
        usesEleventhSkin: idx == 11,
        usesTwelfthSkin: idx == 12,
        usesThirteenthSkin: idx == 13,
        usesFourteenthSkin: idx == 14,
        usesFifteenthSkin: idx == 15,
        color: palette[(idx - 1) % palette.length],
        mass: 15 + rng.nextDouble() * 45,
      ),
    );
  }

  void _spawnOrb({Vector2? at, double? value, Color? color}) {
    final colors = [
      const Color(0xFF38BDF8),
      const Color(0xFFFACC15),
      const Color(0xFF4ADE80),
      const Color(0xFFFB7185),
    ];
    orbs.add(
      Orb(
        at ??
            Vector2(
              rng.nextDouble() * worldSize,
              rng.nextDouble() * worldSize,
            ),
        value ?? (4 + rng.nextDouble() * 6),
        color ?? colors[rng.nextInt(colors.length)],
      ),
    );
  }

  @override
  void onPanStart(DragStartInfo info) {
    if (gameOver) return;
    dragStart = info.eventPosition.global.clone();
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (gameOver || dragStart == null) return;
    final delta = info.eventPosition.global - dragStart!;
    if (delta.length > 12) {
      moveDir = delta.normalized();
    }
  }

  @override
  void onPanEnd(DragEndInfo info) {
    dragStart = null;
    moveDir = Vector2.zero();
  }

  @override
  void onTapDown(TapDownInfo info) {
    if (gameOver) {
      _resetGame();
      return;
    }
    // الضغط على الشاشة لا يطلق؛ إطلاق اللاعب تلقائي فقط عند وجود عدو ضمن مجال الرؤية.
  }

  void _fire(Tank tank) {
    if (tank.fireCooldown > 0) return;
    if (tank.usesFifteenthSkin) {
      tank.fireCooldown = 0.14;
      tank.fireShake = 0.025;
      final dir = Vector2(cos(tank.turretAngle), sin(tank.turretAngle));
      final bodyRotation = tank.bodyAngle + pi / 2;
      final hatchOffset = Vector2(
        -sin(bodyRotation) * tank.radius * 4.0 * 0.02,
        cos(bodyRotation) * tank.radius * 4.0 * 0.02,
      );
      final spawnPos = tank.pos + hatchOffset + dir * (tank.radius * 2.42);
      bullets.add(Bullet(
        spawnPos,
        dir * 650.0,
        false,
        1.6,
        isFifteenthBullet: true,
      ));
      // دخان خفيف يظهر لحظة الإطلاق عند فوهة الرشاش فقط؛ لا يوجد أثر دخان خلف الطلقة.
      for (int i = 0; i < 2; i++) {
        _addParticle(
          spawnPos,
          dir * (5 + rng.nextDouble() * 5) +
              Vector2((rng.nextDouble() - 0.5) * 5, (rng.nextDouble() - 0.5) * 5),
          const Color(0xFFB8BEC5),
          0.10 + rng.nextDouble() * 0.05,
          1.5 + rng.nextDouble() * 0.8,
          isSmoke: true,
        );
      }
      return;
    }
    final launchesRocket = tank.isPlayer || tank.usesPlayerSkin || tank.usesSecondSkin || tank.usesThirdSkin || tank.usesFourthSkin || tank.usesFifthSkin || tank.usesSixthSkin || tank.usesSeventhSkin || tank.usesEighthSkin || tank.usesNinthSkin || tank.usesTenthSkin || tank.usesEleventhSkin || tank.usesThirteenthSkin || tank.usesFourteenthSkin;
    // القذيفة أبطأ من الرصاصة وله فاصل إطلاق أطول حتى تكون حركته واضحة.
    tank.fireCooldown = tank.usesEleventhSkin ? 0.95 + rng.nextDouble() * 0.85 : (launchesRocket ? 1.45 : (tank.isPlayer ? 0.28 : 0.65));
    tank.fireShake = 0.12;
    final launchAngle = tank.usesEleventhSkin
        ? tank.turretAngle + (rng.nextDouble() - 0.5) * 0.22
        : tank.turretAngle;
    final dir = Vector2(cos(launchAngle), sin(launchAngle));
    final speed = launchesRocket ? 520.0 : 560.0;
    // اهتزاز بصري خفيف في مكان الدبابة عند الإطلاق، دون دفعها أو تحريك موقعها.
    // تخرج القذيفة من مقدمة فوهة المدفع، وليس من مركز الدبابة.
    final muzzleDistance = tank.usesFourteenthSkin ? tank.radius * 2.45 : (tank.usesThirteenthSkin ? tank.radius * 2.45 : (tank.usesTenthSkin ? tank.radius * 2.20 : (tank.usesNinthSkin ? tank.radius * 1.85 : (tank.usesEighthSkin ? tank.radius * 1.95 : (tank.usesSeventhSkin ? tank.radius * 3.05 : (tank.usesSixthSkin ? tank.radius * 2.85 : (tank.usesFourthSkin ? tank.radius * 2.95 : (tank.usesThirdSkin ? tank.radius * 3.05 : (tank.usesFifthSkin ? tank.radius * 1.90 : tank.radius * 1.68)))))))));
    Vector2 spawnPos;
    if (tank.usesEleventhSkin) {
      // أربعة مخارج خلفية؛ نختار واحداً عشوائياً مع إبقاء الإطلاق من جسم الكائن.
      const tubePoints = [
        [-0.28, -0.25],
        [-0.28, 0.05],
        [0.28, 0.05],
        [0.28, -0.25],
      ];
      final point = tubePoints[rng.nextInt(tubePoints.length)];
      final localX = tank.radius * point[0];
      final localY = tank.radius * point[1];
      final spriteAngle = tank.bodyAngle + pi / 2;
      final offset = Vector2(
        localX * cos(spriteAngle) - localY * sin(spriteAngle),
        localX * sin(spriteAngle) + localY * cos(spriteAngle),
      );
      spawnPos = tank.pos + offset;
    } else if (tank.usesNinthSkin) {
      spawnPos = tank.pos + Vector2(cos(tank.bodyAngle + pi), sin(tank.bodyAngle + pi)) * (tank.radius * 1.72);
    } else if (tank.usesFourteenthSkin) {
      // نفس إزاحة فتحة الهيكل المستخدمة في رسم قاعدة القاذفة، ليخرج الصاروخ من فوهتها.
      final bodyRotation = tank.bodyAngle + pi / 2;
      final hatchOffset = Vector2(
        -sin(bodyRotation) * tank.radius * 4.0 * 0.027,
        cos(bodyRotation) * tank.radius * 4.0 * 0.027,
      );
      spawnPos = tank.pos + hatchOffset + dir * (tank.radius * 2.15);
    } else if (tank.usesThirteenthSkin) {
      // الصاروخ يخرج من فوهة القاذفة بعد احتساب إزاحة فتحة الهيكل.
      final bodyRotation = tank.bodyAngle + pi / 2;
      final hatchOffset = Vector2(
        -sin(bodyRotation) * tank.radius * 4.0 * 0.027,
        cos(bodyRotation) * tank.radius * 4.0 * 0.027,
      );
      spawnPos = tank.pos + hatchOffset + dir * (tank.radius * 2.15);
    } else {
      spawnPos = tank.pos + dir * muzzleDistance;
    }
    if (tank.usesNinthSkin) {
      tank.ninthFireTimer = 0.52;
      tank.ninthFrameTimer = 0;
      tank.ninthFrameIndex = 3;
    }
    bullets.add(
      Bullet(
        spawnPos,
        dir * speed,
        tank.isPlayer,
        launchesRocket ? 34 + tank.mass * 0.35 : 12 + tank.mass * 0.25,
        isShell: launchesRocket,
        isAltShell: tank.usesSecondSkin,
        isThirdShell: tank.usesThirdSkin,
        isFourthShell: tank.usesFourthSkin,
        isFifthShell: tank.usesFifthSkin,
        isSixthShell: tank.usesSixthSkin,
        isSeventhShell: tank.usesSeventhSkin,
        isEighthShell: tank.usesEighthSkin,
        isNinthShell: tank.usesNinthSkin,
        isTenthShell: tank.usesTenthSkin,
        isEleventhShell: tank.usesEleventhSkin,
        isThirteenthShell: tank.usesThirteenthSkin,
        isFourteenthShell: tank.usesFourteenthSkin,
        arcDuration: tank.usesEleventhSkin ? 0.85 + rng.nextDouble() * 0.55 : 1.0,
      ),
    );
    if (launchesRocket) _shellLaunchEffect(spawnPos, dir);
  }

  void _fireTwelfthBot(Tank tank) {
    // تخرج كرة اللهب من الرأس الأوسط في مقدمة التنين، لا من مركز جسمه.
    final bodyHeight = tank.radius * 4.0;
    final headOffset = Vector2(cos(tank.bodyAngle), sin(tank.bodyAngle)) * (bodyHeight * 0.39);
    final spawnPos = tank.pos + headOffset;
    final targetDelta = player.pos - spawnPos;
    final direction = targetDelta.length > 0.001
        ? targetDelta.normalized()
        : Vector2(cos(tank.bodyAngle), sin(tank.bodyAngle));
    tank.fireCooldown = 1.15 + rng.nextDouble() * 0.45;
    tank.fireShake = 0.12;
    bullets.add(Bullet(
      spawnPos,
      direction * 470.0,
      false,
      32 + tank.mass * 0.30,
      isShell: true,
      isTwelfthShell: true,
    ));
    _shellLaunchEffect(spawnPos, direction);
  }

  void _fireEleventhBurstShot(Tank tank) {
    // كل طلقة تخرج من أنبوب مختلف، وتتجه حسابياً إلى موقع اللاعب الحالي.
    const tubePoints = [
      [-0.28, -0.25],
      [-0.28, 0.05],
      [0.28, 0.05],
      [0.28, -0.25],
    ];
    final point = tubePoints[rng.nextInt(tubePoints.length)];
    final localX = tank.radius * point[0];
    final localY = tank.radius * point[1];
    final spriteAngle = tank.bodyAngle + pi / 2;
    final offset = Vector2(
      localX * cos(spriteAngle) - localY * sin(spriteAngle),
      localX * sin(spriteAngle) + localY * cos(spriteAngle),
    );
    final spawnPos = tank.pos + offset;
    final targetDelta = player.pos - spawnPos;
    final distance = targetDelta.length;
    final flightDuration = (distance / 390.0).clamp(0.28, 1.35).toDouble();
    final direction = distance > 0.001 ? targetDelta / distance : Vector2(cos(tank.bodyAngle), sin(tank.bodyAngle));
    bullets.add(Bullet(
      spawnPos,
      targetDelta / flightDuration,
      false,
      34 + tank.mass * 0.35,
      isShell: true,
      isEleventhShell: true,
      arcDuration: flightDuration,
    ));
    tank.fireShake = 0.10;
    _shellLaunchEffect(spawnPos, direction);
  }

  void _addEleventhGroundMark(Vector2 pos) {
    effects.add(EffectParticle(
      pos.clone(), Vector2.zero(), const Color(0xFF65E64D),
      0.72, 15, isGroundMark: true,
    ));
    for (int i = 0; i < 5; i++) {
      final offset = Vector2(
        (rng.nextDouble() - 0.5) * 22,
        (rng.nextDouble() - 0.5) * 10,
      );
      effects.add(EffectParticle(
        pos + offset, Vector2.zero(), const Color(0xFF65E64D),
        0.48, 3 + rng.nextDouble() * 3, isGroundMark: true,
      ));
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameOver) return;

    // حركة اللاعب
    if (player.hp > 0) {
      player.fireCooldown = max(0, player.fireCooldown - dt);
      player.fireShake = max(0, player.fireShake - dt);
      const speed = 125.0;
      _moveTank(player, moveDir, speed, dt);

      // البرج يستهدف أقرب دبابة معادية ضمن مجال الرؤية ويطلق تلقائياً.
      Tank? visibleTarget;
      var nearestEnemyDistance = playerSightRange;
      for (final enemy in bots) {
        final distance = enemy.pos.distanceTo(player.pos);
        if (enemy.hp > 0 && distance < nearestEnemyDistance) {
          nearestEnemyDistance = distance;
          visibleTarget = enemy;
        }
      }
      if (visibleTarget != null) {
        player.turretInCombat = true;
        final targetVector = visibleTarget.pos - player.pos;
        final desiredAngle = atan2(targetVector.y, targetVector.x);
        final aimed = _rotateTurretToward(player, desiredAngle, dt);
        // لا تطلق القذيفة إلا بعد أن تصطف الفوهة فعلياً مع الهدف.
        if (aimed && nearestEnemyDistance <= playerSightRange) _fire(player);
      } else if (player.turretInCombat) {
        // بعد القتال فقط ترجع الفوهة تدريجياً للأمام، ثم تثبت مع جسم الدبابة.
        final returned = _rotateTurretToward(
          player, player.bodyAngle, dt,
          turnRate: 1.9,
        );
        if (returned) player.turretInCombat = false;
      } else {
        // أثناء الحركة العادية تبقى الفوهة للأمام مع الجسم بلا تأخر أو اهتزاز.
        player.turretAngle = player.bodyAngle;
      }
      _clampToWorld(player);
      _collectOrbs(player);
    }

    // تحديث البوتات
    for (final bot in bots) {
      bot.fireCooldown = max(0, bot.fireCooldown - dt);
      bot.fireShake = max(0, bot.fireShake - dt);
      if (bot.usesEleventhSkin) {
        bot.eleventhBurstRestTimer = max(0, bot.eleventhBurstRestTimer - dt);
        bot.eleventhBurstDelay = max(0, bot.eleventhBurstDelay - dt);
        if (bot.eleventhBurstRemaining > 0 && bot.eleventhBurstDelay <= 0 && player.hp > 0) {
          _fireEleventhBurstShot(bot);
          bot.eleventhBurstRemaining--;
          bot.eleventhBurstDelay = 0.22;
          if (bot.eleventhBurstRemaining == 0) {
            bot.eleventhBurstRestTimer = 2.4;
          }
        }
      }
      if (bot.usesTwelfthSkin && twelfthBotFrames.isNotEmpty && bot.velocity.length > 8) {
        bot.twelfthFrameTimer += dt;
        final safeIndex = bot.twelfthFrameIndex.clamp(0, twelfthBotFrames.length - 1).toInt();
        final frameDuration = twelfthBotFrameDurations[safeIndex].inMicroseconds > 0
            ? twelfthBotFrameDurations[safeIndex].inMicroseconds / 1000000.0
            : 0.10;
        if (bot.twelfthFrameTimer >= frameDuration) {
          bot.twelfthFrameTimer -= frameDuration;
          bot.twelfthFrameIndex = (safeIndex + 1) % twelfthBotFrames.length;
        }
      }
      if (bot.usesEleventhSkin && eleventhBotFrames.isNotEmpty && bot.velocity.length > 8) {
        bot.eleventhFrameTimer += dt;
        final safeIndex = bot.eleventhFrameIndex.clamp(0, eleventhBotFrames.length - 1).toInt();
        final frameDuration = eleventhBotFrameDurations[safeIndex].inMicroseconds > 0
            ? eleventhBotFrameDurations[safeIndex].inMicroseconds / 1000000.0
            : 0.10;
        if (bot.eleventhFrameTimer >= frameDuration) {
          bot.eleventhFrameTimer -= frameDuration;
          bot.eleventhFrameIndex = (safeIndex + 1) % eleventhBotFrames.length;
        }
      }
      if (bot.usesNinthSkin && ninthBotFrames.isNotEmpty) {
        if (bot.ninthFireTimer > 0) {
          // إطارات نهاية الـGIF مخصصة لرفع الذيل وقت الإطلاق فقط.
          bot.ninthFireTimer = max(0, bot.ninthFireTimer - dt);
          bot.ninthFrameTimer += dt;
          final fireStart = min(3, ninthBotFrames.length - 1).toInt();
          final fireEnd = ninthBotFrames.length - 1;
          final safeIndex = bot.ninthFrameIndex.clamp(fireStart, fireEnd).toInt();
          final frameDuration = ninthBotFrameDurations[safeIndex].inMicroseconds > 0
              ? ninthBotFrameDurations[safeIndex].inMicroseconds / 1000000.0
              : 0.10;
          if (bot.ninthFrameTimer >= frameDuration) {
            bot.ninthFrameTimer -= frameDuration;
            bot.ninthFrameIndex = safeIndex >= fireEnd ? fireStart : safeIndex + 1;
          }
          if (bot.ninthFireTimer <= 0) {
            bot.ninthFrameIndex = 0;
            bot.ninthFrameTimer = 0;
          }
        } else if (bot.velocity.length > 8) {
          // أول ثلاثة إطارات تحرّك الأرجل بالتناوب أثناء المشي، بدلاً من انزلاق صورة ثابتة.
          bot.ninthFrameTimer += dt;
          final walkEnd = min(2, ninthBotFrames.length - 1).toInt();
          final safeIndex = bot.ninthFrameIndex.clamp(0, walkEnd).toInt();
          final frameDuration = ninthBotFrameDurations[safeIndex].inMicroseconds > 0
              ? ninthBotFrameDurations[safeIndex].inMicroseconds / 1000000.0
              : 0.10;
          if (bot.ninthFrameTimer >= frameDuration) {
            bot.ninthFrameTimer -= frameDuration;
            bot.ninthFrameIndex = safeIndex >= walkEnd ? 0 : safeIndex + 1;
          }
        } else {
          bot.ninthFrameIndex = 0;
          bot.ninthFrameTimer = 0;
        }
      }
      if (bot.usesSixthSkin) {
        if (bot.sixthEyesClosed) {
          bot.sixthBlinkClosedTimer -= dt;
          if (bot.sixthBlinkClosedTimer <= 0) {
            bot.sixthEyesClosed = false;
            bot.sixthBlinkTimer = 3.0;
          }
        } else {
          bot.sixthBlinkTimer -= dt;
          if (bot.sixthBlinkTimer <= 0) {
            bot.sixthEyesClosed = true;
            bot.sixthBlinkClosedTimer = 0.16;
          }
        }
      }
      if (bot.usesEighthSkin && eighthBotWalkFrames.isNotEmpty) {
        bot.eighthFrameTimer += dt;
        final frameDuration = eighthBotFrameDurations[bot.eighthFrameIndex].inMicroseconds > 0
            ? eighthBotFrameDurations[bot.eighthFrameIndex].inMicroseconds / 1000000.0
            : 0.10;
        if (bot.eighthFrameTimer >= frameDuration) {
          bot.eighthFrameTimer -= frameDuration;
          bot.eighthFrameIndex = (bot.eighthFrameIndex + 1) % eighthBotWalkFrames.length;
        }
      }
      if (bot.usesSeventhSkin) {
        if (bot.seventhEyesClosed) {
          bot.seventhBlinkClosedTimer -= dt;
          if (bot.seventhBlinkClosedTimer <= 0) {
            bot.seventhEyesClosed = false;
            bot.seventhBlinkTimer = 2.0;
          }
        } else {
          bot.seventhBlinkTimer -= dt;
          if (bot.seventhBlinkTimer <= 0) {
            bot.seventhEyesClosed = true;
            bot.seventhBlinkClosedTimer = 0.14;
          }
        }
      }
      bot.aiTimer -= dt;

      if (bot.aiTimer <= 0) {
        bot.aiTimer = 0.6 + rng.nextDouble() * 0.9;
        // البحث عن أقرب كرة طاقة أو هدف
        Orb? nearestOrb;
        double bestDist = 420;
        for (final o in orbs) {
          final d = o.pos.distanceTo(bot.pos);
          if (d < bestDist) {
            bestDist = d;
            nearestOrb = o;
          }
        }
        if (nearestOrb != null) {
          bot.aiTarget = nearestOrb.pos.clone();
        } else {
          bot.aiTarget = Vector2(
            rng.nextDouble() * worldSize,
            rng.nextDouble() * worldSize,
          );
        }
      }

      final toTarget = bot.aiTarget - bot.pos;
      final dir = toTarget.length > 10 ? toTarget.normalized() : Vector2.zero();
      const speed = 105.0;
      _moveTank(bot, dir, speed, dt);

      // تصويب وإطلاق نار نحو اللاعب إذا قريب
      if (player.hp > 0) {
        final toPlayer = player.pos - bot.pos;
        final dist = toPlayer.length;
        final halfScreenWidth = size.x / 2;
        final halfScreenHeight = size.y / 2;
        final playerIsVisible =
            toPlayer.x.abs() <= halfScreenWidth + player.radius &&
            toPlayer.y.abs() <= halfScreenHeight + player.radius;
        if (playerIsVisible) {
          bot.turretInCombat = true;
          if (bot.usesEighthSkin || bot.usesNinthSkin || bot.usesEleventhSkin || bot.usesTwelfthSkin) {
            // العنكبوت والعقرب يوجهان الجسم كاملاً نحو اللاعب؛ لا يملكان برجاً منفصلاً.
            final desiredAngle = atan2(toPlayer.y, toPlayer.x);
            final angleDelta =
                (desiredAngle - bot.bodyAngle + pi) % (2 * pi) - pi;
            final creatureTurnRate = (bot.usesEleventhSkin || bot.usesTwelfthSkin) ? 7.5 : (bot.usesNinthSkin ? 10.0 : 6.5);
            bot.bodyAngle +=
                angleDelta.clamp(-creatureTurnRate * dt, creatureTurnRate * dt).toDouble();
            bot.turretAngle = bot.bodyAngle;
            // العقرب يطلق فور دخوله مجال رؤية اللاعب بعد توجيه جسمه للهدف.
            final firingAlignment = (bot.usesEleventhSkin || bot.usesTwelfthSkin) ? 0.14 : (bot.usesNinthSkin ? 0.16 : 0.07);
            if (bot.usesTwelfthSkin) {
              if (angleDelta.abs() < firingAlignment && bot.fireCooldown <= 0) {
                _fireTwelfthBot(bot);
              }
            } else if (bot.usesEleventhSkin) {
              if (angleDelta.abs() < firingAlignment &&
                  bot.eleventhBurstRemaining == 0 &&
                  bot.eleventhBurstRestTimer <= 0) {
                bot.eleventhBurstRemaining = 4;
                bot.eleventhBurstDelay = 0;
              }
            } else if (angleDelta.abs() < firingAlignment) {
              _fire(bot);
            }
          } else {
            final aimed = _rotateTurretToward(
              bot,
              atan2(toPlayer.y, toPlayer.x),
              dt,
            );
            // يطلق البوت بمجرد ظهور دبابة اللاعب على الشاشة وبعد اكتمال توجيه الفوهة.
            if (aimed) _fire(bot);
          }
        } else if (bot.usesEighthSkin || bot.usesNinthSkin || bot.usesEleventhSkin || bot.usesTwelfthSkin) {
          // عند عدم وجود هدف، يواجه العنكبوت أو العقرب اتجاه حركته.
          if (dir.length > 0.1) {
            bot.bodyAngle = atan2(dir.y, dir.x);
          }
          bot.turretAngle = bot.bodyAngle;
          bot.turretInCombat = false;
        } else if (bot.usesPlayerSkin && bot.turretInCombat) {
          // Bot 1 يشارك دبابتك نفس حركة الرجوع الهادئة بعد انتهاء القتال.
          final returned = _rotateTurretToward(
            bot, bot.bodyAngle, dt,
            turnRate: 1.9,
          );
          if (returned) bot.turretInCombat = false;
        } else if (bot.usesPlayerSkin) {
          bot.turretAngle = bot.bodyAngle;
        } else {
          _rotateTurretToward(bot, bot.bodyAngle, dt);
        }
      }

      _clampToWorld(bot);
      _collectOrbs(bot);
    }

    // منع تداخل الدبابات: تصادم دائري فعلي مع إزاحة الدبابات بعيداً عن بعضها.
    _resolveTankCollisions();

    // تحديث مؤثرات اللهب والدخان الأبيض
    for (int i = effects.length - 1; i >= 0; i--) {
      final p = effects[i];
      if (!p.isGroundMark) {
        p.pos += p.vel * dt;
        p.vel *= pow(0.94, dt * 60).toDouble();
      }
      p.life -= dt;
      if (!p.isGroundMark) p.radius += dt * (p.isSmoke ? 1.4 : 2);
      if (p.life <= 0) effects.removeAt(i);
    }

    // تحديث القذائف والطلقات والتصادم
    for (int i = bullets.length - 1; i >= 0; i--) {
      final b = bullets[i];
      b.pos += b.vel * dt;
      bool eleventhLanded = false;
      if (b.isTwelfthShell && twelfthProjectileFrames.isNotEmpty) {
        b.twelfthFrameTimer += dt;
        final safeIndex = b.twelfthFrameIndex.clamp(0, twelfthProjectileFrames.length - 1).toInt();
        final frameDuration = twelfthProjectileFrameDurations[safeIndex].inMicroseconds > 0
            ? twelfthProjectileFrameDurations[safeIndex].inMicroseconds / 1000000.0
            : 0.10;
        if (b.twelfthFrameTimer >= frameDuration) {
          b.twelfthFrameTimer -= frameDuration;
          b.twelfthFrameIndex = (safeIndex + 1) % twelfthProjectileFrames.length;
        }
      }
      if (b.isEleventhShell) {
        b.flightTime += dt;
        if (b.flightTime >= b.arcDuration) {
          final overshoot = b.flightTime - b.arcDuration;
          b.pos -= b.vel * overshoot;
          eleventhLanded = true;
        }
      }
      b.life -= dt;
      if (b.isShell) {
        b.trailTimer -= dt;
        if (b.trailTimer <= 0) {
          b.trailTimer = 0.055;
          final back = b.vel.normalized();
          _addParticle(
            b.pos - back * 13,
            -back * (5 + rng.nextDouble() * 7),
            const Color(0xFFB8BEC5),
            0.26 + rng.nextDouble() * 0.08,
            1.8 + rng.nextDouble() * 1.2,
            isSmoke: true,
          );
          _addParticle(b.pos - back * 8, -back * 12, const Color(0xFFFFA726), 0.18, 3);
        }
      }
      if (b.life <= 0) {
        bullets.removeAt(i);
        continue;
      }

      bool hit = false;
      if (!b.fromPlayer && player.hp > 0) {
        if (b.pos.distanceTo(player.pos) < player.radius) {
          player.hp -= b.damage;
          hit = true;
          if (b.isShell) _shellImpactEffect(b.pos);
          if (player.hp <= 0) {
            _dropLoot(player.pos, player.mass);
            gameOver = true;
          }
        }
      } else {
        for (int j = bots.length - 1; j >= 0; j--) {
          final bot = bots[j];
          if (b.pos.distanceTo(bot.pos) < bot.radius) {
            bot.hp -= b.damage;
            hit = true;
            if (b.isShell) _shellImpactEffect(b.pos);
            if (bot.hp <= 0) {
              _dropLoot(bot.pos, bot.mass);
              final replacementId = bot.usesFifteenthSkin ? 15 : (bot.usesThirteenthSkin ? 13 : (bot.usesTwelfthSkin ? 12 : (bot.usesEleventhSkin ? 11 : (bot.usesTenthSkin ? 10 : (bot.usesNinthSkin ? 9 : (bot.usesEighthSkin ? 8 : (bot.usesSeventhSkin ? 7 : (bot.usesSixthSkin ? 6 : (bot.usesFifthSkin ? 5 : (bot.usesFourthSkin ? 4 : (bot.usesThirdSkin ? 3 : (bot.usesSecondSkin ? 2 : 1))))))))))));
              bots.removeAt(j);
              if (b.fromPlayer) kills++;
              _spawnBot(replacementId);
            }
            break;
          }
        }
      }
      if (hit) {
        bullets.removeAt(i);
      } else if (eleventhLanded) {
        _addEleventhGroundMark(b.pos);
        bullets.removeAt(i);
      }
    }

    while (orbs.length < 180) {
      _spawnOrb();
    }
  }

  // سرعة ثابتة لا تتغير مع نمو الدبابة، وتسارع وتباطؤ متساويان لكل الأحجام.
  void _moveTank(Tank tank, Vector2 direction, double maxSpeed, double dt) {
    final hasInput = direction.length > 0.1;
    final desiredVelocity = hasInput
        ? direction.normalized() * maxSpeed
        : Vector2.zero();
    final velocityDelta = desiredVelocity - tank.velocity;
    const acceleration = 700.0;
    final rate = hasInput ? acceleration : acceleration * 1.8;
    final maxVelocityChange = rate * dt;

    if (velocityDelta.length > maxVelocityChange) {
      tank.velocity += velocityDelta.normalized() * maxVelocityChange;
    } else {
      tank.velocity = desiredVelocity;
    }

    tank.pos += tank.velocity * dt;

    if (tank.velocity.length > 5) {
      final targetAngle = atan2(tank.velocity.y, tank.velocity.x);
      final angleDelta =
          (targetAngle - tank.bodyAngle + pi) % (2 * pi) - pi;
      final turnRate = tank.usesNinthSkin ? 12.0 : 5.5;
      tank.bodyAngle +=
          angleDelta.clamp(-turnRate * dt, turnRate * dt).toDouble();
    }
  }

  // تدوير الفوهة تدريجياً، وإرجاع true فقط عندما تصبح موجهة نحو الهدف.
  bool _rotateTurretToward(
    Tank tank,
    double desiredAngle,
    double dt, {
    double turnRate = 4.2,
  }) {
    final angleDelta =
        (desiredAngle - tank.turretAngle + pi) % (2 * pi) - pi;
    tank.turretAngle +=
        angleDelta.clamp(-turnRate * dt, turnRate * dt).toDouble();
    final remaining =
        (desiredAngle - tank.turretAngle + pi) % (2 * pi) - pi;
    return remaining.abs() < 0.055;
  }

  void _addParticle(
    Vector2 pos,
    Vector2 velocity,
    Color color,
    double life,
    double radius, {
    bool isSmoke = false,
  }) {
    effects.add(EffectParticle(
      pos.clone(),
      velocity.clone(),
      color,
      life,
      radius,
      isSmoke: isSmoke,
    ));
  }

  void _shellLaunchEffect(Vector2 pos, Vector2 dir) {
    final back = -dir;
    for (int i = 0; i < 9; i++) {
      final spread = Vector2((rng.nextDouble() - 0.5) * 34, (rng.nextDouble() - 0.5) * 34);
      _addParticle(pos + back * 10, back * (35 + rng.nextDouble() * 65) + spread,
          i.isEven ? const Color(0xFFFF6D00) : const Color(0xFFFFD54F),
          0.22 + rng.nextDouble() * 0.16, 3 + rng.nextDouble() * 4);
    }
    // نفثة دخان خفيفة جداً عند الفوهة، صغيرة وناعمة وليست دوائر واضحة.
    for (int i = 0; i < 3; i++) {
      _addParticle(
        pos + back * 15,
        back * (7 + rng.nextDouble() * 9) +
            Vector2((rng.nextDouble() - 0.5) * 7, (rng.nextDouble() - 0.5) * 7),
        const Color(0xFFB8BEC5),
        0.22 + rng.nextDouble() * 0.10,
        1.8 + rng.nextDouble() * 1.0,
        isSmoke: true,
      );
    }
  }

  void _shellImpactEffect(Vector2 pos) {
    // انفجار ناري قصير يتبعه دخان أبيض يتلاشى تدريجياً.
    for (int i = 0; i < 22; i++) {
      final angle = rng.nextDouble() * pi * 2;
      final dir = Vector2(cos(angle), sin(angle));
      _addParticle(pos, dir * (45 + rng.nextDouble() * 125),
          i.isEven ? const Color(0xFFFF6D00) : const Color(0xFFFFD54F),
          0.28 + rng.nextDouble() * 0.24, 4 + rng.nextDouble() * 5);
    }
    for (int i = 0; i < 14; i++) {
      final angle = rng.nextDouble() * pi * 2;
      final dir = Vector2(cos(angle), sin(angle));
      _addParticle(pos, dir * (12 + rng.nextDouble() * 38),
          Colors.white, 0.65 + rng.nextDouble() * 0.45, 5 + rng.nextDouble() * 6);
    }
  }

  double _tankCollisionRadius(Tank t) {
    // نصف قطر التصادم يطابق الحواف المرئية للسكن الكبير، لا مركز الدبابة فقط.
    // هذا يمنع مرور دبابة فوق أخرى بصرياً عند التلامس.
    return (t.isPlayer || t.usesPlayerSkin) ? t.radius * 1.72 : t.radius * 1.12;
  }

  void _resolveTankCollisions() {
    final tanks = <Tank>[if (player.hp > 0) player, ...bots];
    // تصحيح متكرر للتداخل حتى تتلامس الحواف فقط، مع إزالة سرعة الاندفاع
    // باتجاه الدبابة الأخرى حتى لا تعود الدبابات للتراكب في الإطار التالي.
    for (int pass = 0; pass < 7; pass++) {
      for (int i = 0; i < tanks.length; i++) {
        for (int j = i + 1; j < tanks.length; j++) {
          final a = tanks[i];
          final b = tanks[j];
          final delta = b.pos - a.pos;
          final distance = delta.length;
          final minDistance = _tankCollisionRadius(a) + _tankCollisionRadius(b);
          if (distance >= minDistance) continue;

          final normal = distance > 0.001
              ? delta / distance
              : Vector2(1, 0);
          final overlap = minDistance - distance;
          // توزيع الإزاحة بالتساوي كي تتصادم الدبابات من الجانبين.
          final correction = normal * (overlap * 0.52 + 0.08);
          a.pos -= correction;
          b.pos += correction;

          // أزل فقط مركبة السرعة المتجهة إلى داخل التصادم؛ تبقى الحركة
          // الموازية للحافة ممكنة، فينزلقان بمحاذاة بعضهما بدلاً من التراكب.
          final relativeVelocity = b.velocity - a.velocity;
          final closingSpeed = relativeVelocity.dot(normal);
          if (closingSpeed < 0) {
            final impulse = normal * (closingSpeed * 0.5);
            a.velocity += impulse;
            b.velocity -= impulse;
          }
          _clampToWorld(a);
          _clampToWorld(b);
        }
      }
    }
  }

  void _clampToWorld(Tank t) {
    t.pos.x = t.pos.x.clamp(t.radius, worldSize - t.radius);
    t.pos.y = t.pos.y.clamp(t.radius, worldSize - t.radius);
  }

  void _collectOrbs(Tank t) {
    for (int i = orbs.length - 1; i >= 0; i--) {
      final o = orbs[i];
      if (o.pos.distanceTo(t.pos) < t.radius + 10) {
        t.addMass(o.value);
        orbs.removeAt(i);
      }
    }
  }

  void _dropLoot(Vector2 pos, double mass) {
    final count = (mass / 6).clamp(4, 18).toInt();
    for (int i = 0; i < count; i++) {
      final offset = Vector2(
        (rng.nextDouble() - 0.5) * 70,
        (rng.nextDouble() - 0.5) * 70,
      );
      _spawnOrb(at: pos + offset, value: 6, color: const Color(0xFFFACC15));
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final viewOffset = size / 2 - player.pos;

    canvas.save();
    canvas.translate(viewOffset.x, viewOffset.y);

    // شبكة أرضية بسيطة
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1;
    for (double x = 0; x <= worldSize; x += 120) {
      canvas.drawLine(Offset(x, 0), Offset(x, worldSize), gridPaint);
    }
    for (double y = 0; y <= worldSize; y += 120) {
      canvas.drawLine(Offset(0, y), Offset(worldSize, y), gridPaint);
    }

    // حدود الساحة
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, worldSize, worldSize),
      Paint()
        ..color = const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    // كرات الطاقة
    for (final o in orbs) {
      canvas.drawCircle(Offset(o.pos.x, o.pos.y), 6, Paint()..color = o.color);
    }

    // الدخان يرسم كنفثة بيضاوية ناعمة وشفافة، واللهب يبقى واضحاً وقصير المدة.
    for (final p in effects) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      if (p.isGroundMark) {
        final markPaint = Paint()
          ..color = p.color.withOpacity(alpha * 0.78)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(p.pos.x, p.pos.y),
            width: p.radius * 2.8,
            height: p.radius * 1.15,
          ),
          markPaint,
        );
      } else if (p.isSmoke) {
        final smokePaint = Paint()
          ..color = p.color.withOpacity(alpha * 0.20)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
        canvas.save();
        canvas.translate(p.pos.x, p.pos.y);
        final driftAngle = p.vel.length > 0.5 ? atan2(p.vel.y, p.vel.x) : 0.0;
        canvas.rotate(driftAngle);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.radius * 3.2,
            height: p.radius * 1.7,
          ),
          smokePaint,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          Offset(p.pos.x, p.pos.y),
          p.radius,
          Paint()..color = p.color.withOpacity(alpha),
        );
      }
    }

    // القذائف بصورتها المرفوعة، والطلقات العادية تبقى كما هي.
    for (final b in bullets) {
      if (b.isShell || b.isFifteenthBullet) {
        ui.Image projectileSprite = b.isFifteenthBullet ? fifteenthBotBulletSprite : shellSprite;
        if (b.isAltShell) projectileSprite = secondBotShellSprite;
        if (b.isThirdShell) projectileSprite = thirdBotShellSprite;
        if (b.isFourthShell) projectileSprite = fourthBotShellSprite;
        if (b.isFifthShell) projectileSprite = fifthBotShellSprite;
        if (b.isSixthShell) projectileSprite = sixthBotShellSprite;
        if (b.isSeventhShell) projectileSprite = seventhBotShellSprite;
        if (b.isEighthShell) projectileSprite = eighthBotShellSprite;
        if (b.isNinthShell) projectileSprite = ninthBotShellSprite;
        if (b.isTenthShell) projectileSprite = tenthBotShellSprite;
        if (b.isEleventhShell) projectileSprite = eleventhBotShellSprite;
        if (b.isThirteenthShell) projectileSprite = thirteenthBotShellSprite;
        if (b.isFourteenthShell) projectileSprite = fourteenthBotShellSprite;
        if (b.isTwelfthShell && twelfthProjectileFrames.isNotEmpty) {
          projectileSprite = twelfthProjectileFrames[b.twelfthFrameIndex.clamp(0, twelfthProjectileFrames.length - 1).toInt()];
        }
        final arcProgress = b.isEleventhShell ? (b.flightTime / b.arcDuration).clamp(0.0, 1.0) : 0.0;
        final arcHeight = b.isEleventhShell ? 82.0 * 4 * arcProgress * (1 - arcProgress) : 0.0;
        canvas.save();
        canvas.translate(b.pos.x, b.pos.y - arcHeight);
        canvas.rotate(atan2(b.vel.y, b.vel.x) + ((b.isFifteenthBullet || b.isThirdShell || b.isFourthShell || b.isFifthShell || b.isSixthShell || b.isSeventhShell || b.isNinthShell || b.isTenthShell || b.isTwelfthShell || b.isThirteenthShell || b.isFourteenthShell) ? pi / 2 : 0));
        // قذيفة البوت الخامس صورة طولية؛ نحافظ على طولها حتى تظهر كصاروخ
        // واضح بعد تدويرها باتجاه الإطلاق، ولا تتحول إلى نقطة صغيرة.
        final Rect rocketRect;
        if (b.isFifteenthBullet) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 9, height: 20);
        } else if (b.isFourteenthShell) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 18, height: 45);
        } else if (b.isThirteenthShell) {
          // تصغير صاروخ البوت 13 فقط ليكون متناسباً مع حجم الدبابة.
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 16, height: 33);
        } else if (b.isTwelfthShell) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 46, height: 58);
        } else if (b.isEleventhShell) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 42, height: 42);
        } else if (b.isNinthShell || b.isTenthShell) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 20, height: 50);
        } else if (b.isEighthShell) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 48, height: 22);
        } else if (b.isFifthShell || b.isSixthShell || b.isSeventhShell) {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 16, height: 46);
        } else {
          rocketRect = Rect.fromCenter(center: Offset.zero, width: 30, height: 11);
        }
        canvas.drawImageRect(
          projectileSprite,
          Rect.fromLTWH(0, 0, projectileSprite.width.toDouble(), projectileSprite.height.toDouble()),
          rocketRect,
          Paint()..filterQuality = FilterQuality.high,
        );
        canvas.restore();
      } else {
        canvas.drawCircle(
          Offset(b.pos.x, b.pos.y),
          5,
          Paint()..color = b.fromPlayer ? const Color(0xFF4ADE80) : const Color(0xFFF97316),
        );
      }
    }

    // الدبابات
    for (final t in [...bots, if (player.hp > 0) player]) {
      _drawTank(canvas, t);
    }

    canvas.restore();

    // HUD بسيط
    _drawHud(canvas);
  }

  void _drawTank(Canvas canvas, Tank t) {
    canvas.save();
    canvas.translate(t.pos.x, t.pos.y);
    if (t.fireShake > 0) {
      final shakeProgress = 0.12 - t.fireShake;
      final shakeOffset = sin(shakeProgress * 32) * 0.65;
      canvas.translate(shakeOffset, 0);
    }

    // السكن الرابع عشر: هيكل مدرع بفتحة مركزية وقاذفة دوارة مثبتة فوقها.
    if (t.usesFifteenthSkin) {
      final bodyHeight = t.radius * 4.0;
      final bodyWidth = bodyHeight * (fifteenthBotBodySprite.width / fifteenthBotBodySprite.height);
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        fifteenthBotBodySprite,
        Rect.fromLTWH(0, 0, fifteenthBotBodySprite.width.toDouble(), fifteenthBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final turretHeight = t.radius * 3.55;
      final turretWidth = turretHeight * (fifteenthBotTurretSprite.width / fifteenthBotTurretSprite.height);
      // محور قاعدة الرشاش عند الحلقة السفلية؛ يبقى مركزه ثابتاً فوق فتحة الهيكل أثناء الدوران.
      const hatchOffsetYRatio = 0.02;
      final bodyRotation = t.bodyAngle + pi / 2;
      final hatchOffset = Vector2(
        -sin(bodyRotation) * bodyHeight * hatchOffsetYRatio,
        cos(bodyRotation) * bodyHeight * hatchOffsetYRatio,
      );
      final turretPivotY = turretHeight * 0.73;
      final turretRect = Rect.fromLTWH(-turretWidth / 2, -turretPivotY, turretWidth, turretHeight);
      canvas.save();
      canvas.translate(hatchOffset.x, hatchOffset.y);
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        fifteenthBotTurretSprite,
        Rect.fromLTWH(0, 0, fifteenthBotTurretSprite.width.toDouble(), fifteenthBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesFourteenthSkin) {
      final bodyHeight = t.radius * 4.0;
      final bodyWidth = bodyHeight * (fourteenthBotBodySprite.width / fourteenthBotBodySprite.height);
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        fourteenthBotBodySprite,
        Rect.fromLTWH(0, 0, fourteenthBotBodySprite.width.toDouble(), fourteenthBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final turretHeight = t.radius * 2.97;
      final turretWidth = turretHeight * (fourteenthBotTurretSprite.width / fourteenthBotTurretSprite.height);
      // تعويض مركز الفتحة داخل صورة الهيكل، ثم تدوير القاذفة حول حلقتها
      // الدائرية نفسها حتى تبقى القاعدة فوق الفتحة بلا انزياح.
      const hatchOffsetYRatio = 0.027;
      final bodyRotation = t.bodyAngle + pi / 2;
      final hatchOffset = Vector2(
        -sin(bodyRotation) * bodyHeight * hatchOffsetYRatio,
        cos(bodyRotation) * bodyHeight * hatchOffsetYRatio,
      );
      final turretPivotY = turretHeight * 0.70;
      final turretRect = Rect.fromLTWH(-turretWidth / 2, -turretPivotY, turretWidth, turretHeight);
      canvas.save();
      canvas.translate(hatchOffset.x, hatchOffset.y);
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        fourteenthBotTurretSprite,
        Rect.fromLTWH(0, 0, fourteenthBotTurretSprite.width.toDouble(), fourteenthBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesThirteenthSkin) {
      final bodyHeight = t.radius * 4.0;
      final bodyWidth = bodyHeight * (thirteenthBotBodySprite.width / thirteenthBotBodySprite.height);
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        thirteenthBotBodySprite,
        Rect.fromLTWH(0, 0, thirteenthBotBodySprite.width.toDouble(), thirteenthBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final turretHeight = t.radius * 3.65;
      final turretWidth = turretHeight * (thirteenthBotTurretSprite.width / thirteenthBotTurretSprite.height);
      // محور القاذفة يطابق مركز فتحة الهيكل، مع تعويض موضع الفتحة داخل صورة الجسم.
      // مركز حلقة القاذفة الدائرية يطابق مركز فتحة الهيكل؛
      // تدوير الصورة كاملة حول هذا المحور يبقيها داخل نفس الدائرة بكل الاتجاهات.
      const hatchOffsetYRatio = 0.027;
      final bodyRotation = t.bodyAngle + pi / 2;
      final hatchOffset = Vector2(
        -sin(bodyRotation) * bodyHeight * hatchOffsetYRatio,
        cos(bodyRotation) * bodyHeight * hatchOffsetYRatio,
      );
      final turretPivotY = turretHeight * 0.60;
      final turretRect = Rect.fromLTWH(-turretWidth / 2, -turretPivotY, turretWidth, turretHeight);
      canvas.save();
      canvas.translate(hatchOffset.x, hatchOffset.y);
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        thirteenthBotTurretSprite,
        Rect.fromLTWH(0, 0, thirteenthBotTurretSprite.width.toDouble(), thirteenthBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesTwelfthSkin && twelfthBotFrames.isNotEmpty) {
      final sprite = twelfthBotFrames[t.twelfthFrameIndex.clamp(0, twelfthBotFrames.length - 1).toInt()];
      final bodyHeight = t.radius * 4.0;
      final bodyWidth = bodyHeight * sprite.width / sprite.height;
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        sprite,
        Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    // السكن الحادي عشر: مخلوق متحرك بأربعة أنابيب إطلاق على ظهره.
    } else if (t.usesEleventhSkin && eleventhBotFrames.isNotEmpty) {
      final sprite = eleventhBotFrames[t.eleventhFrameIndex.clamp(0, eleventhBotFrames.length - 1).toInt()];
      final bodyHeight = t.radius * 4.0;
      final bodyWidth = bodyHeight * sprite.width / sprite.height;
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        sprite,
        Rect.fromLTWH(0, 0, sprite.width.toDouble(), sprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    // السكن العاشر: جسم مدرع مع برج صاروخي مستقل يدور من مركز الحلقة المثبتة بفتحة الجسم.
    } else if (t.usesTenthSkin) {
      final bodyWidth = t.radius * 2.55;
      final bodyHeight = t.radius * 3.40;
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        tenthBotBodySprite,
        Rect.fromLTWH(0, 0, tenthBotBodySprite.width.toDouble(), tenthBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final turretHeight = t.radius * 3.15;
      final turretWidth = turretHeight * (tenthBotTurretSprite.width / tenthBotTurretSprite.height);
      // مركز الحلقة الدائرية أسفل البرج يثبت تماماً فوق فتحة جسم البوت العاشر.
      final turretPivotY = turretHeight * 0.70;
      final turretRect = Rect.fromLTWH(-turretWidth / 2, -turretPivotY, turretWidth, turretHeight);
      canvas.save();
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        tenthBotTurretSprite,
        Rect.fromLTWH(0, 0, tenthBotTurretSprite.width.toDouble(), tenthBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    // السكن التاسع: عقرب حربي من الأعلى؛ لا يتحرك ذيله إلا أثناء الإطلاق.
    } else if (t.usesNinthSkin && ninthBotFrames.isNotEmpty) {
      final frameIndex = t.ninthFrameIndex.clamp(0, ninthBotFrames.length - 1).toInt();
      final scorpionSprite = ninthBotFrames[frameIndex];
      final spriteSize = t.radius * 3.8;
      final scorpionRect = Rect.fromCenter(
        center: Offset.zero,
        width: spriteSize,
        height: spriteSize,
      );
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        scorpionSprite,
        Rect.fromLTWH(0, 0, scorpionSprite.width.toDouble(), scorpionSprite.height.toDouble()),
        scorpionRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    // السكن الثامن: عنكبوت حربي متحرك من الأعلى، مع دوران جسمه باتجاه الهدف.
    } else if (t.usesEighthSkin && eighthBotWalkFrames.isNotEmpty) {
      final spiderSprite = eighthBotWalkFrames[t.eighthFrameIndex];
      final bodyHeight = t.radius * 3.8;
      final bodyWidth = bodyHeight * spiderSprite.width / spiderSprite.height;
      final spiderRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle - pi / 2);
      canvas.drawImageRect(
        spiderSprite,
        Rect.fromLTWH(0, 0, spiderSprite.width.toDouble(), spiderSprite.height.toDouble()),
        spiderRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesSeventhSkin) {
      final bodySprite = t.seventhEyesClosed ? seventhBotBodyClosedSprite : seventhBotBodySprite;
      final turretSprite = t.seventhEyesClosed ? seventhBotTurretClosedSprite : seventhBotTurretSprite;
      final bodyWidth = t.radius * 2.55;
      final bodyHeight = t.radius * 3.40;
      final bodyRect = Rect.fromCenter(center: Offset.zero, width: bodyWidth, height: bodyHeight);
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(bodySprite, Rect.fromLTWH(0, 0, bodySprite.width.toDouble(), bodySprite.height.toDouble()), bodyRect, Paint()..filterQuality = FilterQuality.high);
      canvas.restore();

      final turretHeight = t.radius * 3.35;
      final turretWidth = turretHeight * (turretSprite.width / turretSprite.height);
      // محور الدوران عند مركز قاعدة البرج الفعلية في الصورة، وليس أسفلها.
      final turretPivotY = turretHeight * 0.60;
      final turretRect = Rect.fromLTWH(-turretWidth / 2, -turretPivotY, turretWidth, turretHeight);
      canvas.save();
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(turretSprite, Rect.fromLTWH(0, 0, turretSprite.width.toDouble(), turretSprite.height.toDouble()), turretRect, Paint()..filterQuality = FilterQuality.high);
      canvas.restore();
    } else if (t.usesSixthSkin) {
      final bodySprite = t.sixthEyesClosed ? sixthBotBodyClosedSprite : sixthBotBodySprite;
      final turretSprite = t.sixthEyesClosed ? sixthBotTurretClosedSprite : sixthBotTurretSprite;
      final bodyWidth = t.radius * 2.55;
      final bodyHeight = t.radius * 3.40;
      final bodyRect = Rect.fromCenter(
        center: Offset.zero,
        width: bodyWidth,
        height: bodyHeight,
      );
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        bodySprite,
        Rect.fromLTWH(0, 0, bodySprite.width.toDouble(), bodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final turretHeight = t.radius * 3.35;
      final turretWidth = turretHeight *
          (turretSprite.width / turretSprite.height);
      // نقطة دوران البرج عند مركز قاعدة السكن أسفل صورة المدفع؛
      // تثبيتها على مركز فتحة الجسم يمنع ظهور فتحة القاعدة أثناء الدوران.
      final turretPivotY = turretHeight * 0.70;
      final turretRect = Rect.fromLTWH(
        -turretWidth / 2,
        -turretPivotY,
        turretWidth,
        turretHeight,
      );
      canvas.save();
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        turretSprite,
        Rect.fromLTWH(0, 0, turretSprite.width.toDouble(), turretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesFifthSkin) {
      // جسم السكن الخامس عمودي، وفتحة البرج تقع أسفل مركز الصورة بقليل.
      // نرسم الجسم بحجمه المتناسب، ثم نثبت قاعدة البرج على مركز الفتحة
      // نفسها. محور الدوران عند نهاية قاعدة البرج، وليس عند منتصف المدفع.
      final bodyWidth = t.radius * 2.55;
      final bodyHeight = t.radius * 3.40;
      final bodyRect = Rect.fromCenter(
        center: Offset.zero,
        width: bodyWidth,
        height: bodyHeight,
      );
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        fifthBotBodySprite,
        Rect.fromLTWH(0, 0, fifthBotBodySprite.width.toDouble(), fifthBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final turretHeight = t.radius * 2.90;
      final turretWidth = turretHeight *
          (fifthBotTurretSprite.width / fifthBotTurretSprite.height);
      // مركز قاعدة البرج الدائرية في صورة السكن يقع عند 70% من ارتفاعها.
      // نجعل هذه النقطة نفسها فوق مركز فتحة جسم الدبابة، بلا إزاحة.
      final turretPivotY = turretHeight * 0.70;
      final turretRect = Rect.fromLTWH(
        -turretWidth / 2,
        -turretPivotY,
        turretWidth,
        turretHeight,
      );
      canvas.save();
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        fifthBotTurretSprite,
        Rect.fromLTWH(0, 0, fifthBotTurretSprite.width.toDouble(), fifthBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesFourthSkin) {
      final bodyWidth = t.radius * 2.55;
      final bodyHeight = t.radius * 3.40;
      final bodyRect = Rect.fromCenter(
        center: Offset.zero,
        width: bodyWidth,
        height: bodyHeight,
      );
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        fourthBotBodySprite,
        Rect.fromLTWH(0, 0, fourthBotBodySprite.width.toDouble(), fourthBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      // محور دوران البرج عند مركز حلقته الدائرية (داخل الصورة قرب 80%
      // من ارتفاعها)، وليس عند حافتها السفلية؛ بذلك تبقى القاعدة فوق فتحة
      // الجسم وتغطيها أثناء دوران الفوهة.
      // تكبير بسيط للفوهة فقط مع الحفاظ على نسبة أبعاد الصورة الأصلية.
      final turretHeight = t.radius * 3.15;
      final turretWidth = turretHeight *
          (fourthBotTurretSprite.width / fourthBotTurretSprite.height);
      final turretPivotY = turretHeight * 0.80;
      final turretRect = Rect.fromLTWH(
        -turretWidth / 2,
        -turretPivotY,
        turretWidth,
        turretHeight,
      );
      canvas.save();
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        fourthBotTurretSprite,
        Rect.fromLTWH(0, 0, fourthBotTurretSprite.width.toDouble(), fourthBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.usesThirdSkin) {
      final bodyWidth = t.radius * 2.55;
      final bodyHeight = t.radius * 3.35;
      final bodyRect = Rect.fromCenter(
        center: Offset.zero,
        width: bodyWidth,
        height: bodyHeight,
      );
      canvas.save();
      canvas.rotate(t.bodyAngle + pi / 2);
      canvas.drawImageRect(
        thirdBotBodySprite,
        Rect.fromLTWH(0, 0, thirdBotBodySprite.width.toDouble(), thirdBotBodySprite.height.toDouble()),
        bodyRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      // قاعدة البرج تقع أسفل صورة البرج؛ نثبتها على مركز حلقة التثبيت،
      // ونحافظ على نسبة أبعاد الصورة حتى لا تنضغط الفوهة أو تنحرف.
      final turretHeight = t.radius * 4.6;
      final turretWidth = turretHeight * 0.75; // النسبة الأصلية للصورة حتى تبقى الفوهة والبرج دون تشويه.
      final turretPivotY = turretHeight * 0.70;
      final turretRect = Rect.fromLTWH(
        -turretWidth / 2,
        -turretPivotY,
        turretWidth,
        turretHeight,
      );
      canvas.save();
      canvas.rotate(t.turretAngle + pi / 2);
      canvas.drawImageRect(
        thirdBotTurretSprite,
        Rect.fromLTWH(0, 0, thirdBotTurretSprite.width.toDouble(), thirdBotTurretSprite.height.toDouble()),
        turretRect,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();
    } else if (t.isPlayer || t.usesPlayerSkin || t.usesSecondSkin) {
      final spriteSize = t.radius * 3.25;
      final bodySprite = t.usesSecondSkin ? secondBotBodySprite : playerBodySprite;
      final turretSprite = t.usesSecondSkin ? secondBotTurretSprite : playerTurretSprite;
      final sourceBody = Rect.fromLTWH(
        0, 0,
        bodySprite.width.toDouble(),
        bodySprite.height.toDouble(),
      );
      final destination = Rect.fromCenter(
        center: Offset.zero,
        width: spriteSize,
        height: spriteSize,
      );

      canvas.save();
      canvas.rotate(t.bodyAngle);
      canvas.drawImageRect(
        bodySprite,
        sourceBody,
        destination,
        Paint()..filterQuality = FilterQuality.high,
      );
      canvas.restore();

      final sourceTurret = Rect.fromLTWH(
        0, 0,
        turretSprite.width.toDouble(),
        turretSprite.height.toDouble(),
      );
      canvas.save();
      // صورة برج السكن الأول غير متمركزة: مركز القاعدة الدائرية عند
      // 35.2% تقريباً من عرض الصورة، بينما فتحة جسم الدبابة في المنتصف.
      // لذلك نزيح صورة البرج محلياً باتجاه الفوهة قبل رسمها، بعد تدويرها،
      // حتى يبقى مركز القاعدة فوق فتحة الجسم مهما دار المدفع.
      canvas.rotate(t.turretAngle);
      if (t.isPlayer || t.usesPlayerSkin) {
        final basePivotOffset = spriteSize * 0.1484;
        final turretWithCenteredBase = Rect.fromCenter(
          center: Offset(basePivotOffset, 0),
          width: spriteSize,
          height: spriteSize,
        );
        canvas.drawImageRect(
          turretSprite,
          sourceTurret,
          turretWithCenteredBase,
          Paint()..filterQuality = FilterQuality.high,
        );
      } else {
        canvas.drawImageRect(
          turretSprite,
          sourceTurret,
          destination,
          Paint()..filterQuality = FilterQuality.high,
        );
      }
      canvas.restore();
    } else {
      // بقية البوتات تحتفظ بشكلها وألوانها المستقلة لتخصيص سكن لكل دبابة لاحقاً.
      canvas.save();
      canvas.rotate(t.bodyAngle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: t.radius * 1.9,
            height: t.radius * 1.5,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = t.color,
      );
      canvas.restore();

      canvas.save();
      canvas.rotate(t.turretAngle);
      canvas.drawRect(
        Rect.fromLTWH(0, -4, t.radius * 1.35, 8),
        Paint()..color = const Color(0xFFE2E8F0),
      );
      canvas.drawCircle(
        Offset.zero,
        t.radius * 0.52,
        Paint()..color = t.color.withOpacity(0.9),
      );
      canvas.restore();
    }

    // شريط الصحة
    final hpRatio = (t.hp / t.maxHp).clamp(0.0, 1.0);
    canvas.drawRect(
      Rect.fromLTWH(-t.radius, -t.radius - 14, t.radius * 2, 5),
      Paint()..color = Colors.black54,
    );
    canvas.drawRect(
      Rect.fromLTWH(-t.radius, -t.radius - 14, t.radius * 2 * hpRatio, 5),
      Paint()..color = hpRatio > 0.4 ? Colors.greenAccent : Colors.redAccent,
    );

    canvas.restore();
  }

  void _drawHud(Canvas canvas) {
    final tp = TextPainter(
      text: TextSpan(
        text: gameOver
            ? 'تم تدميرك! القتلى: $kills — اضغط لإعادة اللعب'
            : 'الكتلة: ${player.mass.toInt()} | القتلى: $kills',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          backgroundColor: Color(0x88000000),
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(canvas, const Offset(16, 16));
  }
}
