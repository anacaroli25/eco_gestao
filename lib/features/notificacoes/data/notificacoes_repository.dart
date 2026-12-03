import '../../../core/network/supabase_client.dart';
import '../../processos/data/processos_repository.dart';
import '../../processos/models/processo_model.dart';
import '../models/notificacao_model.dart';

class NotificacoesRepository {
  static final Set<String> _demoLidas = {};

  const NotificacoesRepository();

  Future<List<NotificacaoModel>> getNotificacoes() async {
    try {
      final userId = supabaseClient.auth.currentUser?.id;
      if (userId == null) return _getDemoNotificacoes();

      final resp = await supabaseClient
          .from('notificacoes')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return (resp as List)
          .map((item) => NotificacaoModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _getDemoNotificacoes();
    }
  }

  Future<void> marcarComoLida(String id) async {
    if (id.startsWith('demo-')) {
      _demoLidas.add(id);
      return;
    }

    try {
      await supabaseClient
          .from('notificacoes')
          .update({'lida': true})
          .eq('id', id);
    } catch (_) {}
  }

  Future<void> marcarTodasComoLidas() async {
    _demoLidas.addAll(['demo-notif-1', 'demo-notif-2']);

    try {
      final userId = supabaseClient.auth.currentUser?.id;
      if (userId == null) return;

      await supabaseClient
          .from('notificacoes')
          .update({'lida': true})
          .eq('user_id', userId)
          .eq('lida', false);
    } catch (_) {}
  }

  static Future<void> registrarNotificacao({
    required String userId,
    String? processoId,
    required String titulo,
    required String mensagem,
  }) async {
    if (userId.isEmpty) return;

    try {
      await supabaseClient.from('notificacoes').insert({
        'user_id': userId,
        if (processoId != null && processoId.isNotEmpty)
          'processo_id': processoId,
        'titulo': titulo,
        'mensagem': mensagem,
        'lida': false,
      });
    } catch (_) {}
  }

  Future<ProcessoModel?> buscarProcessoPorId(String processoId) async {
    try {
      final resp = await supabaseClient
          .from('processos')
          .select('*, orgaos_ambientais(sigla, nome)')
          .eq('id', processoId)
          .maybeSingle();

      if (resp != null) {
        return ProcessoModel.fromJson(resp);
      }
    } catch (_) {}

    final demos = await const ProcessosRepository().getProcessos();
    for (final item in demos) {
      if (item.id == processoId) return item;
    }
    return null;
  }

  List<NotificacaoModel> _getDemoNotificacoes() {
    final agora = DateTime.now();
    return [
      NotificacaoModel(
        id: 'demo-notif-1',
        userId: 'demo-user',
        processoId: 'proc-2',
        titulo: 'Documentos solicitados',
        mensagem: 'Há documentos pendentes no Loteamento Verde.',
        lida: _demoLidas.contains('demo-notif-1'),
        createdAt: agora.subtract(const Duration(hours: 2)),
      ),
      NotificacaoModel(
        id: 'demo-notif-2',
        userId: 'demo-user',
        processoId: 'proc-1',
        titulo: 'Processo em análise',
        mensagem: 'Fazenda Boa Vista avançou para análise técnica no NATURATINS.',
        lida: _demoLidas.contains('demo-notif-2'),
        createdAt: agora.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
