import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CloudinaryCacheManager {
  CloudinaryCacheManager._();

  static const _cacheKey = 'bblr_cloudinary_media_cache';

  static final CacheManager instance = CacheManager(
    Config(
      _cacheKey,
      stalePeriod: const Duration(days: 90),
      maxNrOfCacheObjects: 300,
      repo: JsonCacheInfoRepository(databaseName: _cacheKey),
      fileService: HttpFileService(),
    ),
  );

  static Future<File?> getCachedFile(String url) async {
    final fileInfo = await instance.getFileFromCache(url);
    return fileInfo?.file;
  }

  static Future<File> downloadAndCache(String url) async {
    final fileInfo = await instance.downloadFile(url, key: url);
    return fileInfo.file;
  }
}
