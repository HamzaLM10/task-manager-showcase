import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/announcement.dart';

abstract class AnnouncementsRepository {
  Future<CachedList<Announcement>?> getCachedAnnouncements();

  Future<Result<List<Announcement>>> getAnnouncements();

  Future<Result<Announcement>> getAnnouncement(int id);

  Future<Result<List<AnnouncementRecipient>>> getRecipients(int id);

  Future<Result<Announcement>> createAnnouncement(AnnouncementDraft draft);

  /// التعديل للعنوان والنص فقط؛ المستلمون لا يتغيرون بعد النشر.
  Future<Result<Announcement>> updateAnnouncement(
    int id, {
    required String title,
    required String body,
  });

  Future<Result<void>> deleteAnnouncement(int id);
}
