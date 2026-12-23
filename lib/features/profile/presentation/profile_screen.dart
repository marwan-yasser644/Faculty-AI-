import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final auth = ref.watch(authProvider);
    if (auth is! SignedIn) return const Scaffold();
    final student = auth.student;
    final study = [
      (Icons.school_outlined, l10n.academicLevel, student.level),
      (Icons.apartment_outlined, l10n.department, student.department),
    ];
    final contact = [
      (Icons.email_outlined, l10n.email, student.email),
      (Icons.phone_outlined, l10n.phone, student.phone),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: ref.read(authProvider.notifier).refreshProfile,
          child: ListView(
            padding: Gap.page,
            children: [
              BrandCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      foregroundImage: student.photoUrl == null
                          ? null
                          : NetworkImage(student.photoUrl!),
                      onForegroundImageError: student.photoUrl == null ? null : (_, _) {},
                      child: const Icon(
                        Icons.person_outline_rounded,
                        size: Sizes.iconLarge,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: Gap.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.fmt.name(en: student.nameEn, ar: student.nameAr),
                            style: context.text.titleLarge?.copyWith(color: Colors.white),
                          ),
                          Text(
                            l10n.codeIs(student.code),
                            style: context.text.bodyMedium?.copyWith(color: BrandCard.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              for (final (title, fields) in [
                (l10n.studyInfo, study),
                (l10n.contactInfo, contact),
              ])
                if (fields.any((field) => field.$3 != null)) ...[
                  SectionTitle(title),
                  AppCardList(
                    children: [
                      for (final (icon, label, value) in fields)
                        if (value != null)
                          ListTile(
                            leading: IconBubble(
                              icon,
                              color: context.palette.of(Tone.info),
                              size: 18,
                            ),
                            title: Text(context.fmt.level(value)),
                            subtitle: Text(label),
                          ),
                    ],
                  ),
                ],
              SectionTitle(l10n.account),
              AppCardList(
                children: [
                  LinkTile(
                    icon: Icons.lock_outline_rounded,
                    title: l10n.changePassword,
                    onTap: () => context.push(Routes.changePassword),
                  ),
                  LinkTile(
                    icon: Icons.notifications_outlined,
                    title: l10n.notificationSettings,
                    onTap: () => context.push(Routes.notificationSettings),
                  ),
                  LinkTile(
                    icon: Icons.settings_outlined,
                    title: l10n.settings,
                    onTap: () => context.push(Routes.settings),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
