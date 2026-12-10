import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../../core/network/supabase_client.dart';
import '../../notificacoes/data/notificacoes_repository.dart';
import '../../processos/models/processo_model.dart';

class ClienteResumoModel {
  final String id;
  final String nomeCompleto;
  final String? cpfCnpj;
  final String? telefone;

  const ClienteResumoModel({
    required this.id,
    required this.nomeCompleto,
    this.cpfCnpj,
    this.telefone,
  });

  factory ClienteResumoModel.fromJson(Map<String, dynamic> json) {
    return ClienteResumoModel(
      id: json['id'] as String? ?? '',
      nomeCompleto: json['nome_completo'] as String? ?? 'Cliente',
      cpfCnpj: json['cpf_cnpj'] as String?,
      telefone: json['telefone'] as String?,
    );
  }
}

class CriarClienteResult {
  final String userId;
  final String email;
  final String senha;
  final String nomeCompleto;
  final bool aguardandoConfirmacaoEmail;

  const CriarClienteResult({
    required this.userId,
    required this.email,
    required this.senha,
    required this.nomeCompleto,
    this.aguardandoConfirmacaoEmail = false,
  });
}

class ConsultorBiResumo {
  final int totalProcessos;
  final int emAndamento;
  final int emAnalise;
  final int comPendencia;
  final int licencaEmitida;
  final int arquivado;
  final int pendenciasAbertas;
  final int pendenciasAguardandoConferencia;
  final int pendenciasResolvidas;
  final int prazosProximos30Dias;
  final Map<String, int> processosPorOrgao;

  const ConsultorBiResumo({
    this.totalProcessos = 0,
    this.emAndamento = 0,
    this.emAnalise = 0,
    this.comPendencia = 0,
    this.licencaEmitida = 0,
    this.arquivado = 0,
    this.pendenciasAbertas = 0,
    this.pendenciasAguardandoConferencia = 0,
    this.pendenciasResolvidas = 0,
    this.prazosProximos30Dias = 0,
    this.processosPorOrgao = const {},
  });

  double get taxaConclusaoProcessos =>
      totalProcessos == 0 ? 0 : licencaEmitida / totalProcessos;

  int get totalPendencias =>
      pendenciasAbertas + pendenciasAguardandoConferencia + pendenciasResolvidas;

  double get taxaResolucaoPendencias =>
      totalPendencias == 0 ? 0 : pendenciasResolvidas / totalPendencias;
}

class PerfilAcessoModel {
  final String role;
  final bool ativo;
  final Map<String, bool> permissoes;

  const PerfilAcessoModel({
    this.role = 'cliente',
    this.ativo = true,
    this.permissoes = const {},
  });

  bool get isAdmin => role == 'admin';
  bool get isConsultor => role == 'consultor';
  bool get isConsultorOuAdmin => isAdmin || isConsultor;

  bool temPermissao(String chave) {
    if (!isConsultorOuAdmin) return false;
    return permissoes[chave] ?? true;
  }
}

class ConsultorRepository {
  const ConsultorRepository();

  Future<PerfilAcessoModel> getPerfilAcessoAtual() async {
    try {
      final userId = supabaseClient.auth.currentUser?.id;
      if (userId == null) return const PerfilAcessoModel();

      final resp = await supabaseClient
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (resp == null) return const PerfilAcessoModel();

      final role = resp['role'] as String? ?? 'cliente';
      final ativo = resp['ativo'] as bool? ?? true;
      final rawPerm = resp['permissoes'];
      final permissoes = <String, bool>{};
      if (rawPerm is Map) {
        rawPerm.forEach((key, value) {
          if (value is bool) {
            permissoes[key.toString()] = value;
          }
        });
      }

      return PerfilAcessoModel(
        role: role,
        ativo: ativo,
        permissoes: permissoes,
      );
    } catch (_) {
      return const PerfilAcessoModel();
    }
  }

  Future<bool> isConsultorOuAdmin() async {
    final perfil = await getPerfilAcessoAtual();
    return perfil.isConsultorOuAdmin && perfil.ativo;
  }

