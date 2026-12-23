enum FailureKind {
  /// No connection, or the server did not answer in time.
  offline,

  /// The login ended. The app returns to the login screen.
  session,

  /// The server refused the request and said why.
  rejected,
  notFound,
  server,

  /// The secure storage of the phone did not answer in time.
  slowPhone,
}

/// The only error type that repositories throw.
class Failure implements Exception {
  const Failure(this.kind, {this.message, this.code, this.status, this.data = const {}});

  final FailureKind kind;

  /// The Arabic message from the server, if it sent one.
  final String? message;

  /// The stable reason code from the server, for example `drop_closed`.
  final String? code;
  final int? status;
  final Map<String, dynamic> data;

  bool get isOffline => kind == FailureKind.offline;

  @override
  String toString() => 'Failure($kind, $status, $code)';
}
