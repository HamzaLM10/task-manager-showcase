import '../../../projects/data/mappers/projects_mappers.dart' show parseApiDate;
import '../../domain/entities/app_notification.dart';

/// الـ spec لا يوثّق شكل message و data و type في الإشعارات (message بلا نوع،
/// و data مصفوفة عامة). لذلك هذا الـ parser متسامح عمداً: لا يرمي أبداً،
/// ويقبل message كنص أو كائن ({title, body} أو ar/en)، و data كخريطة أو
/// مصفوفة فارغة (Laravel)، ويستنتج النوع من نص type.
AppNotification? parseNotification(Object? raw) {
  if (raw is! Map<String, dynamic>) {
    return null;
  }
  final id = raw['id']?.toString();
  if (id == null || id.isEmpty) {
    return null;
  }

  final type = raw['type']?.toString() ?? '';
  final data = _dataMap(raw['data']);
  final rawMessage = raw['message'];

  final kind = _kindOf(type, data);
  return AppNotification(
    id: id,
    type: type,
    kind: kind,
    title: _titleText(rawMessage) ?? _text(data['title']),
    message: _bodyText(rawMessage) ?? _text(data['message']) ?? _text(data['body']),
    readAt: parseApiDate(raw['read_at']),
    createdAt: parseApiDate(raw['created_at']),
    taskId: _idFrom(data, 'task'),
    projectId: _idFrom(data, 'project'),
    ticketId: _idFrom(data, 'ticket_request') ??
        _idFrom(data, 'ticketRequest') ??
        _idFrom(data, 'ticket'),
  );
}

Map<String, dynamic> _dataMap(Object? raw) {
  if (raw is! Map) {
    // Laravel يعيد [] لمصفوفة فارغة.
    return const {};
  }
  final result = <String, dynamic>{};
  raw.forEach((key, value) => result[key.toString()] = value);
  // بعض الأنظمة تغلّف الحمولة مرة ثانية داخل data.
  final nested = result['data'];
  if (nested is Map) {
    nested.forEach((key, value) => result.putIfAbsent(key.toString(), () => value));
  }
  return result;
}

String? _text(Object? value) {
  if (value is! String) {
    return null;
  }
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String? _bodyText(Object? message) {
  if (message is String) {
    return _text(message);
  }
  if (message is Map) {
    for (final key in const ['body', 'message', 'text', 'ar', 'en']) {
      final value = _text(message[key]);
      if (value != null) {
        return value;
      }
    }
  }
  return null;
}

String? _titleText(Object? message) {
  if (message is Map) {
    return _text(message['title']);
  }
  return null;
}

int? _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  if (value is String) {
    return int.tryParse(value);
  }
  return null;
}

/// يبحث عن رقم كيان في data: task_id أو taskId أو {task: {id}}.
int? _idFrom(Map<String, dynamic> data, String entity) {
  final direct = _asInt(data['${entity}_id']) ?? _asInt(data['${entity}Id']);
  if (direct != null) {
    return direct;
  }
  final nested = data[entity];
  if (nested is Map) {
    return _asInt(nested['id']);
  }
  return null;
}

/// يستنتج النوع من نص type بعد حذف كل ما ليس حرفاً: "task.completed" و
/// "App\\Notifications\\TaskCompletedNotification" يعطيان نفس الكلمات.
NotificationKind _kindOf(String type, Map<String, dynamic> data) {
  final compact = type.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

  bool has(String word) => compact.contains(word);

  if (has('comment')) {
    return NotificationKind.comment;
  }
  if (has('task')) {
    if (has('complet') || has('finish') || has('done')) {
      return NotificationKind.taskCompleted;
    }
    if (has('assign')) {
      return NotificationKind.taskAssigned;
    }
    if (has('delet') || has('remov')) {
      return NotificationKind.taskDeleted;
    }
    if (has('creat') || has('new')) {
      return NotificationKind.taskCreated;
    }
    return NotificationKind.taskUpdated;
  }
  if (has('project')) {
    if (has('delet') || has('remov')) {
      return NotificationKind.projectDeleted;
    }
    if (has('creat') || has('new')) {
      return NotificationKind.projectCreated;
    }
    return NotificationKind.projectUpdated;
  }
  if (has('ticket')) {
    return NotificationKind.ticket;
  }
  if (has('announcement')) {
    return NotificationKind.announcement;
  }
  if (has('workreport') || has('report')) {
    return NotificationKind.workReport;
  }
  if (has('invit') || has('user') || has('member') || has('position')) {
    return NotificationKind.member;
  }
  return NotificationKind.generic;
}
