class Regra {
  const Regra({
    required this.id,
    required this.texto,
    required this.ativo,
    required this.ordem,
    required this.createdAt,
  });

  final String id;
  final String texto;
  final bool ativo;
  final int ordem;
  final DateTime createdAt;

  Map<String, Object?> toJsonForInsert({required String criadoPor}) => {
    'texto': texto,
    'criado_por': criadoPor,
    'ordem': ordem,
  };

  Map<String, Object?> toJsonForUpdate() => {
    'texto': texto,
    'updated_at': DateTime.now().toUtc().toIso8601String(),
  };

  factory Regra.fromJson(Map<String, dynamic> json) => Regra(
    id: json['id'] as String,
    texto: json['texto'] as String,
    ativo: json['ativo'] as bool,
    ordem: json['ordem'] as int,
    createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
  );
}
