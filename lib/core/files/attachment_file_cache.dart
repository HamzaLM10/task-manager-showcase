import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import 'viewable_file.dart';

/// ينزّل الملفات إلى مجلد مؤقت مرة واحدة ثم يعيد استعمالها، فتُفتح الصور
/// وملفات PDF والفيديو من الجهاز بدل إعادة تنزيلها في كل مرة.
///
/// رابط الملف قد يكون على خادم الـ API نفسه (يحتاج ترويسة Authorization)
/// أو على تخزين خارجي برابط موقّع (يرفض ترويسة غريبة)، لذلك نرسل الـ token
/// فقط إذا كان المضيف هو مضيف الـ API.
class AttachmentFileCache {
  AttachmentFileCache({
    required Dio authorizedDio,
    required Dio plainDio,
    required String apiHost,
  })  : _authorizedDio = authorizedDio,
        _plainDio = plainDio,
        _apiHost = apiHost;

  final Dio _authorizedDio;
  final Dio _plainDio;
  final String _apiHost;

  /// طلبات جارية، حتى لا يُنزَّل الملف مرتين إذا طلبه موضعان معاً.
  final Map<String, Future<File>> _inFlight = {};

  /// يعيد الملف المحلي، وينزّله إن لم يكن موجوداً. [onProgress] يُستدعى
  /// بالبايتات المستلمة والإجمالي (الإجمالي سالب إن لم يُعرف).
  Future<File> fetch(
    ViewableFile file, {
    void Function(int received, int total)? onProgress,
  }) {
    final existing = _inFlight[file.url];
    if (existing != null) {
      return existing;
    }
    final future = _download(file, onProgress).whenComplete(() {
      _inFlight.remove(file.url);
    });
    _inFlight[file.url] = future;
    return future;
  }

  Future<File> _download(
    ViewableFile file,
    void Function(int received, int total)? onProgress,
  ) async {
    final root = await getTemporaryDirectory();
    final folder = Directory('${root.path}/attachments');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final target = File('${folder.path}/${_hash(file.url)}_${_safeName(file)}');
    if (await target.exists() && await target.length() > 0) {
      return target;
    }

    // نكتب في ملف جزئي ثم نعيد تسميته، فلا يبقى ملف نصف منزّل يبدو سليماً.
    final partial = File('${target.path}.part');
    final host = Uri.tryParse(file.url)?.host;
    final dio = host == _apiHost ? _authorizedDio : _plainDio;

    await dio.download(
      file.url,
      partial.path,
      onReceiveProgress: onProgress,
      options: Options(headers: const {'Accept': '*/*'}),
    );
    return partial.rename(target.path);
  }

  /// FNV-1a: ثابت بين مرات التشغيل (على عكس hashCode) فيعاد استعمال الملف.
  String _hash(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }

  String _safeName(ViewableFile file) {
    final cleaned = file.name.replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '_');
    return cleaned.isEmpty ? 'file' : cleaned;
  }
}
