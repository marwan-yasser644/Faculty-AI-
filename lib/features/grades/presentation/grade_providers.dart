import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../../home/presentation/home_providers.dart';
import '../domain/grades.dart';

// Marks are private, so they are never saved on the phone.
final gradesProvider = Loader.provider('/api/grades', Grades.fromJson);

final appealsProvider = Loader.provider(
  '/api/grades/appeals',
  (json) => json.list('appeals', Appeal.fromJson),
);

final sendAppealProvider = Provider(
  (ref) => (String resultId, String text) async {
    try {
      await ref.read(apiProvider).post('/api/grades/appeals', {
        'result_id': resultId,
        'text': text,
      });
      ref
        ..invalidate(gradesProvider)
        ..invalidate(appealsProvider)
        ..invalidate(tasksProvider);
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  },
);
