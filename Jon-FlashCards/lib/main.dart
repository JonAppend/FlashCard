import 'package:flutter/material.dart';

import 'notificacoes.dart';
import 'telas/home_screen.dart';

/// Ponto de entrada do app.
Future<void> main() async {
  // Necessário antes de usar plugins (como o de notificações) no main.
  WidgetsFlutterBinding.ensureInitialized();
  await Notificacoes.iniciar();
  runApp(const FlashcardsApp());
}

/// Widget raiz: define o tema e a tela inicial.
class FlashcardsApp extends StatelessWidget {
  const FlashcardsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlashCards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Gera toda a paleta a partir de uma cor (verde-azulado, igual ao app web)
        colorSchemeSeed: const Color(0xFF0E7C66),
      ),
      home: const HomeScreen(),
    );
  }
}
