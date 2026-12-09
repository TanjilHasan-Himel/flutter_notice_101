enum NoticeFailureType { offline, server, unexpected }

class NoticeFailure implements Exception {
  const NoticeFailure(this.type, [this.message]);

  final NoticeFailureType type;
  final String? message;

  @override
  String toString() =>
      'NoticeFailure($type${message != null ? ': $message' : ''})';
}
