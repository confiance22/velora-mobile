import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_type.dart';

/// Maps a bike from the API onto the bundled Blender renders.
///
/// The fleet is rendered from one VELORA model in three silhouettes
/// (`city`, `mountain`, `electric`) and three paint finishes (`sky`,
/// `glacier`, `onyx`). Renders live in
/// `assets/images/bikes/<silhouette>_<finish>_<angle>.webp`.
class BikeArt {
  const BikeArt._();

  /// The only camera angles shipped with the render set.
  static const List<String> angles = <String>['front', 'side'];

  static const List<String> finishes = <String>['sky', 'glacier', 'onyx'];

  static const Map<String, int> _finishRgb = <String, int>{
    'sky': 0x5CC8FF,
    'glacier': 0xEEF7FF,
    'onyx': 0x05080B,
  };

  /// Backend bikes are distinguished by type, not by marketing name: every
  /// city bike uses the city render, and so on.
  static String variantFor(String name, BikeType type) => switch (type) {
    BikeType.mountain => 'mountain',
    BikeType.electric => 'electric',
    BikeType.city => 'city',
  };

  /// Snaps an arbitrary backend paint hex to the closest rendered finish.
  static String colourNameFor(String? hex) {
    final value = _parseHex(hex);
    if (value == null) return 'sky';
    var best = finishes.first;
    var bestDistance = _distanceSquared(value, _finishRgb[best]!);
    for (final finish in finishes.skip(1)) {
      final distance = _distanceSquared(value, _finishRgb[finish]!);
      if (distance < bestDistance) {
        best = finish;
        bestDistance = distance;
      }
    }
    return best;
  }

  static List<String> coloursFor(String variant) => finishes;

  /// Resolves the render for [bike], falling back to the type's sky finish.
  static String assetFor(
    Bike bike, {
    String? colourHex,
    String angle = 'front',
  }) {
    final variant = variantFor(bike.name, bike.bikeType);
    final finish = colourNameFor(colourHex ?? bike.palette.firstOrNull);
    final view = angles.contains(angle) ? angle : angles.first;
    return 'assets/images/bikes/${variant}_${finish}_$view.webp';
  }

  static int? _parseHex(String? hex) {
    if (hex == null) return null;
    var value = hex.trim().replaceFirst('#', '');
    if (value.length == 8) value = value.substring(2);
    if (value.length != 6) return null;
    return int.tryParse(value, radix: 16);
  }

  static int _distanceSquared(int a, int b) {
    final dr = ((a >> 16) & 0xFF) - ((b >> 16) & 0xFF);
    final dg = ((a >> 8) & 0xFF) - ((b >> 8) & 0xFF);
    final db = (a & 0xFF) - (b & 0xFF);
    return dr * dr + dg * dg + db * db;
  }
}

extension BikeArtX on Bike {
  String heroAsset({String? colourHex}) =>
      BikeArt.assetFor(this, colourHex: colourHex);

  String detailAsset(String angle, {String? colourHex}) =>
      BikeArt.assetFor(this, colourHex: colourHex, angle: angle);
}

extension _FirstOrNull on List<String> {
  String? get firstOrNull => isEmpty ? null : first;
}
