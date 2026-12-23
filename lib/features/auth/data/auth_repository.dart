import '../../../core/network/api.dart';
import '../../../core/storage/local_store.dart';
import '../../../core/storage/secure_store.dart';
import '../../../core/utils/json.dart';
import '../domain/student.dart';

class AuthRepository {
  AuthRepository(this._api, this._secure, this._local);

  final Api _api;
  final SecureStore _secure;
  final LocalStore _local;

  static const _student = 'student';

  /// Reads the saved login. True when there is one.
  Future<bool> loadLogin() async {
    await _secure.load();
    return _secure.refreshToken != null;
  }

  Student? savedStudent() {
    final saved = _local.saved(_student);
    return saved == null ? null : Student.fromJson(saved.data);
  }

  Future<Student> login(String code, String password) async {
    final answer = await _api.postPublic('/api/auth/login', {
      'username': code,
      'password': password,
    });
    await _local.clearSaved();
    await _secure.saveTokens(answer.str('access_token'), answer.str('refresh_token'));
    return _keep(answer.object('student'));
  }

  Future<Student> profile() async => _keep(await _api.get('/api/student/profile'));

  Future<Student> _keep(Json student) async {
    await _local.save(_student, student);
    return Student.fromJson(student);
  }

  /// The server ends every login and answers with new tokens for this phone.
  Future<void> changePassword(String current, String next) async {
    final answer = await _api.post('/api/auth/change-password', {
      'current_password': current,
      'new_password': next,
    });
    await _secure.saveTokens(answer.str('access_token'), answer.str('refresh_token'));
    final student = _local.saved(_student)?.data;
    if (student != null) {
      await _local.save(_student, {...student, 'must_change_password': false});
    }
  }

  /// Always ends the login on this phone, also without internet.
  Future<void> logout() async {
    try {
      await _api.post('/api/auth/logout').timeout(const Duration(seconds: 5));
    } catch (_) {
      // The refresh token is deleted below in any case.
    }
    await forget();
  }

  Future<void> forget() async {
    await _secure.clearTokens();
    await _local.clearSaved();
  }
}
