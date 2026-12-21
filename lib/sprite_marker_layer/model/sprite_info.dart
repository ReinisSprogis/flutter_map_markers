/// Information about a single sprite within a sprite atlas.
class SpriteInfo {
  /// Creates sprite information with position and size within an atlas.
  /// Creates sprite information with position and size within an atlas.
  ///
  /// If the sprite has not been trimmed, [sourceWidth] and [sourceHeight]
  /// default to [width] and [height], while [offsetX] and [offsetY]
  /// default to 0.
  const SpriteInfo({
    this.id,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    int? sourceWidth,
    int? sourceHeight,
    this.offsetX = 0,
    this.offsetY = 0,
  })  : sourceWidth = sourceWidth ?? width,
        sourceHeight = sourceHeight ?? height;
  
  final String? id;
  /// X position of the sprite within the atlas image.
  final int x;
  /// Y position of the sprite within the atlas image.
  final int y;

  /// Width of the sprite within the atlas image.
  final int width;

  /// Height of the sprite within the atlas image.
  final int height;

  /// Original untrimmed width of the sprite before packing.
  ///
  /// Defaults to [width] when the sprite is not trimmed.
  final int sourceWidth;

  /// Original untrimmed height of the sprite before packing.
  ///
  /// Defaults to [height] when the sprite is not trimmed.
  final int sourceHeight;

  /// X position of the trimmed rectangle inside the original image.
  final int offsetX;

  /// Y position of the trimmed rectangle inside the original image.
  final int offsetY;


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpriteInfo &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y &&
          width == other.width &&
          height == other.height &&
          id == other.id;

  @override
  int get hashCode =>
      x.hashCode ^ y.hashCode ^ width.hashCode ^ height.hashCode ^ (id?.hashCode ?? 0);

  @override
  String toString() =>
      'SpriteInfo(x: $x, y: $y, width: $width, height: $height, id: $id)';
}