import '../../../../core/error/result.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../../domain/entities/ticket_filter.dart';
import '../../domain/entities/ticket_request.dart';
import '../../domain/repositories/ticket_requests_repository.dart';
import '../datasources/ticket_requests_local_data_source.dart';
import '../datasources/ticket_requests_remote_data_source.dart';
import '../mappers/ticket_requests_mappers.dart';

class TicketRequestsRepositoryImpl implements TicketRequestsRepository {
  const TicketRequestsRepositoryImpl({
    required TicketRequestsRemoteDataSource remote,
    required TicketRequestsLocalDataSource local,
    required DataChangeBus changes,
  })  : _remote = remote,
        _local = local,
        _changes = changes;

  final TicketRequestsRemoteDataSource _remote;
  final TicketRequestsLocalDataSource _local;
  final DataChangeBus _changes;

  @override
  Future<CachedList<TicketRequest>?> getCachedTickets() async {
    try {
      final cached = await _local.readRows();
      if (cached == null) {
        return null;
      }
      return CachedList(
        sortTickets([for (final json in cached.rows) parseTicketRequest(json)]),
        cached.cachedAt,
      );
    } catch (_) {
      // كاش تالف: نتجاهله.
      return null;
    }
  }

  @override
  Future<Result<List<TicketRequest>>> getTickets({
    String? search,
    TicketFilter filter = const TicketFilter(),
  }) {
    return guardResult(() async {
      final query = search?.trim();
      final rows = await _remote.fetchTickets(
        search: query == null || query.isEmpty ? null : query,
        filter: filter,
      );
      // القائمة الكاملة فقط تُخزَّن؛ نتائج البحث والفلتر لا.
      if ((query == null || query.isEmpty) && filter.isEmpty) {
        try {
          await _local.saveRows(rows);
        } catch (_) {
          // الكاش تحسين فقط.
        }
      }
      return sortTickets([for (final json in rows) parseTicketRequest(json)]);
    });
  }

  @override
  Future<Result<TicketRequest>> getTicket(int id) {
    return guardResult(() async {
      return parseTicketRequest(await _remote.fetchTicket(id));
    });
  }

  @override
  Future<Result<TicketRequest>> review({
    required TicketRequest ticket,
    required bool approve,
    String? rejectionReason,
  }) async {
    final result = await guardResult(() async {
      final json = await _remote.review(
        ticket.id,
        approve: approve,
        rejectionReason: rejectionReason,
      );
      return parseTicketRequest(json, previous: ticket);
    });
    return _announce(result);
  }

  @override
  Future<Result<TicketRequest>> assign({
    required TicketRequest ticket,
    required List<int> assigneeIds,
    String? note,
  }) async {
    final result = await guardResult(() async {
      final json = await _remote.assign(
        ticket.id,
        assigneeIds: assigneeIds,
        note: note,
      );
      return parseTicketRequest(json, previous: ticket);
    });
    return _announce(result);
  }

  Result<T> _announce<T>(Result<T> result) {
    if (result is Success<T>) {
      _changes.notify(DataChange.ticketRequests);
    }
    return result;
  }
}
