import 'dart:async';

import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../../members/presentation/cubit/items_cubit.dart';
import '../../../members/presentation/cubit/items_state.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/announcements_use_cases.dart';

/// قائمة التعاميم. يعيد استعمال أساس القوائم المشترك (كاش أولاً ثم تحديث،
/// وبقاء البيانات القديمة عند فشل التحديث). البحث والفلترة محلياً في الصفحة.
class AnnouncementsCubit extends ItemsCubit<Announcement> {
  AnnouncementsCubit({
    required GetCachedAnnouncementsUseCase getCached,
    required GetAnnouncementsUseCase getAnnouncements,
    required DataChangeBus changes,
  })  : _getCached = getCached,
        _getAnnouncements = getAnnouncements {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.announcements &&
          state is! ItemsLoading<Announcement>) {
        unawaited(fetch());
      }
    });
  }

  final GetCachedAnnouncementsUseCase _getCached;
  final GetAnnouncementsUseCase _getAnnouncements;
  late final StreamSubscription<DataChange> _subscription;

  @override
  Future<CachedList<Announcement>?> readCache() => _getCached();

  @override
  Future<Result<List<Announcement>>> fetchRemote() => _getAnnouncements();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
