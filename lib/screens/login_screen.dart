import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../deployment/deployment_providers.dart';
import '../l10n/l10n_extensions.dart';
import '../models/people_models.dart';
import '../providers/people_providers.dart';
import '../providers/server_session_provider.dart';
import '../store/remote_server_client.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_card.dart';
import '../widgets/fingerprint_hint.dart';
import '../widgets/person_avatar.dart';
import '../widgets/person_password_dialog.dart';

/// Shown before the app shell whenever people exist and there is no active
/// (or no longer trusted, per `requirePasswordLogin`) session.
///
/// When password login is on: name + password (and optional biometrics).
/// When off: a tappable list of people.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  bool _biometricsAvailable = false;
  String? _error;

  /// Set from the profile picker. Only read while password login is off: with
  /// it on the password form is the only screen, so this flag cannot reach
  /// the picker.
  bool _passwordFormOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareBiometrics());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _prepareBiometrics() async {
    final state = ref.read(peopleProvider);
    if (!state.requirePasswordLogin) return;
    final last = state.lastSessionPerson;
    if (last != null && _nameController.text.isEmpty) {
      _nameController.text = last.name;
    }
    final available = await ref
        .read(peopleProvider.notifier)
        .biometricAuth
        .isAvailable;
    if (!mounted) return;
    setState(() => _biometricsAvailable = available);
    // Not unasked on Linux. No system prompt comes up there to cancel, and the
    // password field stays shut for as long as the reader is waited on.
    if (available &&
        state.canUnlockWithBiometrics &&
        !biometricPromptIsSilent) {
      await _unlockWithBiometrics();
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || password.isEmpty) {
      setState(() => _error = l10n.loginMissingFields);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    if (ref.read(deploymentConfigProvider).isServer) {
      try {
        await ref
            .read(serverSessionProvider.notifier)
            .login(name: name, password: password);
        if (!mounted) return;
        setState(() => _isSubmitting = false);
      } on Object catch (error) {
        if (!mounted) return;
        setState(() {
          _isSubmitting = false;
          _error = switch (error) {
            RemoteServerException(statusCode: 401) =>
              l10n.loginInvalidCredentials,
            RemoteServerException() => l10n.errorGeneric(error.message),
            _ => l10n.connectionFailedUnreachable,
          };
        });
      }
      return;
    }

    final person = await ref
        .read(peopleProvider.notifier)
        .login(name, password);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (person == null) _error = l10n.loginInvalidCredentials;
    });
  }

  Future<void> _unlockWithBiometrics() async {
    final l10n = context.l10n;
    showFingerprintHint(context);
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    final person = await ref
        .read(peopleProvider.notifier)
        .loginWithBiometrics(localizedReason: l10n.biometricUnlockReason);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (person == null) _error = l10n.biometricUnlockFailed;
    });
  }

  Future<void> _selectPerson(Person person) async {
    if (person.hasPassword) {
      await showPersonPasswordDialog(context, ref, person);
      return;
    }
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    final selected = await ref
        .read(peopleProvider.notifier)
        .selectPerson(person.id);
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      if (selected == null) _error = context.l10n.loginInvalidCredentials;
    });
  }

  void _setPasswordForm(bool open) {
    _passwordController.clear();
    setState(() {
      _passwordFormOpen = open;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isServer = ref.watch(deploymentConfigProvider).isServer;
    if (isServer) {
      return _buildPasswordForm(context, canBiometric: false, canGoBack: false);
    }

    final peopleState = ref.watch(peopleProvider);
    final passwordRequired =
        peopleState.requirePasswordLogin || peopleState.passwordsUnread;
    if (!passwordRequired && !_passwordFormOpen) {
      return _buildPersonPicker(context, peopleState.people);
    }

    final canBiometric =
        _biometricsAvailable && peopleState.canUnlockWithBiometrics;

    return _buildPasswordForm(
      context,
      canBiometric: canBiometric,
      canGoBack: !passwordRequired,
    );
  }

  Widget _buildPasswordForm(
    BuildContext context, {
    required bool canBiometric,
    required bool canGoBack,
  }) {
    final l10n = context.l10n;
    final colors = context.colors;

    return AuthCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(title: l10n.appTitle, subtitle: l10n.loginSubtitle),
          const SizedBox(height: 28),
          TextField(
            controller: _nameController,
            autofillHints: const [AutofillHints.username],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.username),
            enabled: !_isSubmitting,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.password,
              suffixIcon: IconButton(
                tooltip: _obscurePassword
                    ? l10n.serverShowPassword
                    : l10n.serverHidePassword,
                icon: Icon(
                  _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 18,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            enabled: !_isSubmitting,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.danger, fontSize: 13)),
          ],
          if (ref.watch(peopleProvider).passwordsUnread) ...[
            const SizedBox(height: 12),
            Text(
              l10n.loginPasswordsUnread,
              style: TextStyle(color: colors.danger, fontSize: 13),
            ),
            TextButton(
              onPressed: ref.read(peopleProvider.notifier).retryPasswords,
              child: Text(l10n.credentialsLockedAction),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.login),
            ),
          ),
          if (canBiometric) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _isSubmitting ? null : _unlockWithBiometrics,
              icon: const Icon(LucideIcons.fingerprint, size: 18),
              label: Text(l10n.unlockWithBiometrics),
            ),
          ],
          if (canGoBack) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _isSubmitting ? null : () => _setPasswordForm(false),
              child: Text(l10n.backToProfiles),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPersonPicker(BuildContext context, List<Person> people) {
    final l10n = context.l10n;
    final colors = context.colors;
    final lastId = ref.watch(peopleProvider).lastSessionPersonId;

    return AuthCard(
      maxWidth: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(title: l10n.appTitle, subtitle: l10n.selectUserSubtitle),
          const SizedBox(height: 24),
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: colors.danger, fontSize: 13)),
            const SizedBox(height: 12),
          ],
          ...people.map((person) {
            final isLast = person.id == lastId;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                minTileHeight: 68,
                leading: PersonAvatar(person: person, radius: 22),
                title: Text(person.name),
                subtitle: Text(
                  person.role == PersonRole.admin
                      ? l10n.roleAdmin
                      : person.role == PersonRole.user
                      ? l10n.roleUser
                      : l10n.roleViewer,
                ),
                trailing: isLast
                    ? Icon(
                        LucideIcons.check,
                        size: 18,
                        color: colors.accent.acc,
                      )
                    : null,
                onTap: _isSubmitting ? null : () => _selectPerson(person),
              ),
            );
          }),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: _isSubmitting ? null : () => _setPasswordForm(true),
            child: Text(l10n.signInWithPassword),
          ),
        ],
      ),
    );
  }
}
