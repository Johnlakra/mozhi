import 'package:dio/dio.dart';

import '../../../data/repositories/pack_repository.dart';
import '../audio/network_status.dart';

/// dio + connectivity_plus implementation of [PackDownloader]. Lives in
/// `core/services` so `lib/data` (the offline core) has no network imports;
/// injected into [PackRepository] by `packRepositoryProvider`.
///
/// Only the pack store calls it (index refresh, downloads) — Home, Learn,
/// Review and Grow never trigger a request.
class DioPackDownloader implements PackDownloader {
  DioPackDownloader({this._dio, this._network});

  Dio? _dio;
  NetworkStatus? _network;

  Dio get dio => _dio ??= Dio(
    BaseOptions(connectTimeout: const Duration(seconds: 5), receiveTimeout: const Duration(seconds: 60)),
  );

  /// Lazily created, so building the repository never touches a plugin.
  NetworkStatus get network => _network ??= ConnectivityNetworkStatus();

  static const _tooLarge = 'too large';

  @override
  Future<bool> isOnline() async {
    try {
      return await network.isOnline();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> fetchText(String url, {required Duration timeout}) async {
    final res = await dio.get<String>(
      url,
      options: Options(responseType: ResponseType.plain, receiveTimeout: timeout),
    );
    return res.data ?? '';
  }

  @override
  Future<List<int>> fetchBytes(
    String url, {
    required int maxBytes,
    void Function(int received, int total)? onProgress,
    PackCancelToken? cancelToken,
  }) async {
    final token = CancelToken();
    if (cancelToken != null) {
      if (cancelToken.isCancelled) throw const PackException(PackErrorKind.cancelled);
      cancelToken.whenCancelled.then((_) {
        if (!token.isCancelled) token.cancel('paused');
      });
    }
    try {
      final res = await dio.get<List<int>>(
        url,
        cancelToken: token,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: (received, total) {
          if (total > maxBytes || received > maxBytes) token.cancel(_tooLarge);
          onProgress?.call(received, total);
        },
      );
      return res.data ?? const [];
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        throw PackException(e.error == _tooLarge ? PackErrorKind.tooLarge : PackErrorKind.cancelled);
      }
      throw PackException(PackErrorKind.network, '${e.type}');
    }
  }
}
