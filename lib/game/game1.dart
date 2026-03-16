import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:flutter/material.dart';
import '../components/player.dart';

class Game1 extends FlameGame with HasKeyboardHandlerComponents {
  late Player player;
  late TiledComponent mapComponent;

  @override
  Color backgroundColor() => const Color(0xFF1a1c2c);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    mapComponent = await TiledComponent.load('map.tmx', Vector2.all(16));
    world.add(mapComponent);

    player = Player()
      ..position = Vector2(mapComponent.size.x / 2, mapComponent.size.y / 2);

    world.add(player);
    camera.follow(player);
    camera.viewfinder.zoom = 5;
  }
}
