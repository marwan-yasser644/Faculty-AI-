import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/loader.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/help.dart';

final helpProvider = Loader.provider(
  '/api/help',
  (json) => json
      .list('sections', HelpSection.fromJson)
      .where((section) => section.items.isNotEmpty)
      .toList(),
  saveAs: 'help',
);

/// Questions, offices, hours and contacts. Staff write all of it.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static (String, IconData) _look(AppLocalizations l10n, String kind) => switch (kind) {
    'office' => (l10n.helpOffices, Icons.location_city_outlined),
    'hours' => (l10n.helpHours, Icons.schedule_rounded),
    'contact' => (l10n.helpContacts, Icons.contact_phone_outlined),
    _ => (l10n.helpQuestions, Icons.quiz_outlined),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.help)),
      body: SafeArea(
        child: AsyncView(
          provider: helpProvider,
          isEmpty: (sections) => sections.isEmpty,
          empty: MessageState(icon: Icons.help_outline_rounded, title: l10n.noHelp),
          builder: (context, sections) => ListView(
            // The first title brings its own space.
            padding: Gap.page.copyWith(top: 0),
            children: [
              for (final section in sections) ...[
                SectionTitle(_look(l10n, section.kind).$1),
                AppCardList(
                  children: [
                    for (final item in section.items)
                      Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          leading: IconBubble(
                            _look(l10n, section.kind).$2,
                            color: context.palette.of(Tone.info),
                            size: 18,
                          ),
                          title: Text(item.title, style: context.text.titleSmall),
                          childrenPadding: const EdgeInsets.fromLTRB(Gap.lg, 0, Gap.lg, Gap.lg),
                          expandedAlignment: AlignmentDirectional.centerStart,
                          // Selectable, to copy a phone number or an address.
                          children: [SelectableText(
                              item.body,
                              style: context.text.bodyLarge,
                              textDirection: directionOf(item.body),
                            )],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
