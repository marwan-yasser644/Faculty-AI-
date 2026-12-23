import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/grades.dart';
import 'grade_providers.dart';

Future<void> showAppealSheet(BuildContext context, CourseGrade course) =>
    showAppSheet<void>(context, (_) => _AppealForm(course));

class _AppealForm extends ConsumerStatefulWidget {
  const _AppealForm(this.course);

  final CourseGrade course;

  @override
  ConsumerState<_AppealForm> createState() => _AppealFormState();
}

class _AppealFormState extends ConsumerState<_AppealForm> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  bool _isBusy = false;
  Object? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isBusy || !_form.currentState!.validate()) return;
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    final problem = await ref.read(sendAppealProvider)(widget.course.resultId!, _text.text.trim());
    if (!mounted) return;
    if (problem == null) {
      showMessage(context, context.l10n.appealSent, isDone: true);
      Navigator.pop(context);
    } else {
      setState(() {
        _isBusy = false;
        _problem = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final course = widget.course;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.appeal, style: context.text.titleLarge),
          Text(context.fmt.name(en: course.nameEn, ar: course.nameAr)),
          const SizedBox(height: Gap.lg),
          if (_problem != null) ...[
            AppCard(tone: Tone.danger, child: Text(context.fmt.problem(_problem!))),
            const SizedBox(height: Gap.lg),
          ],
          AppTextField(
            controller: _text,
            label: l10n.appealText,
            maxLines: 5,
            maxLength: 2000,
            validator: (value) => value.trim().isEmpty ? l10n.appealTextRequired : null,
          ),
          const SizedBox(height: Gap.sm),
          AppButton(label: l10n.sendAppeal, onPressed: _send, isLoading: _isBusy),
        ],
      ),
    );
  }
}
