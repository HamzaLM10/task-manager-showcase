import '../../../../core/error/result.dart';
import '../entities/cached_list.dart';
import '../entities/position.dart';

abstract class PositionsRepository {
  Future<CachedList<Position>?> getCachedPositions();

  Future<Result<List<Position>>> getPositions();

  Future<Result<Position>> createPosition({
    required String name,
    bool isActive = true,
  });

  /// تعديل جزئي: ما لم يُمرَّر لا يُرسل للسيرفر.
  Future<Result<Position>> updatePosition({
    required int id,
    String? name,
    bool? isActive,
  });
}
