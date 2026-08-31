import 'package:apostas/core/services/banca_service.dart';
import 'package:apostas/features/apostas/data/repositories/apostas_repository.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/configuracoes/data/repositories/configuracoes_repository.dart';
import 'package:apostas/features/estrategias/data/repositories/estrategias_repository.dart';
import 'package:apostas/features/estrategias/domain/models/estrategia.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ApostasPage extends StatefulWidget {
  const ApostasPage({this.onDataChanged, super.key});
  final VoidCallback? onDataChanged;

  @override
  State<ApostasPage> createState() => _ApostasPageState();
}

class _ApostasPageState extends State<ApostasPage> {
  late final ApostasRepository _repository;
  late final BancaService _bancaService;
  final _busca = TextEditingController();
  List<Aposta> _apostas = [];
  List<Estrategia> _estrategias = [];
  bool _carregando = true;
  int? _mes;
  int? _ano;
  String? _estrategia;
  String? _competicao;
  ResultadoAposta? _resultado;

  @override
  void initState() {
    super.initState();
    _repository = SupabaseApostasRepository();
    _bancaService = BancaService(
      _repository,
      SupabaseConfiguracoesRepository(),
    );
    _carregar();
  }

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  List<Aposta> get _filtradas {
    final texto = _busca.text.trim().toLowerCase();
    return _apostas.where((a) {
      return (_mes == null || a.data.month == _mes) &&
          (_ano == null || a.data.year == _ano) &&
          (_estrategia == null || a.estrategia == _estrategia) &&
          (_competicao == null || a.competicao == _competicao) &&
          (_resultado == null || a.resultado == _resultado) &&
          (texto.isEmpty ||
              a.mandante.toLowerCase().contains(texto) ||
              a.visitante.toLowerCase().contains(texto));
    }).toList()..sort((a, b) => b.data.compareTo(a.data));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Apostas',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _formulario(),
                  icon: const Icon(Icons.add),
                  label: const Text('Nova aposta'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _filtros(),
            const SizedBox(height: 16),
            Expanded(child: _lista()),
          ],
        ),
      ),
    );
  }

  Widget _filtros() {
    final anos = _apostas.map((a) => a.data.year).toSet().toList()..sort();
    final competicoes = _apostas.map((a) => a.competicao).toSet().toList()
      ..sort();
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        SizedBox(
          width: 250,
          child: TextField(
            controller: _busca,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Pesquisar time',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        _dropdown<int>(
          'Mês',
          _mes,
          List.generate(12, (i) => MapEntry(i + 1, '${i + 1}')),
          (v) {
            setState(() => _mes = v);
          },
        ),
        _dropdown<int>(
          'Ano',
          _ano,
          anos.map((v) => MapEntry(v, '$v')).toList(),
          (v) {
            setState(() => _ano = v);
          },
        ),
        _dropdown<String>(
          'Estratégia',
          _estrategia,
          _estrategias.map((v) => MapEntry(v.codigo, v.nome)).toList(),
          (v) {
            setState(() => _estrategia = v);
          },
        ),
        _dropdown<String>(
          'Competição',
          _competicao,
          competicoes.map((v) => MapEntry(v, v)).toList(),
          (v) {
            setState(() => _competicao = v);
          },
        ),
        _dropdown<ResultadoAposta>(
          'Resultado',
          _resultado,
          ResultadoAposta.values
              .map((v) => MapEntry(v, v.valorPersistido))
              .toList(),
          (v) {
            setState(() => _resultado = v);
          },
        ),
        TextButton(
          onPressed: () => setState(() {
            _mes = _ano = null;
            _estrategia = _competicao = null;
            _resultado = null;
            _busca.clear();
          }),
          child: const Text('Limpar'),
        ),
      ],
    );
  }

  Widget _dropdown<T>(
    String label,
    T? value,
    List<MapEntry<T, String>> values,
    ValueChanged<T?> onChanged,
  ) {
    return SizedBox(
      width: 155,
      child: DropdownButtonFormField<T?>(
        isExpanded: true,
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: [
          DropdownMenuItem<T?>(value: null, child: const Text('Todos')),
          ...values.map(
            (e) => DropdownMenuItem(
              value: e.key,
              child: Text(e.value, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _lista() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_filtradas.isEmpty) {
      return const Center(child: Text('Nenhuma aposta encontrada.'));
    }
    return ListView.separated(
      itemCount: _filtradas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final a = _filtradas[i];
        final cor = a.resultado == ResultadoAposta.green
            ? Colors.green
            : a.resultado == ResultadoAposta.red
            ? Colors.red
            : Colors.grey;
        final placar = a.golsMandante == null || a.golsVisitante == null
            ? ''
            : ' ${a.golsMandante} x ${a.golsVisitante}';
        return Card(
          child: ListTile(
            leading: Container(width: 5, height: 55, color: cor),
            title: Text('${a.mandante}$placar ${a.visitante}'),
            subtitle: Text(
              '${_data(a.data)} • ${_nomeEstrategia(a.estrategia)} • ${a.competicao}\n'
              'Odd ${a.odd.toStringAsFixed(2)} • Stake ${_dinheiro(a.stake)} • '
              '${a.resultado.valorPersistido} • Líquido ${_dinheiro(a.resultadoLiquido)} • '
              'Banca ${_dinheiro(a.bancaPosterior ?? a.bancaAnterior)}',
            ),
            isThreeLine: true,
            onTap: () => _detalhes(a),
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'editar') _formulario(a);
                if (v == 'resultado') _alterarResultado(a);
                if (v == 'excluir') _excluir(a);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(
                  value: 'resultado',
                  child: Text('Alterar resultado'),
                ),
                PopupMenuItem(value: 'excluir', child: Text('Excluir')),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _carregar() async {
    try {
      final results = await Future.wait([
        _repository.listar(),
        EstrategiasRepository().listarAtivas(),
      ]);
      final apostas = results[0] as List<Aposta>;
      final estrategias = results[1] as List<Estrategia>;
      if (!mounted) return;
      setState(() {
        _apostas = apostas;
        _estrategias = estrategias;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível carregar suas apostas.'),
        ),
      );
    }
  }

  Future<void> _formulario([Aposta? aposta]) async {
    final valor = await showDialog<Aposta>(
      context: context,
      builder: (_) => _ApostaDialog(aposta: aposta, estrategias: _estrategias),
    );
    if (valor == null) return;
    if (aposta == null) {
      await _repository.criar(valor);
    } else {
      await _repository.atualizar(valor);
    }
    await _bancaService.recalcular();
    await _carregar();
    widget.onDataChanged?.call();
  }

  Future<void> _alterarResultado(Aposta aposta) async => _formulario(aposta);

  Future<void> _excluir(Aposta aposta) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir aposta?'),
        content: Text(
          '${aposta.mandante} x ${aposta.visitante} será removida.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _repository.excluir(aposta.id);
    await _bancaService.recalcular();
    await _carregar();
    widget.onDataChanged?.call();
  }

  void _detalhes(Aposta a) => showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('${a.mandante} x ${a.visitante}'),
      content: SelectableText(
        'Data: ${_data(a.data)}\nEstratégia: ${_nomeEstrategia(a.estrategia)}\nCompetição: ${a.competicao}\nResultado: ${a.resultado.valorPersistido}\nValor: ${_dinheiro(a.valorResultado ?? 0)}\nTaxa: ${_dinheiro(a.taxa)}\nLíquido: ${_dinheiro(a.resultadoLiquido)}\nBanca anterior: ${_dinheiro(a.bancaAnterior)}\nBanca posterior: ${_dinheiro(a.bancaPosterior ?? a.bancaAnterior)}\nObservação: ${a.observacao}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );

  String _nomeEstrategia(String codigo) =>
      _estrategias
          .where((e) => e.codigo == codigo)
          .map((e) => e.nome)
          .firstOrNull ??
      codigo.replaceAll('_', ' ');
}

String _data(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
String _dinheiro(double v) =>
    'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

class _ApostaDialog extends StatefulWidget {
  const _ApostaDialog({this.aposta, required this.estrategias});
  final Aposta? aposta;
  final List<Estrategia> estrategias;
  @override
  State<_ApostaDialog> createState() => _ApostaDialogState();
}

class _ApostaDialogState extends State<_ApostaDialog> {
  final _key = GlobalKey<FormState>();
  late DateTime _data;
  late ResultadoAposta _resultado;
  String? _estrategiaCodigo;
  late final Map<String, TextEditingController> c;
  @override
  void initState() {
    super.initState();
    final a = widget.aposta;
    _data = a?.data ?? DateTime.now();
    _resultado = a?.resultado ?? ResultadoAposta.pendente;
    _estrategiaCodigo = a?.estrategia;
    c = {
      'odd': TextEditingController(text: a?.odd.toString()),
      'stake': TextEditingController(text: a?.stake.toString()),
      'mandante': TextEditingController(text: a?.mandante),
      'visitante': TextEditingController(text: a?.visitante),
      'gm': TextEditingController(text: a?.golsMandante?.toString()),
      'gv': TextEditingController(text: a?.golsVisitante?.toString()),
      'competicao': TextEditingController(text: a?.competicao),
      'valor': TextEditingController(text: a?.valorResultado?.toString()),
      'taxa': TextEditingController(text: a?.taxa.toString() ?? '0'),
      'observacao': TextEditingController(text: a?.observacao),
    };
  }

  @override
  void dispose() {
    for (final x in c.values) {
      x.dispose();
    }
    super.dispose();
  }

  double _n(String k) => double.tryParse(c[k]!.text.replaceAll(',', '.')) ?? 0;
  Widget _f(
    String k,
    String label, {
    bool numero = false,
    bool optional = false,
  }) => TextFormField(
    controller: c[k],
    keyboardType: numero
        ? const TextInputType.numberWithOptions(decimal: true, signed: true)
        : null,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: (v) => optional || v!.trim().isNotEmpty ? null : 'Obrigatório',
  );
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.aposta == null ? 'Nova aposta' : 'Editar aposta'),
    content: SizedBox(
      width: 700,
      child: Form(
        key: _key,
        child: SingleChildScrollView(
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDate: _data,
                  );
                  if (d != null) setState(() => _data = d);
                },
                icon: const Icon(Icons.calendar_today),
                label: Text(DateFormat('dd/MM/yyyy', 'pt_BR').format(_data)),
              ),
              SizedBox(
                width: 215,
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _estrategiaCodigo,
                  decoration: const InputDecoration(
                    labelText: 'Estratégia',
                    border: OutlineInputBorder(),
                  ),
                  items: widget.estrategias
                      .map(
                        (estrategia) => DropdownMenuItem(
                          value: estrategia.codigo,
                          child: Text(estrategia.nome),
                        ),
                      )
                      .toList(),
                  validator: (value) => value == null ? 'Obrigatório' : null,
                  onChanged: (value) =>
                      setState(() => _estrategiaCodigo = value),
                ),
              ),
              SizedBox(width: 140, child: _f('odd', 'Odd', numero: true)),
              SizedBox(width: 140, child: _f('stake', 'Stake', numero: true)),
              SizedBox(width: 215, child: _f('mandante', 'Mandante')),
              SizedBox(width: 215, child: _f('visitante', 'Visitante')),
              SizedBox(
                width: 110,
                child: _f('gm', 'Gols mandante', numero: true, optional: true),
              ),
              SizedBox(
                width: 110,
                child: _f('gv', 'Gols visitante', numero: true, optional: true),
              ),
              SizedBox(width: 215, child: _f('competicao', 'Competição')),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField(
                  initialValue: _resultado,
                  decoration: const InputDecoration(
                    labelText: 'Resultado',
                    border: OutlineInputBorder(),
                  ),
                  items: ResultadoAposta.values
                      .map(
                        (r) => DropdownMenuItem(
                          value: r,
                          child: Text(r.valorPersistido),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _resultado = v!),
                ),
              ),
              SizedBox(
                width: 160,
                child: _f(
                  'valor',
                  'Valor resultado',
                  numero: true,
                  optional: _resultado == ResultadoAposta.pendente,
                ),
              ),
              SizedBox(width: 120, child: _f('taxa', 'Taxa', numero: true)),
              SizedBox(
                width: 680,
                child: _f('observacao', 'Observação', optional: true),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _salvar, child: const Text('Salvar')),
    ],
  );
  void _salvar() {
    if (!_key.currentState!.validate()) return;
    final a = widget.aposta;
    final now = DateTime.now();
    Navigator.pop(
      context,
      Aposta(
        id: a?.id ?? now.microsecondsSinceEpoch.toString(),
        data: _data,
        estrategia: _estrategiaCodigo!,
        odd: _n('odd'),
        stake: _n('stake'),
        percentualStake: a?.percentualStake ?? 0,
        mandante: c['mandante']!.text.trim(),
        visitante: c['visitante']!.text.trim(),
        golsMandante: int.tryParse(c['gm']!.text),
        golsVisitante: int.tryParse(c['gv']!.text),
        competicao: c['competicao']!.text.trim(),
        resultado: _resultado,
        valorResultado: _resultado == ResultadoAposta.pendente
            ? null
            : _n('valor'),
        taxa: _n('taxa'),
        bancaAnterior: a?.bancaAnterior ?? 0,
        bancaPosterior: a?.bancaPosterior,
        percentualResultado: a?.percentualResultado,
        observacao: c['observacao']!.text.trim(),
        criadoEm: a?.criadoEm ?? now,
        atualizadoEm: now,
      ),
    );
  }
}
