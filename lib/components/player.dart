import 'package:flame/components.dart';
import 'package:flame/sprite.dart';
import 'package:flutter/services.dart';
import '../game/game1.dart';

enum PlayerState {
  idleS,
  idleSE,
  idleSW,
  idleNW,
  idleNE,
  idleN,
  idleE,
  idleW,
  walkingDown,
  walkingUp,
  walkingRight,
  walkingLeft,
  dashDown,
  dashUp,
  dashRight,
  dashLeft,
  actionDown,
  actionUp,
  actionRight,
  actionLeft,
}

class Player extends SpriteAnimationGroupComponent<PlayerState>
    with KeyboardHandler, HasGameReference<Game1> {
  Player() : super(size: Vector2(128, 128), anchor: Anchor.bottomCenter);

  static const double baseSpeed = 150.0;
  static const double dashMultiplier = 2.5;
  double speed = baseSpeed;
  
  Vector2 velocity = Vector2.zero();
  PlayerState lastDirection = PlayerState.idleS;
  
  bool isPerformingAction = false;
  bool isDashing = false;

  Future<SpriteAnimation> loadAnim(
    String path,
    int frameCount, {
    double stepTime = 0.15,
    bool loop = true,
  }) async {
    final image = await game.images.load(path);
    return SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: frameCount,
        stepTime: stepTime,
        textureSize: Vector2(96, 80),
        loop: loop,
      ),
    );
  }

  Future<SpriteAnimation> loadSingleIdleFrame(String path, int frameIndex) async {
    final image = await game.images.load(path);
    final spriteSheet = SpriteSheet(image: image, srcSize: Vector2(128, 128));
    return SpriteAnimation.spriteList(
      [spriteSheet.getSprite(0, frameIndex)], 
      stepTime: double.infinity,
    );
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    animations = {
      // New 8-Directional IDLE
      PlayerState.idleS: await loadSingleIdleFrame('character2/Sprite-0001.png', 0),
      PlayerState.idleSE: await loadSingleIdleFrame('character2/Sprite-0001.png', 1),
      PlayerState.idleSW: await loadSingleIdleFrame('character2/Sprite-0001.png', 2),
      PlayerState.idleNW: await loadSingleIdleFrame('character2/Sprite-0001.png', 3),
      PlayerState.idleNE: await loadSingleIdleFrame('character2/Sprite-0001.png', 4),
      PlayerState.idleN: await loadSingleIdleFrame('character2/Sprite-0001.png', 5),
      PlayerState.idleE: await loadSingleIdleFrame('character2/Sprite-0001.png', 6),
      PlayerState.idleW: await loadSingleIdleFrame('character2/Sprite-0001.png', 7),

      // We will map old animations to idle states temporarily since user wants to test only idle now
      PlayerState.walkingDown: await loadSingleIdleFrame('character2/Sprite-0001.png', 0),
      PlayerState.walkingUp: await loadSingleIdleFrame('character2/Sprite-0001.png', 5),
      PlayerState.walkingRight: await loadSingleIdleFrame('character2/Sprite-0001.png', 6),
      PlayerState.walkingLeft: await loadSingleIdleFrame('character2/Sprite-0001.png', 7),

      PlayerState.dashDown: await loadSingleIdleFrame('character2/Sprite-0001.png', 0),
      PlayerState.dashUp: await loadSingleIdleFrame('character2/Sprite-0001.png', 5),
      PlayerState.dashRight: await loadSingleIdleFrame('character2/Sprite-0001.png', 6),
      PlayerState.dashLeft: await loadSingleIdleFrame('character2/Sprite-0001.png', 7),

      PlayerState.actionDown: await loadSingleIdleFrame('character2/Sprite-0001.png', 0),
      PlayerState.actionUp: await loadSingleIdleFrame('character2/Sprite-0001.png', 5),
      PlayerState.actionRight: await loadSingleIdleFrame('character2/Sprite-0001.png', 6),
      PlayerState.actionLeft: await loadSingleIdleFrame('character2/Sprite-0001.png', 7),
    };

    current = PlayerState.idleS;
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (isPerformingAction) return super.onKeyEvent(event, keysPressed);

    velocity.setZero();
    isDashing = keysPressed.contains(LogicalKeyboardKey.shiftLeft) || keysPressed.contains(LogicalKeyboardKey.shiftRight);
    speed = isDashing ? baseSpeed * dashMultiplier : baseSpeed;

    if (keysPressed.contains(LogicalKeyboardKey.space)) {
      isPerformingAction = true;
      current = PlayerState.actionDown; // Temp fallback
      return super.onKeyEvent(event, keysPressed);
    }

    if (keysPressed.contains(LogicalKeyboardKey.keyA) || keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
      velocity.x = -1;
    } else if (keysPressed.contains(LogicalKeyboardKey.keyD) || keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
      velocity.x = 1;
    }
    
    if (keysPressed.contains(LogicalKeyboardKey.keyW) || keysPressed.contains(LogicalKeyboardKey.arrowUp)) {
      velocity.y = -1;
    } else if (keysPressed.contains(LogicalKeyboardKey.keyS) || keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
      velocity.y = 1;
    }

    return super.onKeyEvent(event, keysPressed);
  }

  PlayerState _getIdleStateFromVelocity(Vector2 v, PlayerState currentLast) {
    if (v.x == 0 && v.y == 0) return currentLast;
    
    if (v.x > 0 && v.y > 0) return PlayerState.idleSE;
    if (v.x < 0 && v.y > 0) return PlayerState.idleSW;
    if (v.x < 0 && v.y < 0) return PlayerState.idleNW;
    if (v.x > 0 && v.y < 0) return PlayerState.idleNE;
    
    if (v.x > 0) return PlayerState.idleE;
    if (v.x < 0) return PlayerState.idleW;
    if (v.y > 0) return PlayerState.idleS;
    if (v.y < 0) return PlayerState.idleN;
    
    return currentLast;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPerformingAction) {
      final ticker = animationTickers?[current];
      if (ticker != null && ticker.done()) {
        isPerformingAction = false;
        current = lastDirection;
        ticker.reset();
      }
      return;
    }

    if (!velocity.isZero()) {
      position += velocity.normalized() * speed * dt;

      final mapSize = game.mapComponent.size;
      position.x = position.x.clamp(size.x / 2, mapSize.x - size.x / 2);
      position.y = position.y.clamp(size.y / 2, mapSize.y - size.y / 2);

      lastDirection = _getIdleStateFromVelocity(velocity, lastDirection);
      current = lastDirection; // Show idle sprite while walking since we don't have walk anims yet
    } else {
      current = lastDirection;
    }
  }
}
