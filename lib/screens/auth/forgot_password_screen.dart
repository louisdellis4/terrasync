import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../services/supabase_service.dart';
import '../../widgets/widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_emailCtrl.text.contains('@')) {
      setState(() => _error = 'Email invalide');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      if (SupabaseService.isConfigured) {
        await SupabaseService.resetPassword(_emailCtrl.text.trim());
      }
      setState(() { _sent = true; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(Tr.get('forgotPassword', l).replaceAll(' ?', ''), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l == 'fr' ? 'Réinitialiser votre mot de passe' : 'Reset your password', style: AppTheme.title.copyWith(fontSize: 22)),
              const SizedBox(height: 8),
              Text(l == 'fr' ? 'Entrez votre email pour recevoir un lien de réinitialisation.' : 'Enter your email to receive a reset link.', style: const TextStyle(color: AppColors.muted, fontSize: 14)),
              const SizedBox(height: 28),
              if (_sent)
                InfoBox(Tr.get('resetSent', l))
              else ...[
                if (_error != null) InfoBox(_error!, warning: true),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: Tr.get('email', l), prefixIcon: const Icon(Icons.email_outlined, size: 20)),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: _loading ? Tr.get('loading', l) : (l == 'fr' ? 'Envoyer le lien ▸' : 'Send link ▸'),
                  primary: true,
                  full: true,
                  disabled: _loading,
                  onPressed: _submit,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
