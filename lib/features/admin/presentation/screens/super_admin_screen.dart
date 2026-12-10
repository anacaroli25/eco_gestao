import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/supabase_client.dart';
import '../../../consultor/data/consultor_repository.dart';
import '../../data/admin_repository.dart';

class SuperAdminScreen extends StatefulWidget {
  final int refreshTick;
  final VoidCallback? onDataChanged;
  final AdminRepository repository;

  const SuperAdminScreen({
    super.key,
    this.refreshTick = 0,
    this.onDataChanged,
    this.repository = const AdminRepository(),
  });

  @override
  State<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends State<SuperAdminScreen> {
  final _searchController = TextEditingController();
  bool _isLoading = true;
  String _roleFilter = 'todos';
  AdminResumoSistema _resumo = const AdminResumoSistema();
  List<UsuarioSistemaModel> _usuarios = [];

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  @override
  void didUpdateWidget(covariant SuperAdminScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _carregarDados();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _carregarDados() async {
    setState(() => _isLoading = true);
    final resumoFuture = widget.repository.getResumoSistema();
    final usuariosFuture = widget.repository.listarUsuarios(
      search: _searchController.text,
      roleFilter: _roleFilter,
    );

    final resumo = await resumoFuture;
    final usuarios = await usuariosFuture;

    if (!mounted) return;
    setState(() {
      _resumo = resumo;
      _usuarios = usuarios;
      _isLoading = false;
    });
  }

  Future<void> _abrirNovoAcesso() async {
    final nomeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final senhaCtrl = TextEditingController();
    final cpfCtrl = TextEditingController();
    final telCtrl = TextEditingController();
    String role = 'consultor';
    final permissoes =
        Map<String, bool>.from(UsuarioSistemaModel.defaultPermissoes);

    final criado = await showDialog<CriarClienteResult>(
      context: context,
      builder: (dialogCtx) {
        bool salvando = false;
        bool ocultarSenha = true;
        String? erro;

        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Novo acesso no sistema',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration:
                          const InputDecoration(labelText: 'Perfil de acesso'),
                      items: const [
                        DropdownMenuItem(
                          value: 'consultor',
                          child: Text('Consultor / Engenheiro Ambiental'),
                        ),
                        DropdownMenuItem(
                          value: 'cliente',
                          child: Text('Cliente'),
                        ),
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('SuperAdmin'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setModalState(() => role = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nome completo *',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'E-mail de acesso *',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: senhaCtrl,
                      obscureText: ocultarSenha,
                      decoration: InputDecoration(
                        labelText: 'Senha inicial *',
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Gerar senha rápida',
                              icon: const Icon(Icons.key_rounded, size: 18),
                              onPressed: () {
                                senhaCtrl.text = 'Eco2026!';
                              },
                            ),
                            IconButton(
                              icon: Icon(
                                ocultarSenha
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18,
                              ),
                              onPressed: () {
                                setModalState(
                                    () => ocultarSenha = !ocultarSenha);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: cpfCtrl,
                      decoration: const InputDecoration(
                        labelText: 'CPF / CNPJ (opcional)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: telCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Telefone (opcional)',
                      ),
                    ),
                    if (role != 'cliente') ...[
                      const SizedBox(height: 14),
                      Text(
                        'Permissões do acesso',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...UsuarioSistemaModel.labelsPermissoes.entries
                          .map((entry) {
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: permissoes[entry.key] ?? true,
                          title: Text(
                            entry.value,
                            style: GoogleFonts.inter(fontSize: 12.5),
                          ),
                          onChanged: (v) {
                            setModalState(() {
                              permissoes[entry.key] = v ?? true;
                            });
                          },
                        );
                      }),
                    ],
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
            ),
            actions: [
              TextButton(
                onPressed: salvando ? null : () => Navigator.pop(dialogCtx),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: salvando
                    ? null
                    : () async {
                        if (nomeCtrl.text.trim().isEmpty ||
                            emailCtrl.text.trim().isEmpty ||
                            senhaCtrl.text.length < 6) {
                          setModalState(() {
                            erro =
                                'Informe nome, e-mail e senha (mín. 6 caracteres).';
                          });
                          return;
                        }
                        setModalState(() {
                          salvando = true;
                          erro = null;
                        });
                        try {
                          final res = await widget.repository.criarUsuario(
                            nomeCompleto: nomeCtrl.text,
                            email: emailCtrl.text,
                            senha: senhaCtrl.text,
                            role: role,
                            cpfCnpj: cpfCtrl.text,
                            telefone: telCtrl.text,
                            permissoes: permissoes,
                          );
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx, res);
                          }
                        } catch (e) {
                          setModalState(() {
                            salvando = false;
                            erro = e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      },
                child: Text(salvando ? 'Criando...' : 'Criar acesso'),
              ),
            ],
          ),
        );
      },
    );

    nomeCtrl.dispose();
    emailCtrl.dispose();
    senhaCtrl.dispose();
    cpfCtrl.dispose();
    telCtrl.dispose();

    if (criado != null && mounted) {
      await _carregarDados();
      widget.onDataChanged?.call();
      if (!mounted) return;
      await _mostrarCredenciais(criado);
    }
  }

  Future<void> _mostrarCredenciais(CriarClienteResult res) async {
    final texto =
        'Acesso Portal EcoGestão\nNome: ${res.nomeCompleto}\nE-mail: ${res.email}\nSenha: ${res.senha}';
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Acesso criado!',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: SelectableText(
          'E-mail: ${res.email}\nSenha: ${res.senha}',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Fechar'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: texto));
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Credenciais copiadas!'),
                  backgroundColor: AppColors.primaryDark,
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copiar acesso'),
          ),
        ],
      ),
    );
  }

