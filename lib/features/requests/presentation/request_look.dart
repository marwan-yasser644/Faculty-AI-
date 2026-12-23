import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/student_request.dart';

(String, Tone, IconData) requestLook(AppLocalizations l10n, StudentRequestStatus status) =>
    switch (status) {
      StudentRequestStatus.received => (l10n.requestReceived, Tone.info, Icons.inbox_outlined),
      StudentRequestStatus.inReview => (
        l10n.requestInReview,
        Tone.info,
        Icons.manage_search_rounded,
      ),
      StudentRequestStatus.needsInfo => (
        l10n.requestNeedsInfo,
        Tone.warning,
        Icons.priority_high_rounded,
      ),
      StudentRequestStatus.ready => (l10n.requestReady, Tone.success, Icons.check_rounded),
      StudentRequestStatus.rejected => (l10n.requestRejected, Tone.danger, Icons.close_rounded),
    };

class RequestStatusChip extends StatelessWidget {
  const RequestStatusChip(this.status, {super.key});

  final StudentRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, tone, icon) = requestLook(context.l10n, status);
    return StatusChip(label, tone: tone, icon: icon);
  }
}
