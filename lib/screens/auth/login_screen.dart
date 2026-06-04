import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _showPass = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signIn(_emailCtrl.text.trim(), _passCtrl.text);
    if (ok && mounted) _goHome();
  }

  void _goHome() {
    final parcel = context.read<ParcelProvider>();
    final auth = context.read<AuthProvider>();
    if (auth.user != null) parcel.loadParcels(auth.user!.id);
    Navigator.of(context).pushReplacementNamed(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const Center(child: Text('🌳', style: TextStyle(fontSize: 48))),
                const SizedBox(height: 12),
                Center(child: Text('TerraSync', style: AppTheme.title.copyWith(fontSize: 28))),
                Center(child: Text('Agroforestry Decision Tool', style: TextStyle(color: AppColors.muted, fontSize: 13))),
                const SizedBox(height: 32),

                if (auth.error != null)
                  InfoBox(auth.error!, warning: true),

                if (!context.watch<AuthProvider>().isLoading && _isDemo(l))
                  InfoBox(Tr.get('authOffline', l)),

                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: Tr.get('email', l), prefixIcon: const Icon(Icons.email_outlined, size: 20)),
                  validator: (v) => v == null || !v.contains('@') ? Tr.get('emailInvalid', l) : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: !_showPass,
                  decoration: InputDecoration(
                    labelText: Tr.get('password', l),
                    prefixIcon: const Icon(Icons.lock_outline, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(_showPass ? Icons.visibility_off : Icons.visibility, size: 20, color: AppColors.muted),
                      onPressed: () => setState(() => _showPass = !_showPass),
                    ),
                  ),
                  validator: (v) => v == null || v.length < 6 ? Tr.get('passShort', l) : null,
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pushNamed(Routes.forgotPassword),
                    child: Text(Tr.get('forgotPassword', l), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  ),
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: auth.isLoading ? Tr.get('loading', l) : '${Tr.get('signin', l)} ▸',
                  primary: true,
                  full: true,
                  disabled: auth.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${Tr.get('noAccount', l)} ', style: const TextStyle(color: AppColors.muted, fontSize: 14)),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed(Routes.register),
                      child: Text(Tr.get('signup', l), style: const TextStyle(color: AppColors.greenAccent, fontWeight: FontWeight.w700, fontSize: 14)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Center(
                  child: TextButton(
                    onPressed: () {
                      context.read<AuthProvider>().loginDemo();
                      _goHome();
                    },
                    child: Text(Tr.get('skipAuth', l), style: const TextStyle(color: AppColors.light, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _isDemo(String l) {
    // Show offline banner without importing SupabaseService directly
    return true;
  }
}
