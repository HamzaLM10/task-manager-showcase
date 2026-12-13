import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/usecases/announcements_use_cases.dart';
import 'announcement_details_state.dart';

class AnnouncementDetailsCubit extends Cubit<AnnouncementDetailsState> {
  AnnouncementDetailsCubit({
    required int announcementId,
    Announcement? initial,
    required GetAnnouncementUseCase getAnnouncement,
    required GetAnnouncementRecipientsUseCase getRecipients,
    required DeleteAnnouncementUseCase deleteAnnouncement,
    required DataChangeBus changes,
  })  : _id = announcementId,
        _getAnnouncement = getAnnouncement,
        _getRecipients = getRecipients,
        _deleteAnnouncement = deleteAnnouncement,
        super(
          initial == null
              ? const AnnouncementDetailsLoading()
              : AnnouncementDetailsLoaded(announcement: initial),
        ) {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.announcements && !_deleting) {
        unawaited(load());
      }
    });
  }

  final int _id;
  final GetAnnouncementUseCase _getAnnouncement;
  final GetAnnouncementRecipientsUseCase _getRecipients;
  final DeleteAnnouncementUseCase _deleteAnnouncement;
  late final StreamSubscription<DataChange> _subscription;

  bool _deleting = false;
  int _loadId = 0;

  /// التعميم أولاً ثم المستلمون (كلاهما يُحدَّث بصمت إن كانت هناك بيانات).
  Future<void> load() async {
    final loadId = ++_loadId;

    final result = await _getAnnouncement(_id);
    if (isClosed || loadId != _loadId) {
      return;
    }
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      if (state is! AnnouncementDetailsLoaded) {
        emit(AnnouncementDetailsFailed(failure));
      }
      return;
    }
    final announcement = result.fold<Announcement?>((_) => null, (d) => d);
    if (announcement == null) {
      return;
    }
    final current = state;
    emit(
      current is AnnouncementDetailsLoaded
          ? current.copyWith(announcement: announcement)
          : AnnouncementDetailsLoaded(announcement: announcement),
    );

    final recipientsResult = await _getRecipients(_id);
    if (isClosed || loadId != _loadId) {
      return;
    }
    final latest = state;
    if (latest is! AnnouncementDetailsLoaded) {
      return;
    }
    recipientsResult.fold<void>(
      (f) => emit(latest.copyWith(clearRecipients: true, recipientsFailure: f)),
      (list) => emit(latest.copyWith(recipients: list)),
    );
  }

  /// حذف التعميم. يُرجع الفشل أو null عند النجاح.
  Future<Failure?> delete() async {
    _deleting = true;
    final result = await _deleteAnnouncement(_id);
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      _deleting = false;
    }
    return failure;
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
