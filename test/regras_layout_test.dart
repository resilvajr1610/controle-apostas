import 'package:apostas/features/regras/data/repositories/regras_repository.dart';
import 'package:apostas/features/regras/domain/models/regra.dart';
import 'package:apostas/features/regras/presentation/pages/regras_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _RegrasRepositoryFake implements RegrasRepository {
  _RegrasRepositoryFake({List<Regra>? regras})
    : regras = regras ?? [_regra('1', 'ASSISTIR AO VIVO', 1)];

  final List<Regra> regras;
  List<Regra> ultimaReordenacao = const [];
  Regra? ultimaCriada;

  @override
  Future<List<Regra>> listar() async => List<Regra>.of(regras)
    ..sort((a, b) {
      final porOrdem = a.ordem.compareTo(b.ordem);
      return porOrdem != 0 ? porOrdem : a.createdAt.compareTo(b.createdAt);
    });

  @override
  Future<void> atualizar(Regra regra) async {}

  @override
  Future<void> criar(Regra regra) async => ultimaCriada = regra;

  @override
  Future<void> excluir(String id) async {}

  @override
  Future<void> reordenar(List<Regra> regras) async {
    ultimaReordenacao = regras;
    for (final regra in regras) {
      final index = this.regras.indexWhere((item) => item.id == regra.id);
      this.regras[index] = regra;
    }
  }
}

Regra _regra(String id, String texto, int ordem) => Regra(
  id: id,
  texto: texto,
  ativo: true,
  ordem: ordem,
  createdAt: DateTime(2026),
);

void main() {
  for (final tamanho in [const Size(1200, 800), const Size(390, 800)]) {
    testWidgets('Regras renderiza sem erro em ${tamanho.width}px', (
      tester,
    ) async {
      tester.view.physicalSize = tamanho;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(home: RegrasPage(repository: _RegrasRepositoryFake())),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Regras'), findsOneWidget);
      expect(
        find.text('Cadastre as regras gerais utilizadas nas estratégias.'),
        findsOneWidget,
      );
      expect(find.text('Adicionar'), findsOneWidget);
      expect(find.text('ASSISTIR AO VIVO'), findsOneWidget);

      final titulo = tester.getRect(find.text('Regras'));
      final subtitulo = tester.getRect(
        find.text('Cadastre as regras gerais utilizadas nas estratégias.'),
      );
      expect(titulo.bottom, lessThanOrEqualTo(subtitulo.top));
    });
  }

  testWidgets('reordena e persiste ordens normalizadas', (tester) async {
    final repository = _RegrasRepositoryFake(
      regras: [
        _regra('1', 'REGRA 1', 1),
        _regra('2', 'REGRA 2', 2),
        _regra('3', 'REGRA 3', 3),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(home: RegrasPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    final lista = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    lista.onReorder(2, 0);
    await tester.pumpAndSettle();

    expect(repository.ultimaReordenacao.map((regra) => regra.id), [
      '3',
      '1',
      '2',
    ]);
    expect(repository.ultimaReordenacao.map((regra) => regra.ordem), [1, 2, 3]);
    expect(
      tester.getTopLeft(find.text('REGRA 3')).dy,
      lessThan(tester.getTopLeft(find.text('REGRA 1')).dy),
    );

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpWidget(
      MaterialApp(home: RegrasPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(find.text('REGRA 3')).dy,
      lessThan(tester.getTopLeft(find.text('REGRA 1')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('nova regra recebe a próxima ordem no final', (tester) async {
    final repository = _RegrasRepositoryFake(
      regras: [_regra('1', 'REGRA 1', 1), _regra('2', 'REGRA 2', 2)],
    );
    await tester.pumpWidget(
      MaterialApp(home: RegrasPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'REGRA NOVA');
    await tester.tap(find.text('Adicionar'));
    await tester.pumpAndSettle();

    expect(repository.ultimaCriada?.ordem, 3);
  });
}
