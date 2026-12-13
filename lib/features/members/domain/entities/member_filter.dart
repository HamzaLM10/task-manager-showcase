import 'package:equatable/equatable.dart';

/// فلتر قائمة الأعضاء: الدور (manager / employee) وحالة التفعيل.
/// القيمة null تعني "الكل".
class MemberFilter extends Equatable {
  const MemberFilter({this.role, this.isActive});

  final String? role;
  final bool? isActive;

  bool get isEmpty => role == null && isActive == null;

  @override
  List<Object?> get props => [role, isActive];
}
