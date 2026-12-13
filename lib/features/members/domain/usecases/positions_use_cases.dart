import '../../../../core/error/result.dart';
import '../entities/cached_list.dart';
import '../entities/position.dart';
import '../repositories/positions_repository.dart';

class GetCachedPositionsUseCase {
  const GetCachedPositionsUseCase(this._repository);

  final PositionsRepository _repository;

  Future<CachedList<Position>?> call() => _repository.getCachedPositions();
}

class GetPositionsUseCase {
  const GetPositionsUseCase(this._repository);

  final PositionsRepository _repository;

  Future<Result<List<Position>>> call() => _repository.getPositions();
}

class CreatePositionUseCase {
  const CreatePositionUseCase(this._repository);

  final PositionsRepository _repository;

  Future<Result<Position>> call({required String name, bool isActive = true}) {
    return _repository.createPosition(name: name, isActive: isActive);
  }
}

class UpdatePositionUseCase {
  const UpdatePositionUseCase(this._repository);

  final PositionsRepository _repository;

  Future<Result<Position>> call({
    required int id,
    String? name,
    bool? isActive,
  }) {
    return _repository.updatePosition(id: id, name: name, isActive: isActive);
  }
}
