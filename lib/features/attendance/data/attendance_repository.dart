import '../../../core/error/failure.dart';
import '../../../core/network/api.dart';
import '../../../core/services/location_service.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/utils/json.dart';
import '../domain/attendance.dart';

class SubmitResult {
  const SubmitResult(this.outcome, {this.courseName, this.at, this.problem, this.location});

  final SubmitOutcome outcome;
  final String? courseName;
  final DateTime? at;
  final Failure? problem;

  /// Why the phone could not give its position.
  final LocationProblem? location;
}

class AttendanceRepository {
  AttendanceRepository(this._api, this._location, this._secure);

  final Api _api;
  final LocationService _location;
  final SecureStore _secure;

  /// Sends one session id. The server decides everything, also whether the
  /// position is needed, so a missing position is not an error here.
  Future<SubmitResult> submit(String sessionId) async {
    final position = await _location.current();
    try {
      final answer = await _api.post('/api/attendance/submit', {
        'qr_token': sessionId,
        'latitude': position.latitude,
        'longitude': position.longitude,
        'device_id': await _secure.deviceId(),
      });
      return SubmitResult(
        SubmitOutcome.recorded,
        courseName: answer.strOrNull('course_name'),
        at: answer.time('submitted_at'),
      );
    } on Failure catch (failure) {
      return SubmitResult(
        failure.isOffline ? SubmitOutcome.offline : SubmitOutcome.fromCode(failure.code),
        courseName: failure.data.strOrNull('course_name'),
        at: failure.data.time('submitted_at'),
        problem: failure,
        location: position.problem,
      );
    }
  }
}
