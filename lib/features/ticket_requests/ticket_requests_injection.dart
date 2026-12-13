import 'package:get_it/get_it.dart';

import '../../core/database/app_database.dart';
import '../../core/events/data_change_bus.dart';
import '../../core/network/api_client.dart';
import '../members/domain/usecases/members_use_cases.dart';
import 'data/datasources/ticket_requests_local_data_source.dart';
import 'data/datasources/ticket_requests_remote_data_source.dart';
import 'data/repositories/ticket_requests_repository_impl.dart';
import 'domain/entities/ticket_request.dart';
import 'domain/repositories/ticket_requests_repository.dart';
import 'domain/usecases/ticket_requests_use_cases.dart';
import 'presentation/cubit/assignable_members_cubit.dart';
import 'presentation/cubit/ticket_details_cubit.dart';
import 'presentation/cubit/ticket_requests_cubit.dart';

/// يجب استدعاؤها من main.dart بعد registerMembersDependencies (يعتمد
/// الإسناد والفلتر على GetMembersUseCase).
void registerTicketRequestsDependencies(GetIt getIt) {
  getIt
    ..registerLazySingleton<TicketRequestsRemoteDataSource>(
      () => TicketRequestsRemoteDataSource(getIt<ApiClient>()),
    )
    ..registerLazySingleton<TicketRequestsLocalDataSource>(
      () => TicketRequestsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<TicketRequestsRepository>(
      () => TicketRequestsRepositoryImpl(
        remote: getIt<TicketRequestsRemoteDataSource>(),
        local: getIt<TicketRequestsLocalDataSource>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerLazySingleton<GetCachedTicketRequestsUseCase>(
      () => GetCachedTicketRequestsUseCase(getIt<TicketRequestsRepository>()),
    )
    ..registerLazySingleton<GetTicketRequestsUseCase>(
      () => GetTicketRequestsUseCase(getIt<TicketRequestsRepository>()),
    )
    ..registerLazySingleton<GetTicketRequestUseCase>(
      () => GetTicketRequestUseCase(getIt<TicketRequestsRepository>()),
    )
    ..registerLazySingleton<ReviewTicketRequestUseCase>(
      () => ReviewTicketRequestUseCase(getIt<TicketRequestsRepository>()),
    )
    ..registerLazySingleton<AssignTicketRequestUseCase>(
      () => AssignTicketRequestUseCase(getIt<TicketRequestsRepository>()),
    )
    ..registerFactory<TicketRequestsCubit>(
      () => TicketRequestsCubit(
        getCached: getIt<GetCachedTicketRequestsUseCase>(),
        getTickets: getIt<GetTicketRequestsUseCase>(),
        review: getIt<ReviewTicketRequestUseCase>(),
        assign: getIt<AssignTicketRequestUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactoryParam<TicketDetailsCubit, int, TicketRequest?>(
      (ticketId, initial) => TicketDetailsCubit(
        ticketId: ticketId,
        initial: initial,
        getTicket: getIt<GetTicketRequestUseCase>(),
        review: getIt<ReviewTicketRequestUseCase>(),
        assign: getIt<AssignTicketRequestUseCase>(),
        changes: getIt<DataChangeBus>(),
      ),
    )
    ..registerFactory<AssignableMembersCubit>(
      () => AssignableMembersCubit(getMembers: getIt<GetMembersUseCase>()),
    );
}
