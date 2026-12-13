import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/shared_document.dart';
import '../../domain/usecases/shared_documents_use_cases.dart';

sealed class SharedDocumentDetailsState extends Equatable {
  const SharedDocumentDetailsState();

  @override
  List<Object?> get props => const [];
}

final class SharedDocumentDetailsLoading extends SharedDocumentDetailsState {
  const SharedDocumentDetailsLoading();
}

final class SharedDocumentDetailsFailed extends SharedDocumentDetailsState {
  const SharedDocumentDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class SharedDocumentDetailsLoaded extends SharedDocumentDetailsState {
  const SharedDocumentDetailsLoaded(this.document);

  final SharedDocument document;

  @override
  List<Object?> get props => [document];
}

class SharedDocumentDetailsCubit extends Cubit<SharedDocumentDetailsState> {
  SharedDocumentDetailsCubit({
    required int documentId,
    SharedDocument? initial,
    required GetSharedDocumentUseCase getDocument,
    required DeleteSharedDocumentUseCase deleteDocument,
    required DataChangeBus changes,
  })  : _id = documentId,
        _getDocument = getDocument,
        _deleteDocument = deleteDocument,
        super(
          initial == null
              ? const SharedDocumentDetailsLoading()
              : SharedDocumentDetailsLoaded(initial),
        ) {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.sharedDocuments && !_deleting) {
        unawaited(load());
      }
    });
  }

  final int _id;
  final GetSharedDocumentUseCase _getDocument;
  final DeleteSharedDocumentUseCase _deleteDocument;
  late final StreamSubscription<DataChange> _subscription;

  bool _deleting = false;
  int _loadId = 0;

  Future<void> load() async {
    final loadId = ++_loadId;
    final result = await _getDocument(_id);
    if (isClosed || loadId != _loadId) {
      return;
    }
    result.fold(
      (failure) {
        if (state is! SharedDocumentDetailsLoaded) {
          emit(SharedDocumentDetailsFailed(failure));
        }
      },
      (document) => emit(SharedDocumentDetailsLoaded(document)),
    );
  }

  /// حذف المستند. يُرجع الفشل أو null عند النجاح.
  Future<Failure?> delete() async {
    _deleting = true;
    final result = await _deleteDocument(_id);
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
