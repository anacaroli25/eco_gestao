import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../pendencias/models/pendencia_model.dart';
import '../../../processos/data/processo_detalhes_repository.dart';
import '../../../processos/models/processo_detalhes_models.dart';
import '../../../processos/models/processo_model.dart';
import '../../data/consultor_repository.dart';

class ConsultorProcessoScreen extends StatefulWidget {
  final ProcessoModel processo;
  final ConsultorRepository consultorRepository;
  final ProcessoDetalhesRepository detalhesRepository;
  final Map<String, bool>? permissoes;

  const ConsultorProcessoScreen({
    super.key,
    required this.processo,
    this.consultorRepository = const ConsultorRepository(),
    this.detalhesRepository = const ProcessoDetalhesRepository(),
    this.permissoes,
  });

  @override
  State<ConsultorProcessoScreen> createState() =>
      _ConsultorProcessoScreenState();
}

class _ConsultorProcessoScreenState extends State<ConsultorProcessoScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _houveAlteracao = false;

  late ProcessoModel _processo;
  String _nomeCliente = '';
  List<PendenciaModel> _pendencias = [];
  List<DocumentoModel> _documentos = [];
  List<HistoricoMovimentacaoModel> _historico = [];

  @override
  void initState() {
    super.initState();
    _processo = widget.processo;
    _carregarTudo();
  }

  Future<void> _carregarTudo() async {
    setState(() => _isLoading = true);
    final bundle = await widget.detalhesRepository.carregarDetalhes(_processo);
    final nomeCliente =
        await widget.consultorRepository.getNomeCliente(_processo.userId);

    if (!mounted) return;
    setState(() {
      _processo = bundle.processo;
      _pendencias = bundle.pendencias;
      _documentos = bundle.documentos;
      _historico = bundle.historico;
      _nomeCliente = nomeCliente;
      _isLoading = false;
    });
  }

  Future<void> _alterarStatusDialog() async {
    String statusSelecionado = _processo.status;
    final obsController = TextEditingController();

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Atualizar status do processo',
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
                  DropdownButtonFormField<String>(
                    initialValue: statusSelecionado,
                    decoration: const InputDecoration(labelText: 'Novo status'),
                    items: const [
                      DropdownMenuItem(
                        value: 'em_andamento',
                        child: Text('Em andamento'),
                      ),
                      DropdownMenuItem(
                        value: 'em_analise',
                        child: Text('Em análise'),
                      ),
                      DropdownMenuItem(
                        value: 'com_pendencia',
                        child: Text('Com pendência'),
                      ),
                      DropdownMenuItem(
                        value: 'licenca_emitida',
                        child: Text('Licença emitida'),
                      ),
                      DropdownMenuItem(
                        value: 'arquivado',
                        child: Text('Arquivado'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setModalState(() => statusSelecionado = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: obsController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Observação para o cliente (opcional)',
                      hintText: 'Ex.: Licença emitida pelo órgão ambiental.',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Salvar'),
              ),
            ],
          ),
        );
      },
    );

    if (confirmar != true || !mounted) {
      obsController.dispose();
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.consultorRepository.atualizarStatusProcesso(
        processo: _processo,
        novoStatus: statusSelecionado,
        observacao: obsController.text,
      );
      _houveAlteracao = true;
      await _carregarTudo();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status atualizado e cliente notificado!'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar status: $e'),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
    } finally {
      obsController.dispose();
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _novaPendenciaDialog() async {
    final tituloController = TextEditingController();
    final descricaoController = TextEditingController();
    DateTime? prazo;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) => AlertDialog(
            title: Text(
              'Solicitar documento / pendência',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 17,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: tituloController,
                    decoration: const InputDecoration(
                      labelText: 'Documento ou exigência',
                      hintText: 'Ex.: ART do responsável técnico',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descricaoController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Orientações ao cliente',
                      hintText: 'Descreva o que precisa ser enviado.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final escolhida = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.now().add(const Duration(days: 15)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (escolhida != null) {
                        setModalState(() => prazo = escolhida);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    label: Text(
                      prazo == null
                          ? 'Definir prazo (opcional)'
                          : 'Prazo: ${prazo!.day.toString().padLeft(2, '0')}/${prazo!.month.toString().padLeft(2, '0')}/${prazo!.year}',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancelar'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (tituloController.text.trim().isEmpty) return;
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('Solicitar'),
              ),
            ],
          ),
        );
      },
    );

    if (confirmar != true || !mounted) {
      tituloController.dispose();
      descricaoController.dispose();
      return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.consultorRepository.adicionarPendencia(
        processo: _processo,
        titulo: tituloController.text,
        descricao: descricaoController.text,
        dataLimite: prazo,
      );
      _houveAlteracao = true;
      await _carregarTudo();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendência registrada e cliente notificado!'),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao registrar pendência: $e'),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
    } finally {
      tituloController.dispose();
      descricaoController.dispose();
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _avaliarPendencia(PendenciaModel pendencia, bool aprovar) async {
    String? motivo;
    if (!aprovar) {
      final controller = TextEditingController();
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            'Solicitar reenvio',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'O que está faltando ou incorreto?',
              hintText: 'Ex.: Documento ilegível ou sem assinatura.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.statusComPendencia,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Solicitar reenvio'),
            ),
          ],
        ),
      );
      motivo = controller.text;
      controller.dispose();
      if (ok != true || !mounted) return;
    }

    setState(() => _isSaving = true);
    try {
      await widget.consultorRepository.avaliarPendencia(
        processo: _processo,
        pendenciaId: pendencia.id,
        tituloPendencia: pendencia.titulo,
        aprovar: aprovar,
        motivoReprovacao: motivo,
      );
      _houveAlteracao = true;
      await _carregarTudo();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            aprovar
                ? 'Documento aprovado com sucesso!'
                : 'Reenvio solicitado ao cliente.',
          ),
          backgroundColor: AppColors.primaryDark,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao avaliar pendência: $e'),
          backgroundColor: AppColors.statusComPendencia,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _copiarLinkDocumento(DocumentoModel doc) async {
    final url = await widget.detalhesRepository.obterUrlDownloadDocumento(doc);
    if (!mounted) return;
    if (url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Arquivo disponível apenas em ambiente com Storage.'),
        ),
      );
      return;
    }

    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Link temporário de "${doc.nomeArquivo}" copiado!'),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final podeAlterarStatus = widget.permissoes?['pode_alterar_status'] ?? true;
    final podeAprovarPendencias =
        widget.permissoes?['pode_aprovar_pendencias'] ?? true;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_houveAlteracao);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Análise do Consultor'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(_houveAlteracao),
          ),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.border),
          ),
        ),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.primaryDark),
              )
            : RefreshIndicator(
                onRefresh: _carregarTudo,
                color: AppColors.primaryDark,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROTOCOLO ${_processo.numeroProtocolo}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _processo.empreendimento,
                            style: GoogleFonts.poppins(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cliente: $_nomeCliente',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Órgão: ${_processo.orgaoSigla ?? '-'} • ${_processo.tipoLicenca}',
                            style: GoogleFonts.inter(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: (_isSaving || !podeAlterarStatus)
                                      ? null
                                      : _alterarStatusDialog,
                                  icon: const Icon(Icons.sync_alt_rounded,
                                      size: 18),
                                  label: Text(
                                    podeAlterarStatus
                                        ? 'Status: ${_processo.statusLabel}'
                                        : 'Status: ${_processo.statusLabel} (somente leitura)',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pendências do processo',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (podeAprovarPendencias)
                          TextButton.icon(
                            onPressed: _isSaving ? null : _novaPendenciaDialog,
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Solicitar'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_pendencias.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          'Nenhuma pendência cadastrada neste processo.',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    else
                      ..._pendencias.map((p) {
                        final emAnalise = p.status == 'em_analise_consultoria';
                        final resolvido = p.status == 'resolvido';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.titulo,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: resolvido
                                          ? AppColors.primaryLight
                                          : AppColors.background,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      p.statusLabel,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: resolvido
                                            ? AppColors.primaryDark
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (p.descricao != null &&
                                  p.descricao!.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  p.descricao!,
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                              if (!resolvido) ...[
                                const SizedBox(height: 10),
                                if (podeAprovarPendencias)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: _isSaving
                                              ? null
                                              : () =>
                                                  _avaliarPendencia(p, false),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor:
                                                AppColors.statusComPendencia,
                                            side: const BorderSide(
                                              color:
                                                  AppColors.statusComPendencia,
                                            ),
                                            minimumSize: const Size(0, 40),
                                          ),
                                          child: const Text('Pedir reenvio'),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _isSaving
                                              ? null
                                              : () =>
                                                  _avaliarPendencia(p, true),
                                          style: ElevatedButton.styleFrom(
                                            minimumSize: const Size(0, 40),
                                          ),
                                          child: Text(
                                            emAnalise
                                                ? 'Aprovar envio'
                                                : 'Resolver',
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  Text(
                                    'Sem permissão para aprovar ou solicitar pendências.',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 20),
                    Text(
                      'Documentos do processo',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_documentos.isEmpty)
                      Text(
                        'Nenhum documento anexado.',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      ..._documentos.map(
                        (doc) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.description_outlined,
                              color: AppColors.primaryDark,
                            ),
                            title: Text(
                              doc.nomeArquivo,
                              style: GoogleFonts.inter(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${doc.tipoDocumento} • ${doc.formatoETamanho}',
                              style: GoogleFonts.inter(fontSize: 12),
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.link_rounded),
                              tooltip: 'Copiar link de download',
                              onPressed: () => _copiarLinkDocumento(doc),
                            ),
                          ),
                        ),
                      ),
                    if (_historico.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Últimas movimentações',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._historico.take(5).map(
                            (h) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.circle,
                                    size: 8,
                                    color: AppColors.primaryDark,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${h.etapa}${h.descricao != null ? ' — ${h.descricao}' : ''}',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
