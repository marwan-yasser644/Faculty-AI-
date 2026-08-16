import 'dart:convert';
import 'package:http/http.dart' as http;

/// كل الاتصال بسيرفر Flask (الـ API) بيمر من هنا.
///
/// [baseUrl] لازم تغيّره حسب مكان تشغيل التطبيق:
///   - إيموليتور Android على نفس اللابتوب  -> http://10.0.2.2:5000
///   - موبايل حقيقي على نفس الواي فاي       -> http://<IP بتاع اللابتوب>:5000
///     (مثال: http://192.168.1.15:5000 — هتلاقي الـ IP ده بأمر
///      `ipconfig` على ويندوز تحت "IPv4 Address")
///   - سيرفر حقيقي (Render/Railway/إلخ)      -> https://your-app.onrender.com
class ApiService {
  ApiService._();

  static const String baseUrl = 'http://10.0.2.2:5000';

  /// التوكن بيتخزن هنا في الذاكرة بعد تسجيل الدخول.
  /// (لو عايز يفضل محفوظ بعد إغلاق التطبيق، ضيف package اسمه
  /// shared_preferences بعدين واحفظه فيه بدل المتغير ده).
  static String? _token;
  static String? get token => _token;

  static Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  /// POST /api/student/login
  /// بترجع null لو نجح تسجيل الدخول، أو نص الخطأ لو فشل.
  static Future<String?> login(String studentId, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/student/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'student_id': studentId, 'password': password}),
      );

      final data = jsonDecode(res.body) as Map<String, dynamic>;

      if (res.statusCode == 200) {
        _token = data['token'] as String;
        return null; // null = مفيش خطأ
      }

      // السيرفر بيرجع {"error": "invalid_credentials"} أو غيرها
      switch (data['error']) {
        case 'invalid_credentials':
          return 'رقم الطالب أو كلمة المرور غير صحيحة.';
        default:
          return 'حدث خطأ، حاول مرة أخرى.';
      }
    } catch (e) {
      // مشكلة اتصال (السيرفر مش شغال / مفيش إنترنت / عنوان غلط)
      return 'تعذر الاتصال بالسيرفر. تأكد إن Flask شغال وإن baseUrl صحيح.';
    }
  }

  /// GET /api/student/me
  static Future<Map<String, dynamic>?> getProfile() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/student/me'),
        headers: _authHeaders,
      );
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      return data['student'] as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// POST /api/student/change-password
  /// بترجع null لو نجح، أو نص الخطأ لو فشل.
  static Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/student/change-password'),
        headers: _authHeaders,
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );

      if (res.statusCode == 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      switch (data['error']) {
        case 'current_password_incorrect':
          return 'كلمة المرور الحالية غير صحيحة.';
        case 'new_password_too_short':
          return 'كلمة المرور الجديدة يجب أن تكون 8 أحرف على الأقل.';
        default:
          return 'حدث خطأ، حاول مرة أخرى.';
      }
    } catch (_) {
      return 'تعذر الاتصال بالسيرفر.';
    }
  }

  /// GET /api/student/attendance
  static Future<Map<String, dynamic>?> getAttendance() async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/student/attendance'),
        headers: _authHeaders,
      );
      if (res.statusCode != 200) return null;
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static void logout() {
    _token = null;
  }
}