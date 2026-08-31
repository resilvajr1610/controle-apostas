import 'dart:math' as math;
import 'package:apostas/features/apostas/data/repositories/apostas_repository.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/configuracoes/data/repositories/configuracoes_repository.dart';
import 'package:apostas/features/dashboard/domain/services/dashboard_calculator.dart';
import 'package:flutter/material.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final calc = const DashboardCalculator();
  List<Aposta> apostas = [];
  double inicial = 0;
  bool loading = true;
  bool error = false;
  DateTime mes = DateTime(DateTime.now().year, DateTime.now().month);
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = false;
    });
    try {
      final a = await SupabaseApostasRepository().listar();
      final c = await SupabaseConfiguracoesRepository().buscar();
      if (!mounted) return;
      setState(() {
        apostas = a;
        inicial = c?.bancaInicial ?? 0;
        loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = true;
        });
      }
    }
  }

  Iterable<Aposta> get doMes => apostas.where(
    (a) => a.data.year == mes.year && a.data.month == mes.month && a.finalizada,
  );
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Não foi possível carregar o Dashboard.'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _load,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    final total = calc.resultadoTotal(apostas);
    final mensal = calc.resultadoTotal(doMes);
    final inicioMes = calc.bancaNoInicioDoMes(mes, inicial, apostas);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dashboard', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _card('Banca inicial', _money(inicial)),
              _card('Banca atual', _money(inicial + total)),
              _card('Resultado total', _money(total)),
              _card(
                'Rentabilidade',
                '${calc.percentual(total, inicial).toStringAsFixed(2)}%',
              ),
              _card(
                'Finalizadas',
                '${apostas.where((a) => a.finalizada).length}',
              ),
              _card(
                'GREEN',
                '${apostas.where((a) => a.resultado == ResultadoAposta.green).length}',
              ),
              _card(
                'RED',
                '${apostas.where((a) => a.resultado == ResultadoAposta.red).length}',
              ),
              _card(
                'Taxa de acerto',
                '${calc.taxaAcerto(apostas).toStringAsFixed(1)}%',
              ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              IconButton(
                onPressed: () =>
                    setState(() => mes = DateTime(mes.year, mes.month - 1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(
                '${_mes(mes.month)} ${mes.year}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                onPressed: () =>
                    setState(() => mes = DateTime(mes.year, mes.month + 1)),
                icon: const Icon(Icons.chevron_right),
              ),
              TextButton(
                onPressed: () => setState(
                  () =>
                      mes = DateTime(DateTime.now().year, DateTime.now().month),
                ),
                child: const Text('Mês atual'),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _card('Banca início do mês', _money(inicioMes)),
              _card('Banca final do mês', _money(inicioMes + mensal)),
              _card('Resultado mensal', _money(mensal)),
              _card(
                'Rentabilidade mensal',
                '${calc.percentual(mensal, inicioMes).toStringAsFixed(2)}%',
              ),
              _card('Apostas no mês', '${doMes.length}'),
              _card(
                'Taxa de acerto mensal',
                '${calc.taxaAcerto(doMes).toStringAsFixed(1)}%',
              ),
            ],
          ),
          const SizedBox(height: 20),
          _calendario(),
          const SizedBox(height: 24),
          Text(
            'Resultado diário',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _barrasDiarias(),
          const SizedBox(height: 24),
          Text(
            'Evolução da banca',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _linhaBanca(),
          const SizedBox(height: 24),
          Text(
            'Resultado mensal',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _barrasMensais(),
          const SizedBox(height: 24),
          Text(
            'Resultado por estratégia',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          _estrategias(),
        ],
      ),
    );
  }

  Widget _card(String t, String v) => SizedBox(
    width: 190,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t),
            const SizedBox(height: 7),
            Text(v, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    ),
  );
  Widget _calendario() {
    final first = DateTime(mes.year, mes.month);
    final days = DateTime(mes.year, mes.month + 1, 0).day;
    final offset = first.weekday % 7;
    final grupos = calc.agruparPorDia(doMes);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                for (final d in const ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'])
                  Expanded(child: Center(child: Text(d))),
              ],
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                const alturaMinima = 76.0;
                final larguraCelula = constraints.maxWidth / 7;
                final proporcao = (larguraCelula / alturaMinima).clamp(
                  0.70,
                  1.60,
                );
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: proporcao,
                  ),
                  itemCount: offset + days,
                  itemBuilder: (_, i) {
                    if (i < offset) return const SizedBox();
                    final day = i - offset + 1;
                    final date = DateTime(mes.year, mes.month, day);
                    final list = grupos[date] ?? [];
                    final result = calc.resultadoTotal(list);
                    final bank = calc.bancaNoInicioDoDia(
                      date,
                      inicial,
                      apostas,
                    );
                    return InkWell(
                      onTap: list.isEmpty ? null : () => _dia(date, list, bank),
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: result > 0
                                ? Colors.green
                                : result < 0
                                ? Colors.red
                                : Colors.grey.shade300,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('$day'),
                            if (list.isNotEmpty) ...[
                              const Spacer(),
                              Text(
                                _money(result),
                                style: TextStyle(
                                  color: result >= 0
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${calc.percentual(result, bank).toStringAsFixed(2)}%',
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _barrasDiarias() {
    final g = calc.agruparPorDia(doMes);
    final vals = List.generate(
      DateTime(mes.year, mes.month + 1, 0).day,
      (i) => calc.resultadoTotal(g[DateTime(mes.year, mes.month, i + 1)] ?? []),
    );
    return _Bars(
      values: vals,
      labels: List.generate(vals.length, (i) => '${i + 1}'),
    );
  }

  Widget _linhaBanca() {
    final sorted = apostas.where((a) => a.finalizada).toList()
      ..sort((a, b) => a.data.compareTo(b.data));
    return _Line(
      values: [
        inicial,
        ...sorted.map((a) => a.bancaPosterior ?? a.bancaAnterior),
      ],
    );
  }

  Widget _barrasMensais() {
    final groups = <String, List<Aposta>>{};
    for (final a in apostas.where((a) => a.finalizada)) {
      final k = '${a.data.year}-${a.data.month}';
      groups.putIfAbsent(k, () => []).add(a);
    }
    final entries = groups.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return _Bars(
      values: entries.map((e) => calc.resultadoTotal(e.value)).toList(),
      labels: entries.map((e) => e.key).toList(),
    );
  }

  Widget _estrategias() {
    final e = calc.porEstrategia(apostas).entries.toList()
      ..sort((a, b) => b.value.resultado.compareTo(a.value.resultado));
    if (e.isEmpty) return const Text('Sem dados.');
    return Card(
      child: Column(
        children: e
            .map(
              (x) => ListTile(
                title: Text(x.key.replaceAll('_', ' ')),
                subtitle: Text(
                  '${x.value.quantidade} apostas • ${x.value.greens} GREEN • ${x.value.reds} RED • Acerto ${x.value.taxaAcerto.toStringAsFixed(1)}%',
                ),
                trailing: Text(
                  '${_money(x.value.resultado)}\n${x.value.percentual.toStringAsFixed(2)}%',
                  textAlign: TextAlign.end,
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  void _dia(DateTime d, List<Aposta> list, double bank) => showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('Apostas de ${d.day}/${d.month}'),
      content: SizedBox(
        width: 600,
        child: ListView(
          shrinkWrap: true,
          children: [
            ...list.map(
              (a) => ListTile(
                title: Text('${a.mandante} x ${a.visitante}'),
                subtitle: Text(
                  '${a.estrategia.replaceAll('_', ' ')} • ${a.competicao} • Odd ${a.odd} • Stake ${_money(a.stake)}',
                ),
                trailing: Text(
                  '${a.resultado.valorPersistido}\n${_money(a.resultadoLiquido)}',
                ),
              ),
            ),
            const Divider(),
            Text(
              'Resultado do dia: ${_money(calc.resultadoTotal(list))}\nPercentual do dia: ${calc.percentual(calc.resultadoTotal(list), bank).toStringAsFixed(2)}%',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    ),
  );
}

class _Bars extends StatelessWidget {
  const _Bars({required this.values, required this.labels});
  final List<double> values;
  final List<String> labels;
  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const Text('Sem dados.');
    final max = values.fold<double>(1, (m, v) => math.max(m, v.abs()));
    return SizedBox(
      height: 180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Tooltip(
                message: '${labels[i]}: ${_money(values[i])}',
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: math.max(2, values[i].abs() / max * 130),
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      color: values[i] >= 0 ? Colors.green : Colors.red,
                    ),
                    Text(
                      labels[i],
                      overflow: TextOverflow.clip,
                      style: const TextStyle(fontSize: 8),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.values});
  final List<double> values;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 180,
    width: double.infinity,
    child: CustomPaint(painter: _LinePainter(values)),
  );
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.v);
  final List<double> v;
  @override
  void paint(Canvas c, Size s) {
    if (v.length < 2) return;
    final min = v.reduce(math.min),
        max = v.reduce(math.max),
        range = max - min == 0 ? 1 : max - min;
    final p = Paint()
      ..color = Colors.green
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final x = i / (v.length - 1) * s.width;
      final y = s.height - (v[i] - min) / range * s.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => old.v != v;
}

String _money(double v) => 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';
String _mes(int m) => const [
  '',
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
][m];
