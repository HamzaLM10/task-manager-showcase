import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/usecases/archive_use_cases.dart';

/// سلة المحذوفات (30 يوماً). بلا كاش عمداً: تُجلب حيّة. الاستعادة تعيد
/// `Failure?` (null = نجاح) وتزيل العنصر محلياً فوراً.
class ArchiveTrashCubit extends ItemsCubit<ArchiveTrashedDocument> {
  ArchiveTrashCubit({
    required GetArchiveTrashUseCase getTrash,
    required RestoreArchiveDocumentUseCase restoreDocument,
    required DataChangeBus changes,
  })  : _getTrash = getTrash,
        _restoreDocument = restoreDocument {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.archive &&
          state is! ItemsLoading<ArchiveTrashedDocument>) {
        unawaited(fetch());
      }
    });
  }

  final GetArchiveTrashUseCase _getTrash;
  final RestoreArchiveDocumentUseCase _restoreDocument;
  late final StreamSubscription<DataChange> _subscription;

  @override
  Future<CachedList<ArchiveTrashedDocument>?> readCache() async => null;

  @override
  Future<Result<List<ArchiveTrashedDocument>>> fetchRemote() => _getTrash();

  Future<Failure?> restore(int id) async {
    final result = await _restoreDocument(id);
    return result.fold<Failure?>((failure) => failure, (_) {
      if (!isClosed) {
        updateItems(
          (items) => [
            for (final item in items)
              if (item.id != id) item,
          ],
        );
      }
      return null;
    });
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
