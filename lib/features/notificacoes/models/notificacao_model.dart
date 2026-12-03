class NotificacaoModel {
  final String id;
  final String userId;
  final String? processoId;
  final String titulo;
  final String mensagem;
  final bool lida;
  final DateTime createdAt;

  const NotificacaoModel({
    required this.id,
    required this.userId,
    this.processoId,
    required this.titulo,
    required this.mensagem,
    this.lida = false,
    required this.createdAt,
  });

  factory NotificacaoModel.fromJson(Map<String, dynamic> json) {
    return NotificacaoModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      processoId: json['processo_id'] as String?,
      titulo: json['titulo'] as String? ?? '',
      mensagem: json['mensagem'] as String? ?? '',
      lida: json['lida'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  NotificacaoModel copyWith({bool? lida}) {
    return NotificacaoModel(
      id: id,
      userId: userId,
      processoId: processoId,
      titulo: titulo,
      mensagem: mensagem,
      lida: lida ?? this.lida,
      createdAt: createdAt,
    );
  }
}
