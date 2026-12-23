import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/file_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/student_request.dart';
import 'file_field.dart';
import 'request_look.dart';
import 'request_providers.dart';

class RequestScreen extends StatelessWidget {
  const RequestScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.requestDetails)),
      body: SafeArea(
        child: AsyncView(
          provider: requestProvider(id),
          builder: (context, request) => ListView(
            padding: Gap.page,
            children: [
              Text(request.typeName, style: context.text.headlineSmall),
              const SizedBox(height: Gap.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: RequestStatusChip(request.status),
              ),
              if (request.staffNote != null) ...[
                const SizedBox(height: Gap.md),
                AppCard(
                  tone: requestLook(l10n, request.status).$2,
                  child: StaffText(request.staffNote!, style: context.text.bodyLarge),
                ),
              ],
              if (request.status == StudentRequestStatus.needsInfo) ...[
                const SizedBox(height: Gap.lg),
                _ReplyForm(request.id),
              ],
              SectionTitle(l10n.yourRequest),
              if (request.text != null)
                AppCard(child: StaffText(request.text!, style: context.text.bodyLarge)),
              if (request.dateFrom != null && request.dateTo != null)
                InfoLine(
                  Icons.date_range_rounded,
                  l10n.timeRange(fmt.date(request.dateFrom!), fmt.date(request.dateTo!)),
                ),
              for (final file in request.files) ...[
                const SizedBox(height: Gap.sm),
                Card(child: _FileTile(request.id, file)),
              ],
              SectionTitle(l10n.requestHistory),
              for (final (index, event) in request.history.reversed.indexed)
                _EventLine(event, isFirst: index == 0, isLast: index == request.history.length - 1),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileTile extends ConsumerStatefulWidget {
  const _FileTile(this.requestId, this.file);

  final String requestId;
  final RequestFile file;

  @override
  ConsumerState<_FileTile> createState() => _FileTileState();
}

class _FileTileState extends ConsumerState<_FileTile> {
  bool _isBusy = false;

  Future<void> _open() async {
    setState(() => _isBusy = true);
    final result = await ref.read(requestActionsProvider).openFile(widget.requestId, widget.file);
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (!result.isShown) {
      showMessage(
        context,
        result.problem == null ? context.l10n.noAppForFile : context.fmt.problem(result.problem!),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.insert_drive_file_outlined),
    title: Text(widget.file.name),
    subtitle: Text(context.l10n.fileKb((widget.file.size / 1024).ceil())),
    trailing: _isBusy
        ? const SizedBox.square(
            dimension: Sizes.icon,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : const Icon(Icons.open_in_new_rounded),
    onTap: _isBusy ? null : _open,
  );
}

class _EventLine extends StatelessWidget {
  const _EventLine(this.event, {required this.isFirst, required this.isLast});

  final RequestEvent event;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final (label, tone, icon) = requestLook(context.l10n, event.status);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TimelineRail(
            color: context.palette.of(tone),
            isFirst: isFirst,
            isLast: isLast,
            isFilled: isFirst,
            dotAt: 18,
          ),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Gap.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: Sizes.iconSmall, color: context.palette.of(tone)),
                      const SizedBox(width: Gap.sm),
                      Expanded(child: Text(label, style: context.text.titleSmall)),
                    ],
                  ),
                  Text(
                    [
                      if (event.byStudent) context.l10n.byYou else context.l10n.byStaff,
                      if (event.at != null) context.fmt.dateTime(event.at!),
                    ].join(' · '),
                    style: context.text.bodySmall?.copyWith(color: context.palette.muted),
                  ),
                  if (event.note != null) StaffText(event.note!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown only while staff wait for more information.
class _ReplyForm extends ConsumerStatefulWidget {
  const _ReplyForm(this.requestId);

  final String requestId;

  @override
  ConsumerState<_ReplyForm> createState() => _ReplyFormState();
}

class _ReplyFormState extends ConsumerState<_ReplyForm> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  List<PickedFile> _files = const [];
  bool _isBusy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_isBusy || !_form.currentState!.validate()) return;
    setState(() => _isBusy = true);
    final l10n = context.l10n;
    final problem = await ref
        .read(requestActionsProvider)
        .reply(widget.requestId, _text.text.trim(), _files);
    if (!mounted) return;
    setState(() => _isBusy = false);
    showMessage(
      context,
      problem == null ? l10n.replySent : context.fmt.problem(problem),
      isError: problem != null,
      isDone: problem == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final limits = ref.watch(requestTypesProvider).valueOrNull?.data;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _text,
            label: l10n.yourReply,
            maxLines: 4,
            maxLength: 2000,
            validator: (value) => value.trim().isEmpty ? l10n.requestTextRequired : null,
          ),
          if (limits != null) ...[
            const SizedBox(height: Gap.sm),
            FileField(
              files: _files,
              limits: limits,
              onChanged: (files) => setState(() => _files = files),
            ),
          ],
          const SizedBox(height: Gap.lg),
          AppButton(label: l10n.sendReply, onPressed: _send, isLoading: _isBusy),
        ],
      ),
    );
  }
}
