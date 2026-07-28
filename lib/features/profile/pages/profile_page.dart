import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../controllers/auth_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/pages/auth_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final ProfileController _profileController;
  late final AuthController _authController;

  final TextEditingController _nameController =
      TextEditingController();

  final TextEditingController _emailController =
      TextEditingController();

  bool _profileLoadedIntoFields = false;

  @override
  void initState() {
    super.initState();

    _profileController = ProfileController();
    _authController = AuthController();

    _profileController.addListener(_onProfileChanged);
    _authController.addListener(_refresh);

    _profileController.load();
  }

  void _onProfileChanged() {
    if (!mounted) {
      return;
    }

    final profile = _profileController.profile;

    if (profile != null && !_profileLoadedIntoFields) {
      _nameController.text = profile.name;
      _emailController.text = profile.email ?? '';

      _profileLoadedIntoFields = true;
    }

    setState(() {});
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _profileController.removeListener(_onProfileChanged);
    _authController.removeListener(_refresh);

    _profileController.dispose();
    _authController.dispose();

    _nameController.dispose();
    _emailController.dispose();

    super.dispose();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty) {
      _showMessage(
        'Informe seu nome.',
        isError: true,
      );
      return;
    }

    await _profileController.save(
      name: name,
      email: email.isEmpty ? null : email,
    );

    if (!mounted) {
      return;
    }

    _showMessage('Perfil salvo com sucesso.');
  }

  Future<void> _openAuthPage() async {
    final authenticated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => const AuthPage(),
      ),
    );

    if (!mounted || authenticated != true) {
      return;
    }

    final user = _authController.user;

    if (user != null) {
      final metadataName =
          user.userMetadata?['name']?.toString();

      if (_nameController.text.trim().isEmpty &&
          metadataName != null &&
          metadataName.trim().isNotEmpty) {
        _nameController.text = metadataName.trim();
      }

      if (user.email != null) {
        _emailController.text = user.email!;
      }

      await _saveProfile();
    }

    if (!mounted) {
      return;
    }

    setState(() {});
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sair da conta'),
          content: const Text(
            'Seus dados locais continuarão neste aparelho. '
            'Deseja realmente sair?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await _authController.signOut();

    if (!mounted) {
      return;
    }

    if (_authController.errorMessage != null) {
      _showMessage(
        _authController.errorMessage!,
        isError: true,
      );
      return;
    }

    _showMessage('Você saiu da conta.');
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? AppColors.red : AppColors.primary,
      ),
    );
  }

  String _userInitial(User? user) {
    final localName = _nameController.text.trim();

    if (localName.isNotEmpty) {
      return localName.substring(0, 1).toUpperCase();
    }

    final metadataName =
        user?.userMetadata?['name']?.toString().trim();

    if (metadataName != null && metadataName.isNotEmpty) {
      return metadataName.substring(0, 1).toUpperCase();
    }

    final email = user?.email;

    if (email != null && email.isNotEmpty) {
      return email.substring(0, 1).toUpperCase();
    }

    return 'G';
  }

  String _displayName(User? user) {
    final localName = _nameController.text.trim();

    if (localName.isNotEmpty) {
      return localName;
    }

    final metadataName =
        user?.userMetadata?['name']?.toString().trim();

    if (metadataName != null && metadataName.isNotEmpty) {
      return metadataName;
    }

    return 'Usuário Green Tracker';
  }

  Widget _buildAccountCard(User? user) {
    final authenticated = user != null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary,
            Color(0xFF15803D),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 37,
            backgroundColor:
                Colors.white.withValues(alpha: 0.18),
            child: Text(
              _userInitial(user),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            _displayName(user),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            authenticated
                ? user.email ?? 'Conta conectada'
                : 'Use o app sem login ou conecte uma conta',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  authenticated
                      ? Icons.cloud_done_outlined
                      : Icons.cloud_off_outlined,
                  size: 18,
                  color: Colors.white,
                ),
                const SizedBox(width: 7),
                Text(
                  authenticated
                      ? 'Conta conectada'
                      : 'Backup não conectado',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 2,
        bottom: 10,
      ),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _authController.user;
    final authenticated = user != null;

    final loading = _profileController.isLoading ||
        _authController.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Perfil',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: _profileController.load,
              child: ListView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _buildAccountCard(user),
                  const SizedBox(height: 26),

                  _buildSectionTitle(
                    'Informações pessoais',
                  ),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius:
                          BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: _nameController,
                          textCapitalization:
                              TextCapitalization.words,
                          decoration: _inputDecoration(
                            label: 'Nome',
                            icon: Icons.person_outline,
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: _emailController,
                          keyboardType:
                              TextInputType.emailAddress,
                          decoration: _inputDecoration(
                            label: 'E-mail',
                            icon: Icons.email_outlined,
                          ),
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: _saveProfile,
                            icon: const Icon(
                              Icons.save_outlined,
                            ),
                            label: const Text(
                              'Salvar perfil',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 26),
                  _buildSectionTitle('Conta'),

                  _buildSectionCard(
                    children: [
                      if (!authenticated)
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor:
                                Color(0x1A16A34A),
                            child: Icon(
                              Icons.login_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                          title: const Text(
                            'Entrar ou criar conta',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: const Text(
                            'Conecte uma conta para usar o backup.',
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                          ),
                          onTap: _openAuthPage,
                        )
                      else ...[
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor:
                                Color(0x1A16A34A),
                            child: Icon(
                              Icons.verified_user_outlined,
                              color: AppColors.primary,
                            ),
                          ),
                          title: const Text(
                            'Conta conectada',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            user.email ?? '',
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor:
                                Color(0x1AF44336),
                            child: Icon(
                              Icons.logout_rounded,
                              color: AppColors.red,
                            ),
                          ),
                          title: const Text(
                            'Sair da conta',
                            style: TextStyle(
                              color: AppColors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: _signOut,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 26),
                  _buildSectionTitle(
                    'Backup e sincronização',
                  ),

                  _buildSectionCard(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: authenticated
                              ? AppColors.primary.withValues(
                                  alpha: 0.10,
                                )
                              : Colors.grey.withValues(
                                  alpha: 0.12,
                                ),
                          child: Icon(
                            authenticated
                                ? Icons.cloud_done_outlined
                                : Icons.cloud_off_outlined,
                            color: authenticated
                                ? AppColors.primary
                                : AppColors.subtitle,
                          ),
                        ),
                        title: Text(
                          authenticated
                              ? 'Pronto para sincronizar'
                              : 'Backup indisponível',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          authenticated
                              ? 'Sua conta está conectada ao Supabase.'
                              : 'Entre em uma conta para proteger seus dados.',
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        enabled: authenticated,
                        leading: const Icon(
                          Icons.cloud_upload_outlined,
                        ),
                        title: const Text(
                          'Fazer backup agora',
                        ),
                        subtitle: const Text(
                          'Envia seus dados locais para a nuvem.',
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                        ),
                        onTap: authenticated
                            ? () {
                                _showMessage(
                                  'A sincronização será implementada no próximo passo.',
                                );
                              }
                            : null,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        enabled: authenticated,
                        leading: const Icon(
                          Icons.cloud_download_outlined,
                        ),
                        title: const Text(
                          'Restaurar backup',
                        ),
                        subtitle: const Text(
                          'Baixa os dados salvos na sua conta.',
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                        ),
                        onTap: authenticated
                            ? () {
                                _showMessage(
                                  'A restauração será implementada no próximo passo.',
                                );
                              }
                            : null,
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),
                  _buildSectionTitle('Aplicativo'),

                  _buildSectionCard(
                    children: const [
                      ListTile(
                        leading: Icon(
                          Icons.insights_rounded,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          'Green Tracker',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Versão 1.0.0',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}