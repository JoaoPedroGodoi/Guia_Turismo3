import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Guia Turismo',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 32),
                if (auth.carregando)
                  const CircularProgressIndicator()
                else
                  FilledButton.icon(
                    onPressed: auth.entrar,
                    icon: const Icon(Icons.login),
                    label: const Text('Entrar com Google'),
                  ),
                if (auth.erro.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    auth.erro,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
