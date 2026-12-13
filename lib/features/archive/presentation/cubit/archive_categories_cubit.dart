import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/archive_category.dart';
import '../../domain/usecases/archive_use_cases.dart';

/// تصنيفات الأرشيف (شرائح الصفحة وورقة الإدارة). دوال الكتابة تعيد
/// `Failure?` (null = نجاح) والقائمة تتحدث تلقائياً عبر DataChange.archive.
class ArchiveCategoriesCubit extends ItemsCubit<ArchiveCategory> {
  ArchiveCategoriesCubit({
    required GetCachedArchiveCategoriesUseCase getCached,
    required GetArchiveCategoriesUseCase getCategories,
    required CreateArchiveCategoryUseCase createCategory,
    required UpdateArchiveCategoryUseCase updateCategory,
    required DeleteArchiveCategoryUseCase deleteCategory,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getCategories = getCategories,
        _createCategory = createCategory,
        _updateCategory = updateCategory,
        _deleteCategory = deleteCategory {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.archive &&
          state is! ItemsLoading<ArchiveCategory>) {
        unawaited(fetch());
      }
    });
  }

  final GetCachedArchiveCategoriesUseCase _getCached;
  final GetArchiveCategoriesUseCase _getCategories;
  final CreateArchiveCategoryUseCase _createCategory;
  final UpdateArchiveCategoryUseCase _updateCategory;
  final DeleteArchiveCategoryUseCase _deleteCategory;
  late final StreamSubscription<DataChange> _subscription;

  @override
  Future<CachedList<ArchiveCategory>?> readCache() => _getCached();

  @override
  Future<Result<List<ArchiveCategory>>> fetchRemote() => _getCategories();

  Future<Failure?> create(String name) async {
    final result = await _createCategory(name);
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }

  Future<Failure?> rename(int id, String name) async {
    final result = await _updateCategory(id, name);
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }

  Future<Failure?> delete(int id) async {
    final result = await _deleteCategory(id);
    return result.fold<Failure?>((failure) => failure, (_) => null);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
