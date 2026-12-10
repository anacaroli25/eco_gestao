import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../../../core/network/supabase_client.dart';
import '../../consultor/data/consultor_repository.dart';

class UsuarioSistemaModel {
  final String id;
  final String nomeCompleto;
  final String? cpfCnpj;
  final String? telefone;
  final String role;
  final bool ativo;
  final Map<String, bool> permissoes;
  final DateTime? createdAt;

  const UsuarioSistemaModel({
    required this.id,
    required this.nomeCompleto,
    this.cpfCnpj,
    this.telefone,
    this.role = 'cliente',
    this.ativo = true,
    this.permissoes = defaultPermissoes,
    this.createdAt,
  });

  static const Map<String, bool> defaultPermissoes = {
    'pode_criar_clientes': true,
    'pode_cadastrar_processos': true,
    'pode_aprovar_pendencias': true,
    'pode_alterar_status': true,
    'pode_cadastrar_orgaos': true,
  };

  static const Map<String, String> labelsPermissoes = {
    'pode_criar_clientes': 'Criar acessos de clientes',
    'pode_cadastrar_processos': 'Cadastrar processos / OCR',
    'pode_aprovar_pendencias': 'Aprovar ou pedir reenvio de documentos',
    'pode_alterar_status': 'Alterar status e emitir licenças',
    'pode_cadastrar_orgaos': 'Cadastrar novos órgãos ambientais',
  };

