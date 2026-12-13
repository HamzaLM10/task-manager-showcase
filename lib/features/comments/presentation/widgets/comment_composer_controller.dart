import 'package:flutter/material.dart';

import '../../domain/entities/comment.dart';

/// حالة صندوق كتابة التعليق، مرفوعة خارج الـ widget حتى لا يضيع النص عند
/// التنقل بين التبويبات. الوضع إما: تعليق جديد، أو رد ([replyTo])،
/// أو تعديل ([editing]).
class CommentComposerController extends ChangeNotifier {
  CommentComposerController() {
    text.addListener(notifyListeners);
  }

  static const int maxFiles = 5;
  static const int maxFileBytes = 10 * 1024 * 1024;

  final TextEditingController text = TextEditingController();
  final FocusNode focusNode = FocusNode();

  final List<PickedAttachment> _files = [];
  final Set<int> _removedAttachmentIds = {};

  Comment? _replyTo;
  Comment? _editing;
  bool _isSending = false;

  List<PickedAttachment> get files => List.unmodifiable(_files);
  Comment? get replyTo => _replyTo;
  Comment? get editing => _editing;
  bool get isSending => _isSending;
  Set<int> get removedAttachmentIds => Set.unmodifiable(_removedAttachmentIds);

  /// مرفقات التعليق الموجودة سابقاً والتي لم يحذفها المستخدم بعد (وضع التعديل).
  List<CommentAttachment> get keptAttachments {
    final comment = _editing;
    if (comment == null) {
      return const [];
    }
    return [
      for (final attachment in comment.attachments)
        if (!_removedAttachmentIds.contains(attachment.id)) attachment,
    ];
  }

  int get totalFiles => _files.length + keptAttachments.length;

  bool get canSend {
    if (_isSending) {
      return false;
    }
    return text.text.trim().isNotEmpty || totalFiles > 0;
  }

  void startReply(Comment comment) {
    clear();
    // الرد على رد يُربط بالتعليق الرئيسي: الـ API يعرض مستوى ردود واحداً.
    _replyTo = comment;
    notifyListeners();
    focusNode.requestFocus();
  }

  void startEdit(Comment comment) {
    clear();
    _editing = comment;
    text.text = comment.body ?? '';
    text.selection = TextSelection.collapsed(offset: text.text.length);
    notifyListeners();
    focusNode.requestFocus();
  }

  /// يضيف ملفات بحد أقصى [maxFiles] مجتمعة. يعيد عدد ما لم يُقبل.
  int addFiles(List<PickedAttachment> picked) {
    var rejected = 0;
    for (final file in picked) {
      if (totalFiles >= maxFiles) {
        rejected++;
        continue;
      }
      _files.add(file);
    }
    notifyListeners();
    return rejected;
  }

  void removeFile(PickedAttachment file) {
    _files.remove(file);
    notifyListeners();
  }

  void removeExisting(CommentAttachment attachment) {
    _removedAttachmentIds.add(attachment.id);
    notifyListeners();
  }

  void setSending(bool value) {
    _isSending = value;
    notifyListeners();
  }

  /// يعيد الصندوق إلى حالة تعليق جديد فارغ.
  void clear() {
    text.removeListener(notifyListeners);
    text.clear();
    text.addListener(notifyListeners);
    _files.clear();
    _removedAttachmentIds.clear();
    _replyTo = null;
    _editing = null;
    notifyListeners();
  }

  @override
  void dispose() {
    text.removeListener(notifyListeners);
    text.dispose();
    focusNode.dispose();
    super.dispose();
  }
}
