import 'package:flutter/material.dart';

import '../../../controllers/auth_controller.dart';
import '../../../core/theme/app_colors.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage>
    with SingleTickerProviderStateMixin {
  late final AuthController _controller;
  late final TabController _tabController;

  final GlobalKey<FormState> _loginFormKey =
      GlobalKey<FormState>();

  final GlobalKey<FormState> _registerFormKey =
      GlobalKey<FormState>();

  final TextEditingController _loginEmailController =
      TextEditingController();

  final TextEditingController _loginPasswordController =
      TextEditingController();

  final TextEditingController _registerNameController =
      TextEditingController();

  final TextEditingController _registerEmailController =
      TextEditingController();

  final TextEditingController _registerPasswordController =
      TextEditingController();

  final TextEditingController
      _registerConfirmPasswordController =
      TextEditingController();

  bool _hideLoginPassword = true;
  bool _hideRegisterPassword = true;
  bool _hideRegisterConfirmPassword = true;

  @override
  void initState() {
    super.initState();

    _controller = AuthController();
    _controller.addListener(_refresh);

    _tabController = TabController(
      length: 2,
      vsync: this,
    );
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();

    _tabController.dispose();

    _loginEmailController.dispose();
    _loginPasswordController.dispose();

    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();

    super.dispose();
  }

  String? _emailValidator(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Informe seu e-mail';
    }

    final emailRegex = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    );

    if (!emailRegex.hasMatch(email)) {
      return 'Informe um e-mail válido';
    }

    return null;
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return 'Informe sua senha';
    }

    if (password.length < 6) {
      return 'A senha deve possuir pelo menos 6 caracteres';
    }

    return null;
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();

    if (!_loginFormKey.currentState!.validate()) {
      return;
    }

    final success = await _controller.signIn(
      email: _loginEmailController.text,
      password: _loginPasswordController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login realizado com sucesso.'),
        ),
      );

      Navigator.pop(context, true);
      return;
    }

    _showError();
  }

  Future<void> _signUp() async {
    FocusScope.of(context).unfocus();

    if (!_registerFormKey.currentState!.validate()) {
      return;
    }

    final password =
        _registerPasswordController.text;

    final confirmation =
        _registerConfirmPasswordController.text;

    if (password != confirmation) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('As senhas não coincidem.'),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    final success = await _controller.signUp(
      name: _registerNameController.text,
      email: _registerEmailController.text,
      password: password,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Conta criada. Verifique seu e-mail para confirmar o cadastro.',
          ),
        ),
      );

      _tabController.animateTo(0);

      _loginEmailController.text =
          _registerEmailController.text;

      _loginPasswordController.clear();

      return;
    }

    _showError();
  }

  Future<void> _sendPasswordReset() async {
    final email =
        _loginEmailController.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe seu e-mail antes de solicitar a recuperação.',
          ),
        ),
      );
      return;
    }

    try {
      await _controller.sendPasswordReset(email);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enviamos um link de recuperação para seu e-mail.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showError();
    }
  }

  void _showError() {
    final message = _controller.errorMessage ??
        'Não foi possível concluir a operação.';

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.red,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppColors.red,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Form(
      key: _loginFormKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          20,
          24,
          20,
          30,
        ),
        children: [
          TextFormField(
            controller: _loginEmailController,
            keyboardType:
                TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [
              AutofillHints.email,
            ],
            validator: _emailValidator,
            decoration: _inputDecoration(
              label: 'E-mail',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller:
                _loginPasswordController,
            obscureText: _hideLoginPassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [
              AutofillHints.password,
            ],
            validator: _passwordValidator,
            onFieldSubmitted: (_) {
              _signIn();
            },
            decoration: _inputDecoration(
              label: 'Senha',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                tooltip: _hideLoginPassword
                    ? 'Exibir senha'
                    : 'Ocultar senha',
                onPressed: () {
                  setState(() {
                    _hideLoginPassword =
                        !_hideLoginPassword;
                  });
                },
                icon: Icon(
                  _hideLoginPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _controller.isLoading
                  ? null
                  : _sendPasswordReset,
              child: const Text(
                'Esqueci minha senha',
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _controller.isLoading
                  ? null
                  : _signIn,
              icon: _controller.isLoading
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.login_rounded,
                    ),
              label: Text(
                _controller.isLoading
                    ? 'Entrando...'
                    : 'Entrar',
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'Você pode continuar usando o Green Tracker sem login. A conta é necessária apenas para backup e sincronização.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.subtitle,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return Form(
      key: _registerFormKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          20,
          24,
          20,
          30,
        ),
        children: [
          TextFormField(
            controller:
                _registerNameController,
            textInputAction: TextInputAction.next,
            textCapitalization:
                TextCapitalization.words,
            autofillHints: const [
              AutofillHints.name,
            ],
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty) {
                return 'Informe seu nome';
              }

              return null;
            },
            decoration: _inputDecoration(
              label: 'Nome',
              icon: Icons.person_outline,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller:
                _registerEmailController,
            keyboardType:
                TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [
              AutofillHints.newUsername,
            ],
            validator: _emailValidator,
            decoration: _inputDecoration(
              label: 'E-mail',
              icon: Icons.email_outlined,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller:
                _registerPasswordController,
            obscureText: _hideRegisterPassword,
            textInputAction: TextInputAction.next,
            autofillHints: const [
              AutofillHints.newPassword,
            ],
            validator: _passwordValidator,
            decoration: _inputDecoration(
              label: 'Senha',
              icon: Icons.lock_outline,
              suffixIcon: IconButton(
                tooltip: _hideRegisterPassword
                    ? 'Exibir senha'
                    : 'Ocultar senha',
                onPressed: () {
                  setState(() {
                    _hideRegisterPassword =
                        !_hideRegisterPassword;
                  });
                },
                icon: Icon(
                  _hideRegisterPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller:
                _registerConfirmPasswordController,
            obscureText:
                _hideRegisterConfirmPassword,
            textInputAction: TextInputAction.done,
            validator: (value) {
              final error =
                  _passwordValidator(value);

              if (error != null) {
                return error;
              }

              if (value !=
                  _registerPasswordController
                      .text) {
                return 'As senhas não coincidem';
              }

              return null;
            },
            onFieldSubmitted: (_) {
              _signUp();
            },
            decoration: _inputDecoration(
              label: 'Confirmar senha',
              icon: Icons.lock_reset_outlined,
              suffixIcon: IconButton(
                tooltip:
                    _hideRegisterConfirmPassword
                        ? 'Exibir senha'
                        : 'Ocultar senha',
                onPressed: () {
                  setState(() {
                    _hideRegisterConfirmPassword =
                        !_hideRegisterConfirmPassword;
                  });
                },
                icon: Icon(
                  _hideRegisterConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _controller.isLoading
                  ? null
                  : _signUp,
              icon: _controller.isLoading
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.person_add_alt_1_rounded,
                    ),
              label: Text(
                _controller.isLoading
                    ? 'Criando conta...'
                    : 'Criar conta',
              ),
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Ao criar a conta, você poderá manter suas apostas e movimentações protegidas na nuvem.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.subtitle,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Conta Green Tracker',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                18,
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary,
                      Color(0xFF15803D),
                    ],
                  ),
                  borderRadius:
                      BorderRadius.circular(22),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.insights_rounded,
                      size: 44,
                      color: Colors.white,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Green Tracker',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight:
                            FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Entre para sincronizar seus dados e manter seu histórico seguro.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius:
                    BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Entrar'),
                  Tab(text: 'Criar conta'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLoginForm(),
                  _buildRegisterForm(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}