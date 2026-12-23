import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/error/failure.dart';
import '../../../core/services/file_service.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../../home/presentation/home_providers.dart';
import '../domain/student_request.dart';

final requestsProvider = Loader.provider(
  '/api/requests',
  (json) => json.list('requests', StudentRequest.fromJson),
  saveAs: 'requests',
);

final requestTypesProvider = Loader.provider('/api/requests/types', RequestTypes.fromJson);

final requestProvider = StateNotifierProvider.autoDispose
    .family<Loader<StudentRequest>, AsyncValue<Loaded<StudentRequest>>, String>(
      (ref, id) => Loader(
        ref.watch(apiProvider),
        ref.watch(localStoreProvider),
        '/api/requests/$id',
        StudentRequest.fromJson,
        now: ref.watch(clockProvider),
      ),
    );

final requestActionsProvider = Provider((ref) => RequestActions(ref));

class RequestActions {
  RequestActions(this._ref);

  final Ref _ref;

  Future<Failure?> create({
    required String typeId,
    required String text,
    DateTime? from,
    DateTime? to,
    List<PickedFile> files = const [],
  }) => _send('/api/requests', {
    'type_id': typeId,
    'text': text,
    if (from != null) 'date_from': dateParam(from),
    if (to != null) 'date_to': dateParam(to),
  }, files);

  Future<Failure?> reply(String id, String text, List<PickedFile> files) =>
      _send('/api/requests/$id/reply', {'text': text}, files);

  Future<Failure?> _send(String path, Map<String, String> fields, List<PickedFile> files) async {
    try {
      await _ref.read(apiProvider).upload(path, () async {
        final form = FormData.fromMap(fields);
        for (final file in files) {
          form.files.add(
            MapEntry('files', MultipartFile.fromBytes(await file.read(), filename: file.name)),
          );
        }
        return form;
      });
      _ref
        ..invalidate(requestsProvider)
        ..invalidate(requestProvider)
        ..invalidate(tasksProvider);
      return null;
    } on Failure catch (failure) {
      return failure;
    }
  }

  /// Downloads a private file with the login and shows it.
  Future<({Failure? problem, bool isShown})> openFile(String requestId, RequestFile file) async {
    try {
      final bytes = await _ref
          .read(apiProvider)
          .bytes('/api/requests/$requestId/files/${file.id}');
      return (problem: null, isShown: await _ref.read(fileServiceProvider).open(file.name, bytes));
    } on Failure catch (failure) {
      return (problem: failure, isShown: false);
    }
  }
}
