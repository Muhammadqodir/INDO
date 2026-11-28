import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_alert.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/segmented.dart';
import '../application/projects_controller.dart';
import '../data/projects_repository.dart';
import '../domain/project.dart';
import 'project_labels.dart';

/// Create or edit a project. Resolves to the saved project.
Future<Project?> showProjectForm(BuildContext context, {Project? project}) {
  return showModalBottomSheet<Project>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (_) => ProjectFormSheet(project: project),
  );
}

class ProjectFormSheet extends ConsumerStatefulWidget {
  const ProjectFormSheet({super.key, this.project});

  final Project? project;

  @override
  ConsumerState<ProjectFormSheet> createState() => _ProjectFormSheetState();
}

class _ProjectFormSheetState extends ConsumerState<ProjectFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.project?.name);
  late final _address = TextEditingController(text: widget.project?.address);
  late final _description = TextEditingController(
    text: widget.project?.description,
  );
  late ProjectStatus _status = widget.project?.status ?? ProjectStatus.design;

  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  bool get _isEdit => widget.project != null;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _serverError(String field) => _fieldErrors[field]?.firstOrNull;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    final actions = ref.read(projectActionsProvider);
    final draft = ProjectDraft(
      name: _name.text.trim(),
      address: _address.text.trim(),
      description: _description.text.trim(),
      status: _status,
    );

    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });

    try {
      final project = _isEdit
          ? await actions.update(widget.project!.id, draft)
          : await actions.create(draft);
      if (mounted) Navigator.of(context).pop(project);
    } on ValidationException catch (e) {
      setState(() {
        _fieldErrors = e.errors;
        if (!e.errors.keys.any(_knownFields.contains)) _error = e.message;
      });
    } on ApiException catch (e) {
      setState(() => _error = l10n.errorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  static const _knownFields = {'name', 'address', 'description', 'status'};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isEdit ? l10n.editProject : l10n.newProject,
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                AppAlert(_error!),
                const SizedBox(height: 16),
              ],
              AppTextField(
                label: l10n.projectNameLabel,
                hint: l10n.projectNameHint,
                controller: _name,
                autofocus: !_isEdit,
                errorText: _serverError('name'),
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.addressLabel,
                hint: l10n.optional,
                controller: _address,
                prefixIcon: LucideIcons.mapPin,
                errorText: _serverError('address'),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.descriptionLabel,
                hint: l10n.optional,
                controller: _description,
                errorText: _serverError('description'),
                minLines: 2,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 16),
              Text(l10n.stageLabel, style: context.text.labelLarge),
              const SizedBox(height: 6),
              AppSegmented<ProjectStatus>(
                value: _status,
                onChanged: (s) => setState(() => _status = s),
                options: [
                  for (final s in ProjectStatus.values)
                    SegmentOption(s, s.label(l10n)),
                ],
              ),
              if (_serverError('status') case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    error,
                    style: context.text.bodySmall?.copyWith(
                      color: c.destructive,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              AppButton(
                label: _isEdit ? l10n.save : l10n.create,
                onPressed: _save,
                loading: _saving,
                size: AppButtonSize.lg,
                expand: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
