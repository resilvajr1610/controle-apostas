import 'package:apostas/features/regras/data/repositories/regras_repository.dart';
import 'package:apostas/features/regras/domain/models/regra.dart';
import 'package:flutter/material.dart';

class RegrasPage extends StatefulWidget {
  const RegrasPage({this.repository, super.key});

  final RegrasRepository? repository;

  @override
  State<RegrasPage> createState() => _RegrasPageState();
}

class _RegrasPageState extends State<RegrasPage> {
  late final RegrasRepository _repository;
  final _textoController = TextEditingController();
  List<Regra> _regras = const [];
  bool _carregando = true;
  bool _salvando = false;
  bool _salvandoOrdem = false;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SupabaseRegrasRepository();
    _carregar();
  }

  @override
  void dispose() {
    _textoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Padding(
            padding: EdgeInsets.all(
              MediaQuery.sizeOf(context).width < 700 ? 20 : 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Regras',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Cadastre as regras gerais utilizadas nas estratégias.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _formulario(),
                const SizedBox(height: 24),
                Expanded(child: _conteudo()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _formulario() {
    final campo = TextField(
      controller: _textoController,
      enabled: !_salvando,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _adicionar(),
      decoration: const InputDecoration(
        labelText: 'Nova regra',
        hintText: 'Escreva uma nova regra...',
        prefixIcon: Icon(Icons.rule_outlined),
        border: OutlineInputBorder(),
      ),
    );
    final botao = FilledButton.icon(
      onPressed: _salvando ? null : _adicionar,
      icon: _salvando
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.add),
      label: const Text('Adicionar'),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [campo, const SizedBox(height: 12), botao],
          );
        }
        return Row(
          children: [
            Expanded(child: campo),
            const SizedBox(width: 12),
            botao,
          ],
        );
      },
    );
  }

  Widget _conteudo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Não foi possível carregar as regras.'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _carregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    if (_regras.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.rule_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhuma regra cadastrada.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      itemCount: _regras.length,
      onReorder: _reordenar,
      itemBuilder: (context, index) {
        final regra = _regras[index];
        return Padding(
          key: ValueKey(regra.id),
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(regra.texto),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PopupMenuButton<String>(
                    onSelected: (acao) {
                      if (acao == 'editar') _editar(regra);
                      if (acao == 'excluir') _confirmarExclusao(regra);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'editar', child: Text('Editar')),
                      PopupMenuItem(value: 'excluir', child: Text('Excluir')),
                    ],
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    enabled: !_salvandoOrdem,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.drag_indicator),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
      _erro = false;
    });
    try {
      final regras = await _repository.listar();
      if (!mounted) return;
      setState(() {
        _regras = regras;
        _carregando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = true;
      });
    }
  }

  Future<void> _adicionar() async {
    final texto = _textoController.text.trim();
    if (texto.isEmpty) {
      _mostrarErro('Escreva uma regra antes de adicionar.');
      return;
    }
    if (_salvando) return;
    setState(() => _salvando = true);
    final agora = DateTime.now();
    final proximaOrdem = _regras.isEmpty
        ? 1
        : _regras.map((regra) => regra.ordem).reduce((a, b) => a > b ? a : b) +
              1;
    try {
      await _repository.criar(
        Regra(
          id: '',
          texto: texto,
          ativo: true,
          ordem: proximaOrdem,
          createdAt: agora,
        ),
      );
      _textoController.clear();
      await _carregar();
    } catch (_) {
      if (mounted) _mostrarErro('Não foi possível adicionar a regra.');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _editar(Regra regra) async {
    final controller = TextEditingController(text: regra.texto);
    final texto = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar regra'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Regra',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) Navigator.pop(dialogContext, value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, controller.text);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (texto == null) return;

    try {
      await _repository.atualizar(
        Regra(
          id: regra.id,
          texto: texto.trim(),
          ativo: regra.ativo,
          ordem: regra.ordem,
          createdAt: regra.createdAt,
        ),
      );
      await _carregar();
    } catch (_) {
      if (mounted) _mostrarErro('Não foi possível editar a regra.');
    }
  }

  Future<void> _confirmarExclusao(Regra regra) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir regra?'),
        content: const Text('Tem certeza que deseja excluir esta regra?'),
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
    if (confirmado != true) return;

    try {
      await _repository.excluir(regra.id);
      final restantes = _regras.where((item) => item.id != regra.id).toList();
      final normalizadas = _normalizarOrdens(restantes);
      await _repository.reordenar(normalizadas);
      await _carregar();
    } catch (_) {
      if (mounted) _mostrarErro('Não foi possível excluir a regra.');
    }
  }

  Future<void> _reordenar(int oldIndex, int newIndex) async {
    if (_salvandoOrdem || oldIndex == newIndex) return;
    if (newIndex > oldIndex) newIndex--;
    if (oldIndex == newIndex) return;

    final reordenadas = List<Regra>.of(_regras);
    final movida = reordenadas.removeAt(oldIndex);
    reordenadas.insert(newIndex, movida);
    final normalizadas = _normalizarOrdens(reordenadas);

    setState(() {
      _regras = normalizadas;
      _salvandoOrdem = true;
    });
    try {
      await _repository.reordenar(normalizadas);
    } catch (erro, stackTrace) {
      debugPrint('Erro ao salvar a ordem das regras: $erro');
      debugPrintStack(stackTrace: stackTrace);
      await _carregar();
      if (mounted) _mostrarErro('Não foi possível salvar a nova ordem.');
    } finally {
      if (mounted) setState(() => _salvandoOrdem = false);
    }
  }

  List<Regra> _normalizarOrdens(List<Regra> regras) => [
    for (var index = 0; index < regras.length; index++)
      Regra(
        id: regras[index].id,
        texto: regras[index].texto,
        ativo: regras[index].ativo,
        ordem: index + 1,
        createdAt: regras[index].createdAt,
      ),
  ];

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }
}
