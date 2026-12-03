import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../processos/presentation/screens/processo_detalhes_screen.dart';
import '../../data/notificacoes_repository.dart';
import '../../models/notificacao_model.dart';

class NotificacoesScreen extends StatefulWidget {
  final int refreshTick;
  final VoidCallback? onDataChanged;
  final NotificacoesRepository repository;

  const NotificacoesScreen({
    super.key,
    this.refreshTick = 0,
    this.onDataChanged,
    this.repository = const NotificacoesRepository(),
  });

  @override
  State<NotificacoesScreen> createState() => _NotificacoesScreenState();
}

class _NotificacoesScreenState extends State<NotificacoesScreen> {
  bool _isLoading = true;
  List<NotificacaoModel> _notificacoes = [];

  @override
  void initState() {
    super.initState();
    _carregarNotificacoes();
  }

  @override
  void didUpdateWidget(covariant NotificacoesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTick != oldWidget.refreshTick) {
      _carregarNotificacoes();
    }
  }

  Future<void> _carregarNotificacoes() async {
    setState(() => _isLoading = true);
    final lista = await widget.repository.getNotificacoes();
    if (!mounted) return;
    setState(() {
      _notificacoes = lista;
      _isLoading = false;
    });
  }

  Future<void> _marcarTodasComoLidas() async {
    await widget.repository.marcarTodasComoLidas();
    if (!mounted) return;
    setState(() {
      _notificacoes = _notificacoes.map((n) => n.copyWith(lida: true)).toList();
    });
    widget.onDataChanged?.call();
  }

  Future<void> _abrirNotificacao(NotificacaoModel item) async {
    if (!item.lida) {
      await widget.repository.marcarComoLida(item.id);
      if (mounted) {
        setState(() {
          _notificacoes = _notificacoes
              .map((n) => n.id == item.id ? n.copyWith(lida: true) : n)
              .toList();
        });
        widget.onDataChanged?.call();
      }
    }

    if (item.processoId == null || item.processoId!.isEmpty) return;

    final processo = await widget.repository.buscarProcessoPorId(item.processoId!);
    if (!mounted || processo == null) return;

    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => ProcessoDetalhesScreen(processo: processo),
      ),
    );

    if (!mounted) return;
    if (result == true || result == 'go_home') {
      await _carregarNotificacoes();
      widget.onDataChanged?.call();
    }
  }

  String _formatarData(DateTime data) {
    final agora = DateTime.now();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final diaItem = DateTime(data.year, data.month, data.day);
    final hora =
        '${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}';

    if (diaItem == hoje) {
      return 'Hoje, às $hora';
    }
    final dia = data.day.toString().padLeft(2, '0');
    final mes = data.month.toString().padLeft(2, '0');
    return '$dia/$mes/${data.year} às $hora';
  }

  @override
  Widget build(BuildContext context) {
    final temNaoLidas = _notificacoes.any((n) => !n.lida);

    return RefreshIndicator(
      onRefresh: _carregarNotificacoes,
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
                      'Notificações',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Acompanhe avisos de pendências e atualizações.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (temNaoLidas)
                TextButton(
                  onPressed: _marcarTodasComoLidas,
                  child: Text(
                    'Marcar lidas',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primaryDark),
              ),
            )
          else if (_notificacoes.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 40,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nenhuma notificação por enquanto.',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quando houver movimentações nos seus processos, elas aparecerão aqui.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ..._notificacoes.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: item.lida ? AppColors.surface : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _abrirNotificacao(item),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: item.lida
                              ? AppColors.border
                              : AppColors.primaryMedium.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: item.lida
                                  ? AppColors.background
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              item.lida
                                  ? Icons.notifications_none_rounded
                                  : Icons.notifications_active_outlined,
                              color: AppColors.primaryDark,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.titulo,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (!item.lida)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primaryDark,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.mensagem,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatarData(item.createdAt),
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
