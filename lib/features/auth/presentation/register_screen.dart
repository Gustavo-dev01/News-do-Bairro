import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/mobile_container.dart';

class RegisterScreen extends StatefulWidget {
  final AppState appState;
  const RegisterScreen({super.key, required this.appState});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _acceptTerms = false;
  bool _saving = false;
  String? _error;
  String _neighborhood = 'Jardim das Flores & Centro';

  static const _neighborhoods = [
    'Jardim das Flores & Centro',
    'Vila Nova',
    'Parque dos Ipês',
    'Jardim Paulista',
    'Vila Mariana',
  ];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_name.text.trim().split(RegExp(r'\s+')).length < 2) return 'Informe seu nome e sobrenome.';
    if (!AppState.isValidEmail(_email.text)) return 'Digite um e-mail válido (nome@exemplo.com).';
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10 || digits.length > 11) return 'Digite um telefone com DDD.';
    if (_password.text.length < 8) return 'A senha deve ter no mínimo 8 caracteres.';
    if (_password.text != _confirm.text) return 'As senhas não conferem.';
    if (!_acceptTerms) return 'Aceite os termos de uso para continuar.';
    return null;
  }

  void _submit() {
    final err = _validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      final result = widget.appState.register(
        name: _name.text,
        email: _email.text,
        phone: _phone.text,
        password: _password.text,
        neighborhood: _neighborhood,
      );
      if (result != null) {
        setState(() {
          _saving = false;
          _error = result;
        });
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Conta criada! Bem-vindo ao News do Bairro.'), backgroundColor: AppColors.success),
      );
      // O redirect do roteador leva ao feed.
    });
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      );

  @override
  Widget build(BuildContext context) {
    return MobileContainer(
      maxWidth: 520,
      useCardLayout: true,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 1,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.primary),
            onPressed: () => context.go('/login'),
          ),
          title: const Text(
            'Criar nova conta',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(_error!, style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B), fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              _label('Nome completo'),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'Ex: Maria Souza',
                  prefixIcon: Icon(Icons.person_outline, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _label('E-mail'),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'nome@exemplo.com',
                  prefixIcon: Icon(Icons.mail_outline_rounded, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _label('Telefone (com DDD)'),
              TextField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  hintText: '(11) 91234-5678',
                  prefixIcon: Icon(Icons.phone_outlined, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _label('Bairro'),
              DropdownButtonFormField<String>(
                initialValue: _neighborhood,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.location_city_outlined, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _neighborhoods.map((n) => DropdownMenuItem(value: n, child: Text(n, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) => setState(() => _neighborhood = v ?? _neighborhood),
              ),
              const SizedBox(height: 14),
              _label('Senha (mínimo 8 caracteres)'),
              TextField(
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: 'Crie uma senha',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textSecondary),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              _label('Confirmar senha'),
              TextField(
                controller: _confirm,
                obscureText: _obscure,
                decoration: const InputDecoration(
                  hintText: 'Repita a senha',
                  prefixIcon: Icon(Icons.lock_outline_rounded, color: AppColors.textSecondary),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () => setState(() => _acceptTerms = !_acceptTerms),
                child: Row(
                  children: [
                    Checkbox(
                      value: _acceptTerms,
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                    ),
                    const Expanded(
                      child: Text(
                        'Li e aceito os termos de uso e a política de privacidade.',
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.outline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _saving ? 'Criando conta...' : 'Criar conta',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.go('/login'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      side: const BorderSide(color: Color(0xFF94A3B8)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text(
                      'Já tenho conta',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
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
