import 'package:equatable/equatable.dart';

class Pagination extends Equatable {
  const Pagination({
    required this.total,
    required this.count,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      total: json['total'] as int? ?? 0,
      count: json['count'] as int? ?? 0,
      perPage: json['per_page'] as int? ?? 0,
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
    );
  }

  final int total;
  final int count;
  final int perPage;
  final int currentPage;
  final int lastPage;

  bool get hasNextPage => currentPage < lastPage;

  @override
  List<Object?> get props => [total, count, perPage, currentPage, lastPage];
}

class ApiResponse {
  const ApiResponse({
    required this.statusCode,
    this.message,
    this.data,
    this.pagination,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    final rawPagination = json['pagination'];
    return ApiResponse(
      statusCode: json['status_code'] as int? ?? 0,
      message: json['message'] as String?,
      data: json['data'],
      pagination: rawPagination is Map<String, dynamic>
          ? Pagination.fromJson(rawPagination)
          : null,
    );
  }

  final int statusCode;
  final String? message;
  final Object? data;
  final Pagination? pagination;
}