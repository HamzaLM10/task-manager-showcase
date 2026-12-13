import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/project_draft.dart';

typedef Json = Map<String, dynamic>;

/// استدعاءات المشاريع. تُرجع JSON خاماً، والتحويل مسؤولية الـ repository.
class ProjectsRemoteDataSource {
  const ProjectsRemoteDataSource(this._client);

  final ApiClient _client;

  static const int _perPage = 100;
  static const int _maxPages = 10;

  /// يجلب كل الصفحات (حتى 1000 مشروع). المعامل page غير موثّق في /projects
  /// لكن الاستجابة تحمل pagination، فنرسله ونتوقف إذا لم يأتِ جديد.
  Future<List<Json>> fetchProjects({String? search}) {
    return _fetchAll(
      '/projects',
      extra: {if (search != null && search.isNotEmpty) 'search': search},
    );
  }

  /// مشروع واحد مع مرفقاته.
  Future<Json> fetchProject(int id) async {
    final response = await _client.get('/projects/$id');
    final data = response.data;
    if (data is! Json) {
      throw const UnknownException();
    }
    return data;
  }

  /// مهام مشروع (ملخّص).
  Future<List<Json>> fetchProjectTasks(int id) {
    return _fetchAll('/projects/$id/tasks');
  }

  /// كل مرفقات المشروع (مرفقاته ومرفقات مهامه).
  Future<List<Json>> fetchProjectAttachments(int id) {
    return _fetchAll('/projects/$id/all-attachments');
  }

  /// إنشاء مشروع (multipart لأن الـ API يقبل مرفقات).
  Future<Json> createProject(ProjectDraft draft) async {
    final form = await _buildForm(draft);
    final response = await _client.post('/projects', data: form);
    return _asJson(response.data);
  }

  /// الـ spec يحدد PUT، لكن Laravel لا يقرأ multipart في PUT، فنرسل POST مع
  /// `_method=PUT`.
  Future<Json> updateProject(int id, ProjectDraft draft) async {
    final form = await _buildForm(draft, isUpdate: true);
    final response = await _client.post('/projects/$id', data: form);
    return _asJson(response.data);
  }

  Future<void> deleteProject(int id) async {
    await _client.delete('/projects/$id');
  }

  Future<FormData> _buildForm(
    ProjectDraft draft, {
    bool isUpdate = false,
  }) async {
    final form = FormData();
    if (isUpdate) {
      form.fields.add(const MapEntry('_method', 'PUT'));
    }
    form.fields
      ..add(MapEntry('name', draft.name))
      // الحقل مطلوب في الإنشاء (يقبل null)، فنرسله دائماً ولو فارغاً.
      ..add(MapEntry('description', draft.description))
      ..add(MapEntry('priority', draft.priority.apiValue))
      ..add(MapEntry('status', draft.status.apiValue))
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
