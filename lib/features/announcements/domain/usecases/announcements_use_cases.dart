import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/announcement.dart';
import '../repositories/announcements_repository.dart';

class GetCachedAnnouncementsUseCase {
  const GetCachedAnnouncementsUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<CachedList<Announcement>?> call() {
    return _repository.getCachedAnnouncements();
  }
}

class GetAnnouncementsUseCase {
  const GetAnnouncementsUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<List<Announcement>>> call() => _repository.getAnnouncements();
}

class GetAnnouncementUseCase {
  const GetAnnouncementUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<Announcement>> call(int id) => _repository.getAnnouncement(id);
}

class GetAnnouncementRecipientsUseCase {
  const GetAnnouncementRecipientsUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<List<AnnouncementRecipient>>> call(int id) {
    return _repository.getRecipients(id);
  }
}

class CreateAnnouncementUseCase {
  const CreateAnnouncementUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<Announcement>> call(AnnouncementDraft draft) {
    return _repository.createAnnouncement(draft);
  }
}

class UpdateAnnouncementUseCase {
  const UpdateAnnouncementUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<Announcement>> call(
    int id, {
    required String title,
    required String body,
  }) {
    return _repository.updateAnnouncement(id, title: title, body: body);
  }
}

class DeleteAnnouncementUseCase {
  const DeleteAnnouncementUseCase(this._repository);

  final AnnouncementsRepository _repository;

  Future<Result<void>> call(int id) => _repository.deleteAnnouncement(id);
}
