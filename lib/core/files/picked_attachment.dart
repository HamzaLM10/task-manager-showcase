import 'package:equatable/equatable.dart';

/// ملف اختاره المستخدم من جهازه لإرفاقه (بتعليق أو مشروع).
class PickedAttachment extends Equatable {
  const PickedAttachment({
    required this.path,
    required this.name,
    required this.size,
  });

  final String path;
  final String name;

  /// الحجم بالبايت.
  final int size;

  @override
  List<Object?> get props => [path, name, size];
}
