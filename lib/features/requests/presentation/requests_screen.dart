import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import 'request_look.dart';
import 'request_providers.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.requests)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: AppButton(
          label: l10n.newRequest,
          icon: Icons.add_rounded,
          onPressed: () => context.push(Routes.newRequest),
        ),
      ),
      body: SafeArea(
        child: AsyncView(
          provider: requestsProvider,
          isEmpty: (requests) => requests.isEmpty,
          empty: MessageState(
            icon: Icons.description_outlined,
            title: l10n.noRequests,
            message: l10n.noRequestsText,
          ),
          builder: (context, requests) => ListView.separated(
            padding: Gap.page,
            itemCount: requests.length,
            separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
            itemBuilder: (context, index) {
              final request = requests[index];
              return AppCard(
                onTap: () => context.push(Routes.request(request.id)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBubble(Icons.description_outlined, color: context.palette.of(Tone.info)),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StaffText(request.typeName, style: context.text.titleMedium),
                          const SizedBox(height: Gap.xs),
                          RequestStatusChip(request.status),
                          if (request.staffNote != null) ...[
                            const SizedBox(height: Gap.xs),
                            StaffText(request.staffNote!),
                          ],
                          if (request.updatedAt != null)
                            Padding(
                              padding: const EdgeInsets.only(top: Gap.sm),
                              child: Text(
                                l10n.updatedAt(context.fmt.dateTime(request.updatedAt!)),
                                style: context.text.bodySmall?.copyWith(
                                  color: context.palette.muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: context.palette.muted),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
