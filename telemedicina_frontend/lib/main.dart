import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/paciente/perfil_screen.dart';
import 'screens/medico/perfil_medico_screen.dart';
import 'screens/editar_perfil_screen.dart';
import 'models/user.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Telemedicina La Guajira',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/editarPerfil': (context) {
          final user = ModalRoute.of(context)!.settings.arguments as User;
          return EditarPerfilScreen(user: user);
        },
        '/perfilPaciente': (context) {
          final user = ModalRoute.of(context)!.settings.arguments as User;
          return PerfilScreen(user: user);
        },
        '/perfilMedico': (context) {
          final user = ModalRoute.of(context)!.settings.arguments as User;
          return PerfilMedicoScreen(user: user);
        },
      },
    );
  }
}

