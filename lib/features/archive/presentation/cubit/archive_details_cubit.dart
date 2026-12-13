import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/events/data_change_bus.dart';
import '../../domain/entities/archive_document.dart';
import '../../domain/usecases/archive_use_cases.dart';

sealed class ArchiveDetailsState extends Equatable {
  const ArchiveDetailsState();

  @override
  List<Object?> get props => const [];
}

final class ArchiveDetailsLoading extends ArchiveDetailsState {
  const ArchiveDetailsLoading();
}

final class ArchiveDetailsFailed extends ArchiveDetailsState {
  const ArchiveDetailsFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class ArchiveDetailsLoaded extends ArchiveDetailsState {
  const ArchiveDetailsLoaded(this.document);

  final ArchiveDocument document;

  @override
  List<Object?> get props => [document];
}

class ArchiveDetailsCubit extends Cubit<ArchiveDetailsState> {
  ArchiveDetailsCubit({
    required int documentId,
    ArchiveDocument? initial,
    required GetArchiveDocumentUseCase getDocument,
    required DeleteArchiveDocumentUseCase deleteDocument,
    required DataChangeBus changes,
  })  : _id = documentId,
        _getDocument = getDocument,
        _deleteDocument = deleteDocument,
        super(
          initial == null
              ? const ArchiveDetailsLoading()
              : ArchiveDetailsLoaded(initial),
        ) {
    _subscription = changes.stream.listen((change) {
      if (change == DataChange.archive && !_deleting) {
        unawaited(load());
      }
    });
  }

  final int _id;
  final GetArchiveDocumentUseCase _getDocument;
  final DeleteArchiveDocumentUseCase _deleteDocument;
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
        if (state is! ArchiveDetailsLoaded) {
          emit(ArchiveDetailsFailed(failure));
        }
      },
      (document) => emit(ArchiveDetailsLoaded(document)),
    );
  }

  /// ينقل المستند إلى السلة. يُرجع الفشل أو null عند النجاح.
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
