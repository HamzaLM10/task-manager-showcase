import 'package:equatable/equatable.dart';

import 'archive_document.dart';

/// معرّف شريحة "بدون تصنيف" في الفلتر (لا يطابق أي id حقيقي).
const int archiveUncategorizedId = -1;

enum ArchiveSort { createdAt, expiresOn, issuedOn, name }

/// فترة بين يومين (شاملة الطرفين).
class ArchiveDateRange extends Equatable {
  const ArchiveDateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime? date) {
    if (date == null) {
      return false;
    }
    final day = DateTime(date.year, date.month, date.day);
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(end.year, end.month, end.day);
    return !day.isBefore(from) && !day.isAfter(to);
  }

  @override
  List<Object?> get props => [start, end];
}

/// فلتر وترتيب قائمة الأرشيف، يُطبَّقان محلياً على القائمة المحمّلة.
class ArchiveFilter extends Equatable {
  const ArchiveFilter({
    this.categoryId,
    this.status,
    this.issuedRange,
    this.expiryRange,
    this.sort = ArchiveSort.createdAt,
    this.descending = true,
  });

  final int? categoryId;
  final ArchiveStatus? status;
  final ArchiveDateRange? issuedRange;
  final ArchiveDateRange? expiryRange;
  final ArchiveSort sort;
  final bool descending;

  /// أي شيء غير الشرائح (التي لها مكانها في الصفحة): يضيء زر الفلتر.
  bool get hasSheetFilter =>
      status != null ||
      issuedRange != null ||
      expiryRange != null ||
      sort != ArchiveSort.createdAt ||
      !descending;

  ArchiveFilter withCategory(int? id) {
    return ArchiveFilter(
      categoryId: id,
      status: status,
      issuedRange: issuedRange,
      expiryRange: expiryRange,
      sort: sort,
      descending: descending,
    );
  }

  ArchiveFilter withSheet({
    required ArchiveStatus? status,
    required ArchiveDateRange? issuedRange,
    required ArchiveDateRange? expiryRange,
    required ArchiveSort sort,
    required bool descending,
  }) {
    return ArchiveFilter(
      categoryId: categoryId,
      status: status,
      issuedRange: issuedRange,
      expiryRange: expiryRange,
      sort: sort,
      descending: descending,
    );
  }

  List<ArchiveDocument> apply(List<ArchiveDocument> items) {
    final list = [
      for (final document in items)
        if (_matches(document)) document,
    ];
    list.sort(_compare);
    return list;
  }

  bool _matches(ArchiveDocument d) {
    final category = categoryId;
    if (category != null) {
      if (category == archiveUncategorizedId) {
        if (d.category != null) {
          return false;
        }
      } else if (d.category?.id != category) {
        return false;
      }
    }
    if (status != null && d.status != status) {
      return false;
    }
    final issued = issuedRange;
    if (issued != null && !issued.contains(d.issuedOn)) {
      return false;
    }
    final expiry = expiryRange;
    if (expiry != null && !expiry.contains(d.expiresOn)) {
      return false;
    }
    return true;
  }

  int _compare(ArchiveDocument a, ArchiveDocument b) {
    final result = switch (sort) {
      ArchiveSort.name => _directed(
          a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        ),
      ArchiveSort.expiresOn => _compareDates(a.expiresOn, b.expiresOn),
      ArchiveSort.issuedOn => _compareDates(a.issuedOn, b.issuedOn),
      ArchiveSort.createdAt => _compareDates(a.createdAt, b.createdAt),
    };
    if (result != 0) {
      return result;
    }
    return b.id.compareTo(a.id);
  }

  int _directed(int value) => descending ? -value : value;

  /// التواريخ الفارغة في النهاية مهما كان الاتجاه.
  int _compareDates(DateTime? a, DateTime? b) {
    if (a == null && b == null) {
      return 0;
    }
    if (a == null) {
      return 1;
    }
    if (b == null) {
      return -1;
    }
    return _directed(a.compareTo(b));
  }

  @override
  List<Object?> get props =>
      [categoryId, status, issuedRange, expiryRange, sort, descending];
}
