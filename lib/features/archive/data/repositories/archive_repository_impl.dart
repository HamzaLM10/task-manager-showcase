import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../domain/entities/archive_category.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/repositories/archive_repository.dart';
import '../datasources/archive_local_data_source.dart';
import '../datasources/archive_remote_data_source.dart';
import '../mappers/archive_mappers.dart';

class ArchiveRepositoryImpl implements ArchiveRepository {
  const ArchiveRepositoryImpl({
    required ArchiveRemoteDataSource remote,
    required ArchiveLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final ArchiveRemoteDataSource _remote;
  final ArchiveLocalDataSource _local;
  final DataChangeBus _changes;

  @override
  Future<CachedList<ArchiveDocument>?> getCachedDocuments() async {
    try {
      final cached = await _local.readDocuments();
      if (cached == null) {
        return null;
      }
      return CachedList(
        [
          for (final item in cached.rows)
            if (item is Map<String, dynamic>) parseArchiveDocument(item),
        ],
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<ArchiveDocument>>> getDocuments({String search = ''}) {
    return guardResult(() async {
      final rows = await _remote.fetchDocuments(search: search);
      // الكاش للقائمة الكاملة فقط (نتائج البحث لا تُخزَّن).
      if (search.trim().isEmpty) {
        try {
          await _local.saveDocuments(rows);
        } catch (_) {
          // الكاش تحسين فقط.
        }
      }
      return [for (final json in rows) parseArchiveDocument(json)];
    });
  }

  @override
  Future<Result<ArchiveDocument>> getDocument(int id) {
    return guardResult(() async {
      return parseArchiveDocument(await _remote.fetchDocument(id));
    });
  }

  @override
  Future<Result<ArchiveDocument>> createDocument(
    ArchiveDocumentDraft draft,
  ) async {
    final result = await guardResult(() async {
      return parseArchiveDocument(await _remote.createDocument(draft));
    });
    return _announce(result);
  }

  @override
  Future<Result<ArchiveDocument>> updateDocument(
    int id,
    ArchiveDocumentDraft draft,
  ) async {
    final result = await guardResult(() async {
      return parseArchiveDocument(await _remote.updateDocument(id, draft));
    });
    return _announce(result);
  }

  @override
  Future<Result<void>> deleteDocument(int id) async {
    final result = await guardResult(() => _remote.deleteDocument(id));
    return _announce(result);
  }

  @override
  Future<Result<List<ArchiveTrashedDocument>>> getTrash() {
    return guardResult(() async {
      final rows = await _remote.fetchTrash();
      return [for (final json in rows) parseArchiveTrashed(json)];
    });
  }

  @override
  Future<Result<ArchiveDocument>> restoreDocument(int id) async {
    final result = await guardResult(() async {
      return parseArchiveDocument(await _remote.restoreDocument(id));
    });
    return _announce(result);
  }

  @override
  Future<CachedList<ArchiveCategory>?> getCachedCategories() async {
    try {
      final cached = await _local.readCategories();
      if (cached == null) {
        return null;
      }
      return CachedList(
        [
          for (final item in cached.rows)
            if (item is Map<String, dynamic>) parseArchiveCategory(item),
        ],
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<ArchiveCategory>>> getCategories() {
    return guardResult(() async {
      final rows = await _remote.fetchCategories();
      try {
        await _local.saveCategories(rows);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return [for (final json in rows) parseArchiveCategory(json)];
    });
  }

  @override
  Future<Result<ArchiveCategory>> createCategory(String name) async {
    final result = await guardResult(() async {
      return parseArchiveCategory(await _remote.createCategory(name));
    });
    return _announce(result);
  }

  @override
  Future<Result<ArchiveCategory>> updateCategory(int id, String name) async {
    final result = await guardResult(() async {
      return parseArchiveCategory(await _remote.updateCategory(id, name));
    });
    return _announce(result);
  }

  @override
  Future<Result<void>> deleteCategory(int id) async {
    final result = await guardResult(() => _remote.deleteCategory(id));
    return _announce(result);
  }

  Result<T> _announce<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.archive);
    }
    return result;
  }
}
