import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../ocr/presentation/screens/novo_processo_ocr_screen.dart';
import '../../../processos/models/processo_model.dart';
import '../../../processos/presentation/widgets/processo_card.dart';
import '../../data/consultor_repository.dart';
import 'consultor_processo_screen.dart';

class ConsultorScreen extends StatefulWidget {
  final int refreshTick;
  final VoidCallback? onDataChanged;
  final ConsultorRepository repository;
  final Map<String, bool>? permissoes;

  const ConsultorScreen({
    super.key,
    this.refreshTick = 0,
    this.onDataChanged,
    this.repository = const ConsultorRepository(),
    this.permissoes,
  });

  @override
  State<ConsultorScreen> createState() => _ConsultorScreenState();
}

class _ConsultorScreenState extends State<ConsultorScreen> {
  final _searchController = TextEditingController();
  bool _isLoading = true;
  String _statusSelecionado = 'todos';
  List<ProcessoModel> _processos = [];
  List<ClienteResumoModel> _clientes = [];
  ClienteResumoModel? _clienteSelecionado;
  ConsultorBiResumo _bi = const ConsultorBiResumo();

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  @override
  void didUpdateWidget(covariant ConsultorScreen oldWidget) {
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
    final clienteId = _clienteSelecionado?.id;

    final clientesFuture = widget.repository.listarClientes();
    final biFuture = widget.repository.getBiResumo(clienteId: clienteId);
    final processosFuture = widget.repository.getTodosProcessos(
      search: _searchController.text,
      status: _statusSelecionado,
      clienteId: clienteId,
    );

    final clientes = await clientesFuture;
    final bi = await biFuture;
    final lista = await processosFuture;

    if (!mounted) return;
    setState(() {
      _clientes = clientes;
      if (_clienteSelecionado != null &&
          !clientes.any((c) => c.id == _clienteSelecionado!.id)) {
        _clienteSelecionado = null;
      }
      _bi = bi;
      _processos = lista;
      _isLoading = false;
    });
  }

  void _selecionarCliente(ClienteResumoModel? cliente) {
    setState(() => _clienteSelecionado = cliente);
    _carregarDados();
  }

