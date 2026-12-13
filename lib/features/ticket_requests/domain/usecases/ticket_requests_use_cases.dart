import '../../../../core/error/result.dart';
import '../../../members/domain/entities/cached_list.dart';
import '../entities/ticket_filter.dart';
import '../entities/ticket_request.dart';
import '../repositories/ticket_requests_repository.dart';

class GetCachedTicketRequestsUseCase {
  const GetCachedTicketRequestsUseCase(this._repository);

  final TicketRequestsRepository _repository;

  Future<CachedList<TicketRequest>?> call() => _repository.getCachedTickets();
}

class GetTicketRequestsUseCase {
  const GetTicketRequestsUseCase(this._repository);

  final TicketRequestsRepository _repository;

  Future<Result<List<TicketRequest>>> call({
    String? search,
    TicketFilter filter = const TicketFilter(),
  }) {
    return _repository.getTickets(search: search, filter: filter);
  }
}

class GetTicketRequestUseCase {
  const GetTicketRequestUseCase(this._repository);

  final TicketRequestsRepository _repository;

  Future<Result<TicketRequest>> call(int id) => _repository.getTicket(id);
}

class ReviewTicketRequestUseCase {
  const ReviewTicketRequestUseCase(this._repository);

  final TicketRequestsRepository _repository;

  Future<Result<TicketRequest>> call({
    required TicketRequest ticket,
    required bool approve,
    String? rejectionReason,
  }) {
    return _repository.review(
      ticket: ticket,
      approve: approve,
      rejectionReason: rejectionReason,
    );
  }
}

class AssignTicketRequestUseCase {
  const AssignTicketRequestUseCase(this._repository);

  final TicketRequestsRepository _repository;

  Future<Result<TicketRequest>> call({
    required TicketRequest ticket,
    required List<int> assigneeIds,
    String? note,
  }) {
    return _repository.assign(
      ticket: ticket,
      assigneeIds: assigneeIds,
      note: note,
    );
  }
}
