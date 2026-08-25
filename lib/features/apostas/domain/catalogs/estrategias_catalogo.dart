class EstrategiaAposta {
  const EstrategiaAposta({required this.codigo, required this.nome});

  final String codigo;
  final String nome;
}

abstract final class EstrategiasCatalogo {
  static const todas = <EstrategiaAposta>[
    EstrategiaAposta(codigo: 'LAY_0X0', nome: 'LAY 0X0'),
    EstrategiaAposta(codigo: 'LAY_0X1', nome: 'LAY 0X1'),
    EstrategiaAposta(codigo: 'LAY_0X2', nome: 'LAY 0X2'),
    EstrategiaAposta(codigo: 'LAY_1X0', nome: 'LAY 1X0'),
    EstrategiaAposta(codigo: 'LAY_1X1', nome: 'LAY 1X1'),
    EstrategiaAposta(codigo: 'LAY_1X2', nome: 'LAY 1X2'),
    EstrategiaAposta(codigo: 'LAY_2X3', nome: 'LAY 2X3'),
    EstrategiaAposta(codigo: 'LAY_2X1', nome: 'LAY 2X1'),
    EstrategiaAposta(codigo: 'LAY_2X0', nome: 'LAY 2X0'),
    EstrategiaAposta(codigo: 'LAY_2X2', nome: 'LAY 2X2'),
    EstrategiaAposta(codigo: 'LAY_3X0', nome: 'LAY 3X0'),
    EstrategiaAposta(codigo: 'LAY_3X2', nome: 'LAY 3X2'),
    EstrategiaAposta(codigo: 'LAY_3X3', nome: 'LAY 3X3'),
  ];

  static EstrategiaAposta? buscar(String codigoOuNome) {
    final valor = _normalizar(codigoOuNome);
    for (final estrategia in todas) {
      if (_normalizar(estrategia.codigo) == valor ||
          _normalizar(estrategia.nome) == valor) {
        return estrategia;
      }
    }
    return null;
  }

  static String? codigoDe(String codigoOuNome) => buscar(codigoOuNome)?.codigo;

  static String codigoOuLegado(String codigoOuNome) =>
      codigoDe(codigoOuNome) ?? codigoOuNome.trim();

  static String nomeDe(String codigoOuNome) =>
      buscar(codigoOuNome)?.nome ?? codigoOuNome.trim();

  static String _normalizar(String value) =>
      value.trim().toUpperCase().replaceAll(RegExp(r'[\s_]+'), '_');
}
