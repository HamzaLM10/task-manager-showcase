import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../domain/entities/shared_document.dart';
import '../../domain/repositories/shared_documents_repository.dart';
import '../datasources/shared_documents_local_data_source.dart';
import '../datasources/shared_documents_remote_data_source.dart';
import '../mappers/shared_documents_mappers.dart';

class SharedDocumentsRepositoryImpl implements SharedDocumentsRepository {
  const SharedDocumentsRepositoryImpl({
    required SharedDocumentsRemoteDataSource remote,
    required SharedDocumentsLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final SharedDocumentsRemoteDataSource _remote;
  final SharedDocumentsLocalDataSource _local;
  final DataChangeBus _changes;

  @override
  Future<CachedList<SharedDocument>?> getCachedDocuments() async {
    try {
      final cached = await _local.read();
      if (cached == null) {
        return null;
      }
      return CachedList(
        [
          for (final item in cached.rows)
            if (item is Map<String, dynamic>) parseSharedDocument(item),
        ],
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<SharedDocument>>> getDocuments() {
    return guardResult(() async {
      final rows = await _remote.fetchDocuments();
      try {
        await _local.save(rows);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return [for (final json in rows) parseSharedDocument(json)];
    });
  }

  @override
  Future<Result<SharedDocument>> getDocument(int id) {
    return guardResult(() async {
      return parseSharedDocument(await _remote.fetchDocument(id));
    });
  }

  @override
  Future<Result<SharedDocument>> createDocument(
    SharedDocumentDraft draft,
  ) async {
    final result = await guardResult(() async {
      return parseSharedDocument(await _remote.createDocument(draft));
    });
    return _announce(result);
  }

  @override
  Future<Result<SharedDocument>> updateDocument(
    int id,
    SharedDocumentDraft draft,
  ) async {
    final result = await guardResult(() async {
      return parseSharedDocument(await _remote.updateDocument(id, draft));
    });
    return _announce(result);
  }

  @override
  Future<Result<void>> deleteDocument(int id) async {
    final result = await guardResult(() => _remote.deleteDocument(id));
    return _announce(result);
  }

  Result<T> _announce<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.sharedDocuments);
    }
    return result;
  }
}
