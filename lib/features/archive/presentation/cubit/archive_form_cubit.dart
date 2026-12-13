import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/archive_category.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/usecases/archive_use_cases.dart';

class ArchiveFormState extends Equatable {
  const ArchiveFormState({
    this.categories = const [],
    this.categoriesLoading = true,
    this.categoriesFailure,
    this.isSubmitting = false,
    this.isCreatingCategory = false,
  });

  final List<ArchiveCategory> categories;
  final bool categoriesLoading;
  final Failure? categoriesFailure;
  final bool isSubmitting;
  final bool isCreatingCategory;

  ArchiveFormState copyWith({
    List<ArchiveCategory>? categories,
    bool? categoriesLoading,
    Failure? categoriesFailure,
    bool clearCategoriesFailure = false,
    bool? isSubmitting,
    bool? isCreatingCategory,
  }) {
    return ArchiveFormState(
      categories: categories ?? this.categories,
      categoriesLoading: categoriesLoading ?? this.categoriesLoading,
      categoriesFailure: clearCategoriesFailure
          ? null
          : (categoriesFailure ?? this.categoriesFailure),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isCreatingCategory: isCreatingCategory ?? this.isCreatingCategory,
    );
  }

  @override
  List<Object?> get props => [
        categories,
        categoriesLoading,
        categoriesFailure,
        isSubmitting,
        isCreatingCategory,
      ];
}

/// نموذج إضافة/تعديل مستند أرشيف: يجلب التصنيفات (الكاش أولاً)، ويُنشئ
/// تصنيفاً جديداً من داخل النموذج، ويرسل الحفظ.
class ArchiveFormCubit extends Cubit<ArchiveFormState> {
  ArchiveFormCubit({
    required GetCachedArchiveCategoriesUseCase getCachedCategories,
    required GetArchiveCategoriesUseCase getCategories,
    required CreateArchiveCategoryUseCase createCategory,
    required CreateArchiveDocumentUseCase createDocument,
    required UpdateArchiveDocumentUseCase updateDocument,
  })  : _getCachedCategories = getCachedCategories,
        _getCategories = getCategories,
        _createCategory = createCategory,
        _createDocument = createDocument,
        _updateDocument = updateDocument,
        super(const ArchiveFormState());

  final GetCachedArchiveCategoriesUseCase _getCachedCategories;
  final GetArchiveCategoriesUseCase _getCategories;
  final CreateArchiveCategoryUseCase _createCategory;
  final CreateArchiveDocumentUseCase _createDocument;
  final UpdateArchiveDocumentUseCase _updateDocument;

  /// الكاش أولاً (إن وُجد) ثم السيرفر.
  Future<void> loadCategories() async {
    emit(state.copyWith(categoriesLoading: true, clearCategoriesFailure: true));

    final cached = await _getCachedCategories();
    if (isClosed) {
      return;
    }
    if (cached != null) {
      emit(state.copyWith(categories: cached.items));
    }

    final result = await _getCategories();
    if (isClosed) {
      return;
    }
    result.fold(
      (failure) => emit(
        state.copyWith(
          categoriesLoading: false,
          categoriesFailure: cached == null ? failure : null,
        ),
      ),
      (categories) => emit(
        state.copyWith(
          categories: categories,
          categoriesLoading: false,
          clearCategoriesFailure: true,
        ),
      ),
    );
  }

  /// ينشئ تصنيفاً ويضيفه للقائمة فوراً ليختاره المستخدم.
  Future<Result<ArchiveCategory>> createCategory(String name) async {
    emit(state.copyWith(isCreatingCategory: true));
    final result = await _createCategory(name);
    if (isClosed) {
      return result;
    }
    result.fold(
      (_) => emit(state.copyWith(isCreatingCategory: false)),
      (created) => emit(
        state.copyWith(
          categories: [...state.categories, created],
          isCreatingCategory: false,
        ),
      ),
    );
    return result;
  }

  Future<Result<ArchiveDocument>> publish(ArchiveDocumentDraft draft) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _createDocument(draft);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }

  Future<Result<ArchiveDocument>> update(
    int id,
    ArchiveDocumentDraft draft,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    final result = await _updateDocument(id, draft);
    if (!isClosed) {
      emit(state.copyWith(isSubmitting: false));
    }
    return result;
  }
}
