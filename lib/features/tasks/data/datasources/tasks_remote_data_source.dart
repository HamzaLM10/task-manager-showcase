import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/task_draft.dart';

typedef Json = Map<String, dynamic>;

/// استدعاءات المهام. تُرجع JSON خاماً، والتحويل مسؤولية الـ repository.
class TasksRemoteDataSource {
  const TasksRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  /// كل مهام الشركة (حتى 1000). لا يوجد فلتر مشروع في GET /tasks، فالتمييز
  /// بين المستقلة ومهام المشاريع يتم في الـ repository.
  Future<List<Json>> fetchTasks({String? search}) {
    return _fetchAll(
      '/tasks',
      extra: {if (search != null && search.isNotEmpty) 'search': search},
    );
  }

  Future<Json> fetchTask(int id) async {
    final response = await _client.get('/tasks/$id');
    return _asJson(response.data);
  }

  Future<List<Json>> fetchTaskAttachments(int id) {
    return _fetchAll('/tasks/$id/all-attachments');
  }

  /// مستقلة (POST /tasks) أو داخل مشروع (POST /projects/{id}/tasks).
  Future<Json> createTask(TaskDraft draft, {int? projectId}) async {
    final form = await _buildForm(draft);
    final path = projectId == null ? '/tasks' : '/projects/$projectId/tasks';
    final response = await _client.post(path, data: form);
    return _asJson(response.data);
  }

  /// الـ spec يحدد PUT، لكن Laravel لا يقرأ multipart في PUT، فنرسل POST مع
  /// `_method=PUT`.
  Future<Json> updateTask(int id, TaskDraft draft) async {
    final form = await _buildForm(draft, isUpdate: true);
    final response = await _client.post('/tasks/$id', data: form);
    return _asJson(response.data);
  }

  Future<void> deleteTask(int id) async {
    await _client.delete('/tasks/$id');
  }

  Future<FormData> _buildForm(
    TaskDraft draft, {
    bool isUpdate = false,
  }) async {
    final form = FormData();
    if (isUpdate) {
      form.fields.add(const MapEntry('_method', 'PUT'));
    }
    form.fields
      ..add(MapEntry('title', draft.title))
      // الحقل مطلوب (يقبل null)، فنرسله دائماً ولو فارغاً.
      ..add(MapEntry('description', draft.description))
      ..add(MapEntry('priority', draft.priority.apiValue))
      // لا نرسل status: السيرفر يرفضه (422: حقل الحالة محظور).
      ..add(MapEntry('start_date', _formatDateTime(draft.startDate)))
      ..add(MapEntry('end_date', _formatDateTime(draft.endDate)));
    for (final id in draft.developerIds) {
      form.fields.add(MapEntry('developer_ids[]', '$id'));
    }
    for (final id in draft.deleteAttachmentIds) {
      form.fields.add(MapEntry('delete_attachments[]', '$id'));
    }
    for (final file in draft.newFiles) {
      form.files.add(
        MapEntry(
          'attachments[]',
          await MultipartFile.fromFile(file.path, filename: file.name),
        ),
      );
    }
    return form;
  }

  /// الموقع يرسل التاريخ كيوم فقط (yyyy-MM-dd) وهكذا يقبله السيرفر في التعديل؛
  /// إرسال لحظة كاملة (ISO UTC) كان يرفض بداية في الماضي بالرسالة "يجب أن يكون
  /// تاريخ البداية اليوم أو بعده". اليوم هو اليوم بتوقيت الجهاز كما اختاره
  /// المستخدم.
  String _formatDateTime(DateTime value) {
    final local = value.isUtc ? value.toLocal() : value;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  Json _asJson(Object? data) {
    if (data is! Json) {
      throw const UnknownException();
    }
    return data;
  }

  /// يكرر طلب الصفحات حتى نهايتها (أو حد أقصى)، ويتوقف إن تجاهل السيرفر
  /// page وأعاد العناصر نفسها.
  Future<List<Json>> _fetchAll(
    String path, {
    Map<String, Object?> extra = const {},
  }) async {
    final items = <Json>[];
    final seenIds = <int>{};

    for (var page = 1; page <= _maxPages; page++) {
      final response = await _client.get(
        path,
        queryParameters: {'per_page': _perPage, 'page': page, ...extra},
      );

      var addedNew = false;
      for (final item in _asList(response.data)) {
        final id = item['id'];
        if (id is int && seenIds.add(id)) {
          items.add(item);
          addedNew = true;
        }
      }

      final pagination = response.pagination;
      if (!addedNew || pagination == null || !pagination.hasNextPage) {
        break;
      }
    }
    return items;
  }

  List<Json> _asList(Object? data) {
    if (data is! List) {
      throw const UnknownException();
    }
    return data.whereType<Json>().toList();
  }
}
