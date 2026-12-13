import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/usecases/archive_use_cases.dart';

/// قائمة مستندات الأرشيف. يعيد استعمال أساس القوائم المشترك (كاش أولاً ثم
/// تحديث). البحث يُرسل للسيرفر بعد 400ms، والتصنيف والحالة والترتيب والتواريخ
/// محلياً في الصفحة عبر ArchiveFilter.
class ArchiveDocumentsCubit extends ItemsCubit<ArchiveDocument> {
  ArchiveDocumentsCubit({
    required GetCachedArchiveDocumentsUseCase getCached,
    required GetArchiveDocumentsUseCase getDocuments,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getDocuments = getDocuments {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.archive &&
          state is! ItemsLoading<ArchiveDocument>) {
        unawaited(fetch());
      }
    });
  }

  final GetCachedArchiveDocumentsUseCase _getCached;
  final GetArchiveDocumentsUseCase _getDocuments;
  late final StreamSubscription<DataChange> _subscription;
  Timer? _debounce;
  String _search = '';

  @override
  Future<CachedList<ArchiveDocument>?> readCache() => _getCached();

  @override
  Future<Result<List<ArchiveDocument>>> fetchRemote() {
    return _getDocuments(search: _search);
  }

  /// بحث من السيرفر بعد توقف الكتابة 400ms.
  void setSearch(String value) {
    final next = value.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (isClosed || next == _search) {
        return;
      }
      _search = next;
      unawaited(fetch());
    });
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _subscription.cancel();
    return super.close();
  }
}
