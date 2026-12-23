import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../domain/schedule.dart';

/// One week, by its Saturday. Each week is saved for use without internet.
final weekProvider = StateNotifierProvider.autoDispose
    .family<Loader<WeekSchedule>, AsyncValue<Loaded<WeekSchedule>>, DateTime>((ref, saturday) {
      final day = dateParam(saturday);
      return Loader(
        ref.watch(apiProvider),
        ref.watch(localStoreProvider),
        '/api/schedule/weekly',
        WeekSchedule.fromJson,
        query: {'week_start': day},
        saveAs: 'week.$day',
        now: ref.watch(clockProvider),
      );
    });
