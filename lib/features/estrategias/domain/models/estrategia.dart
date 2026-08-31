class Estrategia {
  const Estrategia({required this.codigo, required this.nome});
  final String codigo;
  final String nome;
  factory Estrategia.fromJson(Map<String, dynamic> json) => Estrategia(
    codigo: json['codigo'] as String,
    nome: json['nome'] as String,
  );
}
