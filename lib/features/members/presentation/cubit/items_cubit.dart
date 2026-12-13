import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import 'items_state.dart';

/// أساس مشترك للقوائم الثلاث: يعرض الكاش فوراً إن وُجد ثم يحدّث من السيرفر،
/// ويُبقي البيانات القديمة ظاهرة لو فشل التحديث.
abstract class ItemsCubit<T> extends Cubit<ItemsState<T>> {
  ItemsCubit() : super(ItemsLoading<T>());

  int _requestId = 0;

  @protected
  Future<CachedList<T>?> readCache();

  @protected
  Future<Result<List<T>>> fetchRemote();

  /// تحميل أولي أو إعادة محاولة بعد فشل.
  Future<void> load() async {
    final cached = await readCache();
    if (isClosed) {
      return;
    }
    if (cached == null) {
      emit(ItemsLoading<T>());
    } else {
      emit(
        ItemsLoaded<T>(
          items: cached.items,
          cachedAt: cached.cachedAt,
          isRefreshing: true,
        ),
      );
    }
    await fetch();
  }

  /// سحب للتحديث.
  Future<void> refresh() => fetch();

  @protected
  Future<void> fetch() async {
    // رقم الطلب يمنع استجابة قديمة من الكتابة فوق استجابة أحدث
    // (مثلاً أثناء الكتابة السريعة في البحث).
    final requestId = ++_requestId;

    final before = state;
    if (before is ItemsLoaded<T>) {
      emit(before.copyWith(isRefreshing: true));
    } else if (before is ItemsFailed<T>) {
      emit(ItemsLoading<T>());
    }

    final result = await fetchRemote();
    if (isClosed || requestId != _requestId) {
      return;
    }

    result.fold(
      (failure) {
        final current = state;
        if (current is ItemsLoaded<T>) {
          emit(
            current.copyWith(
              isRefreshing: false,
              refreshFailure: failure,
              failureTick: current.failureTick + 1,
            ),
          );
        } else {
          emit(ItemsFailed<T>(failure));
        }
      },
      (items) {
        final current = state;
        emit(
          ItemsLoaded<T>(
            items: items,
            failureTick: current is ItemsLoaded<T> ? current.failureTick : 0,
          ),
        );
      },
    );
  }

  /// تعديل محلي فوري للعناصر الظاهرة (بعد نجاح عملية كتابة).
  @protected
  void updateItems(List<T> Function(List<T> items) transform) {
    final current = state;
    if (current is! ItemsLoaded<T>) {
      return;
    }
    emit(current.copyWith(items: transform(current.items)));
  }
}
