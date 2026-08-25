class Anotacao {
  const Anotacao({
    required this.id,
    required this.categoria,
    required this.time,
    required this.observacao,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  final String id;
  final String categoria;
  final String time;
  final String observacao;
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  Map<String, Object?> toMap() => {
    'id': id,
    'categoria': categoria,
    'time': time,
    'observacao': observacao,
    'criadoEm': criadoEm.toIso8601String(),
    'atualizadoEm': atualizadoEm.toIso8601String(),
  };

  factory Anotacao.fromMap(Map<String, Object?> map) => Anotacao(
    id: map['id']! as String,
    categoria: map['categoria']! as String,
    time: map['time']! as String,
    observacao: map['observacao']! as String,
    criadoEm: DateTime.parse(map['criadoEm']! as String),
    atualizadoEm: DateTime.parse(map['atualizadoEm']! as String),
  );
}
