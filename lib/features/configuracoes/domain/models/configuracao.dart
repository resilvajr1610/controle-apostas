class Configuracao {
  const Configuracao({required this.bancaInicial, required this.moeda});

  final double bancaInicial;
  final String moeda;

  Map<String, Object?> toMap() => {
    'bancaInicial': bancaInicial,
    'moeda': moeda,
  };

  factory Configuracao.fromMap(Map<String, Object?> map) => Configuracao(
    bancaInicial: (map['bancaInicial']! as num).toDouble(),
    moeda: map['moeda']! as String,
  );
}
