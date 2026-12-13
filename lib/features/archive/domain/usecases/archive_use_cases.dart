import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/archive_category.dart';
import '../entities/archive_document.dart';
import '../repositories/archive_repository.dart';

class GetCachedArchiveDocumentsUseCase {
  const GetCachedArchiveDocumentsUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<CachedList<ArchiveDocument>?> call() {
    return _repository.getCachedDocuments();
  }
}

class GetArchiveDocumentsUseCase {
  const GetArchiveDocumentsUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<List<ArchiveDocument>>> call({String search = ''}) {
    return _repository.getDocuments(search: search);
  }
}

class GetArchiveDocumentUseCase {
  const GetArchiveDocumentUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<ArchiveDocument>> call(int id) => _repository.getDocument(id);
}

class CreateArchiveDocumentUseCase {
  const CreateArchiveDocumentUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<ArchiveDocument>> call(ArchiveDocumentDraft draft) {
    return _repository.createDocument(draft);
  }
}

class UpdateArchiveDocumentUseCase {
  const UpdateArchiveDocumentUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<ArchiveDocument>> call(int id, ArchiveDocumentDraft draft) {
    return _repository.updateDocument(id, draft);
  }
}

class DeleteArchiveDocumentUseCase {
  const DeleteArchiveDocumentUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteDocument(id);
}

class GetArchiveTrashUseCase {
  const GetArchiveTrashUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<List<ArchiveTrashedDocument>>> call() {
    return _repository.getTrash();
  }
}

class RestoreArchiveDocumentUseCase {
  const RestoreArchiveDocumentUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<ArchiveDocument>> call(int id) {
    return _repository.restoreDocument(id);
  }
}

class GetCachedArchiveCategoriesUseCase {
  const GetCachedArchiveCategoriesUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<CachedList<ArchiveCategory>?> call() {
    return _repository.getCachedCategories();
  }
}

class GetArchiveCategoriesUseCase {
  const GetArchiveCategoriesUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<List<ArchiveCategory>>> call() => _repository.getCategories();
}

class CreateArchiveCategoryUseCase {
  const CreateArchiveCategoryUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<ArchiveCategory>> call(String name) {
    return _repository.createCategory(name);
  }
}

class UpdateArchiveCategoryUseCase {
  const UpdateArchiveCategoryUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<ArchiveCategory>> call(int id, String name) {
    return _repository.updateCategory(id, name);
  }
}

class DeleteArchiveCategoryUseCase {
  const DeleteArchiveCategoryUseCase(this._repository);

  final ArchiveRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteCategory(id);
}
