import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/archive_category.dart';
import '../entities/archive_document.dart';

abstract class ArchiveRepository {
  Future<CachedList<ArchiveDocument>?> getCachedDocuments();

  /// كل المستندات (صفحات متتالية). [search] يُرسل للسيرفر، والكاش للقائمة
  /// غير المبحوثة فقط.
  Future<Result<List<ArchiveDocument>>> getDocuments({String search = ''});

  Future<Result<ArchiveDocument>> getDocument(int id);

  /// إضافة مستند (multipart). الملف إجباري في [draft].
  Future<Result<ArchiveDocument>> createDocument(ArchiveDocumentDraft draft);

  /// تعديل الحقول، واستبدال الملف إن وُجد filePath في [draft].
  Future<Result<ArchiveDocument>> updateDocument(
    int id,
    ArchiveDocumentDraft draft,
  );

  /// ينقل المستند إلى السلة (يُستعاد خلال 30 يوماً).
  Future<Result<void>> deleteDocument(int id);

  Future<Result<List<ArchiveTrashedDocument>>> getTrash();

  Future<Result<ArchiveDocument>> restoreDocument(int id);

  Future<CachedList<ArchiveCategory>?> getCachedCategories();

  Future<Result<List<ArchiveCategory>>> getCategories();

  Future<Result<ArchiveCategory>> createCategory(String name);

  Future<Result<ArchiveCategory>> updateCategory(int id, String name);

  /// يرفضه السيرفر (422) إن بقي في التصنيف مستندات.
  Future<Result<void>> deleteCategory(int id);
}
