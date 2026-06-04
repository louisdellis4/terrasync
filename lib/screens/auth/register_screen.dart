import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../i18n/translations.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parcel_provider.dart';
import '../../widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _farmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _showPass = false;
  String? _department;

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose(); _farmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signUp(
      _emailCtrl.text.trim(),
      _passCtrl.text,
      _nameCtrl.text.trim(),
      farmName: _farmCtrl.text.trim().isEmpty ? null : _farmCtrl.text.trim(),
      department: _department,
    );
    if (ok && mounted) {
      final parcel = context.read<ParcelProvider>();
      if (auth.user != null) parcel.loadParcels(auth.user!.id);
      Navigator.of(context).pushReplacementNamed(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.watch<AppStateProvider>().lang;
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(Tr.get('signup', l), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (auth.error != null) InfoBox(auth.error!, warning: true),

                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(labelText: Tr.get('name', l), prefixIcon: const Icon(Icons.person_outline, size: 20)),
                  validator: (v) => v == null || v.trim().isEmpty ? Tr.get('nameRequired', l) : null,
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmCtrl,
                  obscureText: true,
                  decoration: InputDecoration(labelText: Tr.get('confirmPassword', l), prefixIcon: const Icon(Icons.lock_outline, size: 20)),
                  validator: (v) => v != _passCtrl.text ? Tr.get('passMismatch', l) : null,
                ),
                const SizedBox(height: 20),
                SectionLabel(l == 'fr' ? 'EXPLOITATION (OPTIONNEL)' : 'FARM (OPTIONAL)'),
                TextFormField(
                  controller: _farmCtrl,
                  decoration: InputDecoration(labelText: Tr.get('farmName', l), prefixIcon: const Icon(Icons.agriculture_outlined, size: 20)),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: _department,
                  decoration: InputDecoration(labelText: Tr.get('department', l), prefixIcon: const Icon(Icons.location_on_outlined, size: 20)),
                  items: Tr.departments.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 14)))).toList(),
                  onChanged: (v) => setState(() => _department = v),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: auth.isLoading ? Tr.get('loading', l) : '${Tr.get('signup', l)} ▸',
                  gold: true,
                  full: true,
                  disabled: auth.isLoading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 16),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text(
                      '${Tr.get('hasAccount', l)} ${Tr.get('signin', l)}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
