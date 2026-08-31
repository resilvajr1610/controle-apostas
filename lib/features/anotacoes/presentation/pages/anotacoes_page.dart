import 'package:apostas/features/anotacoes/data/repositories/anotacoes_repository.dart';
import 'package:apostas/features/anotacoes/domain/models/anotacao.dart';
import 'package:flutter/material.dart';

class AnotacoesPage extends StatefulWidget {
  const AnotacoesPage({this.repository, super.key});

  final AnotacoesRepository? repository;

  @override
  State<AnotacoesPage> createState() => _AnotacoesPageState();
}

class _AnotacoesPageState extends State<AnotacoesPage> {
  late final AnotacoesRepository _repository;
  final _pesquisaController = TextEditingController();
  List<Anotacao> _anotacoes = const [];
  String? _categoriaSelecionada;
  bool _carregando = true;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SupabaseAnotacoesRepository();
    _carregar();
  }

  @override
  void dispose() {
    _pesquisaController.dispose();
    super.dispose();
  }

  List<String> get _categorias {
    final categorias =
        _anotacoes
            .map((item) => _normalizarCategoria(item.categoria))
            .toSet()
            .toList()
          ..sort();
    return categorias;
  }

  List<Anotacao> get _anotacoesFiltradas {
    final termo = _pesquisaController.text.trim().toLowerCase();
    return _anotacoes.where((anotacao) {
      final correspondeCategoria =
          _categoriaSelecionada == null ||
          _normalizarCategoria(anotacao.categoria) == _categoriaSelecionada;
      final correspondePesquisa =
          termo.isEmpty ||
          anotacao.time.toLowerCase().contains(termo) ||
          anotacao.categoria.toLowerCase().contains(termo) ||
          anotacao.observacao.toLowerCase().contains(termo);
      return correspondeCategoria && correspondePesquisa;
    }).toList();
  }

  Map<String, List<Anotacao>> get _grupos {
    final grupos = <String, List<Anotacao>>{};
    for (final anotacao in _anotacoesFiltradas) {
      grupos
          .putIfAbsent(_normalizarCategoria(anotacao.categoria), () => [])
          .add(anotacao);
    }
    final categorias = grupos.keys.toList()..sort();
    return {for (final categoria in categorias) categoria: grupos[categoria]!};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cabecalho(),
                const SizedBox(height: 24),
                _filtros(),
                const SizedBox(height: 24),
                Expanded(child: _conteudo()),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: MediaQuery.sizeOf(context).width < 700
          ? FloatingActionButton(
              onPressed: () => _abrirFormulario(),
              tooltip: 'Nova anotação',
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _cabecalho() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Anotações',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Organize observações de times por categoria.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 700)
          FilledButton.icon(
            onPressed: () => _abrirFormulario(),
            icon: const Icon(Icons.add),
            label: const Text('Nova anotação'),
          ),
      ],
    );
  }

  Widget _filtros() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compacta = constraints.maxWidth < 680;
        final pesquisa = TextField(
          controller: _pesquisaController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Pesquisar',
            hintText: 'Time, categoria ou observação',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _pesquisaController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Limpar pesquisa',
                    onPressed: () {
                      _pesquisaController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
            border: const OutlineInputBorder(),
          ),
        );
        final categoria = DropdownButtonFormField<String?>(
          initialValue: _categoriaSelecionada,
          decoration: const InputDecoration(
            labelText: 'Categoria',
            prefixIcon: Icon(Icons.filter_list),
            border: OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('Todas')),
            ..._categorias.map(
              (item) => DropdownMenuItem(value: item, child: Text(item)),
            ),
          ],
          onChanged: (value) => setState(() => _categoriaSelecionada = value),
        );

        if (compacta) {
          return Column(
            children: [pesquisa, const SizedBox(height: 12), categoria],
          );
        }
        return Row(
          children: [
            Expanded(flex: 2, child: pesquisa),
            const SizedBox(width: 16),
            Expanded(child: categoria),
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
            const Text('Não foi possível carregar suas anotações.'),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _carregar,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    if (_grupos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.note_alt_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              _anotacoes.isEmpty
                  ? 'Nenhuma anotação cadastrada.'
                  : 'Nenhuma anotação encontrada.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: _grupos.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final grupo = _grupos.entries.elementAt(index);
        return _GrupoCategoria(
          categoria: grupo.key,
          anotacoes: grupo.value,
          onEditar: _abrirFormulario,
          onExcluir: _confirmarExclusao,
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
      final anotacoes = await _repository.listar();
      if (!mounted) return;
      setState(() {
        _anotacoes = anotacoes;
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

  Future<void> _abrirFormulario([Anotacao? anotacao]) async {
    final resultado = await showDialog<_DadosAnotacao>(
      context: context,
      builder: (context) =>
          _AnotacaoDialog(anotacao: anotacao, categorias: _categorias),
    );
    if (resultado == null) return;

    final agora = DateTime.now();
    final valor = Anotacao(
      id: anotacao?.id ?? agora.microsecondsSinceEpoch.toString(),
      categoria: resultado.categoria.trim().toUpperCase(),
      time: resultado.time.trim(),
      observacao: resultado.observacao.trim(),
      criadoEm: anotacao?.criadoEm ?? agora,
      atualizadoEm: agora,
    );

    try {
      if (anotacao == null) {
        await _repository.criar(valor);
      } else {
        await _repository.atualizar(valor);
      }
      await _carregar();
    } catch (_) {
      if (mounted) _mostrarErro('Não foi possível salvar a anotação.');
    }
  }

  Future<void> _confirmarExclusao(Anotacao anotacao) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir anotação?'),
        content: Text('A anotação de ${anotacao.time} será removida.'),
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
      await _repository.excluir(anotacao.id);
      await _carregar();
    } catch (_) {
      if (mounted) _mostrarErro('Não foi possível excluir a anotação.');
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(mensagem)));
  }
}

String _normalizarCategoria(String value) => value.trim().toUpperCase();

class _GrupoCategoria extends StatelessWidget {
  const _GrupoCategoria({
    required this.categoria,
    required this.anotacoes,
    required this.onEditar,
    required this.onExcluir,
  });

  final String categoria;
  final List<Anotacao> anotacoes;
  final ValueChanged<Anotacao> onEditar;
  final ValueChanged<Anotacao> onExcluir;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: colors.secondaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    categoria,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .5,
                    ),
                  ),
                ),
                Text('${anotacoes.length}'),
              ],
            ),
          ),
          for (var index = 0; index < anotacoes.length; index++) ...[
            if (index > 0) const Divider(height: 1, indent: 20, endIndent: 20),
            _AnotacaoItem(
              anotacao: anotacoes[index],
              onEditar: () => onEditar(anotacoes[index]),
              onExcluir: () => onExcluir(anotacoes[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnotacaoItem extends StatelessWidget {
  const _AnotacaoItem({
    required this.anotacao,
    required this.onEditar,
    required this.onExcluir,
  });

  final Anotacao anotacao;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 10, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Icon(Icons.circle, size: 7),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anotacao.time,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (anotacao.observacao.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    anotacao.observacao,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: onEditar,
            tooltip: 'Editar',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: onExcluir,
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _DadosAnotacao {
  const _DadosAnotacao({
    required this.categoria,
    required this.time,
    required this.observacao,
  });

  final String categoria;
  final String time;
  final String observacao;
}

class _AnotacaoDialog extends StatefulWidget {
  const _AnotacaoDialog({this.anotacao, required this.categorias});

  final Anotacao? anotacao;
  final List<String> categorias;

  @override
  State<_AnotacaoDialog> createState() => _AnotacaoDialogState();
}

class _AnotacaoDialogState extends State<_AnotacaoDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _categoriaController;
  late final TextEditingController _timeController;
  late final TextEditingController _observacaoController;

  @override
  void initState() {
    super.initState();
    _categoriaController = TextEditingController(
      text: widget.anotacao?.categoria,
    );
    _timeController = TextEditingController(text: widget.anotacao?.time);
    _observacaoController = TextEditingController(
      text: widget.anotacao?.observacao,
    );
  }

  @override
  void dispose() {
    _categoriaController.dispose();
    _timeController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.anotacao == null ? 'Nova anotação' : 'Editar anotação',
      ),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Autocomplete<String>(
                initialValue: TextEditingValue(text: _categoriaController.text),
                optionsBuilder: (value) => widget.categorias.where(
                  (categoria) => categoria.toLowerCase().contains(
                    value.text.trim().toLowerCase(),
                  ),
                ),
                onSelected: (value) => _categoriaController.text = value,
                fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                  controller.addListener(() {
                    _categoriaController.text = controller.text;
                  });
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: true,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Categoria',
                      hintText: 'Selecione ou digite uma nova',
                      border: OutlineInputBorder(),
                    ),
                    validator: _obrigatorio,
                  );
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _timeController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Time',
                  border: OutlineInputBorder(),
                ),
                validator: _obrigatorio,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _observacaoController,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Observação',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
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
  }

  String? _obrigatorio(String? value) => value == null || value.trim().isEmpty
      ? 'Este campo é obrigatório.'
      : null;

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _DadosAnotacao(
        categoria: _categoriaController.text,
        time: _timeController.text,
        observacao: _observacaoController.text,
      ),
    );
  }
}
