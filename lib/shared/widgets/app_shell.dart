import 'package:apostas/features/anotacoes/presentation/pages/anotacoes_page.dart';
import 'package:apostas/features/apostas/presentation/pages/apostas_page.dart';
import 'package:apostas/features/configuracoes/presentation/pages/configuracoes_page.dart';
import 'package:apostas/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:apostas/features/regras/presentation/pages/regras_page.dart';
import 'package:flutter/material.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _dataRevision = 0;

  static const _items = [
    (Icons.space_dashboard_outlined, Icons.space_dashboard, 'Dashboard'),
    (Icons.sports_soccer_outlined, Icons.sports_soccer, 'Apostas'),
    (Icons.notes_outlined, Icons.notes, 'Anotações'),
    (Icons.rule_outlined, Icons.rule, 'Regras'),
    (Icons.settings_outlined, Icons.settings, 'Configurações'),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        return Scaffold(
          appBar: isDesktop ? null : AppBar(title: const Text('Apostas')),
          body: Row(
            children: [
              if (isDesktop) ...[
                NavigationRail(
                  extended: constraints.maxWidth >= 1200,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Icon(Icons.analytics_outlined, size: 32),
                  ),
                  destinations: _items
                      .map(
                        (item) => NavigationRailDestination(
                          icon: Icon(item.$1),
                          selectedIcon: Icon(item.$2),
                          label: Text(item.$3),
                        ),
                      )
                      .toList(),
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectPage,
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(child: _page()),
            ],
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectPage,
                  destinations: _items
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.$1),
                          selectedIcon: Icon(item.$2),
                          label: item.$3,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }

  void _selectPage(int index) => setState(() => _selectedIndex = index);

  Widget _page() => switch (_selectedIndex) {
    0 => DashboardPage(key: ValueKey(_dataRevision)),
    1 => ApostasPage(onDataChanged: _dadosAlterados),
    2 => const AnotacoesPage(),
    3 => const RegrasPage(),
    _ => ConfiguracoesPage(onDataChanged: _dadosAlterados),
  };

  void _dadosAlterados() => setState(() => _dataRevision++);
}
