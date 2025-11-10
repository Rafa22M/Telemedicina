import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user.dart';

class AuthService {
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        await _saveToken(data['data']['token']);
        
        return {
          'success': true,
          'user': User.fromJson(data['data']['usuario']),
          'token': data['data']['token'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al iniciar sesión',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Registro de paciente
  Future<Map<String, dynamic>> registro({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    String? telefono,
    String? comunidad,
    String? idioma,
  }) async {
    try {
      final body = {
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'password': password,
        'rol': 'paciente', // Siempre paciente en registro público
      };

      // Agregar campos opcionales solo si no están vacíos
      if (telefono != null && telefono.isNotEmpty) {
        body['telefono'] = telefono;
      }
      if (comunidad != null && comunidad.isNotEmpty) {
        body['comunidad'] = comunidad;
      }
      if (idioma != null && idioma.isNotEmpty) {
        body['idioma'] = idioma;
      }

      final response = await http.post(
        Uri.parse(ApiConfig.registro),
        headers: ApiConfig.headers,
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success']) {
        return {
          'success': true,
          'message': data['message'] ?? 'Registro exitoso',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Error al registrarse',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Error de conexión: $e',
      };
    }
  }

  // Logout
  Future<void> logout() async {
    await removeToken();
  }
}
