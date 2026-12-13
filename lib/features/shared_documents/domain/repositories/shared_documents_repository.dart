import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/shared_document.dart';

abstract class SharedDocumentsRepository {
  Future<CachedList<SharedDocument>?> getCachedDocuments();

  Future<Result<List<SharedDocument>>> getDocuments();

  Future<Result<SharedDocument>> getDocument(int id);

  /// رفع مستند جديد (multipart). الملف إجباري في [draft].
  Future<Result<SharedDocument>> createDocument(SharedDocumentDraft draft);

  /// التعديل للعنوان والوصف والفئة والمستلمين؛ الملف لا يُستبدل.
  Future<Result<SharedDocument>> updateDocument(
    int id,
    SharedDocumentDraft draft,
  );

  Future<Result<void>> deleteDocument(int id);
}