  factory UsuarioSistemaModel.fromJson(Map<String, dynamic> json) {
    final rawPerm = json['permissoes'];
    final parsedPerm = Map<String, bool>.from(defaultPermissoes);
    if (rawPerm is Map) {
      for (final key in defaultPermissoes.keys) {
        if (rawPerm[key] is bool) {
          parsedPerm[key] = rawPerm[key] as bool;
        }
      }
    }

    return UsuarioSistemaModel(
      id: json['id'] as String? ?? '',
      nomeCompleto: json['nome_completo'] as String? ?? 'Usuário',
      cpfCnpj: json['cpf_cnpj'] as String?,
      telefone: json['telefone'] as String?,
      role: json['role'] as String? ?? 'cliente',
      ativo: json['ativo'] as bool? ?? true,
      permissoes: parsedPerm,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  String get roleLabel {
    switch (role) {
      case 'admin':
        return 'SuperAdmin';
      case 'consultor':
        return 'Consultor';
      default:
        return 'Cliente';
    }
  }
}

class AdminResumoSistema {
  final int totalUsuarios;
  final int totalAdmins;
  final int totalConsultores;
  final int totalClientes;
  final int totalProcessos;

  const AdminResumoSistema({
    this.totalUsuarios = 0,
    this.totalAdmins = 0,
    this.totalConsultores = 0,
    this.totalClientes = 0,
    this.totalProcessos = 0,
  });
}

class AdminRepository {
  const AdminRepository();

  Future<AdminResumoSistema> getResumoSistema() async {
    try {
      final profilesResp =
          await supabaseClient.from('profiles').select('id, role') as List;
      final processosResp =
          await supabaseClient.from('processos').select('id') as List;

      int admins = 0;
      int consultores = 0;
      int clientes = 0;

      for (final raw in profilesResp) {
        final role = (raw as Map<String, dynamic>)['role'] as String? ?? '';
        if (role == 'admin') {
          admins++;
        } else if (role == 'consultor') {
          consultores++;
        } else {
          clientes++;
        }
      }

      return AdminResumoSistema(
        totalUsuarios: profilesResp.length,
        totalAdmins: admins,
        totalConsultores: consultores,
        totalClientes: clientes,
        totalProcessos: processosResp.length,
      );
    } catch (_) {
      return const AdminResumoSistema();
    }
  }

  Future<List<UsuarioSistemaModel>> listarUsuarios({
    String? search,
    String? roleFilter,
  }) async {
    try {
      var query = supabaseClient.from('profiles').select();
      if (roleFilter != null &&
          roleFilter.isNotEmpty &&
          roleFilter != 'todos') {
        query = query.eq('role', roleFilter);
      }

      final resp = await query.order('created_at', ascending: false);
      var list = (resp as List)
          .map((e) => UsuarioSistemaModel.fromJson(e as Map<String, dynamic>))
          .toList();

      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim().toLowerCase();
        list = list.where((u) {
          return u.nomeCompleto.toLowerCase().contains(q) ||
              (u.cpfCnpj ?? '').toLowerCase().contains(q) ||
              u.roleLabel.toLowerCase().contains(q);
        }).toList();
      }

      return list;
    } catch (_) {
      return const [];
    }
  }

  Future<CriarClienteResult> criarUsuario({
    required String nomeCompleto,
    required String email,
    required String senha,
    required String role,
    String? cpfCnpj,
    String? telefone,
    Map<String, bool>? permissoes,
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
      throw Exception(_traduzirErro(rawMsg));
    }

    final userObj = body['user'] as Map<String, dynamic>?;
    final userId = (userObj?['id'] ?? body['id'] ?? '') as String;
    if (userId.isEmpty) {
      throw Exception('Não foi possível obter o ID do usuário criado.');
    }

    final payload = <String, dynamic>{
      'id': userId,
      'nome_completo': nomeLimpo,
      if (cpfLimpo.isNotEmpty) 'cpf_cnpj': cpfLimpo,
      if (telLimpo.isNotEmpty) 'telefone': telLimpo,
      'role': role,
      'ativo': true,
      'permissoes': permissoes ?? UsuarioSistemaModel.defaultPermissoes,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      await supabaseClient.from('profiles').upsert(payload);
    } catch (_) {
      // Caso as colunas novas ainda não tenham sido criadas no banco
      await supabaseClient.from('profiles').upsert({
        'id': userId,
        'nome_completo': nomeLimpo,
        if (cpfLimpo.isNotEmpty) 'cpf_cnpj': cpfLimpo,
        if (telLimpo.isNotEmpty) 'telefone': telLimpo,
        'role': role,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    }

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

  Future<void> atualizarUsuario({
    required String id,
    String? nomeCompleto,
    String? cpfCnpj,
    String? telefone,
    required String role,
    required bool ativo,
    required Map<String, bool> permissoes,
  }) async {
    final meuId = supabaseClient.auth.currentUser?.id;
    if (meuId != null && id == meuId && (role != 'admin' || !ativo)) {
      throw Exception(
        'Por segurança, você não pode rebaixar ou desativar sua própria conta de SuperAdmin.',
      );
    }

    final agoraIso = DateTime.now().toUtc().toIso8601String();
    final payload = <String, dynamic>{
      'role': role,
      'ativo': ativo,
      'permissoes': permissoes,
      'updated_at': agoraIso,
    };

    if (nomeCompleto != null && nomeCompleto.trim().isNotEmpty) {
      payload['nome_completo'] = nomeCompleto.trim();
    }
    if (cpfCnpj != null) {
      final cpfLimpo = cpfCnpj.trim();
      payload['cpf_cnpj'] = cpfLimpo.isEmpty ? null : cpfLimpo;
    }
    if (telefone != null) {
      final telLimpo = telefone.trim();
      payload['telefone'] = telLimpo.isEmpty ? null : telLimpo;
    }

    await supabaseClient
        .from('profiles')
        .update(payload)
        .eq('id', id)
        .select('id')
        .single();
  }

  Future<void> excluirUsuario(String id) async {
    final meuId = supabaseClient.auth.currentUser?.id;
    if (meuId != null && id == meuId) {
      throw Exception(
        'Por segurança, você não pode excluir sua própria conta de SuperAdmin.',
      );
    }

    await supabaseClient
        .from('profiles')
        .delete()
        .eq('id', id)
        .select('id')
        .single();
  }

  Future<void> enviarRedefinicaoSenha(String email) async {
    final emailLimpo = email.trim();
    if (emailLimpo.isEmpty || !emailLimpo.contains('@')) {
      throw Exception('Informe um e-mail válido para redefinir a senha.');
    }
    await supabaseClient.auth.resetPasswordForEmail(emailLimpo);
  }

  String _traduzirErro(String raw) {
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
    return raw.isEmpty ? 'Não foi possível criar o usuário.' : raw;
  }
}
