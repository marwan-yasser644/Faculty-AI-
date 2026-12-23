import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../notifications/presentation/notification_providers.dart';

/// The greeting, the name, the level and the bell, in white on the blue header.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadCountProvider);
    final auth = ref.watch(authProvider);
    final student = auth is SignedIn ? auth.student : null;
    final photo = student?.photoUrl;
    final soft = Colors.white.withValues(alpha: 0.85);
    final greeting = now.hour < 12
        ? l10n.goodMorning
        : now.hour < 17
        ? l10n.goodAfternoon
        : l10n.goodEvening;

    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            hint: l10n.profile,
            child: InkWell(
              onTap: () => context.push(Routes.profile),
              borderRadius: BorderRadius.circular(Corner.control),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Gap.xs),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      foregroundImage: photo == null ? null : NetworkImage(photo),
                      onForegroundImageError: photo == null ? null : (_, _) {},
                      child: const Icon(Icons.person_outline_rounded, color: Colors.white),
                    ),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(greeting, style: context.text.bodySmall?.copyWith(color: soft)),
                          if (student != null)
                            Text(
                              context.fmt.name(en: student.nameEn, ar: student.nameAr),
                              style: context.text.titleLarge?.copyWith(color: Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          if (student?.level case final level?)
                            Text(
                              context.fmt.level(level),
                              style: context.text.bodySmall?.copyWith(color: soft),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: Gap.sm),
        IconButton(
          tooltip: unread == 0 ? l10n.notifications : l10n.unreadNotifications(unread),
          onPressed: () => context.push(Routes.notifications),
          style: IconButton.styleFrom(
            minimumSize: const Size.square(Sizes.touch),
            foregroundColor: Colors.white,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
          ),
          icon: Badge.count(
            count: unread,
            isLabelVisible: unread > 0,
            backgroundColor: AppColors.accentRed,
            textColor: Colors.white,
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
      ],
    );
  }
}
