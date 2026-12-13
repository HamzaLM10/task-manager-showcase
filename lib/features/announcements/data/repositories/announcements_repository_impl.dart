import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcements_repository.dart';
import '../datasources/announcements_local_data_source.dart';
import '../datasources/announcements_remote_data_source.dart';
import '../mappers/announcements_mappers.dart';

class AnnouncementsRepositoryImpl implements AnnouncementsRepository {
  const AnnouncementsRepositoryImpl({
    required AnnouncementsRemoteDataSource remote,
    required AnnouncementsLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final AnnouncementsRemoteDataSource _remote;
  final AnnouncementsLocalDataSource _local;
  final DataChangeBus _changes;

  @override
  Future<CachedList<Announcement>?> getCachedAnnouncements() async {
    try {
      final cached = await _local.read();
      if (cached == null) {
        return null;
      }
      return CachedList(
        [
          for (final item in cached.rows)
            if (item is Map<String, dynamic>) parseAnnouncement(item),
        ],
        cached.cachedAt,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Result<List<Announcement>>> getAnnouncements() {
    return guardResult(() async {
      final rows = await _remote.fetchAnnouncements();
      try {
        await _local.save(rows);
      } catch (_) {
        // الكاش تحسين فقط.
      }
      return [for (final json in rows) parseAnnouncement(json)];
    });
  }

  @override
  Future<Result<Announcement>> getAnnouncement(int id) {
    return guardResult(() async {
      return parseAnnouncement(await _remote.fetchAnnouncement(id));
    });
  }

  @override
  Future<Result<List<AnnouncementRecipient>>> getRecipients(int id) {
    return guardResult(() async {
      final rows = await _remote.fetchRecipients(id);
      return [for (final json in rows) parseRecipient(json)];
    });
  }

  @override
  Future<Result<Announcement>> createAnnouncement(
    AnnouncementDraft draft,
  ) async {
    final result = await guardResult(() async {
      return parseAnnouncement(await _remote.createAnnouncement(draft));
    });
    return _announce(result);
  }

  @override
  Future<Result<Announcement>> updateAnnouncement(
    int id, {
    required String title,
    required String body,
  }) async {
    final result = await guardResult(() async {
      return parseAnnouncement(
        await _remote.updateAnnouncement(id, title: title, body: body),
      );
    });
    return _announce(result);
  }

  @override
  Future<Result<void>> deleteAnnouncement(int id) async {
    final result = await guardResult(() => _remote.deleteAnnouncement(id));
    return _announce(result);
  }

  Result<T> _announce<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.announcements);
    }
    return result;
  }
}
