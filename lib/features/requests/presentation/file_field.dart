import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/services/file_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/student_request.dart';

/// Chooses files and checks the limits of the college before sending.
class FileField extends ConsumerWidget {
  const FileField({
    super.key,
    required this.files,
    required this.limits,
    required this.onChanged,
    this.label,
  });

  final List<PickedFile> files;
  final RequestTypes limits;
  final ValueChanged<List<PickedFile>> onChanged;
  final String? label;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final List<PickedFile> picked;
    try {
      picked = await ref.read(fileServiceProvider).pick();
    } catch (_) {
      if (context.mounted) showMessage(context, l10n.fileNotRead, isError: true);
      return;
    }
    final maxBytes = limits.maxFileMb * 1024 * 1024;
    final fitting = picked.where((file) => file.size <= maxBytes).toList();
    final all = [...files, ...fitting];
    final total = all.fold(0, (sum, file) => sum + file.size);
    if (total > limits.maxTotalMb * 1024 * 1024) {
      if (context.mounted) {
        showMessage(context, l10n.filesTooLarge(limits.maxTotalMb), isError: true);
      }
      return;
    }
    if (context.mounted) {
      if (fitting.length < picked.length) {
        showMessage(context, l10n.fileTooLarge(limits.maxFileMb), isError: true);
      } else if (all.length > limits.maxFiles) {
        showMessage(context, l10n.tooManyFiles(limits.maxFiles), isError: true);
      }
    }
    onChanged(all.take(limits.maxFiles).toList());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) InfoLine(Icons.attach_file_rounded, label!),
        for (final file in files)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.insert_drive_file_outlined),
            title: Text(file.name),
            trailing: IconButton(
              tooltip: l10n.removeFile,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => onChanged([...files]..remove(file)),
            ),
          ),
        if (files.length < limits.maxFiles)
          AppButton(
            label: l10n.addFile,
            icon: Icons.attach_file_rounded,
            kind: ButtonKind.secondary,
            onPressed: () => _add(context, ref),
          ),
        const SizedBox(height: Gap.xs),
        Text(
          l10n.fileRules(limits.maxFiles, limits.maxTotalMb),
          style: context.text.bodySmall?.copyWith(color: context.palette.muted),
        ),
      ],
    );
  }
}
