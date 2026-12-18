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
  double life = 1.6;
  Bullet(this.pos, this.vel, this.fromPlayer, this.damage);
}

class Tank {
  String name;
  Vector2 pos;
  double radius;
  double mass; // يمثل النمو/الطاقة
  double bodyAngle = 0;
  double turretAngle = 0;
  // طور حركة حلقات الزنجيل أثناء سير الدبابة.
  double treadPhase = 0;
  double hp;
  double maxHp;
  double fireCooldown = 0;
  bool isPlayer;
  Color color;
  Vector2 aiTarget = Vector2.zero();
  double aiTimer = 0;

  Tank({
    required this.name,
    required this.pos,
    required this.isPlayer,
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
  static const double playerSightRange = 420;
  final List<Tank> bots = [];
  final List<Orb> orbs = [];
  final List<Bullet> bullets = [];

  Vector2? dragStart;
  Vector2 moveDir = Vector2.zero();
  int kills = 0;
  bool gameOver = false;

  @override
  Future<void> onLoad() async {
    playerBodySprite = await images.load('1797608707479.png');
    playerTurretSprite = await images.load('1797608712142.png');
    _resetGame();
  }

  void _resetGame() {
    bots.clear();
    orbs.clear();
    bullets.clear();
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

    for (int i = 0; i < 14; i++) {
      _spawnBot(i + 1);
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
    ];
    bots.add(
      Tank(
        name: 'Bot $idx',
        pos: Vector2(
          rng.nextDouble() * worldSize,
          rng.nextDouble() * worldSize,
        ),
        isPlayer: false,
        color: palette[idx % palette.length],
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
    _fire(player);
  }

  void _fire(Tank tank) {
    if (tank.fireCooldown > 0) return;
    tank.fireCooldown = tank.isPlayer ? 0.28 : 0.65;
    final dir = Vector2(cos(tank.turretAngle), sin(tank.turretAngle));
    final speed = 460.0;
    final spawnPos = tank.pos + dir * (tank.radius + 10);
    bullets.add(
      Bullet(
        spawnPos,
        dir * speed,
        tank.isPlayer,
        12 + tank.mass * 0.25,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (gameOver) return;

    // حركة اللاعب
    if (player.hp > 0) {
      player.fireCooldown = max(0, player.fireCooldown - dt);
      final speed = (220 - player.radius * 1.4).clamp(95, 220).toDouble();
      if (moveDir.length > 0.1) {
        player.pos += moveDir * speed * dt;
        player.bodyAngle = atan2(moveDir.y, moveDir.x);
        // تحريك نمط حلقات الزنجيل بسرعة مرتبطة بسرعة الدبابة.
        player.treadPhase = (player.treadPhase + speed * dt * 0.055) % 1.0;
      }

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
        final targetVector = visibleTarget.pos - player.pos;
        final desiredAngle = atan2(targetVector.y, targetVector.x);
        var angleDelta = (desiredAngle - player.turretAngle + pi) % (2 * pi) - pi;
        player.turretAngle += angleDelta.clamp(-3.8 * dt, 3.8 * dt).toDouble();
        if (nearestEnemyDistance <= playerSightRange) _fire(player);
      }
      _clampToWorld(player);
      _collectOrbs(player);
    }

    // تحديث البوتات
    for (final bot in bots) {
      bot.fireCooldown = max(0, bot.fireCooldown - dt);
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
      if (toTarget.length > 10) {
        final dir = toTarget.normalized();
        final speed = (180 - bot.radius * 1.2).clamp(80, 180).toDouble();
        bot.pos += dir * speed * dt;
        bot.bodyAngle = atan2(dir.y, dir.x);
      }

      // تصويب وإطلاق نار نحو اللاعب إذا قريب
      if (player.hp > 0) {
        final toPlayer = player.pos - bot.pos;
        final dist = toPlayer.length;
        if (dist < 420) {
          bot.turretAngle = atan2(toPlayer.y, toPlayer.x);
          if (dist < 300) _fire(bot);
        } else {
          bot.turretAngle = bot.bodyAngle;
        }
      }

      _clampToWorld(bot);
      _collectOrbs(bot);
    }

    // تحديث الطلقات والتصادم
    for (int i = bullets.length - 1; i >= 0; i--) {
      final b = bullets[i];
      b.pos += b.vel * dt;
      b.life -= dt;
      if (b.life <= 0) {
        bullets.removeAt(i);
        continue;
      }

      bool hit = false;
      if (!b.fromPlayer && player.hp > 0) {
        if (b.pos.distanceTo(player.pos) < player.radius) {
          player.hp -= b.damage;
          hit = true;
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
            if (bot.hp <= 0) {
              _dropLoot(bot.pos, bot.mass);
              bots.removeAt(j);
              if (b.fromPlayer) kills++;
              _spawnBot(rng.nextInt(999) + 10);
            }
            break;
          }
        }
      }
      if (hit) bullets.removeAt(i);
    }

    while (orbs.length < 180) {
      _spawnOrb();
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

    // الطلقات
    for (final b in bullets) {
      canvas.drawCircle(
        Offset(b.pos.x, b.pos.y),
        5,
        Paint()
          ..color = b.fromPlayer ? const Color(0xFF4ADE80) : const Color(0xFFF97316),
      );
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

    if (t.isPlayer) {
      // جسم الدبابة يتحرك مع اتجاهها، والبرج يدور بصورة مستقلة نحو العدو.
      final spriteSize = t.radius * 3.25;
      final sourceBody = Rect.fromLTWH(0, 0, playerBodySprite.width.toDouble(), playerBodySprite.height.toDouble());
      final destination = Rect.fromCenter(center: Offset.zero, width: spriteSize, height: spriteSize);
      canvas.save();
      canvas.rotate(t.bodyAngle);
      canvas.drawImageRect(playerBodySprite, sourceBody, destination, Paint()..filterQuality = FilterQuality.high);
      _drawMovingTreads(canvas, spriteSize, t.treadPhase);
      canvas.restore();

      final sourceTurret = Rect.fromLTWH(0, 0, playerTurretSprite.width.toDouble(), playerTurretSprite.height.toDouble());
      canvas.save();
      canvas.rotate(t.turretAngle);
      canvas.drawImageRect(playerTurretSprite, sourceTurret, destination, Paint()..filterQuality = FilterQuality.high);
      canvas.restore();
    } else {
      // هيكل البوتات
      canvas.save();
      canvas.rotate(t.bodyAngle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: t.radius * 1.9, height: t.radius * 1.5),
          const Radius.circular(6),
        ),
        Paint()..color = t.color,
      );
      canvas.restore();

      // برج ومدفع البوتات
      canvas.save();
      canvas.rotate(t.turretAngle);
      canvas.drawRect(
        Rect.fromLTWH(0, -4, t.radius * 1.35, 8),
        Paint()..color = const Color(0xFFE2E8F0),
      );
      canvas.drawCircle(Offset.zero, t.radius * 0.52, Paint()..color = t.color.withOpacity(0.9));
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


  // تأثير بصري لحركة الزنجيل فوق صورة الهيكل الأصلية، دون الحاجة إلى صور إضافية.
  void _drawMovingTreads(Canvas canvas, double spriteSize, double phase) {
    final spacing = spriteSize * 0.105;
    final trackLength = spriteSize * 0.76;
    final trackWidth = spriteSize * 0.105;
    final startX = -trackLength / 2;
    final offset = phase * spacing;

    final treadPaint = Paint()
      ..color = const Color(0x99515A60)
      ..strokeWidth = max(1.2, spriteSize * 0.012)
      ..strokeCap = StrokeCap.round;

    final highlightPaint = Paint()
      ..color = const Color(0x667F898D)
      ..strokeWidth = max(0.8, spriteSize * 0.006)
      ..strokeCap = StrokeCap.round;

    for (final side in [-1.0, 1.0]) {
      final centerY = side * spriteSize * 0.295;
      for (int i = -1; i < 10; i++) {
        final x = startX + i * spacing + offset;
        if (x < -trackLength / 2 || x > trackLength / 2) continue;
        final top = Offset(x, centerY - trackWidth / 2);
        final bottom = Offset(x, centerY + trackWidth / 2);
        canvas.drawLine(top, bottom, treadPaint);
        canvas.drawLine(
          Offset(x + spriteSize * 0.012, centerY - trackWidth * 0.32),
          Offset(x + spriteSize * 0.012, centerY + trackWidth * 0.32),
          highlightPaint,
        );
      }
    }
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
