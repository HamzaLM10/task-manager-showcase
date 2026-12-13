import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/comment.dart';

typedef Json = Map<String, dynamic>;

/// صفحة JSON خام مع معرفة وجود صفحة تالية.
class JsonPage {
  const JsonPage({required this.items, required this.hasNextPage});

  final List<Json> items;
  final bool hasNextPage;
}

/// استدعاءات التعليقات. تُرجع JSON خاماً، والتحويل مسؤولية الـ repository.
class CommentsRemoteDataSource {
  const CommentsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int perPage = 20;

  Future<JsonPage> fetchComments(CommentTarget target, int page) async {
    final response = await _client.get(
      '/${target.type}/${target.id}/comments',
      queryParameters: {'per_page': perPage, 'page': page},
    );
    return JsonPage(
      items: _asList(response.data),
      hasNextPage: response.pagination?.hasNextPage ?? false,
    );
  }

  Future<List<Json>> fetchReplies(int commentId) async {
    final response = await _client.get(
      '/comments/$commentId/replies',
      queryParameters: {'per_page': 100, 'page': 1},
    );
    return _asList(response.data);
  }

  Future<Json> addComment(
    CommentTarget target, {
    String? body,
    int? parentId,
    List<PickedAttachment> files = const [],
  }) async {
    final form = FormData();
    if (body != null && body.isNotEmpty) {
      form.fields.add(MapEntry('body', body));
    }
    if (parentId != null) {
      form.fields.add(MapEntry('parent_id', '$parentId'));
    }
    await _addFiles(form, files);

    final response = await _client.post(
      '/${target.type}/${target.id}/comments',
      data: form,
    );
    return _asJson(response.data);
  }

  /// الـ spec يحدد PUT، لكن Laravel لا يقرأ multipart في PUT، فنرسل POST
  /// مع `_method=PUT` (أسلوب Laravel القياسي).
  Future<Json> updateComment(
    int commentId, {
    String? body,
    List<PickedAttachment> newFiles = const [],
    List<int> deleteAttachmentIds = const [],
  }) async {
    final form = FormData();
    form.fields.add(const MapEntry('_method', 'PUT'));
    form.fields.add(MapEntry('body', body ?? ''));
    for (final id in deleteAttachmentIds) {
      form.fields.add(MapEntry('delete_attachments[]', '$id'));
    }
    await _addFiles(form, newFiles);

    final response = await _client.post('/comments/$commentId', data: form);
    return _asJson(response.data);
  }

  Future<void> deleteComment(int commentId) async {
    await _client.delete('/comments/$commentId');
  }

  Future<Json> setReaction(int commentId, CommentReaction reaction) async {
    final response = await _client.post(
      '/comments/$commentId/reactions',
      data: {'reaction_type': reaction.apiValue},
    );
    return _asJson(response.data);
  }

  Future<Json> removeReaction(int commentId) async {
    final response = await _client.delete('/comments/$commentId/reaction');
    return _asJson(response.data);
  }

  Future<void> markRead(int commentId) async {
    await _client.post('/comments/$commentId/read');
  }

  Future<void> _addFiles(FormData form, List<PickedAttachment> files) async {
    for (final file in files) {
      form.files.add(
        MapEntry(
          'attachments[]',
          await MultipartFile.fromFile(file.path, filename: file.name),
        ),
      );
    }
  }

  Json _asJson(Object? data) {
    if (data is! Json) {
      throw const UnknownException();
    }
    return data;
  }

  List<Json> _asList(Object? data) {
    if (data is! List) {
      throw const UnknownException();
    }
    return data.whereType<Json>().toList();
  }
}
