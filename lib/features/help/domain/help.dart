import '../../../core/utils/json.dart';

class HelpItem {
  HelpItem.fromJson(Json json) : title = json.str('title'), body = json.str('body');

  final String title;
  final String body;
}

class HelpSection {
  HelpSection.fromJson(Json json)
    : kind = json.str('section'),
      items = json.list('items', HelpItem.fromJson);

  /// `question`, `office`, `hours` or `contact`.
  final String kind;
  final List<HelpItem> items;
}
