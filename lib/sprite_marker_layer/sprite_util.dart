import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class SpriteUtil {
  SpriteUtil._();

  static final http.Client _httpClient = http.Client();

  static final Map<String, Future<ui.Image>> _networkImageCache = {};
  static final Map<String, Future<ui.Image>> _assetImageCache = {};

  /// Load an atlas image from an asset path.
  ///
  /// The decoded image is cached by [assetPath], so repeated requests
  /// for the same atlas do not reload or decode it.
  static Future<ui.Image> loadAtlasImageFromAssets(
    String assetPath,
  ) {
    return _assetImageCache.putIfAbsent(
      assetPath,
      () => _loadAtlasImageFromAssets(assetPath),
    );
  }

  static Future<ui.Image> _loadAtlasImageFromAssets(
    String assetPath,
  ) async {
    final ByteData data = await rootBundle.load(assetPath);

    // Use offsetInBytes/length rather than assuming the ByteData starts
    // at offset zero in its underlying buffer.
    final Uint8List bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    return _decodeImage(bytes);
  }

  /// Load an atlas image from a network URL.
  ///
  /// The decoded image is cached by [url], so repeated requests for the
  /// same atlas share the same Future and do not trigger multiple downloads.
  static Future<ui.Image> loadAtlasImageFromNetwork(
    String url,
  ) {
    return _networkImageCache.putIfAbsent(
      url,
      () => _loadAtlasImageFromNetwork(url),
    );
  }

  static Future<ui.Image> _loadAtlasImageFromNetwork(
    String url,
  ) async {
    final Uri uri = Uri.parse(url);

    final http.Response response = await _httpClient.get(uri);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Failed to load sprite atlas "$url": '
        'HTTP ${response.statusCode}',
      );
    }

    return _decodeImage(response.bodyBytes);
  }

  /// Decode encoded image bytes into a [ui.Image].
  static Future<ui.Image> _decodeImage(Uint8List bytes) async {
    final ui.ImmutableBuffer buffer =
        await ui.ImmutableBuffer.fromUint8List(bytes);

    try {
      final ui.ImageDescriptor descriptor =
          await ui.ImageDescriptor.encoded(buffer);

      try {
        final ui.Codec codec = await descriptor.instantiateCodec();

        try {
          final ui.FrameInfo frameInfo = await codec.getNextFrame();
          return frameInfo.image;
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } finally {
      buffer.dispose();
    }
  }

  /// Remove a network atlas from the cache.
  ///
  /// The image itself is disposed because [ui.Image] owns native resources.
  static void evictNetworkImage(String url) {
    final Future<ui.Image>? future = _networkImageCache.remove(url);

    future?.then((image) {
      image.dispose();
    });
  }

  /// Remove an asset atlas from the cache.
  static void evictAssetImage(String assetPath) {
    final Future<ui.Image>? future = _assetImageCache.remove(assetPath);

    future?.then((image) {
      image.dispose();
    });
  }

  /// Clear all cached network atlases.
  ///
  /// Cached [ui.Image] objects are disposed.
  static void clearNetworkCache() {
    final List<Future<ui.Image>> images =
        _networkImageCache.values.toList();

    _networkImageCache.clear();

    for (final Future<ui.Image> future in images) {
      future.then((image) {
        image.dispose();
      });
    }
  }

  /// Clear all cached asset atlases.
  ///
  /// Cached [ui.Image] objects are disposed.
  static void clearAssetCache() {
    final List<Future<ui.Image>> images =
        _assetImageCache.values.toList();

    _assetImageCache.clear();

    for (final Future<ui.Image> future in images) {
      future.then((image) {
        image.dispose();
      });
    }
  }

  /// Clear all cached atlases.
  static void clearCache() {
    clearNetworkCache();
    clearAssetCache();
  }

  /// Close the shared HTTP client.
  ///
  /// Call this only when the application/package is shutting down and
  /// you will no longer load network atlases.
  static void dispose() {
    _httpClient.close();

    clearNetworkCache();
    clearAssetCache();
  }
}