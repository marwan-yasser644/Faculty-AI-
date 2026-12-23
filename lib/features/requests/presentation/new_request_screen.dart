import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/file_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/student_request.dart';
import 'file_field.dart';
import 'request_providers.dart';

/// First the kind of request, then its form.
class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key});

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  RequestType? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = _type;
    return PopScope(
      canPop: type == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _type = null);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(type?.name ?? l10n.newRequest)),
        body: SafeArea(
          child: AsyncView(
            provider: requestTypesProvider,
            isEmpty: (types) => types.types.isEmpty,
            empty: MessageState(icon: Icons.description_outlined, title: l10n.noRequestTypes),
            builder: (context, types) => type != null
                ? _RequestForm(type: type, limits: types)
                : ListView(
                    padding: Gap.page,
                    children: [
                      Text(l10n.chooseRequestType, style: context.text.titleMedium),
                      const SizedBox(height: Gap.md),
                      AppCardList(
                        children: [
                          for (final item in types.types)
                            LinkTile(
                              icon: Icons.description_outlined,
                              title: item.name,
                              onTap: () => setState(() => _type = item),
                            ),
                        ],
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _RequestForm extends ConsumerStatefulWidget {
  const _RequestForm({required this.type, required this.limits});

  final RequestType type;
  final RequestTypes limits;

  @override
  ConsumerState<_RequestForm> createState() => _RequestFormState();
}

class _RequestFormState extends ConsumerState<_RequestForm> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  List<PickedFile> _files = const [];
  DateTimeRange? _dates;
  bool _isBusy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final dates = await showDateRangePicker(
      context: context,
      initialDateRange: _dates,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (dates != null && mounted) setState(() => _dates = dates);
  }

  Future<void> _send() async {
    final l10n = context.l10n;
    final type = widget.type;
    if (_isBusy || !_form.currentState!.validate()) return;
    final missing = type.needsDates && _dates == null
        ? l10n.datesRequired
        : _files.length < type.minFiles
        ? l10n.filesRequired(type.minFiles)
        : null;
    if (missing != null) {
      showMessage(context, missing, isError: true);
      return;
    }
    setState(() => _isBusy = true);
    final problem = await ref
        .read(requestActionsProvider)
        .create(
          typeId: type.id,
          text: _text.text.trim(),
          from: _dates?.start,
          to: _dates?.end,
          files: _files,
        );
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (problem != null) {
      showMessage(context, context.fmt.problem(problem), isError: true);
      return;
    }
    showMessage(context, l10n.requestSent, isDone: true);
    // The "back" of this page returns to the list of types, so leave it directly.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final type = widget.type;
    final dates = _dates;
    return Form(
      key: _form,
      child: ListView(
        padding: Gap.page,
        children: [
          if (type.instructions != null) ...[
            AppCard(tone: Tone.info, child: StaffText(type.instructions!)),
            const SizedBox(height: Gap.lg),
          ],
          if (type.needsDates) ...[
            AppButton(
              label: dates == null
                  ? l10n.chooseDates
                  : l10n.timeRange(fmt.shortDay(dates.start), fmt.shortDay(dates.end)),
              icon: Icons.date_range_rounded,
              kind: ButtonKind.secondary,
              onPressed: _pickDates,
            ),
            const SizedBox(height: Gap.lg),
          ],
          AppTextField(
            controller: _text,
            label: l10n.requestText,
            maxLines: 5,
            maxLength: 2000,
            validator: (value) => value.trim().isEmpty ? l10n.requestTextRequired : null,
          ),
          const SizedBox(height: Gap.lg),
          FileField(
            files: _files,
            limits: widget.limits,
            label: type.attachments == null ? null : l10n.attachmentsAre(type.attachments!),
            onChanged: (files) => setState(() => _files = files),
          ),
          const SizedBox(height: Gap.xl),
          AppButton(label: l10n.sendRequest, onPressed: _send, isLoading: _isBusy),
        ],
      ),
    );
  }
}
