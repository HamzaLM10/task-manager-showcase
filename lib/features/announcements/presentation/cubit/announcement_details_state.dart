import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/announcement.dart';

sealed class AnnouncementDetailsState extends Equatable {
  const AnnouncementDetailsState();

  @override
  List<Object?> get props => const [];
}

final class AnnouncementDetailsLoading extends AnnouncementDetailsState {
  const AnnouncementDetailsLoading();
}

final class AnnouncementDetailsFailed extends AnnouncementDetailsState {
  const AnnouncementDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class AnnouncementDetailsLoaded extends AnnouncementDetailsState {
  const AnnouncementDetailsLoaded({
    required this.announcement,
    this.recipients,
    this.recipientsFailure,
  });

  final Announcement announcement;

  /// null = ما زالوا يُحمَّلون (أو فشل التحميل: انظر [recipientsFailure]).
  final List<AnnouncementRecipient>? recipients;
  final Failure? recipientsFailure;

  AnnouncementDetailsLoaded copyWith({
    Announcement? announcement,
    List<AnnouncementRecipient>? recipients,
    Failure? recipientsFailure,
    bool clearRecipients = false,
  }) {
    return AnnouncementDetailsLoaded(
      announcement: announcement ?? this.announcement,
      recipients: clearRecipients ? null : recipients ?? this.recipients,
      recipientsFailure: clearRecipients
          ? recipientsFailure
          : recipients != null
              ? null
              : recipientsFailure ?? this.recipientsFailure,
    );
  }

  @override
  List<Object?> get props => [announcement, recipients, recipientsFailure];
}
