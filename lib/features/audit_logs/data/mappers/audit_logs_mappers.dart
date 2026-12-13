import '../../../projects/data/mappers/projects_mappers.dart';
import '../../domain/entities/audit_log.dart';

// مفاتيح محتملة لشكل التغيير (الـ spec يصف changes كمصفوفة عامة دون عناصر).
const _fieldKeys = ['field', 'attribute', 'key', 'name', 'label'];
const _oldKeys = ['old', 'old_value', 'before', 'from', 'previous', 'original'];
const _newKeys = ['new', 'new_value', 'after', 'to', 'current', 'value'];

typedef _Picked = ({bool found, Object? value});

_Picked _pick(Map<dynamic, dynamic> map, List<String> keys) {
  for (final key in keys) {
    if (map.containsKey(key)) {
      return (found: true, value: map[key]);
    }
  }
  return (found: false, value: null);
}

/// خريطة تحوي مفاتيح قبل/بعد فقط (مثل {"new": "x"} عند الإنشاء أو {"old": "x"}
/// عند الحذف)، أي صندوق قيمة وليست كائناً حقيقياً.
bool _isValueBox(Map<dynamic, dynamic> map) {
  if (map.isEmpty) {
    return false;
  }
  final allowed = {..._oldKeys, ..._newKeys};
  final onlyBoxKeys = map.keys.every((key) => allowed.contains('$key'));
  return onlyBoxKeys &&
      (_pick(map, _oldKeys).found || _pick(map, _newKeys).found);
}

AuditChange _fromBox(String field, Map<dynamic, dynamic> box) {
  final oldPick = _pick(box, _oldKeys);
  final newPick = _pick(box, _newKeys);
  return AuditChange(
    field: field,
    oldValue: oldPick.value,
    newValue: newPick.value,
    hasOld: oldPick.found,
    hasNew: newPick.found,
  );
}

String _text(Object? value) => value?.toString() ?? '';

String? _nullable(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

int _int(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return int.tryParse('$value') ?? 0;
}

/// يقرأ سجلاً بتسامح (لا يرمي أبداً). التاريخ يُحوَّل إلى توقيت الجهاز.
AuditLog parseAuditLog(Map<String, dynamic> json) {
  final rawActor = json['actor'];
  AuditLogActor? actor;
  if (rawActor is Map<String, dynamic>) {
    final position = rawActor['position'];
    actor = AuditLogActor(
      id: _int(rawActor['id']),
      name: _text(rawActor['name']),
      avatarUrl: _nullable(rawActor['avatar_url']),
      positionName:
          position is Map ? _nullable(position['name']) : null,
    );
  }

  final actorName = _nullable(json['actor_name']) ?? actor?.name ?? '';

  return AuditLog(
    actor: actor,
    actorName: actorName,
    action: _text(json['action']),
    subjectType: _text(json['subject_type']),
    subjectId: _int(json['subject_id']),
    subjectLabel: _nullable(json['subject_label']),
    changes: normalizeChanges(json['changes']),
    createdAt: parseApiDate(json['created_at']),
  );
}

/// يوحّد أي شكل محتمل لـ changes إلى قائمة [AuditChange]:
/// - قائمة عناصر {field, old, new} (أو before/after أو from/to...)
/// - خريطة حقل ← {old, new} أو حقل ← قيمة
/// - قيم نصية أو رقمية مجردة
List<AuditChange> normalizeChanges(Object? raw) {
  if (raw == null) {
    return const [];
  }
  if (raw is List) {
    return [for (final item in raw) ..._fromItem(item)];
  }
  if (raw is Map) {
    return _fromItem(raw);
  }
  return [_single('', raw)];
}

AuditChange _single(String field, Object? value) {
  return AuditChange(field: field, newValue: value, hasNew: true);
}

List<AuditChange> _fromItem(Object? item) {
  if (item is! Map) {
    if (item == null) {
      return const [];
    }
    return [_single('', item)];
  }
  if (item.isEmpty) {
    return const [];
  }

  // عنصر واحد بصيغة {field, old, new}.
  final oldPick = _pick(item, _oldKeys);
  final newPick = _pick(item, _newKeys);
  if (oldPick.found && newPick.found) {
    final fieldPick = _pick(item, _fieldKeys);
    return [
      AuditChange(
        field: _text(fieldPick.value),
        oldValue: oldPick.value,
        newValue: newPick.value,
        hasOld: true,
        hasNew: true,
      ),
    ];
  }
  // {field: 'status', new: 'x'} (إنشاء) أو {field: 'status', old: 'x'} (حذف).
  final fieldPick = _pick(item, ['field', 'attribute']);
  if (fieldPick.found && (newPick.found || oldPick.found)) {
    return [
      AuditChange(
        field: _text(fieldPick.value),
        oldValue: oldPick.value,
        newValue: newPick.value,
        hasOld: oldPick.found,
        hasNew: newPick.found,
      ),
    ];
  }
  // {new: 'x'} بلا اسم حقل.
  if (_isValueBox(item)) {
    return [_fromBox('', item)];
  }

  // خريطة حقول: كل مدخل تغيير مستقل.
  final result = <AuditChange>[];
  for (final entry in item.entries) {
    final key = _text(entry.key);
    final value = entry.value;
    if (value is Map && _isValueBox(value)) {
      result.add(_fromBox(key, value));
      continue;
    }
    result.add(_single(key, value));
  }
  return result;
}
