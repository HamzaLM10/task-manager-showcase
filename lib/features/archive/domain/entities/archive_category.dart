import 'package:equatable/equatable.dart';

class ArchiveCategory extends Equatable {
  const ArchiveCategory({
    required this.id,
    required this.name,
    this.sortOrder,
    this.documentsCount = 0,
  });

  final int id;
  final String name;
  final int? sortOrder;
  final int documentsCount;

  @override
  List<Object?> get props => [id, name, sortOrder, documentsCount];
}
