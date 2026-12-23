import '../../../core/utils/json.dart';

enum StudentRequestStatus {
  received,
  inReview,
  needsInfo,
  ready,
  rejected;

  static StudentRequestStatus from(String status) => switch (status) {
    'in_review' => inReview,
    'needs_info' => needsInfo,
    'ready' => ready,
    'rejected' => rejected,
    _ => received,
  };
}

/// A kind of request, written by staff.
class RequestType {
  RequestType.fromJson(Json json)
    : id = json.str('id'),
      name = json.str('name'),
      instructions = json.strOrNull('instructions'),
      attachments = json.strOrNull('attachments'),
      minFiles = json.integer('min_files'),
      needsDates = json.flag('needs_dates');

  final String id;
  final String name;
  final String? instructions;
  final String? attachments;
  final int minFiles;
  final bool needsDates;
}

class RequestTypes {
  RequestTypes.fromJson(Json json)
    : maxFiles = json.integer('max_files'),
      maxFileMb = json.integer('max_file_mb'),
      maxTotalMb = json.integer('max_total_mb'),
      types = json.list('types', RequestType.fromJson);

  final int maxFiles;
  final int maxFileMb;

  /// All files of one request together.
  final int maxTotalMb;
  final List<RequestType> types;
}

class RequestFile {
  RequestFile.fromJson(Json json)
    : id = json.str('id'),
      name = json.str('name'),
      size = json.integer('size');

  final String id;
  final String name;
  final int size;
}

class RequestEvent {
  RequestEvent.fromJson(Json json)
    : status = StudentRequestStatus.from(json.str('status')),
      note = json.strOrNull('note'),
      byStudent = json.flag('by_student'),
      at = json.time('at');

  final StudentRequestStatus status;
  final String? note;
  final bool byStudent;
  final DateTime? at;
}

class StudentRequest {
  StudentRequest.fromJson(Json json)
    : id = json.str('id'),
      typeName = json.str('type_name'),
      status = StudentRequestStatus.from(json.str('status')),
      staffNote = json.strOrNull('staff_note'),
      createdAt = json.time('created_at'),
      updatedAt = json.time('updated_at'),
      text = json.strOrNull('text'),
      dateFrom = DateTime.tryParse(json.str('date_from')),
      dateTo = DateTime.tryParse(json.str('date_to')),
      files = json.list('files', RequestFile.fromJson),
      history = json.list('history', RequestEvent.fromJson);

  final String id;
  final String typeName;
  final StudentRequestStatus status;
  final String? staffNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Only in the details of one request.
  final String? text;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final List<RequestFile> files;
  final List<RequestEvent> history;
}