  Future<List<ProcessoModel>> getTodosProcessos({
    String? search,
    String? status,
    String? clienteId,
  }) async {
    try {
      var query = supabaseClient
          .from('processos')
          .select('*, orgaos_ambientais(sigla, nome)');

      if (clienteId != null && clienteId.isNotEmpty) {
        query = query.eq('user_id', clienteId);
      }

      if (status != null && status.isNotEmpty && status != 'todos') {
        query = query.eq('status', status);
      }

      final resp = await query.order('updated_at', ascending: false);

      var list = (resp as List)
          .map((item) => ProcessoModel.fromJson(item as Map<String, dynamic>))
          .toList();

      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim().toLowerCase();
        final qDigits = q.replaceAll(RegExp(r'\D'), '');

        final clientes = await listarClientes();
        final mapaClientes = {
          for (final c in clientes) c.id: c,
        };

        list = list.where((p) {
          final cliente = mapaClientes[p.userId];
          final nomeCliente = (cliente?.nomeCompleto ?? '').toLowerCase();
          final docCliente = (cliente?.cpfCnpj ?? '').toLowerCase();
          final docDigits = docCliente.replaceAll(RegExp(r'\D'), '');

          final matchDoc = docCliente.contains(q) ||
              (qDigits.isNotEmpty && docDigits.contains(qDigits));

          return p.empreendimento.toLowerCase().contains(q) ||
              p.numeroProtocolo.toLowerCase().contains(q) ||
              (p.orgaoSigla ?? '').toLowerCase().contains(q) ||
              nomeCliente.contains(q) ||
              matchDoc;
        }).toList();
      }

      return list;
    } catch (_) {
      return const [];
    }
  }

  Future<ConsultorBiResumo> getBiResumo({String? clienteId}) async {
    try {
      var processosQuery = supabaseClient
          .from('processos')
          .select('id, user_id, status, data_vencimento, orgaos_ambientais(sigla)');

      if (clienteId != null && clienteId.isNotEmpty) {
        processosQuery = processosQuery.eq('user_id', clienteId);
      }

      final processosResp = await processosQuery as List;
      final processosIds = <String>{};

      int emAndamento = 0;
      int emAnalise = 0;
      int comPendencia = 0;
      int licencaEmitida = 0;
      int arquivado = 0;
      int prazosProximos = 0;
      final porOrgao = <String, int>{};

      final hoje = DateTime.now();
      final limite30Dias = hoje.add(const Duration(days: 30));

      for (final raw in processosResp) {
        final p = raw as Map<String, dynamic>;
        final id = p['id'] as String? ?? '';
        if (id.isNotEmpty) processosIds.add(id);

        final status = p['status'] as String? ?? 'em_analise';
        switch (status) {
          case 'em_andamento':
            emAndamento++;
            break;
          case 'em_analise':
            emAnalise++;
            break;
          case 'com_pendencia':
            comPendencia++;
            break;
          case 'licenca_emitida':
            licencaEmitida++;
            break;
          case 'arquivado':
            arquivado++;
            break;
        }

        final orgaoMap = p['orgaos_ambientais'] as Map<String, dynamic>?;
        final sigla = (orgaoMap?['sigla'] as String?) ?? 'Outro';
        porOrgao[sigla] = (porOrgao[sigla] ?? 0) + 1;

        if (status != 'licenca_emitida' &&
            status != 'arquivado' &&
            p['data_vencimento'] != null) {
          final venc = DateTime.tryParse(p['data_vencimento'].toString());
          if (venc != null && !venc.isAfter(limite30Dias)) {
            prazosProximos++;
          }
        }
      }

      int pendAbertas = 0;
      int pendConferencia = 0;
      int pendResolvidas = 0;

      if (clienteId == null || clienteId.isEmpty || processosIds.isNotEmpty) {
        final pendenciasResp = await supabaseClient
            .from('pendencias')
            .select('id, processo_id, status, data_limite') as List;

        for (final raw in pendenciasResp) {
          final pend = raw as Map<String, dynamic>;
          final procId = pend['processo_id'] as String? ?? '';
          if (clienteId != null &&
              clienteId.isNotEmpty &&
              !processosIds.contains(procId)) {
            continue;
          }

          final statusPend = pend['status'] as String? ?? 'pendente';
          if (statusPend == 'pendente') {
            pendAbertas++;
            if (pend['data_limite'] != null) {
              final limite = DateTime.tryParse(pend['data_limite'].toString());
              if (limite != null && !limite.isAfter(limite30Dias)) {
                prazosProximos++;
              }
            }
          } else if (statusPend == 'em_analise_consultoria') {
            pendConferencia++;
          } else if (statusPend == 'resolvido') {
            pendResolvidas++;
          }
        }
      }

      final orgaosOrdenados = Map.fromEntries(
        porOrgao.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
      );

      return ConsultorBiResumo(
        totalProcessos: processosResp.length,
        emAndamento: emAndamento,
        emAnalise: emAnalise,
        comPendencia: comPendencia,
        licencaEmitida: licencaEmitida,
        arquivado: arquivado,
        pendenciasAbertas: pendAbertas,
        pendenciasAguardandoConferencia: pendConferencia,
        pendenciasResolvidas: pendResolvidas,
        prazosProximos30Dias: prazosProximos,
        processosPorOrgao: orgaosOrdenados,
      );
    } catch (_) {
      return const ConsultorBiResumo();
    }
  }

  Future<String> getNomeCliente(String userId) async {
    try {
      final resp = await supabaseClient
          .from('profiles')
          .select('nome_completo')
          .eq('id', userId)
          .maybeSingle();

      final nome = resp?['nome_completo'] as String?;
      if (nome != null && nome.trim().isNotEmpty) return nome;
    } catch (_) {}
    return 'Cliente';
  }

  Future<List<ClienteResumoModel>> listarClientes() async {
    try {
      final resp = await supabaseClient
          .from('profiles')
          .select('id, nome_completo, cpf_cnpj, telefone')
          .eq('role', 'cliente')
          .order('nome_completo');

      return (resp as List)
          .map((e) => ClienteResumoModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<CriarClienteResult> criarAcessoCliente({
    required String nomeCompleto,
    required String email,
    required String senha,
    String? cpfCnpj,
    String? telefone,
  }) async {
    final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
    final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception('Configuração do Supabase ausente no .env.');
    }

    final nomeLimpo = nomeCompleto.trim();
    final emailLimpo = email.trim();
    final cpfLimpo = cpfCnpj?.trim() ?? '';
    final telLimpo = telefone?.trim() ?? '';

    final response = await http.post(
      Uri.parse('$supabaseUrl/auth/v1/signup'),
      headers: {
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $supabaseAnonKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': emailLimpo,
        'password': senha,
        'data': {'nome_completo': nomeLimpo},
      }),
    );

    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 400) {
      final rawMsg =
          (body['msg'] ?? body['error_description'] ?? body['message'] ?? '')
              .toString();
      throw Exception(_traduzirErroCadastro(rawMsg));
    }

    final userObj = body['user'] as Map<String, dynamic>?;
    final userId = (userObj?['id'] ?? body['id'] ?? '') as String;

    if (userId.isEmpty) {
      throw Exception('Não foi possível obter o ID do usuário criado.');
    }

    await supabaseClient.from('profiles').upsert({
      'id': userId,
      'nome_completo': nomeLimpo,
      if (cpfLimpo.isNotEmpty) 'cpf_cnpj': cpfLimpo,
      if (telLimpo.isNotEmpty) 'telefone': telLimpo,
      'role': 'cliente',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });

    final temSessao = body['access_token'] != null ||
        (body['session'] is Map &&
            (body['session'] as Map)['access_token'] != null);

    return CriarClienteResult(
      userId: userId,
      email: emailLimpo,
      senha: senha,
      nomeCompleto: nomeLimpo,
      aguardandoConfirmacaoEmail: !temSessao,
    );
  }

  String _traduzirErroCadastro(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('already registered') ||
        lower.contains('user_already_exists')) {
      return 'Este e-mail já possui uma conta cadastrada.';
    }
    if (lower.contains('at least 6') || lower.contains('weak_password')) {
      return 'A senha deve ter pelo menos 6 caracteres.';
    }
    if (lower.contains('rate limit') || lower.contains('too many')) {
      return 'Muitas tentativas em sequência. Aguarde um instante.';
    }
    if (raw.isEmpty) return 'Não foi possível criar o acesso do cliente.';
    return raw;
  }

  Future<void> atualizarStatusProcesso({
    required ProcessoModel processo,
    required String novoStatus,
    String? observacao,
  }) async {
    final agoraIso = DateTime.now().toUtc().toIso8601String();
    final obs = observacao?.trim() ?? '';

    await supabaseClient.from('processos').update({
      'status': novoStatus,
      if (obs.isNotEmpty) 'observacoes': obs,
      'updated_at': agoraIso,
    }).eq('id', processo.id);

    final labelStatus = _labelStatus(novoStatus);
    await supabaseClient.from('historico_movimentacoes').insert({
      'processo_id': processo.id,
      'etapa': 'Status atualizado para $labelStatus',
      'descricao': obs.isNotEmpty
          ? obs
          : 'Atualização realizada pelo consultor ambiental.',
      'status_etapa': novoStatus == 'licenca_emitida'
          ? 'concluido'
          : 'em_andamento',
    });

    await NotificacoesRepository.registrarNotificacao(
      userId: processo.userId,
      processoId: processo.id,
      titulo: 'Atualização no processo ${processo.empreendimento}',
      mensagem:
          'O status do protocolo ${processo.numeroProtocolo} foi atualizado para $labelStatus.',
    );
  }

  Future<void> avaliarPendencia({
    required ProcessoModel processo,
    required String pendenciaId,
    required String tituloPendencia,
    required bool aprovar,
    String? motivoReprovacao,
  }) async {
    final agoraIso = DateTime.now().toUtc().toIso8601String();
    final novoStatusPendencia = aprovar ? 'resolvido' : 'pendente';

    await supabaseClient.from('pendencias').update({
      'status': novoStatusPendencia,
      'updated_at': agoraIso,
    }).eq('id', pendenciaId);

    final obs = motivoReprovacao?.trim() ?? '';
    await supabaseClient.from('historico_movimentacoes').insert({
      'processo_id': processo.id,
      'etapa': aprovar
          ? 'Pendência aprovada: $tituloPendencia'
          : 'Reenvio solicitado: $tituloPendencia',
      'descricao': aprovar
          ? 'Documento conferido e aprovado pelo engenheiro ambiental.'
          : (obs.isNotEmpty
              ? obs
              : 'Consultoria solicitou novo envio do documento.'),
      'status_etapa': aprovar ? 'concluido' : 'aguardando',
    });

    if (!aprovar) {
      await supabaseClient.from('processos').update({
        'status': 'com_pendencia',
        'updated_at': agoraIso,
      }).eq('id', processo.id);
    }

    await NotificacoesRepository.registrarNotificacao(
      userId: processo.userId,
      processoId: processo.id,
      titulo: aprovar ? 'Documento aprovado' : 'Novo envio solicitado',
      mensagem: aprovar
          ? 'O documento "$tituloPendencia" do processo ${processo.empreendimento} foi aprovado.'
          : 'É necessário reenviar "$tituloPendencia" no processo ${processo.empreendimento}.${obs.isNotEmpty ? ' Motivo: $obs' : ''}',
    );
  }

  Future<void> adicionarPendencia({
    required ProcessoModel processo,
    required String titulo,
    required String descricao,
    DateTime? dataLimite,
  }) async {
    final agoraIso = DateTime.now().toUtc().toIso8601String();

    await supabaseClient.from('pendencias').insert({
      'processo_id': processo.id,
      'titulo': titulo.trim(),
      'descricao': descricao.trim(),
      'status': 'pendente',
      if (dataLimite != null)
        'data_limite': dataLimite.toIso8601String().split('T').first,
    });

    await supabaseClient.from('processos').update({
      'status': 'com_pendencia',
      'updated_at': agoraIso,
    }).eq('id', processo.id);

    await supabaseClient.from('historico_movimentacoes').insert({
      'processo_id': processo.id,
      'etapa': 'Nova pendência registrada: ${titulo.trim()}',
      'descricao': descricao.trim().isNotEmpty
          ? descricao.trim()
          : 'Documento solicitado pelo engenheiro ambiental.',
      'status_etapa': 'aguardando',
    });

    await NotificacoesRepository.registrarNotificacao(
      userId: processo.userId,
      processoId: processo.id,
      titulo: 'Nova pendência no processo ${processo.empreendimento}',
      mensagem:
          'A consultoria solicitou: ${titulo.trim()} (Protocolo ${processo.numeroProtocolo}).',
    );
  }

  String _labelStatus(String status) {
    switch (status) {
      case 'em_andamento':
        return 'Em andamento';
      case 'em_analise':
        return 'Em análise';
      case 'com_pendencia':
        return 'Com pendência';
      case 'licenca_emitida':
        return 'Licença emitida';
      case 'arquivado':
        return 'Arquivado';
      default:
        return status;
    }
  }
}
