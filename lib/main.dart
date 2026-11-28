import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'rotas.dart';
import 'services/sqflite_inicializacao.dart';
import 'viewmodels/cliente_viewmodel.dart';
import 'viewmodels/configuracoes_viewmodel.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'viewmodels/fornecedor_viewmodel.dart';
import 'viewmodels/item_viewmodel.dart';
import 'viewmodels/navegacao_viewmodel.dart';
import 'viewmodels/orcamento_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  inicializarSqflite();

  final configuracoes = ConfiguracoesViewModel();
  await configuracoes.carregar();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: configuracoes),
        ChangeNotifierProvider(create: (_) => NavegacaoViewModel()),
        ChangeNotifierProvider(
            create: (_) =>
                ItemViewModel(estoqueMinimo: configuracoes.estoqueMinimo)
                  ..carregar()),
        ChangeNotifierProvider(
            create: (_) => FornecedorViewModel()..carregar()),
        ChangeNotifierProvider(create: (_) => ClienteViewModel()..carregar()),
        ChangeNotifierProvider(create: (_) => OrcamentoViewModel()..carregar()),
        ProxyProvider3<ItemViewModel, ClienteViewModel, OrcamentoViewModel,
            DashboardViewModel>(
          update: (_, itens, clientes, orcamentos, __) =>
              DashboardViewModel.calcular(
            itens: itens,
            clientes: clientes,
            orcamentos: orcamentos,
          ),
        ),
      ],
      child: const MovelControlApp(),
    ),
  );
}

class MovelControlApp extends StatelessWidget {
  const MovelControlApp({super.key});

  static const _corBase = Colors.brown;

  @override
  Widget build(BuildContext context) {
    final tema = context
        .select<ConfiguracoesViewModel, ThemeMode>((config) => config.tema);

    return MaterialApp(
      title: 'MovelControl',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _corBase),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: _corBase, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      themeMode: tema,
      initialRoute: Rotas.inicio,
      onGenerateRoute: Rotas.gerar,
    );
  }
}