  Future<void> _abrirAnalise(ProcessoModel processo) async {
    final mudou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ConsultorProcessoScreen(
          processo: processo,
          permissoes: widget.permissoes,
        ),
      ),
    );

    if (mudou == true && mounted) {
      await _carregarDados();
      widget.onDataChanged?.call();
    }
  }

  Future<void> _abrirNovoProcesso({String? clienteId}) async {
    final podeCadastrarOrgaos =
        widget.permissoes?['pode_cadastrar_orgaos'] ?? true;
    final salvou = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => NovoProcessoOcrScreen(
          modoConsultor: true,
          initialClienteId: clienteId ?? _clienteSelecionado?.id,
          podeCadastrarOrgaos: podeCadastrarOrgaos,
        ),
      ),
    );

    if (salvou == true && mounted) {
      await _carregarDados();
      widget.onDataChanged?.call();
    }
  }

  Future<void> _abrirDialogNovoCliente() async {
    final nomeCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final senhaCtrl = TextEditingController();
    final cpfCtrl = TextEditingController();
    final telCtrl = TextEditingController();

    final criado = await showDialog<CriarClienteResult>(
      context: context,
      builder: (dialogCtx) {
        bool salvando = false;
        bool ocultarSenha = true;
        bool isPj = false;
        String? erro;

        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Criar acesso de cliente',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Pessoa Física'),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Empresa (CNPJ)'),
                      ),
                    ],
                    selected: {isPj},
                    onSelectionChanged: (sel) {
                      setModalState(() => isPj = sel.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nomeCtrl,
                    decoration: InputDecoration(
                      labelText: isPj ? 'Razão social / Nome *' : 'Nome completo *',
                      hintText: isPj
                          ? 'Ex.: Agropecuária Boa Vista Ltda'
                          : 'Ex.: João da Silva',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail de acesso *',
                      hintText: 'cliente@empresa.com',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: senhaCtrl,
                    obscureText: ocultarSenha,
                    decoration: InputDecoration(
                      labelText: 'Senha inicial *',
                      hintText: 'Mínimo 6 caracteres',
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
                              setModalState(() => ocultarSenha = !ocultarSenha);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: cpfCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isPj ? 'CNPJ (opcional)' : 'CPF (opcional)',
                      hintText: isPj
                          ? '00.000.000/0001-00'
                          : '000.000.000-00',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: telCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefone (opcional)',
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
                                'Preencha nome, e-mail e senha com pelo menos 6 caracteres.';
                          });
                          return;
                        }
                        setModalState(() {
                          salvando = true;
                          erro = null;
                        });
                        try {
                          final res =
                              await widget.repository.criarAcessoCliente(
                            nomeCompleto: nomeCtrl.text,
                            email: emailCtrl.text,
                            senha: senhaCtrl.text,
                            cpfCnpj: cpfCtrl.text,
                            telefone: telCtrl.text,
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
      if (!mounted) return;
      await _mostrarCredenciaisCriadas(criado);
    }
  }

  Future<void> _mostrarCredenciaisCriadas(CriarClienteResult cliente) async {
    final textoCopiar =
        'Acesso Portal EcoGestão\nCliente: ${cliente.nomeCompleto}\nE-mail: ${cliente.email}\nSenha: ${cliente.senha}';

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Acesso criado com sucesso!',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Envie os dados abaixo para ${cliente.nomeCompleto} acompanhar os processos:',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: SelectableText(
                'E-mail: ${cliente.email}\nSenha: ${cliente.senha}',
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (cliente.aguardandoConfirmacaoEmail) ...[
              const SizedBox(height: 10),
              Text(
                'Obs.: se a confirmação de e-mail estiver ativa no Supabase, o cliente precisará confirmar o link recebido.',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Fechar'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: textoCopiar));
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

  Future<void> _abrirListaClientes() async {
    final clientes = await widget.repository.listarClientes();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(
          'Clientes cadastrados (${clientes.length})',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 17),
        ),
        content: SizedBox(
          width: 420,
          child: clientes.isEmpty
              ? Text(
                  'Nenhum cliente cadastrado ainda.',
                  style: GoogleFonts.inter(color: AppColors.textSecondary),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: clientes.length,
                  separatorBuilder: (_, _) => const Divider(height: 12),
                  itemBuilder: (_, index) {
                    final c = clientes[index];
                    final subtitulo = [
                      if (c.cpfCnpj != null && c.cpfCnpj!.isNotEmpty)
                        c.cpfCnpj!,
                      if (c.telefone != null && c.telefone!.isNotEmpty)
                        c.telefone!,
                    ].join(' • ');
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      title: Text(
                        c.nomeCompleto,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                      subtitle: subtitulo.isNotEmpty
                          ? Text(subtitulo, style: GoogleFonts.inter(fontSize: 12))
                          : null,
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                      onTap: () {
                        Navigator.pop(dialogCtx);
                        _selecionarCliente(c);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clienteValue = (_clienteSelecionado != null &&
            _clientes.any((c) => c.id == _clienteSelecionado!.id))
        ? _clienteSelecionado!.id
        : 'todos';

    return RefreshIndicator(
      onRefresh: _carregarDados,
      color: AppColors.primaryDark,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Painel do Consultor Ambiental',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Gerencie os processos dos clientes, acompanhe indicadores e atualize status.',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (widget.permissoes?['pode_criar_clientes'] ?? true)
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _abrirDialogNovoCliente,
                    icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                    label: const Text('Novo cliente'),
                  ),
                ),
              if ((widget.permissoes?['pode_criar_clientes'] ?? true) &&
                  (widget.permissoes?['pode_cadastrar_processos'] ?? true))
                const SizedBox(width: 10),
              if (widget.permissoes?['pode_cadastrar_processos'] ?? true)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _abrirNovoProcesso(),
                    icon: const Icon(Icons.post_add_rounded, size: 18),
                    label: const Text('Novo processo'),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _abrirListaClientes,
              icon: const Icon(Icons.groups_outlined, size: 18),
              label: const Text('Ver clientes'),
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: clienteValue,
            decoration: const InputDecoration(
              labelText: 'Filtrar por cliente',
              prefixIcon: Icon(Icons.person_search_outlined),
            ),
            items: [
              const DropdownMenuItem(
                value: 'todos',
                child: Text('Todos os clientes (Visão geral)'),
              ),
              ..._clientes.map((c) {
                final doc = (c.cpfCnpj != null && c.cpfCnpj!.isNotEmpty)
                    ? ' (${c.cpfCnpj})'
                    : '';
                return DropdownMenuItem(
                  value: c.id,
                  child: Text(
                    '${c.nomeCompleto}$doc',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }),
            ],
            onChanged: (value) {
              if (value == null || value == 'todos') {
                _selecionarCliente(null);
              } else {
                final encontrado = _clientes.firstWhere((c) => c.id == value);
                _selecionarCliente(encontrado);
              }
            },
          ),
          if (_clienteSelecionado != null) ...[
            const SizedBox(height: 14),
            _ClienteResumoCard(
              cliente: _clienteSelecionado!,
              bi: _bi,
              podeCadastrarProcessos:
                  widget.permissoes?['pode_cadastrar_processos'] ?? true,
              onLimpar: () => _selecionarCliente(null),
              onNovoProcesso: () =>
                  _abrirNovoProcesso(clienteId: _clienteSelecionado!.id),
            ),
          ],
          const SizedBox(height: 16),
          _ConsultorBiCard(
            bi: _bi,
            tituloContexto: _clienteSelecionado == null
                ? 'Geral'
                : 'Resumo: ${_clienteSelecionado!.nomeCompleto}',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: (_) => _carregarDados(),
            decoration: const InputDecoration(
              hintText: 'Buscar por empreendimento, protocolo, órgão ou CPF/CNPJ...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _statusSelecionado,
            decoration: const InputDecoration(labelText: 'Filtrar por status'),
            items: const [
              DropdownMenuItem(value: 'todos', child: Text('Todos os status')),
              DropdownMenuItem(value: 'em_analise', child: Text('Em análise')),
              DropdownMenuItem(
                value: 'com_pendencia',
                child: Text('Com pendência'),
              ),
              DropdownMenuItem(
                value: 'em_andamento',
                child: Text('Em andamento'),
              ),
              DropdownMenuItem(
                value: 'licenca_emitida',
                child: Text('Licença emitida'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _statusSelecionado = value);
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
          else if (_processos.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text(
                  'Nenhum processo encontrado para os filtros aplicados.',
                  style: GoogleFonts.inter(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ..._processos.map(
              (p) => ProcessoCard(
                processo: p,
                onTap: () => _abrirAnalise(p),
              ),
            ),
        ],
      ),
    );
  }
}

class _ClienteResumoCard extends StatelessWidget {
  final ClienteResumoModel cliente;
  final ConsultorBiResumo bi;
  final bool podeCadastrarProcessos;
  final VoidCallback onLimpar;
  final VoidCallback onNovoProcesso;

  const _ClienteResumoCard({
    required this.cliente,
    required this.bi,
    this.podeCadastrarProcessos = true,
    required this.onLimpar,
    required this.onNovoProcesso,
  });

  @override
  Widget build(BuildContext context) {
    final contato = [
      if (cliente.cpfCnpj != null && cliente.cpfCnpj!.isNotEmpty)
        'CPF/CNPJ: ${cliente.cpfCnpj}',
      if (cliente.telefone != null && cliente.telefone!.isNotEmpty)
        'Tel: ${cliente.telefone}',
    ].join(' • ');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryMedium.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_rounded,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cliente.nomeCompleto,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (contato.isNotEmpty)
                      Text(
                        contato,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Voltar para visão geral',
                onPressed: onLimpar,
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _ResumoChip(
                label: 'Processos',
                valor: bi.totalProcessos,
                cor: AppColors.primaryDark,
              ),
              const SizedBox(width: 6),
              _ResumoChip(
                label: 'Análise',
                valor: bi.emAnalise,
                cor: AppColors.statusEmAnalise,
              ),
              const SizedBox(width: 6),
              _ResumoChip(
                label: 'Pendentes',
                valor: bi.pendenciasAbertas,
                cor: AppColors.statusComPendencia,
              ),
              const SizedBox(width: 6),
              _ResumoChip(
                label: 'Conferir',
                valor: bi.pendenciasAguardandoConferencia,
                cor: AppColors.statusEmAndamento,
              ),
            ],
          ),
          if (podeCadastrarProcessos) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onNovoProcesso,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Novo processo para este cliente'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ConsultorBiCard extends StatelessWidget {
  final ConsultorBiResumo bi;
  final String tituloContexto;

  const _ConsultorBiCard({
    required this.bi,
    required this.tituloContexto,
  });

  @override
  Widget build(BuildContext context) {
    final pctConclusao = (bi.taxaConclusaoProcessos * 100).round();
    final topOrgaos = bi.processosPorOrgao.entries.take(5).toList();
    final maxOrgao = topOrgaos.isNotEmpty ? topOrgaos.first.value : 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.bar_chart_rounded,
                color: AppColors.primaryDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Indicadores (BI)',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tituloContexto,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _ResumoChip(
                label: 'Total',
                valor: bi.totalProcessos,
                cor: AppColors.primaryDark,
              ),
              const SizedBox(width: 6),
              _ResumoChip(
                label: 'Andamento',
                valor: bi.emAndamento,
                cor: AppColors.statusEmAndamento,
              ),
              const SizedBox(width: 6),
              _ResumoChip(
                label: 'Análise',
                valor: bi.emAnalise,
                cor: AppColors.statusEmAnalise,
              ),
              const SizedBox(width: 6),
              _ResumoChip(
                label: 'Emitidas',
                valor: bi.licencaEmitida,
                cor: AppColors.statusLicencaEmitida,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (bi.totalProcessos > 0) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    if (bi.emAndamento > 0)
                      Expanded(
                        flex: bi.emAndamento,
                        child: Container(color: AppColors.statusEmAndamento),
                      ),
                    if (bi.emAnalise > 0)
                      Expanded(
                        flex: bi.emAnalise,
                        child: Container(color: AppColors.statusEmAnalise),
                      ),
                    if (bi.comPendencia > 0)
                      Expanded(
                        flex: bi.comPendencia,
                        child: Container(color: AppColors.statusComPendencia),
                      ),
                    if (bi.licencaEmitida > 0)
                      Expanded(
                        flex: bi.licencaEmitida,
                        child: Container(color: AppColors.statusLicencaEmitida),
                      ),
                    if (bi.arquivado > 0)
                      Expanded(
                        flex: bi.arquivado,
                        child: Container(color: AppColors.statusArquivado),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                _LegendaStatus(
                  cor: AppColors.statusEmAndamento,
                  texto: 'Andamento (${bi.emAndamento})',
                ),
                _LegendaStatus(
                  cor: AppColors.statusEmAnalise,
                  texto: 'Análise (${bi.emAnalise})',
                ),
                _LegendaStatus(
                  cor: AppColors.statusComPendencia,
                  texto: 'Pendência (${bi.comPendencia})',
                ),
                _LegendaStatus(
                  cor: AppColors.statusLicencaEmitida,
                  texto: 'Emitida (${bi.licencaEmitida})',
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              _AlertaMiniCard(
                titulo: 'Aguard. conferência',
                valor: bi.pendenciasAguardandoConferencia,
                cor: AppColors.statusEmAndamento,
              ),
              const SizedBox(width: 8),
              _AlertaMiniCard(
                titulo: 'Com cliente',
                valor: bi.pendenciasAbertas,
                cor: AppColors.statusComPendencia,
              ),
              const SizedBox(width: 8),
              _AlertaMiniCard(
                titulo: 'Prazos (30d)',
                valor: bi.prazosProximos30Dias,
                cor: AppColors.statusEmAnalise,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Taxa de licenças emitidas',
                style: GoogleFonts.inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$pctConclusao%',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: bi.taxaConclusaoProcessos,
              minHeight: 8,
              backgroundColor: AppColors.background,
              color: AppColors.primaryDark,
            ),
          ),
          if (topOrgaos.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Processos por órgão',
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            ...topOrgaos.map((entry) {
              final fator = maxOrgao == 0 ? 0.0 : entry.value / maxOrgao;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 86,
                      child: Text(
                        entry.key,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: fator,
                          minHeight: 8,
                          backgroundColor: AppColors.background,
                          color: AppColors.primaryMedium,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${entry.value}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _LegendaStatus extends StatelessWidget {
  final Color cor;
  final String texto;

  const _LegendaStatus({
    required this.cor,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          texto,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _AlertaMiniCard extends StatelessWidget {
  final String titulo;
  final int valor;
  final Color cor;

  const _AlertaMiniCard({
    required this.titulo,
    required this.valor,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              '$valor',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: cor,
              ),
            ),
            Text(
              titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumoChip extends StatelessWidget {
  final String label;
  final int valor;
  final Color cor;

  const _ResumoChip({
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
