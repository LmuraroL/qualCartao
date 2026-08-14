// Ponto de entrada do aplicativo Flutter
// Equivalente ao método main() em Java

import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  // Inicializa o Flutter e executa o app
  runApp(const AssistenteCartoesApp());
}

// Widget principal do aplicativo
// StatelessWidget porque este widget não tem estado mutável
class AssistenteCartoesApp extends StatelessWidget {
  const AssistenteCartoesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Configurações do app
      title: 'qualCartao',
      debugShowCheckedModeBanner: false, // Remove a faixa de debug
      // Tema usando Material 3 (Material You)
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple, // Cor base do tema
          brightness: Brightness.light,
        ),
        useMaterial3: true, // Habilita Material 3
      ),

      // Tela inicial do app
      home: const HomePage(),
    );
  }
}
