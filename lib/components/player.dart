import 'package:flame/components.dart';
import 'package:flutter/services.dart';
import '../game/game1.dart';

enum PlayerState {
  idleDown,
  idleUp,
  idleRight,
  idleLeft,
  idleRightDown,
  idleRightUp,
  idleLeftDown,
  idleLeftUp,
  walkingDown,
  walkingUp,
  walkingRight,
  walkingLeft,
  walkingRightDown,
  walkingRightUp,
  walkingLeftDown,
  walkingLeftUp,
  actionDown,
  actionUp,
  actionRight,
  actionLeft,
  actionRightDown,
  actionRightUp,
  actionLeftDown,
  actionLeftUp,
}

class Player extends SpriteAnimationGroupComponent<PlayerState>
    with KeyboardHandler, HasGameReference<Game1> {
  // Ajuste esse tamanho para o tamanho final que quer que o player apareça na tela
  // Manteremos a proporção de 48x64 -> 64x85 aproximadamente
  Player() : super(size: Vector2(48, 64), anchor: Anchor.center);

  static const double speed = 150.0;
  Vector2 velocity = Vector2.zero();
  PlayerState lastDirection = PlayerState.idleDown;
  bool isPerformingAction = false;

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
        textureSize: Vector2(48, 64), // Tamanho real de cada quadro
        loop: loop,
      ),
    );
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Mapeando a matriz baseada na sua imagem usando SpriteAnimation.fromFrameData
    animations = {
      PlayerState.idleDown: await loadAnim('character/Idle/idle_down.png', 8),
      PlayerState.idleUp: await loadAnim('character/Idle/idle_up.png', 8),
      PlayerState.idleRight: await loadAnim(
        'character/Idle/idle_right_down.png',
        8,
      ), // Reusing RightDown
      PlayerState.idleLeft: await loadAnim(
        'character/Idle/idle_left_down.png',
        8,
      ), // Reusing LeftDown
      PlayerState.idleRightDown: await loadAnim(
        'character/Idle/idle_right_down.png',
        8,
      ),
      PlayerState.idleRightUp: await loadAnim(
        'character/Idle/idle_right_up.png',
        8,
      ),
      PlayerState.idleLeftDown: await loadAnim(
        'character/Idle/idle_left_down.png',
        8,
      ),
      PlayerState.idleLeftUp: await loadAnim(
        'character/Idle/idle_left_up.png',
        8,
      ),

      PlayerState.walkingDown: await loadAnim(
        'character/Walk/walk_down.png',
        8,
      ),
      PlayerState.walkingUp: await loadAnim('character/Walk/walk_up.png', 8),
      PlayerState.walkingRight: await loadAnim(
        'character/Walk/walk_right_down.png',
        8,
      ), // Reusing RightDown
      PlayerState.walkingLeft: await loadAnim(
        'character/Walk/walk_left_down.png',
        8,
      ), // Reusing LeftDown
      PlayerState.walkingRightDown: await loadAnim(
        'character/Walk/walk_right_down.png',
        8,
      ),
      PlayerState.walkingRightUp: await loadAnim(
        'character/Walk/walk_right_up.png',
        8,
      ),
      PlayerState.walkingLeftDown: await loadAnim(
        'character/Walk/walk_left_down.png',
        8,
      ),
      PlayerState.walkingLeftUp: await loadAnim(
        'character/Walk/walk_left_up.png',
        8,
      ),

      // 8 frames para animação de pulo (Action)
      PlayerState.actionDown: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Down.png',
        8,
        stepTime: 0.1,
        loop: false,
      ),
      PlayerState.actionUp: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Up.png',
        8,
        stepTime: 0.1,
        loop: false,
      ),
      PlayerState.actionRight: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Right_Down.png',
        8,
        stepTime: 0.1,
        loop: false,
      ), // Reusing RightDown
      PlayerState.actionLeft: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Left_Down.png',
        8,
        stepTime: 0.1,
        loop: false,
      ), // Reusing LeftDown
      PlayerState.actionRightDown: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Right_Down.png',
        8,
        stepTime: 0.1,
        loop: false,
      ),
      PlayerState.actionRightUp: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Right_Up.png',
        8,
        stepTime: 0.1,
        loop: false,
      ),
      PlayerState.actionLeftDown: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Left_Down.png',
        8,
        stepTime: 0.1,
        loop: false,
      ),
      PlayerState.actionLeftUp: await loadAnim(
        'character/Jump - NEW/Normal/Jump_Left_Up.png',
        8,
        stepTime: 0.1,
        loop: false,
      ),
    };

    current = PlayerState.idleDown;
  }

  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    velocity.setZero();

    if (keysPressed.contains(LogicalKeyboardKey.space)) {
      if (!isPerformingAction) {
        isPerformingAction = true;

        // Determina a direção da ação baseada na última direção
        switch (lastDirection) {
          case PlayerState.idleUp:
          case PlayerState.walkingUp:
          case PlayerState.actionUp:
            current = PlayerState.actionUp;
            lastDirection = PlayerState.idleUp;
            break;
          case PlayerState.idleRightUp:
          case PlayerState.walkingRightUp:
          case PlayerState.actionRightUp:
            current = PlayerState.actionRightUp;
            lastDirection = PlayerState.idleRightUp;
            break;
          case PlayerState.idleLeftUp:
          case PlayerState.walkingLeftUp:
          case PlayerState.actionLeftUp:
            current = PlayerState.actionLeftUp;
            lastDirection = PlayerState.idleLeftUp;
            break;
          case PlayerState.idleRight:
          case PlayerState.walkingRight:
          case PlayerState.actionRight:
            current = PlayerState.actionRight;
            lastDirection = PlayerState.idleRight;
            break;
          case PlayerState.idleLeft:
          case PlayerState.walkingLeft:
          case PlayerState.actionLeft:
            current = PlayerState.actionLeft;
            lastDirection = PlayerState.idleLeft;
            break;
          case PlayerState.idleRightDown:
          case PlayerState.walkingRightDown:
          case PlayerState.actionRightDown:
            current = PlayerState.actionRightDown;
            lastDirection = PlayerState.idleRightDown;
            break;
          case PlayerState.idleLeftDown:
          case PlayerState.walkingLeftDown:
          case PlayerState.actionLeftDown:
            current = PlayerState.actionLeftDown;
            lastDirection = PlayerState.idleLeftDown;
            break;
          default:
            current = PlayerState.actionDown;
            lastDirection = PlayerState.idleDown;
            break;
        }
      }
    }

    if (!isPerformingAction) {
      if (keysPressed.contains(LogicalKeyboardKey.keyA) ||
          keysPressed.contains(LogicalKeyboardKey.arrowLeft)) {
        velocity.x = -1;
      } else if (keysPressed.contains(LogicalKeyboardKey.keyD) ||
          keysPressed.contains(LogicalKeyboardKey.arrowRight)) {
        velocity.x = 1;
      }

      if (keysPressed.contains(LogicalKeyboardKey.keyW) ||
          keysPressed.contains(LogicalKeyboardKey.arrowUp)) {
        velocity.y = -1;
      } else if (keysPressed.contains(LogicalKeyboardKey.keyS) ||
          keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
        velocity.y = 1;
      }
    }

    return super.onKeyEvent(event, keysPressed);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (isPerformingAction) {
      final ticker = animationTickers?[current];
      if (ticker != null && ticker.done()) {
        isPerformingAction = false;
        current = lastDirection;
        ticker.reset(); // Prepara a animação para a próxima vez
      }
      return; // Trava o movimento enquanto faz a animação
    }

    if (!velocity.isZero()) {
      position += velocity.normalized() * speed * dt;

      final mapSize = game.mapComponent.size;
      position.x = position.x.clamp(size.x / 2, mapSize.x - size.x / 2);
      position.y = position.y.clamp(size.y / 2, mapSize.y - size.y / 2);

      // Garantindo que a imagem não esteja rotacionada caso estejamos em transição
      if (isFlippedHorizontally) {
        flipHorizontally();
      }

      // Checa direções combinadas sem espelhar imagem (já temos todas desenhadas)
      if (velocity.x > 0 && velocity.y < 0) {
        current = PlayerState.walkingRightUp;
        lastDirection = PlayerState.idleRightUp;
      } else if (velocity.x > 0 && velocity.y > 0) {
        current = PlayerState.walkingRightDown;
        lastDirection = PlayerState.idleRightDown;
      } else if (velocity.x < 0 && velocity.y < 0) {
        current = PlayerState.walkingLeftUp;
        lastDirection = PlayerState.idleLeftUp;
      } else if (velocity.x < 0 && velocity.y > 0) {
        current = PlayerState.walkingLeftDown;
        lastDirection = PlayerState.idleLeftDown;
      }
      // Movimento apenas Horizontal (Usando estados puros)
      else if (velocity.x > 0) {
        current = PlayerState.walkingRight;
        lastDirection = PlayerState.idleRight;
      } else if (velocity.x < 0) {
        current = PlayerState.walkingLeft;
        lastDirection = PlayerState.idleLeft;
      }
      // Movimento apenas Vertical
      else if (velocity.y > 0) {
        current = PlayerState.walkingDown;
        lastDirection = PlayerState.idleDown;
      } else if (velocity.y < 0) {
        current = PlayerState.walkingUp;
        lastDirection = PlayerState.idleUp;
      }
    } else {
      current = lastDirection;
    }
  }
}
