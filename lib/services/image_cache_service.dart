import 'dart:typed_data';

import 'package:dio/dio.dart';

class ImageCacheService {
  static final ImageCacheService _instance = ImageCacheService._internal();
  factory ImageCacheService() => _instance;
  ImageCacheService._internal();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 2),
      receiveTimeout: const Duration(seconds: 2),
      headers: {'Cache-Control': 'max-age=3600'},
    ),
  );

  final Map<String, Uint8List> _memoryCache = {};
  final Set<String> _loadingImages = {};

  Future<Uint8List?> getEmployeeImage(String empcd) async {
    // Check memory cache first (fastest)
    if (_memoryCache.containsKey(empcd)) {
      print('✅ Image loaded from memory cache');
      return _memoryCache[empcd];
    }

    // Prevent multiple simultaneous requests for same image
    if (_loadingImages.contains(empcd)) {
      print('⏳ Image already loading, waiting...');
      await Future.delayed(const Duration(milliseconds: 100));
      return _memoryCache[empcd];
    }

    _loadingImages.add(empcd);

    try {
      final imageUrl =
          'https://ifayacapi.theworkpc.com/api/reports/whoami/$empcd';

      // Make fast API call
      final response = await _dio.get(imageUrl);

      if (response.statusCode == 200) {
        final data = response.data as List;

        if (data.isNotEmpty && data[0]['ImageStream'] != null) {
          final imageStream = data[0]['ImageStream'];

          if (imageStream['data'] != null) {
            // Convert to Uint8List efficiently
            final List<int> rawData = List<int>.from(imageStream['data']);
            final Uint8List imageData = Uint8List.fromList(rawData);

            // Store in memory cache
            _memoryCache[empcd] = imageData;

            // Limit cache size (keep last 20 images)
            if (_memoryCache.length > 20) {
              final keyToRemove = _memoryCache.keys.first;
              _memoryCache.remove(keyToRemove);
            }

            print('✅ Image loaded from network');
            return imageData;
          }
        }
      }
    } catch (e) {
      print('❌ Error loading image: $e');
    } finally {
      _loadingImages.remove(empcd);
    }

    return null;
  }

  void clearCache() {
    _memoryCache.clear();
    _loadingImages.clear();
  }
}
