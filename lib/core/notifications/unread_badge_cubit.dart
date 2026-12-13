import 'package:flutter_bloc/flutter_bloc.dart';

/// عدد الإشعارات غير المقروءة المعروض على أجراس التطبيق كلها. حالة واحدة
/// مشتركة (singleton) تعيش في core حتى تقرأها أي صفحة دون أن تعرف feature
/// الإشعارات. من يحدّثها هو feature الإشعارات فقط.
class UnreadBadgeCubit extends Cubit<int> {
  UnreadBadgeCubit() : super(0);

  void set(int count) {
    final value = count < 0 ? 0 : count;
    if (value != state) {
      emit(value);
    }
  }

  void decrement([int by = 1]) => set(state - by);

  void reset() => set(0);
}
