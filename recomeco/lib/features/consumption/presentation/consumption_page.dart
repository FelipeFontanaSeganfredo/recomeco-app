import 'package:flutter/material.dart';

import '../../relapses/presentation/relapses_tab.dart';
import 'daily_logs_tab.dart';

/// Tela de registros, com as abas de diário e de recaídas.
class ConsumptionPage extends StatelessWidget {
  const ConsumptionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Registros'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Diário'),
              Tab(text: 'Recaídas'),
            ],
          ),
        ),
        body: const TabBarView(children: [DailyLogsTab(), RelapsesTab()]),
      ),
    );
  }
}