  Future<void> _editarUsuario(UsuarioSistemaModel usuario) async {
    final nomeCtrl = TextEditingController(text: usuario.nomeCompleto);
    final cpfCtrl = TextEditingController(text: usuario.cpfCnpj ?? '');
    final telCtrl = TextEditingController(text: usuario.telefone ?? '');
    String role = usuario.role;
    bool ativo = usuario.ativo;
    final permissoes = Map<String, bool>.from(usuario.permissoes);
    bool isProprioUsuario = false;
    try {
      isProprioUsuario = usuario.id == supabaseClient.auth.currentUser?.id;
    } catch (_) {}

    final salvou = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        bool salvando = false;
        String? erro;
        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Editar: ${usuario.nomeCompleto}',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16.5,
              ),
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isProprioUsuario) ...[
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Por segurança, você não pode rebaixar nem desativar sua própria conta de SuperAdmin.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                    TextField(
                      controller: nomeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nome completo *',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: cpfCtrl,
                      decoration: const InputDecoration(
                        labelText: 'CPF / CNPJ',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: telCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Telefone',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: role,
                      decoration: const InputDecoration(labelText: 'Perfil'),
                      items: const [
                        DropdownMenuItem(
                          value: 'cliente',
                          child: Text('Cliente'),
                        ),
                        DropdownMenuItem(
                          value: 'consultor',
                          child: Text('Consultor / Engenheiro Ambiental'),
                        ),
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('SuperAdmin'),
                        ),
                      ],
                      onChanged: isProprioUsuario
                          ? null
                          : (v) {
                              if (v != null) setModalState(() => role = v);
                            },
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Acesso ativo no portal',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      value: ativo,
                      activeThumbColor: AppColors.primaryDark,
                      onChanged: isProprioUsuario
                          ? null
                          : (v) => setModalState(() => ativo = v),
                    ),
                    const Divider(),
                    if (role != 'cliente') ...[
                      Text(
                        'Permissões específicas',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...UsuarioSistemaModel.labelsPermissoes.entries
                          .map((entry) {
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: permissoes[entry.key] ?? true,
                          title: Text(
                            entry.value,
                            style: GoogleFonts.inter(fontSize: 12.5),
                          ),
                          onChanged: (v) {
                            setModalState(() {
                              permissoes[entry.key] = v ?? true;
                            });
                          },
                        );
                      }),
                    ] else
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Clientes apenas acompanham seus processos e enviam documentos de pendências solicitadas.',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                          ),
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
            ),
            actions: [
              TextButton(
                onPressed: salvando ? null : () => Navigator.pop(dialogCtx, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: salvando
                    ? null
                    : () async {
                        if (nomeCtrl.text.trim().isEmpty) {
                          setModalState(() {
                            erro = 'Informe o nome completo do usuário.';
                          });
                          return;
                        }
                        setModalState(() {
                          salvando = true;
                          erro = null;
                        });
                        try {
                          await widget.repository.atualizarUsuario(
                            id: usuario.id,
                            nomeCompleto: nomeCtrl.text,
                            cpfCnpj: cpfCtrl.text,
                            telefone: telCtrl.text,
                            role: role,
                            ativo: ativo,
                            permissoes: permissoes,
                          );
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx, true);
                          }
                        } catch (e) {
                          setModalState(() {
                            salvando = false;
                            erro =
                                e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      },
                child: Text(salvando ? 'Salvando...' : 'Salvar'),
              ),
            ],
          ),
        );
      },
    );

    nomeCtrl.dispose();
    cpfCtrl.dispose();
    telCtrl.dispose();

    if (salvou == true && mounted) {
      await _carregarDados();
      widget.onDataChanged?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuário atualizado com sucesso!'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    }
  }

  Future<void> _redefinirSenhaUsuario(UsuarioSistemaModel usuario) async {
    final emailCtrl = TextEditingController();
    final enviou = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        bool enviando = false;
        String? erro;
        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Refazer senha: ${usuario.nomeCompleto}',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 16.5,
              ),
            ),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informe o e-mail de acesso do usuário para enviar o link de redefinição de senha.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail do usuário *',
                      hintText: 'usuario@empresa.com',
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
                onPressed: enviando ? null : () => Navigator.pop(dialogCtx, false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: enviando
                    ? null
                    : () async {
                        setModalState(() {
                          enviando = true;
                          erro = null;
                        });
                        try {
                          await widget.repository
                              .enviarRedefinicaoSenha(emailCtrl.text);
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx, true);
                          }
                        } catch (e) {
                          setModalState(() {
                            enviando = false;
                            erro =
                                e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      },
                child: Text(enviando ? 'Enviando...' : 'Enviar link'),
              ),
            ],
          ),
        );
      },
    );

    emailCtrl.dispose();

    if (enviou == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link de redefinição de senha enviado com sucesso!'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    }
  }

  Future<void> _excluirUsuario(UsuarioSistemaModel usuario) async {
    bool isProprioUsuario = false;
    try {
      isProprioUsuario = usuario.id == supabaseClient.auth.currentUser?.id;
    } catch (_) {}

    if (isProprioUsuario) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por segurança, você não pode excluir sua própria conta de SuperAdmin.',
          ),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Excluir usuário',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 17),
        ),
        content: Text(
          'Deseja remover "${usuario.nomeCompleto}" do portal? Essa ação também exclui os processos vinculados a este perfil.',
          style: GoogleFonts.inter(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.statusComPendencia,
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await widget.repository.excluirUsuario(usuario.id);
      await _carregarDados();
      widget.onDataChanged?.call();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuário removido com sucesso.'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _carregarDados,
      color: AppColors.primaryDark,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Painel SuperAdmin',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Gerencie acessos de consultores, clientes e permissões do sistema.',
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
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _abrirNovoAcesso,
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
            label: const Text('Novo acesso'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _AdminChip(
                label: 'Usuários',
                valor: _resumo.totalUsuarios,
                cor: AppColors.primaryDark,
              ),
              const SizedBox(width: 8),
              _AdminChip(
                label: 'Consultores',
                valor: _resumo.totalConsultores,
                cor: AppColors.statusEmAndamento,
              ),
              const SizedBox(width: 8),
              _AdminChip(
                label: 'Clientes',
                valor: _resumo.totalClientes,
                cor: AppColors.statusLicencaEmitida,
              ),
              const SizedBox(width: 8),
              _AdminChip(
                label: 'Processos',
                valor: _resumo.totalProcessos,
                cor: AppColors.statusEmAnalise,
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (_) => _carregarDados(),
            decoration: const InputDecoration(
              hintText: 'Buscar usuário por nome ou CPF/CNPJ...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _roleFilter,
            decoration: const InputDecoration(labelText: 'Filtrar por perfil'),
            items: const [
              DropdownMenuItem(value: 'todos', child: Text('Todos os perfis')),
              DropdownMenuItem(value: 'admin', child: Text('SuperAdmin')),
              DropdownMenuItem(
                value: 'consultor',
                child: Text('Consultores'),
              ),
              DropdownMenuItem(value: 'cliente', child: Text('Clientes')),
            ],
            onChanged: (v) {
              if (v != null) {
                setState(() => _roleFilter = v);
                _carregarDados();
              }
            },
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryDark),
              ),
            )
          else if (_usuarios.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text(
                  'Nenhum usuário encontrado.',
                  style: GoogleFonts.inter(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ..._usuarios.map((u) {
              final corPerfil = u.role == 'admin'
                  ? AppColors.statusComPendencia
                  : u.role == 'consultor'
                      ? AppColors.statusEmAndamento
                      : AppColors.primaryDark;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: corPerfil.withValues(alpha: 0.12),
                      child: Icon(
                        u.role == 'admin'
                            ? Icons.admin_panel_settings_outlined
                            : u.role == 'consultor'
                                ? Icons.engineering_outlined
                                : Icons.person_outline_rounded,
                        color: corPerfil,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            u.nomeCompleto,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _TagChip(texto: u.roleLabel, cor: corPerfil),
                              _TagChip(
                                texto: u.ativo ? 'Ativo' : 'Inativo',
                                cor: u.ativo
                                    ? AppColors.statusLicencaEmitida
                                    : AppColors.statusArquivado,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _editarUsuario(u),
                      child: const Text('Editar'),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Mais ações',
                      onSelected: (acao) {
                        if (acao == 'editar') {
                          _editarUsuario(u);
                        } else if (acao == 'senha') {
                          _redefinirSenhaUsuario(u);
                        } else if (acao == 'excluir') {
                          _excluirUsuario(u);
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'editar',
                          child: Text('Editar perfil e permissões'),
                        ),
                        PopupMenuItem(
                          value: 'senha',
                          child: Text('Refazer senha'),
                        ),
                        PopupMenuItem(
                          value: 'excluir',
                          child: Text('Excluir usuário'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _AdminChip extends StatelessWidget {
  final String label;
  final int valor;
  final Color cor;

  const _AdminChip({
    required this.label,
    required this.valor,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              valor.toString().padLeft(2, '0'),
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: cor,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String texto;
  final Color cor;

  const _TagChip({
    required this.texto,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: cor,
        ),
      ),
    );
  }
}
