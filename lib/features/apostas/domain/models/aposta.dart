enum ResultadoAposta {
  pendente('PENDENTE'),
  green('GREEN'),
  red('RED'),
  anulada('ANULADA');

  const ResultadoAposta(this.valorPersistido);
  final String valorPersistido;

  static ResultadoAposta fromString(String value) => values.firstWhere(
    (resultado) => resultado.valorPersistido == value,
    orElse: () => throw FormatException('Resultado inválido: $value'),
  );
}

class Aposta {
  const Aposta({
    required this.id,
    required this.data,
    required this.estrategia,
    required this.odd,
    required this.stake,
    required this.percentualStake,
    required this.mandante,
    required this.visitante,
    required this.golsMandante,
    required this.golsVisitante,
    required this.competicao,
    required this.resultado,
    required this.valorResultado,
    required this.taxa,
    required this.bancaAnterior,
    required this.bancaPosterior,
    required this.percentualResultado,
    required this.observacao,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  final String id;
  final DateTime data;
  final String estrategia;
  final double odd;
  final double stake;
  final double percentualStake;
  final String mandante;
  final String visitante;
  final int? golsMandante;
  final int? golsVisitante;
  final String competicao;
  final ResultadoAposta resultado;
  final double? valorResultado;
  final double taxa;
  final double bancaAnterior;
  final double? bancaPosterior;
  final double? percentualResultado;
  final String observacao;
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  double get resultadoLiquido =>
      resultado == ResultadoAposta.pendente ? 0 : (valorResultado ?? 0) - taxa;

  bool get finalizada => resultado != ResultadoAposta.pendente;

  Aposta copyWith({
    String? estrategia,
    double? percentualStake,
    double? bancaAnterior,
    double? bancaPosterior,
    double? percentualResultado,
    DateTime? atualizadoEm,
  }) => Aposta(
    id: id,
    data: data,
    estrategia: estrategia ?? this.estrategia,
    odd: odd,
    stake: stake,
    percentualStake: percentualStake ?? this.percentualStake,
    mandante: mandante,
    visitante: visitante,
    golsMandante: golsMandante,
    golsVisitante: golsVisitante,
    competicao: competicao,
    resultado: resultado,
    valorResultado: valorResultado,
    taxa: taxa,
    bancaAnterior: bancaAnterior ?? this.bancaAnterior,
    bancaPosterior: bancaPosterior ?? this.bancaPosterior,
    percentualResultado: percentualResultado ?? this.percentualResultado,
    observacao: observacao,
    criadoEm: criadoEm,
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'data': data.toIso8601String(),
    'estrategia': estrategia,
    'odd': odd,
    'stake': stake,
    'percentualStake': percentualStake,
    'mandante': mandante,
    'visitante': visitante,
    'golsMandante': golsMandante,
    'golsVisitante': golsVisitante,
    'competicao': competicao,
    'resultado': resultado.valorPersistido,
    'valorResultado': valorResultado,
    'taxa': taxa,
    'bancaAnterior': bancaAnterior,
    'bancaPosterior': bancaPosterior,
    'percentualResultado': percentualResultado,
    'observacao': observacao,
    'criadoEm': criadoEm.toIso8601String(),
    'atualizadoEm': atualizadoEm.toIso8601String(),
  };

  Map<String, Object?> toJsonForInsert({required String userId}) => {
    'user_id': userId,
    ..._mutableJson,
  };

  Map<String, Object?> toJsonForUpdate() => _mutableJson;

  Map<String, Object?> get _mutableJson => {
    'data': DateTime(
      data.year,
      data.month,
      data.day,
      12,
    ).toUtc().toIso8601String(),
    'estrategia': estrategia,
    'odd': odd,
    'stake': stake,
    'percentual_stake': percentualStake,
    'mandante': mandante,
    'visitante': visitante,
    'gols_mandante': golsMandante,
    'gols_visitante': golsVisitante,
    'competicao': competicao,
    'resultado': resultado.valorPersistido,
    'valor_resultado': valorResultado,
    'taxa': taxa,
    'resultado_liquido': resultadoLiquido,
    'banca_anterior': bancaAnterior,
    'banca_posterior': bancaPosterior,
    'percentual_resultado': percentualResultado,
    'observacao': observacao,
    'atualizado_em': atualizadoEm.toUtc().toIso8601String(),
  };

  factory Aposta.fromJson(Map<String, dynamic> json) => Aposta(
    id: json['id'] as String,
    data: DateTime.parse(json['data'] as String).toLocal(),
    estrategia: json['estrategia'] as String,
    odd: (json['odd'] as num).toDouble(),
    stake: (json['stake'] as num).toDouble(),
    percentualStake: (json['percentual_stake'] as num?)?.toDouble() ?? 0,
    mandante: json['mandante'] as String,
    visitante: json['visitante'] as String,
    golsMandante: (json['gols_mandante'] as num?)?.toInt(),
    golsVisitante: (json['gols_visitante'] as num?)?.toInt(),
    competicao: json['competicao'] as String,
    resultado: ResultadoAposta.fromString(json['resultado'] as String),
    valorResultado: (json['valor_resultado'] as num?)?.toDouble(),
    taxa: (json['taxa'] as num?)?.toDouble() ?? 0,
    bancaAnterior: (json['banca_anterior'] as num?)?.toDouble() ?? 0,
    bancaPosterior: (json['banca_posterior'] as num?)?.toDouble(),
    percentualResultado: (json['percentual_resultado'] as num?)?.toDouble(),
    observacao: json['observacao'] as String? ?? '',
    criadoEm: DateTime.parse(json['criado_em'] as String).toLocal(),
    atualizadoEm: DateTime.parse(json['atualizado_em'] as String).toLocal(),
  );

  factory Aposta.fromMap(Map<String, Object?> map) => Aposta(
    id: map['id']! as String,
    data: DateTime.parse(map['data']! as String),
    estrategia: map['estrategia']! as String,
    odd: (map['odd']! as num).toDouble(),
    stake: (map['stake']! as num).toDouble(),
    percentualStake: (map['percentualStake']! as num).toDouble(),
    mandante: map['mandante']! as String,
    visitante: map['visitante']! as String,
    golsMandante: map['golsMandante'] as int?,
    golsVisitante: map['golsVisitante'] as int?,
    competicao: map['competicao']! as String,
    resultado: ResultadoAposta.fromString(map['resultado']! as String),
    valorResultado: (map['valorResultado'] as num?)?.toDouble(),
    taxa: (map['taxa']! as num).toDouble(),
    bancaAnterior: (map['bancaAnterior']! as num).toDouble(),
    bancaPosterior: (map['bancaPosterior'] as num?)?.toDouble(),
    percentualResultado: (map['percentualResultado'] as num?)?.toDouble(),
    observacao: map['observacao']! as String,
    criadoEm: DateTime.parse(map['criadoEm']! as String),
    atualizadoEm: DateTime.parse(map['atualizadoEm']! as String),
  );
}
