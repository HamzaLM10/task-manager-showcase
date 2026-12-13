import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/shared_document.dart';
import '../repositories/shared_documents_repository.dart';

class GetCachedSharedDocumentsUseCase {
  const GetCachedSharedDocumentsUseCase(this._repository);

  final SharedDocumentsRepository _repository;

  Future<CachedList<SharedDocument>?> call() {
    return _repository.getCachedDocuments();
  }
}

class GetSharedDocumentsUseCase {
  const GetSharedDocumentsUseCase(this._repository);

  final SharedDocumentsRepository _repository;

  Future<Result<List<SharedDocument>>> call() => _repository.getDocuments();
}

class GetSharedDocumentUseCase {
  const GetSharedDocumentUseCase(this._repository);

  final SharedDocumentsRepository _repository;

  Future<Result<SharedDocument>> call(int id) => _repository.getDocument(id);
}

class CreateSharedDocumentUseCase {
  const CreateSharedDocumentUseCase(this._repository);

  final SharedDocumentsRepository _repository;

  Future<Result<SharedDocument>> call(SharedDocumentDraft draft) {
    return _repository.createDocument(draft);
  }
}

class UpdateSharedDocumentUseCase {
  const UpdateSharedDocumentUseCase(this._repository);

  final SharedDocumentsRepository _repository;

  Future<Result<SharedDocument>> call(int id, SharedDocumentDraft draft) {
    return _repository.updateDocument(id, draft);
  }
}

class DeleteSharedDocumentUseCase {
  const DeleteSharedDocumentUseCase(this._repository);

  final SharedDocumentsRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteDocument(id);
}
