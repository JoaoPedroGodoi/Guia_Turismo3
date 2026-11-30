import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import '../controllers/lugar_controller.dart';
import 'cadastro_screen.dart';
import '../widgets/foto_lugar.dart';
import 'mapa_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Adia para depois do primeiro build (notifyListeners durante o build dá erro).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LugarController>().carregar();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final ctrl = context.watch<LugarController>();
    final nome = auth.usuario?.displayName?.split(' ').first ?? 'turista';
    return Scaffold(
      appBar: AppBar(
        title: Text('Olá, $nome'),
        actions: [
          IconButton(
            tooltip: 'Mapa',
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapaScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: auth.sair,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Novo local',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CadastroScreen()),
        ),
        child: const Icon(Icons.add_a_photo),
      ),
      body: ctrl.carregando
          ? const Center(child: CircularProgressIndicator())
          : ctrl.lugares.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(ctrl.erro.isEmpty
                          ? 'Nenhum local cadastrado.'
                          : ctrl.erro),
                      if (ctrl.erro.isNotEmpty)
                        TextButton(
                          onPressed: ctrl.carregar,
                          child: const Text('Tentar de novo'),
                        ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: ctrl.lugares.length,
                  itemBuilder: (context, i) {
                    final l = ctrl.lugares[i];
                    return Card(
                      margin: const EdgeInsets.all(8),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FotoLugar(foto: l.foto),
                          ListTile(
                            title: Text(l.nome),
                            subtitle: Text(l.descricao),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => ctrl.remover(l),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
