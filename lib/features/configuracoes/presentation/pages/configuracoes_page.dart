import 'dart:convert';
import 'dart:typed_data';
import 'package:apostas/core/services/banca_service.dart';
import 'package:apostas/features/anotacoes/data/repositories/anotacoes_repository.dart';
import 'package:apostas/features/apostas/data/repositories/apostas_repository.dart';
import 'package:apostas/features/apostas/domain/models/aposta.dart';
import 'package:apostas/features/configuracoes/data/repositories/configuracoes_repository.dart';
import 'package:apostas/features/configuracoes/domain/models/configuracao.dart';
import 'package:apostas/features/configuracoes/domain/services/backup_service.dart';
import 'package:apostas/features/auth/data/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({this.onDataChanged, super.key});
  final VoidCallback? onDataChanged;
  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  late final ApostasRepository apostasRepo;
  late final AnotacoesRepository anotacoesRepo;
  late final ConfiguracoesRepository configRepo;
  late final BackupService backup;
  final banca = TextEditingController();
  String moeda = 'BRL';
  List<Aposta> apostas = [];
  int notas = 0;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    apostasRepo = SupabaseApostasRepository();
    anotacoesRepo = SupabaseAnotacoesRepository();
    configRepo = SupabaseConfiguracoesRepository();
    backup = BackupService(apostasRepo, anotacoesRepo, configRepo);
    _load();
  }

  @override
  void dispose() {
    banca.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final config = await configRepo.buscar();
    final lista = await apostasRepo.listar();
    final anotacoes = await anotacoesRepo.listar();
    if (!mounted) return;
    setState(() {
      banca.text = (config?.bancaInicial ?? 0).toStringAsFixed(2);
      moeda = config?.moeda ?? 'BRL';
      apostas = lista;
      notas = anotacoes.length;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    final sorted = [...apostas]..sort((a, b) => a.data.compareTo(b.data));
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configurações',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 20),
            _section(
              'Banca inicial',
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: banca,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Valor',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<String>(
                      initialValue: moeda,
                      items: const [
                        DropdownMenuItem(value: 'BRL', child: Text('BRL')),
                      ],
                      onChanged: (v) => moeda = v!,
                      decoration: const InputDecoration(
                        labelText: 'Moeda',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(onPressed: _salvar, child: const Text('Salvar')),
                ],
              ),
            ),
            _section(
              'Informações do banco',
              Text(
                'Apostas: ${apostas.length}\nAnotações: $notas\nPrimeira aposta: ${sorted.isEmpty ? '-' : _date(sorted.first.data)}\nÚltima aposta: ${sorted.isEmpty ? '-' : _date(sorted.last.data)}',
              ),
            ),
            _section(
              'Backup e exportação',
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    onPressed: _exportJson,
                    icon: const Icon(Icons.download),
                    label: const Text('Exportar backup'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _importJson,
                    icon: const Icon(Icons.upload),
                    label: const Text('Importar backup'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _exportCsv,
                    icon: const Icon(Icons.table_view),
                    label: const Text('Exportar apostas CSV'),
                  ),
                ],
              ),
            ),
            _section(
              'Usuário',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(Supabase.instance.client.auth.currentUser?.email ?? '-'),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _sair,
                    icon: const Icon(Icons.logout),
                    label: const Text('Sair'),
                  ),
                ],
              ),
            ),
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Zona de risco',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Esta operação é irreversível caso não exista um backup.',
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _delete,
                      icon: const Icon(Icons.delete_forever),
                      label: const Text('Apagar todos os dados'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Os dados são armazenados com segurança no Supabase e isolados por usuário.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    ),
  );

  Future<void> _salvar() async {
    final value = double.tryParse(banca.text.replaceAll(',', '.'));
    if (value == null) {
      _msg('Informe uma banca válida.');
      return;
    }
    if (!await _confirm(
      'Alterar a banca inicial recalculará o histórico da banca.',
    )) {
      return;
    }
    await configRepo.atualizar(Configuracao(bancaInicial: value, moeda: moeda));
    await BancaService(apostasRepo, configRepo).recalcular();
    await _load();
    widget.onDataChanged?.call();
    _msg('Configuração salva.');
  }

  Future<void> _exportJson() async => FileSaver.instance.saveFile(
    name: 'backup_apostas',
    bytes: Uint8List.fromList(utf8.encode(await backup.exportarJson())),
    fileExtension: 'json',
    mimeType: MimeType.json,
  );
  Future<void> _exportCsv() async => FileSaver.instance.saveFile(
    name: 'apostas',
    bytes: Uint8List.fromList(utf8.encode(await backup.exportarCsv())),
    fileExtension: 'csv',
    mimeType: MimeType.csv,
  );
  Future<void> _importJson() async {
    _msg(
      'A importação está temporariamente desabilitada para evitar registros duplicados.',
    );
  }

  Future<void> _sair() async {
    await AuthRepository().sair();
  }

  Future<void> _delete() async {
    if (!await _confirm(
      'Apagar apostas, anotações e configuração? Esta operação é irreversível sem backup.',
    )) {
      return;
    }
    await backup.apagarTudo();
    await _load();
    _msg('Todos os dados foram apagados.');
  }

  Future<bool> _confirm(String text) async =>
      (await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Confirmação'),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      )) ??
      false;
  void _msg(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
