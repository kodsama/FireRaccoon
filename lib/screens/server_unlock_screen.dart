import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/l10n_extensions.dart';
import '../providers/server_session_provider.dart';
import '../theme/app_theme.dart';
import '../utils/app_feedback.dart';
import '../widgets/auth_card.dart';

/// Server-mode storage gate.
///
/// - Empty DATA_DIR: one-time create (password + confirm). After that, set
///   `DATA_PASSWORD` so restarts unlock automatically.
/// - Existing locked DATA_DIR: do **not** ask end users for the storage
///   password — instruct the operator to set `DATA_PASSWORD` (with an
///   emergency unlock for recovery).
class ServerUnlockScreen extends ConsumerStatefulWidget {
  const ServerUnlockScreen({super.key});

  @override
  ConsumerState<ServerUnlockScreen> createState() => _ServerUnlockScreenState();
}

class _ServerUnlockScreenState extends ConsumerState<ServerUnlockScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _setupCode = TextEditingController();
  bool _obscure = true;
  bool _submitting = false;
  bool _showEmergencyUnlock = false;
  bool? _createOverride;
  String? _error;

  void _switchForm({required bool toCreate}) {
    _password.clear();
    _confirm.clear();
    setState(() {
      _createOverride = toCreate;
      _error = null;
      _showEmergencyUnlock = false;
    });
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _setupCode.dispose();
    super.dispose();
  }

  Future<void> _submit({
    required bool creating,
    String? confirmPassword,
  }) async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(serverSessionProvider.notifier)
          .unlockStore(
            password: _password.text,
            confirmPassword: confirmPassword,
            setupCode: creating ? _setupCode.text.trim() : null,
          );
      if (!mounted) return;
      context.go('/');
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _error = readableError(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(serverSessionProvider);

    return async.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: Center(
          child: Text(
            context.l10n.serverUnlockUnreachable(readableError(error)),
          ),
        ),
      ),
      data: (session) {
        final storeExists = session?.storeExists ?? false;
        final showCreate = _createOverride ?? !storeExists;
        if (!showCreate) {
          return _buildNeedsEnvPassword(context);
        }
        return _buildCreateForm(context, fromLink: storeExists);
      },
    );
  }

  /// Existing encrypted volume: unlock via DATA_PASSWORD on boot.
  Widget _buildNeedsEnvPassword(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return AuthCard(
      maxWidth: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(
            title: l10n.serverUnlockLockedTitle,
            subtitle: l10n.serverUnlockLockedBody,
            logoSize: 88,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.pageBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border, width: 1.5),
            ),
            child: SelectableText(
              'environment:\n'
              '  DATA_PASSWORD: your-storage-password',
              style: TextStyle(fontFamily: 'monospace', color: colors.text),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () =>
                  setState(() => _showEmergencyUnlock = !_showEmergencyUnlock),
              child: Text(
                _showEmergencyUnlock
                    ? l10n.serverUnlockHideEmergency
                    : l10n.serverUnlockShowEmergency,
              ),
            ),
          ),
          if (_showEmergencyUnlock) ...[
            const SizedBox(height: 16),
            Text(
              l10n.serverUnlockEmergencyHint,
              style: TextStyle(fontSize: 14, color: colors.text2),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: l10n.serverUnlockStoragePassword,
                suffixIcon: IconButton(
                  tooltip: _obscure
                      ? l10n.serverShowPassword
                      : l10n.serverHidePassword,
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                ),
              ),
              onSubmitted: (_) => _submit(creating: false),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: colors.danger)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _submitting ? null : () => _submit(creating: false),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.serverUnlockOnce),
              ),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _switchForm(toCreate: true),
            child: Text(l10n.serverUnlockFirstTime),
          ),
        ],
      ),
    );
  }

  /// First boot with empty DATA_DIR and no DATA_PASSWORD.
  /// [fromLink] is set when a store was found and the user chose to create
  /// one anyway, so the "no encrypted data" copy would be false.
  Widget _buildCreateForm(BuildContext context, {required bool fromLink}) {
    final colors = context.colors;
    final l10n = context.l10n;
    return AuthCard(
      maxWidth: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeader(
            title: l10n.serverUnlockCreateTitle,
            subtitle: fromLink
                ? l10n.serverUnlockCreateLinkBody
                : l10n.serverUnlockCreateBody,
            logoSize: 88,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _setupCode,
            autofocus: true,
            autocorrect: false,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.serverSetupCode,
              helperText: l10n.serverSetupCodeHint,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: l10n.serverUnlockNewPassword,
              helperText: l10n.serverUnlockNewPasswordHint,
              suffixIcon: IconButton(
                tooltip: _obscure
                    ? l10n.serverShowPassword
                    : l10n.serverHidePassword,
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirm,
            obscureText: _obscure,
            decoration: InputDecoration(labelText: l10n.serverUnlockConfirm),
            onSubmitted: (_) =>
                _submit(creating: true, confirmPassword: _confirm.text),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: colors.danger)),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _submitting
                  ? null
                  : () =>
                        _submit(creating: true, confirmPassword: _confirm.text),
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.serverUnlockCreate),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _switchForm(toCreate: false),
            child: Text(l10n.serverUnlockHaveStorage),
          ),
        ],
      ),
    );
  }
}
