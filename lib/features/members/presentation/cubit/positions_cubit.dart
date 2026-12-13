import 'dart:async';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/cached_list.dart';
import '../../domain/entities/position.dart';
import '../../domain/usecases/positions_use_cases.dart';
import 'items_cubit.dart';

class PositionsCubit extends ItemsCubit<Position> {
  PositionsCubit({
    required GetCachedPositionsUseCase getCached,
    required GetPositionsUseCase getPositions,
    required CreatePositionUseCase createPosition,
    required UpdatePositionUseCase updatePosition,
  })  : _getCached = getCached,
        _getPositions = getPositions,
        _createPosition = createPosition,
        _updatePosition = updatePosition;

  final GetCachedPositionsUseCase _getCached;
  final GetPositionsUseCase _getPositions;
  final CreatePositionUseCase _createPosition;
  final UpdatePositionUseCase _updatePosition;

  @override
  Future<CachedList<Position>?> readCache() => _getCached();

  @override
  Future<Result<List<Position>>> fetchRemote() => _getPositions();

  Future<Failure?> create({required String name, bool isActive = true}) async {
    final result = await _createPosition(name: name, isActive: isActive);
    return result.fold<Failure?>(
      (failure) => failure,
      (created) {
        updateItems((items) => [...items, created]);
        unawaited(refresh());
        return null;
      },
    );
  }

  Future<Failure?> update(int id, {String? name, bool? isActive}) async {
    final result = await _updatePosition(
      id: id,
      name: name,
      isActive: isActive,
    );
    return result.fold<Failure?>(
      (failure) => failure,
      (updated) {
        updateItems(
          (items) => [
            for (final item in items) item.id == updated.id ? updated : item,
          ],
        );
        unawaited(refresh());
        return null;
      },
    );
  }
}
