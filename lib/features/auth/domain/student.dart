import '../../../core/utils/json.dart';

class Student {
  const Student({
    required this.id,
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.email,
    required this.level,
    this.phone,
    this.department,
    this.photoUrl,
    this.mustChangePassword = false,
  });

  Student.fromJson(Json json)
    : this(
        id: json.str('id'),
        code: json.str('student_id'),
        nameEn: json.str('full_name_en'),
        nameAr: json.str('full_name_ar'),
        email: json.strOrNull('email'),
        level: json.strOrNull('academic_year'),
        phone: json.strOrNull('phone'),
        department: json.strOrNull('department'),
        photoUrl: json.strOrNull('photo_url'),
        mustChangePassword: json.flag('must_change_password'),
      );

  final String id;
  final String code;
  final String nameEn;
  final String nameAr;

  // Null when the college did not record it. The screens hide empty fields.
  final String? email;
  final String? level;
  final String? phone;
  final String? department;
  final String? photoUrl;
  final bool mustChangePassword;
}
