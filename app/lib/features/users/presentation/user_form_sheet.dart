import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/widgets/app_alert.dart';
import '../../../core/ui/widgets/app_button.dart';
import '../../../core/ui/widgets/app_text_field.dart';
import '../../../core/ui/widgets/feedback.dart';
import '../../../core/ui/widgets/segmented.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/role_label.dart';
import '../application/users_controller.dart';
import '../data/users_repository.dart';

/// What the sheet did: a toast message, and the saved user (null if deleted).
typedef UserFormResult = ({String message, AppUser? user});

/// Opens the create/edit sheet. [role] presets the role of a new account;
/// with [lockRole] it can't be changed (e.g. "New foreman").
Future<UserFormResult?> showUserForm(
  BuildContext context, {
  AppUser? user,
  UserRole role = UserRole.foreman,
  bool lockRole = false,
}) {
  return showModalBottomSheet<UserFormResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (_) => UserFormSheet(user: user, role: role, lockRole: lockRole),
  );
}

class UserFormSheet extends ConsumerStatefulWidget {
  const UserFormSheet({
    super.key,
    this.user,
    this.role = UserRole.foreman,
    this.lockRole = false,
  });

  final AppUser? user;
  final UserRole role;
  final bool lockRole;

  @override
  ConsumerState<UserFormSheet> createState() => _UserFormSheetState();
}

class _UserFormSheetState extends ConsumerState<UserFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.name);
  late final _login = TextEditingController(text: widget.user?.login);
  late final _phone = TextEditingController(text: widget.user?.phone);
  final _password = TextEditingController();
  late UserRole _role = widget.user?.role ?? widget.role;
  late bool _active = widget.user?.isActive ?? true;

  bool _saving = false;
  String? _error;
  Map<String, List<String>> _fieldErrors = const {};

  bool get _isEdit => widget.user != null;

  @override
  void dispose() {
    _name.dispose();
    _login.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _serverError(String field) => _fieldErrors[field]?.firstOrNull;

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;

    final l10n = context.l10n;
    final controller = ref.read(usersControllerProvider.notifier);
    final draft = UserDraft(
      name: _name.text.trim(),
      login: _login.text.trim(),
      phone: _phone.text.trim(),
      role: _role,
      isActive: _active,
      password: _password.text,
    );

    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });

    try {
      if (_isEdit) {
        final saved = await controller.save(widget.user!.id, draft);
        ref.read(authControllerProvider.notifier).updateUser(saved);
        if (mounted) {
          Navigator.of(context).pop((message: l10n.saved, user: saved));
        }
      } else {
        final created = await controller.create(draft);
        if (mounted) {
          Navigator.of(context).pop((message: l10n.userCreated, user: created));
        }
      }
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

  static const _knownFields = {
    'name',
    'login',
    'phone',
    'role',
    'password',
    'is_active',
  };

  Future<void> _delete() async {
    final l10n = context.l10n;
    final user = widget.user!;
    final ok = await showConfirmDialog(
      context,
      title: l10n.deleteUserTitle,
      body: l10n.deleteUserBody(user.name),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;

    setState(() => _saving = true);
    try {
      await ref.read(usersControllerProvider.notifier).delete(user.id);
      if (mounted) {
        Navigator.of(context).pop((message: l10n.userDeleted, user: null));
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = l10n.errorText(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final isSelf =
        widget.user?.id == ref.watch(authControllerProvider).value?.id;
    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l10n.fieldRequired : null;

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
                _isEdit
                    ? l10n.editUser
                    : widget.lockRole && _role == UserRole.foreman
                    ? l10n.newForeman
                    : l10n.newUser,
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                AppAlert(_error!),
                const SizedBox(height: 16),
              ],
              AppTextField(
                label: l10n.nameLabel,
                controller: _name,
                validator: required,
                errorText: _serverError('name'),
                textInputAction: TextInputAction.next,
                autofocus: !_isEdit,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.loginLabel,
                controller: _login,
                validator: required,
                errorText: _serverError('login'),
                prefixIcon: LucideIcons.atSign,
                keyboardType: TextInputType.visiblePassword,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._-]')),
                  TextInputFormatter.withFunction(
                    (_, v) => v.copyWith(text: v.text.toLowerCase()),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.phoneLabel,
                controller: _phone,
                hint: '+998 90 123 45 67',
                errorText: _serverError('phone'),
                prefixIcon: LucideIcons.phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]')),
                ],
              ),
              if (!isSelf && !widget.lockRole) ...[
                const SizedBox(height: 16),
                Text(l10n.roleLabel, style: context.text.labelLarge),
                const SizedBox(height: 6),
                AppSegmented<UserRole>(
                  value: _role,
                  onChanged: (r) => setState(() => _role = r),
                  options: [
                    for (final r in UserRole.values)
                      SegmentOption(r, r.label(l10n)),
                  ],
                ),
                if (_serverError('role') case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      error,
                      style: context.text.bodySmall?.copyWith(
                        color: c.destructive,
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              AppTextField(
                label: _isEdit ? l10n.newPasswordLabel : l10n.passwordLabel,
                controller: _password,
                obscure: true,
                showPasswordLabel: l10n.showPassword,
                hidePasswordLabel: l10n.hidePassword,
                helper: _isEdit ? l10n.passwordKeepHint : l10n.passwordNewHint,
                errorText: _serverError('password'),
                prefixIcon: LucideIcons.lock,
                autofillHints: const [AutofillHints.newPassword],
                validator: (v) {
                  final value = v ?? '';
                  if (!_isEdit && value.isEmpty) return l10n.fieldRequired;
                  if (value.isNotEmpty && value.length < 8) {
                    return l10n.passwordNewHint;
                  }
                  return null;
                },
              ),
              if (_isEdit && !isSelf) ...[
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.activeLabel, style: context.text.labelLarge),
                  subtitle: Text(
                    l10n.activeHint,
                    style: context.text.bodySmall,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              AppButton(
                label: _isEdit ? l10n.save : l10n.create,
                onPressed: _save,
                loading: _saving,
                size: AppButtonSize.lg,
                expand: true,
              ),
              if (_isEdit && !isSelf) ...[
                const SizedBox(height: 8),
                AppButton(
                  label: l10n.deleteUser,
                  icon: LucideIcons.trash2,
                  variant: AppButtonVariant.ghost,
                  expand: true,
                  onPressed: _saving ? null : _delete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
