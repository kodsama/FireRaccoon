import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/server_session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_card.dart';
import '../widgets/insecure_connection_notice.dart';

/// First-boot admin setup for Docker / server mode.
class ServerSetupScreen extends ConsumerStatefulWidget {
  const ServerSetupScreen({super.key});

  @override
  ConsumerState<ServerSetupScreen> createState() => _ServerSetupScreenState();
}

class _ServerSetupScreenState extends ConsumerState<ServerSetupScreen> {
  final _adminName = TextEditingController();
  final _adminPassword = TextEditingController();
  final _fireflyUrl = TextEditingController();
  final _fireflyToken = TextEditingController();
  final _dataPassword = TextEditingController();
  bool _allowInsecure = false;
  bool _obscure = true;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _adminName.dispose();
    _adminPassword.dispose();
    _dataPassword.dispose();
    _fireflyUrl.dispose();
    _fireflyToken.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(serverSessionProvider.notifier)
          .setup(
            adminName: _adminName.text.trim(),
            adminPassword: _adminPassword.text,
            dataPassword: _dataPassword.text,
            fireflyUrl: _fireflyUrl.text.trim(),
            fireflyToken: _fireflyToken.text.trim(),
            allowInsecure: _allowInsecure,
          );
      if (!mounted) return;
      context.go('/');
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AuthCard(
      maxWidth: 480,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            title: "Hello! Let's set things up",
            subtitle: 'Three things and FireRaccoon is ready.',
            logoSize: 80,
          ),
          const SizedBox(height: 20),
          const _StepBar(),
          const SizedBox(height: 24),
          TextField(
            controller: _fireflyUrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Firefly III URL',
              hintText: 'https://firefly.example',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _fireflyToken,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Firefly personal access token',
              hintText: 'Paste it from Firefly, Options, Profile',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _adminName,
            decoration: const InputDecoration(labelText: 'Admin name'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _adminPassword,
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Admin password',
              helperText: 'Min 10 characters',
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dataPassword,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Data password',
              helperText:
                  'Seals your data on this device. Write it down, it cannot '
                  'be recovered.',
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          _InsecureToggle(
            value: _allowInsecure,
            onChanged: (v) => setState(() => _allowInsecure = v),
          ),
          if (_allowInsecure) ...[
            const SizedBox(height: 12),
            const InsecureConnectionWarning(),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: colors.danger)),
          ],
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create admin and connect'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three steps across the top. The form covers the first two; the third
/// happens once the server has accepted it.
class _StepBar extends StatelessWidget {
  const _StepBar();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    const steps = ['1. Firefly III', '2. You', '3. Lock it'];
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: i < 2 ? colors.accent.acc : colors.track,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  steps[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: i < 2 ? colors.text : colors.text2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A whole row is the tap target, so the switch is never a 32px sliver.
class _InsecureToggle extends StatelessWidget {
  const _InsecureToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.pageBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onChanged(!value),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.border, width: 1.5),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Allow insecure HTTP',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.text,
                      ),
                    ),
                    Text(
                      'Only for a server on your own network',
                      style: TextStyle(fontSize: 14, color: colors.text2),
                    ),
                  ],
                ),
              ),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}
