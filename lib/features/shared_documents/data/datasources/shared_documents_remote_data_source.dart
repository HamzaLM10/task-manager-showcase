import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/shared_document.dart';

/// استدعاءات الملفات المشتركة. تُرجع JSON خاماً.
class SharedDocumentsRemoteDataSource {
  const SharedDocumentsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  Future<List<Map<String, dynamic>>> fetchDocuments() async {
    final items = <Map<String, dynamic>>[];
    final seen = <Object?>{};
    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        '/shared-documents',
        queryParameters: {'per_page': _perPage, 'page': page},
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
    final response = await _client.get('/shared-documents/$id');
    return _asMap(response.data);
  }

  Future<Map<String, dynamic>> createDocument(
    SharedDocumentDraft draft,
  ) async {
    final path = draft.filePath;
    if (path == null) {
      throw const UnknownException();
    }
    final form = FormData();
    form.fields
      ..add(MapEntry('title', draft.title))
      ..add(MapEntry('audience', draft.audience.apiValue));
    if (draft.description.trim().isNotEmpty) {
      form.fields.add(MapEntry('description', draft.description));
    }
    if (draft.audience == SharedDocumentAudience.selected) {
      for (final id in draft.employeeIds) {
        form.fields.add(MapEntry('employee_ids[]', '$id'));
      }
    }
    form.files.add(
      MapEntry(
        'file',
        await MultipartFile.fromFile(path, filename: draft.fileName),
      ),
    );
    final response = await _client.post('/shared-documents', data: form);
    return _asMap(response.data);
  }

  /// PATCH بجسم JSON؛ الوصف null عند الفراغ ليُمسح.
  Future<Map<String, dynamic>> updateDocument(
    int id,
    SharedDocumentDraft draft,
  ) async {
    final body = <String, dynamic>{
      'title': draft.title,
      'description':
          draft.description.trim().isEmpty ? null : draft.description,
      'audience': draft.audience.apiValue,
      if (draft.audience == SharedDocumentAudience.selected)
        'employee_ids': draft.employeeIds,
    };
    final response = await _client.patch('/shared-documents/$id', data: body);
    return _asMap(response.data);
  }

  Future<void> deleteDocument(int id) async {
    await _client.delete('/shared-documents/$id');
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const UnknownException();
    }
    return data;
  }
}
