import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/archive_document.dart';

/// استدعاءات الأرشيف الإلكتروني. تُرجع JSON خاماً.
class ArchiveRemoteDataSource {
  const ArchiveRemoteDataSource(this._client);

  final ApiClient _client;

  static const String _base = '/electronic-archive';
  static const int _perPage = 100;
  static const int _maxPages = 10;

  Future<List<Map<String, dynamic>>> fetchDocuments({
    String search = '',
  }) {
    final text = search.trim();
    return _fetchAll(
      '$_base/documents',
      query: {if (text.isNotEmpty) 'search': text},
    );
  }

  Future<List<Map<String, dynamic>>> fetchTrash() {
    return _fetchAll('$_base/documents/trash');
  }

  Future<List<Map<String, dynamic>>> _fetchAll(
    String path, {
    Map<String, dynamic> query = const {},
  }) async {
    final items = <Map<String, dynamic>>[];
    final seen = <Object?>{};
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        path,
        queryParameters: {...query, 'per_page': _perPage, 'page': page},
      );
      final data = response.data;
      if (data is! List) {
        throw const UnknownException();
      }
      for (final item in data.whereType<Map<String, dynamic>>()) {
        // dedupe بالـ id إن تجاهل السيرفر page.
        if (seen.add(item['id'])) {
          items.add(item);
        }
      }
      final pagination = response.pagination;
      if (pagination == null || !pagination.hasNextPage) {
        break;
      }
    }
    return items;
  }

  Future<Map<String, dynamic>> fetchDocument(int id) async {
    final response = await _client.get('$_base/documents/$id');
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> createDocument(
    ArchiveDocumentDraft draft,
  ) async {
    final path = draft.filePath;
    if (path == null) {
      throw const UnknownException();
    }
    final form = await _buildForm(draft, path);
    final response = await _client.post('$_base/documents', data: form);
    return _asMap(response.data);
  }

  /// بلا ملف جديد: PATCH بجسم JSON (null يمسح الحقل). مع ملف جديد: Laravel لا
  /// يقرأ multipart في PATCH حقيقي، فنرسل POST مع `_method=PATCH` كما يطلب
  /// الـ spec.
  Future<Map<String, dynamic>> updateDocument(
    int id,
    ArchiveDocumentDraft draft,
  ) async {
    final path = draft.filePath;
    if (path == null) {
      final response = await _client.patch(
        '$_base/documents/$id',
        data: _jsonBody(draft),
      );
      return _asMap(response.data);
    }
    final form = await _buildForm(draft, path, method: 'PATCH');
    final response = await _client.post('$_base/documents/$id', data: form);
    return _asMap(response.data);
  }

  Future<void> deleteDocument(int id) async {
    await _client.delete('$_base/documents/$id');
  }

  Future<Map<String, dynamic>> restoreDocument(int id) async {
    final response = await _client.post('$_base/documents/$id/restore');
    return _asMap(response.data);
  }

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    final response = await _client.get('$_base/categories');
    final data = response.data;
    if (data is! List) {
      throw const UnknownException();
    }
    return data.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createCategory(String name) async {
    final response = await _client.post(
      '$_base/categories',
      data: {'name': name},
    );
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> updateCategory(int id, String name) async {
    final response = await _client.patch(
      '$_base/categories/$id',
      data: {'name': name},
    );
    return _asMap(response.data);
  }

  Future<void> deleteCategory(int id) async {
    await _client.delete('$_base/categories/$id');
  }

  Map<String, dynamic> _jsonBody(ArchiveDocumentDraft draft) {
    final permanent = draft.isPermanent;
    final expires = draft.expiresOn;
    final issued = draft.issuedOn;
    return {
      'name': draft.name,
      'category_id': draft.categoryId,
      'reference_number': _nullIfEmpty(draft.referenceNumber),
      'issuing_authority': _nullIfEmpty(draft.issuingAuthority),
      'notes': _nullIfEmpty(draft.notes),
      'issued_on': issued == null ? null : _ymd(issued),
      'is_permanent': permanent,
      'expires_on': permanent || expires == null ? null : _ymd(expires),
      'notify_before_days': permanent ? null : draft.notifyBeforeDays,
    };
  }

  /// multipart: القيمة الفارغة تصل السيرفر null (ConvertEmptyStringsToNull)،
  /// والمنطقي يُرسل 1/0 لأن Laravel لا يقبل النص true/false.
  Future<FormData> _buildForm(
    ArchiveDocumentDraft draft,
    String filePath, {
    String? method,
  }) async {
    final permanent = draft.isPermanent;
    final expires = draft.expiresOn;
    final issued = draft.issuedOn;
    final isUpdate = method != null;

    final form = FormData();
    void add(String key, String? value) {
      if (value != null && value.trim().isNotEmpty) {
        form.fields.add(MapEntry(key, value));
      } else if (isUpdate) {
        form.fields.add(MapEntry(key, ''));
      }
    }

    if (method != null) {
      form.fields.add(MapEntry('_method', method));
    }
    form.fields
      ..add(MapEntry('name', draft.name))
      ..add(MapEntry('is_permanent', permanent ? '1' : '0'));
    add('category_id', draft.categoryId?.toString());
    add('reference_number', draft.referenceNumber);
    add('issuing_authority', draft.issuingAuthority);
    add('notes', draft.notes);
    add('issued_on', issued == null ? null : _ymd(issued));
    add(
      'expires_on',
      permanent || expires == null ? null : _ymd(expires),
    );
    add(
      'notify_before_days',
      permanent ? null : draft.notifyBeforeDays?.toString(),
    );
    form.files.add(
      MapEntry(
        'file',
        await MultipartFile.fromFile(filePath, filename: draft.fileName),
      ),
    );
    return form;
  }

  String? _nullIfEmpty(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  /// يوم فقط بصيغة yyyy-MM-dd كما يتوقع الـ API.
  String _ymd(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const UnknownException();
    }
    return data;
  }
}
