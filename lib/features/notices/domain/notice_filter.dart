import 'package:notice_101/features/notices/domain/notice.dart';

enum NoticeStatusFilter { all, unread }

class NoticeFilter {
  const NoticeFilter({this.status = NoticeStatusFilter.all, this.category});

  final NoticeStatusFilter status;
  final NoticeCategory? category;

  NoticeFilter copyWith({
    NoticeStatusFilter? status,
    NoticeCategory? Function()? category,
  }) {
    return NoticeFilter(
      status: status ?? this.status,
      category: category != null ? category() : this.category,
    );
  }

  List<Notice> apply(List<Notice> items) {
    return items
        .where((notice) {
          if (status == NoticeStatusFilter.unread && notice.isRead) {
            return false;
          }
          if (category != null && notice.category != category) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoticeFilter &&
          status == other.status &&
          category == other.category;

  @override
  int get hashCode => Object.hash(status, category);
}
