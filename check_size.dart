import 'dart:io';
import 'package:image/image.dart';

void main() {
  final files = ['lord_knight.png', 'male_heads.png', 'all_swords.png'];
  for (var f in files) {
    var file = File('assets/images/$f');
    if (!file.existsSync()) {
      print('$f: Not Found');
      continue;
    }
    final img = decodeImage(file.readAsBytesSync());
    print('$f: ${img?.width}x${img?.height}');
  }
}
