import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/supabase_client.dart';
import '../../../auth/data/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService authService;
  final VoidCallback? onProfileUpdated;

  const ProfileScreen({
    super.key,
    this.authService = const AuthService(),
    this.onProfileUpdated,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _cpfCnpjController = TextEditingController();
  final _telefoneController = TextEditingController();

  bool _isLoadingProfile = true;
  bool _isSaving = false;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _carregarPerfil();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _cpfCnpjController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  Future<void> _carregarPerfil() async {
    final user = widget.authService.currentUser;
    final nomePadrao = (user?.userMetadata?['nome_completo'] as String?) ??
        user?.email?.split('@').first ??
        'Cliente EcoGestão';

    _nomeController.text = nomePadrao;

    if (user == null) {
      if (mounted) setState(() => _isLoadingProfile = false);
      return;
    }

    try {
      final resp = await supabaseClient
          .from('profiles')
          .select('nome_completo, cpf_cnpj, telefone')
          .eq('id', user.id)
          .maybeSingle();

      if (resp != null && mounted) {
        final nomeDb = resp['nome_completo'] as String?;
        if (nomeDb != null && nomeDb.trim().isNotEmpty) {
          _nomeController.text = nomeDb;
        }
        _cpfCnpjController.text = (resp['cpf_cnpj'] as String?) ?? '';
        _telefoneController.text = (resp['telefone'] as String?) ?? '';
      }
    } catch (_) {
      // Mantém os dados básicos caso esteja sem conexão
    }

    if (mounted) {
      setState(() => _isLoadingProfile = false);
    }
  }

  Future<void> _salvarPerfil() async {
    if (!_formKey.currentState!.validate()) return;

    final user = widget.authService.currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);

    final nome = _nomeController.text.trim();
    final cpfCnpj = _cpfCnpjController.text.trim();
    final telefone = _telefoneController.text.trim();

    try {
      await supabaseClient.from('profiles').upsert({
        'id': user.id,
        'nome_completo': nome,
        'cpf_cnpj': cpfCnpj.isEmpty ? null : cpfCnpj,
        'telefone': telefone.isEmpty ? null : telefone,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

      await supabaseClient.auth.updateUser(
        UserAttributes(data: {'nome_completo': nome}),
      );

      if (!mounted) return;
      widget.onProfileUpdated?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados do perfil atualizados com sucesso!'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.mapErrorMessage(error)),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _abrirAlterarSenha() async {
    final novaSenhaCtrl = TextEditingController();
    final confirmaSenhaCtrl = TextEditingController();
    bool ocultar = true;

    final alterou = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        bool salvando = false;
        String? erro;
        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Alterar senha',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            content: SizedBox(
              width: 380,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: novaSenhaCtrl,
                    obscureText: ocultar,
                    decoration: InputDecoration(
                      labelText: 'Nova senha *',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          ocultar
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 18,
                        ),
                        onPressed: () =>
                            setModalState(() => ocultar = !ocultar),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmaSenhaCtrl,
                    obscureText: ocultar,
                    decoration: const InputDecoration(
                      labelText: 'Confirmar nova senha *',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                    ),
                  ),
                  if (erro != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      erro!,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.statusComPendencia,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed:
                    salvando ? null : () => Navigator.pop(dialogCtx, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: salvando
                    ? null
                    : () async {
                        final nova = novaSenhaCtrl.text;
                        final confirma = confirmaSenhaCtrl.text;
                        if (nova.length < 6) {
                          setModalState(() {
                            erro = 'A nova senha deve ter pelo menos 6 caracteres.';
                          });
                          return;
                        }
                        if (nova != confirma) {
                          setModalState(() {
                            erro = 'As senhas não conferem.';
                          });
                          return;
                        }
                        setModalState(() {
                          salvando = true;
                          erro = null;
                        });
                        try {
                          await supabaseClient.auth.updateUser(
                            UserAttributes(password: nova),
                          );
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx, true);
                          }
                        } catch (e) {
                          setModalState(() {
                            salvando = false;
                            erro = AuthService.mapErrorMessage(e);
                          });
                        }
                      },
                child: Text(salvando ? 'Salvando...' : 'Salvar senha'),
              ),
            ],
          ),
        );
      },
    );

    novaSenhaCtrl.dispose();
    confirmaSenhaCtrl.dispose();

    if (alterou == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Senha alterada com sucesso!'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    }
  }

  Future<void> _confirmSignOut() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Sair da conta',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        content: Text(
          'Deseja encerrar sua sessão no Portal EcoGestão?',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusComPendencia,
              minimumSize: const Size(100, 42),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    setState(() => _isSigningOut = true);
    try {
      await widget.authService.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.mapErrorMessage(error)),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
      setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;
    final nomeAtual = _nomeController.text.trim().isNotEmpty
        ? _nomeController.text.trim()
        : ((user?.userMetadata?['nome_completo'] as String?) ??
            user?.email?.split('@').first ??
            'Cliente EcoGestão');
    final email = user?.email ?? 'E-mail não identificado';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    nomeAtual.isNotEmpty ? nomeAtual[0].toUpperCase() : 'E',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nomeAtual,
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: _isLoadingProfile
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  )
                : Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dados cadastrais',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Nome completo',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nomeController,
                          decoration: const InputDecoration(
                            hintText: 'Seu nome completo',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Informe seu nome completo.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'CPF ou CNPJ',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _cpfCnpjController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '000.000.000-00 ou 00.000.000/0001-00',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Telefone',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _telefoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            hintText: '(63) 99999-9999',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _salvarPerfil,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Salvar alterações'),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _abrirAlterarSenha,
            icon: const Icon(Icons.lock_reset_rounded),
            label: const Text('Alterar senha'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.statusComPendencia,
              side: const BorderSide(
                color: AppColors.statusComPendencia,
                width: 1.5,
              ),
            ),
            onPressed: _isSigningOut ? null : _confirmSignOut,
            icon: _isSigningOut
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
            label: Text(_isSigningOut ? 'Saindo...' : 'Sair da conta'),
          ),
        ],
      ),
    );
  }
}
