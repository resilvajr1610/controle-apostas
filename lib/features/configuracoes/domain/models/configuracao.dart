class Configuracao {
  const Configuracao({required this.bancaInicial, required this.moeda});

  final double bancaInicial;
  final String moeda;

  Map<String, Object?> toMap() => {
    'bancaInicial': bancaInicial,
    'moeda': moeda,
  };

  Map<String, Object?> toJson({required String userId}) => {
    'user_id': userId,
    'banca_inicial': bancaInicial,
    'moeda': moeda,
    'atualizado_em': DateTime.now().toUtc().toIso8601String(),
  };

  factory Configuracao.fromJson(Map<String, dynamic> json) => Configuracao(
    bancaInicial: (json['banca_inicial'] as num?)?.toDouble() ?? 0,
    moeda: json['moeda'] as String? ?? 'BRL',
  );

  factory Configuracao.fromMap(Map<String, Object?> map) => Configuracao(
    bancaInicial: (map['bancaInicial']! as num).toDouble(),
    moeda: map['moeda']! as String,
  );
}
