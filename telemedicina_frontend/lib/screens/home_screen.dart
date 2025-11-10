import 'package:flutter/material.dart';
import '../models/user.dart';
import 'paciente/home_paciente_screen.dart';
import 'medico/home_medico_screen.dart';

class HomeScreen extends StatelessWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    // Redirigir según el rol del usuario
    if (user.rol == 'paciente') {
      return HomePacienteScreen(user: user);
    } else if (user.rol == 'medico') {
      return HomeMedicoScreen(user: user);
    } else {
      // Admin u otro rol (por ahora redirigir a paciente)
      return HomePacienteScreen(user: user);
    }
  }
}