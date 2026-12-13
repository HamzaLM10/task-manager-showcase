import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';

/// حالة قائمة عامة تُستخدم للأعضاء والمسميات والدعوات.
sealed class ItemsState<T> extends Equatable {
  const ItemsState();

  @override
  List<Object?> get props => const [];
}

final class ItemsLoading<T> extends ItemsState<T> {
  const ItemsLoading();
}

final class ItemsFailed<T> extends ItemsState<T> {
  const ItemsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class ItemsLoaded<T> extends ItemsState<T> {
  const ItemsLoaded({
    required this.items,
    this.cachedAt,
    this.isRefreshing = false,
    this.refreshFailure,
    this.failureTick = 0,
  });

  final List<T> items;

  /// غير null يعني أن البيانات من الكاش ولم تُحدَّث من السيرفر بعد.
  final DateTime? cachedAt;
  final bool isRefreshing;

  /// فشل تحديث لاحق مع بقاء البيانات القديمة. [failureTick] يزداد مع كل
  /// فشل حتى يصل للـ listener حتى لو تكرر نفس الخطأ.
  final Failure? refreshFailure;
  final int failureTick;

  ItemsLoaded<T> copyWith({
    List<T>? items,
    bool? isRefreshing,
    Failure? refreshFailure,
    int? failureTick,
  }) {
    return ItemsLoaded<T>(
      items: items ?? this.items,
      cachedAt: cachedAt,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      refreshFailure: refreshFailure ?? this.refreshFailure,
      failureTick: failureTick ?? this.failureTick,
    );
  }

  @override
  List<Object?> get props => [
        items,
        cachedAt,
        isRefreshing,
        refreshFailure,
        failureTick,
      ];
}
