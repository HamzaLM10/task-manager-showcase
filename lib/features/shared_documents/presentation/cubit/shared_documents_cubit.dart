import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/shared_document.dart';
import '../../domain/usecases/shared_documents_use_cases.dart';

/// قائمة الملفات المشتركة. يعيد استعمال أساس القوائم المشترك (كاش أولاً ثم
/// تحديث). البحث والفلترة محلياً في الصفحة.
class SharedDocumentsCubit extends ItemsCubit<SharedDocument> {
  SharedDocumentsCubit({
    required GetCachedSharedDocumentsUseCase getCached,
    required GetSharedDocumentsUseCase getDocuments,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getDocuments = getDocuments {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.sharedDocuments &&
          state is! ItemsLoading<SharedDocument>) {
        unawaited(fetch());
      }
    });
  }

  final GetCachedSharedDocumentsUseCase _getCached;
  final GetSharedDocumentsUseCase _getDocuments;
  late final StreamSubscription<DataChange> _subscription;

  @override
  Future<CachedList<SharedDocument>?> readCache() => _getCached();

  @override
  Future<Result<List<SharedDocument>>> fetchRemote() => _getDocuments();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
